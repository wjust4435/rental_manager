//---------------------------------------------------------------------
// Rental ERP — Desktop OAuth 2.0 PKCE Loopback Client (Windows / Linux)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const String _kDefaultDesktopClientId =
    '267588831798-6k8k2huqueq085ta3tbq374tmslc4e67.apps.googleusercontent.com';
const String _kFlavorRaw = String.fromEnvironment('FLAVOR', defaultValue: 'github');
bool get _kIsFdroidFlavor => _kFlavorRaw.trim().toLowerCase() == 'fdroid';

const String _kDesktopClientIdEnv = String.fromEnvironment(
  'GOOGLE_DESKTOP_CLIENT_ID',
  defaultValue: '',
);
const String _kDesktopClientSecretEnv = String.fromEnvironment(
  'GOOGLE_DESKTOP_CLIENT_SECRET',
  defaultValue: '',
);

/// Pure-Dart OAuth 2.0 Authorization Code + PKCE (`S256`) loopback flow for
/// desktop platforms (Windows & Linux) where `google_sign_in` has no native
/// implementation.
///
/// Requires a **Google Cloud "Desktop app" OAuth 2.0 Client ID** (configured
/// either at build time via `--dart-define=GOOGLE_DESKTOP_CLIENT_ID=...` and
/// optional `--dart-define=GOOGLE_DESKTOP_CLIENT_SECRET=...`, or entered by the
/// user inside Settings → Backup & Restore).
class DesktopGoogleOAuth {
  static const String prefClientId = 'desktop_google_client_id';
  static const String prefClientSecret = 'desktop_google_client_secret';
  static const String prefAccessToken = 'desktop_google_access_token';
  static const String prefRefreshToken = 'desktop_google_refresh_token';
  static const String prefExpiresAtUtc = 'desktop_google_expires_at_utc';

  static const String _authEndpoint = 'https://accounts.google.com/o/oauth2/v2/auth';
  static const String _tokenEndpoint = 'https://oauth2.googleapis.com/token';
  static const String _revokeEndpoint = 'https://oauth2.googleapis.com/revoke';
  static const String _userinfoEndpoint = 'https://www.googleapis.com/oauth2/v3/userinfo';
  static const Duration _authTimeout = Duration(minutes: 3);

  static bool get isSupportedPlatform => Platform.isWindows || Platform.isLinux;

  static Future<String> getClientId() async {
    if (_kIsFdroidFlavor) return '';
    final env = _kDesktopClientIdEnv.trim();
    if (env.isNotEmpty) return env;
    final prefs = await SharedPreferences.getInstance();
    final saved = (prefs.getString(prefClientId) ?? '').trim();
    if (saved.isNotEmpty) return saved;
    return _kDefaultDesktopClientId;
  }

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  static Future<String> _readSecret(String key) async {
    try {
      final v = await _secureStorage.read(key: key);
      if (v != null && v.isNotEmpty) return v.trim();
      final prefs = await SharedPreferences.getInstance();
      final legacy = (prefs.getString(key) ?? '').trim();
      if (legacy.isNotEmpty) {
        await _secureStorage.write(key: key, value: legacy);
        await prefs.remove(key);
        return legacy;
      }
      return '';
    } on MissingPluginException {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getString(key) ?? '').trim();
    } on PlatformException {
      // OS keychain / DPAPI unavailable or locked — fail gracefully without plaintext fallback.
      return '';
    }
  }

  static Future<void> _writeSecret(String key, String value) async {
    final v = value.trim();
    try {
      if (v.isEmpty) {
        await _secureStorage.delete(key: key);
      } else {
        await _secureStorage.write(key: key, value: v);
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(key);
    } on MissingPluginException {
      final prefs = await SharedPreferences.getInstance();
      if (v.isEmpty) {
        await prefs.remove(key);
      } else {
        await prefs.setString(key, v);
      }
    } on PlatformException {
      if (v.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(key);
      } else {
        throw Exception('Secure OS storage is unavailable. Credential could not be saved safely.');
      }
    }
  }

  static Future<String> getClientSecret() async {
    final env = _kDesktopClientSecretEnv.trim();
    if (env.isNotEmpty) return env;
    return _readSecret(prefClientSecret);
  }

  static Future<bool> hasClientConfig() async => (await getClientId()).isNotEmpty;

  static Future<void> saveClientConfig({
    required String clientId,
    String clientSecret = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final id = clientId.trim();
    final secret = clientSecret.trim();
    if (id.isEmpty) {
      await prefs.remove(prefClientId);
      await _writeSecret(prefClientSecret, '');
    } else {
      await prefs.setString(prefClientId, id);
      await _writeSecret(prefClientSecret, secret);
    }
  }

  static bool get hasBuildTimeClientId =>
      !_kIsFdroidFlavor && (_kDesktopClientIdEnv.trim().isNotEmpty || _kDefaultDesktopClientId.isNotEmpty);

  /// Generates a URL-safe base64 string without padding from secure randomness.
  static String generateRandomToken({int byteLength = 32}) {
    final rng = Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  /// Computes RFC 7636 PKCE `S256` challenge for [verifier].
  static String pkceChallengeS256(String verifier) {
    final digest = sha256.convert(utf8.encode(verifier));
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }

  /// Builds the Google OAuth 2.0 authorization URL.
  static Uri buildAuthorizationUri({
    required String clientId,
    required String redirectUri,
    required List<String> scopes,
    required String state,
    required String codeChallenge,
  }) {
    return Uri.parse(_authEndpoint).replace(
      queryParameters: {
        'client_id': clientId,
        'redirect_uri': redirectUri,
        'response_type': 'code',
        'scope': scopes.join(' '),
        'state': state,
        'code_challenge': codeChallenge,
        'code_challenge_method': 'S256',
        'access_type': 'offline',
        'prompt': 'consent',
      },
    );
  }

  /// Returns a valid cached access token, refreshing silently via
  /// `refresh_token` when expired. Never opens a browser window.
  static Future<String?> getValidAccessToken({http.Client? httpClient}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = await _readSecret(prefAccessToken);
    final expiresRaw = (prefs.getString(prefExpiresAtUtc) ?? '').trim();
    final expiresAt = DateTime.tryParse(expiresRaw)?.toUtc();
    if (token.isNotEmpty && expiresAt != null && expiresAt.isAfter(DateTime.now().toUtc())) {
      return token;
    }

    final refreshToken = await _readSecret(prefRefreshToken);
    if (refreshToken.isEmpty) return null;

    return refreshAccessToken(refreshToken: refreshToken, httpClient: httpClient);
  }

  /// Exchanges a stored `refresh_token` for a fresh `access_token`.
  static Future<String?> refreshAccessToken({
    required String refreshToken,
    http.Client? httpClient,
  }) async {
    final clientId = await getClientId();
    if (clientId.isEmpty) return null;
    final clientSecret = await getClientSecret();

    final client = httpClient ?? http.Client();
    final owns = httpClient == null;
    try {
      final body = <String, String>{
        'client_id': clientId,
        'refresh_token': refreshToken,
        'grant_type': 'refresh_token',
      };
      if (clientSecret.isNotEmpty) {
        body['client_secret'] = clientSecret;
      }
      final resp = await client.post(
        Uri.parse(_tokenEndpoint),
        headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body,
      ).timeout(const Duration(seconds: 25));
      if (resp.statusCode != 200) {
        if (resp.statusCode == 400 && resp.body.contains('invalid_grant')) {
          final prefs = await SharedPreferences.getInstance();
          await _writeSecret(prefAccessToken, '');
          await _writeSecret(prefRefreshToken, '');
          await prefs.remove(prefExpiresAtUtc);
        }
        return null;
      }
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final newToken = (data['access_token'] as String? ?? '').trim();
      final rotatedRefresh = (data['refresh_token'] as String? ?? '').trim();
      final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 3600;
      if (newToken.isEmpty) return null;
      final expiresAt = DateTime.now().toUtc().add(Duration(seconds: max(60, expiresIn - 60)));
      final prefs = await SharedPreferences.getInstance();
      await _writeSecret(prefAccessToken, newToken);
      await prefs.setString(prefExpiresAtUtc, expiresAt.toIso8601String());
      if (rotatedRefresh.isNotEmpty) {
        await _writeSecret(prefRefreshToken, rotatedRefresh);
      }
      return newToken;
    } catch (_) {
      return null;
    } finally {
      if (owns) client.close();
    }
  }

  /// Launches the system browser for interactive Google sign-in, receives the
  /// OAuth authorization code on `http://127.0.0.1:<port>/callback`, exchanges
  /// it with PKCE, fetches the user's email, and saves tokens locally.
  static Future<String?> signInInteractive({
    required List<String> scopes,
    http.Client? httpClient,
  }) async {
    final clientId = await getClientId();
    if (clientId.isEmpty) {
      throw Exception(
        'Desktop Google OAuth Client ID is not set yet. Tap "Connect Google Drive" to configure it, or pick your Google Drive for Desktop folder under Local Backup Folder.',
      );
    }
    final clientSecret = await getClientSecret();

    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final port = server.port;
    final redirectUri = 'http://127.0.0.1:$port/callback';
    final state = generateRandomToken(byteLength: 24);
    final verifier = generateRandomToken(byteLength: 48);
    final challenge = pkceChallengeS256(verifier);

    final fullScopes = <String>{'openid', 'email', ...scopes}.toList();
    final authUri = buildAuthorizationUri(
      clientId: clientId,
      redirectUri: redirectUri,
      scopes: fullScopes,
      state: state,
      codeChallenge: challenge,
    );

    final completer = Completer<String?>();
    StreamSubscription<HttpRequest>? sub;
    sub = server.listen((req) async {
      try {
        if (req.method != 'GET' || req.uri.path != '/callback') {
          req.response.statusCode = req.uri.path != '/callback'
              ? HttpStatus.notFound
              : HttpStatus.methodNotAllowed;
          await req.response.close();
          return;
        }
        final err = req.uri.queryParameters['error'];
        final recvState = req.uri.queryParameters['state'];
        final code = req.uri.queryParameters['code'];

        req.response.headers.contentType = ContentType.html;
        bool constTimeEquals(String? a, String b) {
          if (a == null || a.length != b.length) return false;
          var diff = 0;
          for (var i = 0; i < b.length; i++) {
            diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
          }
          return diff == 0;
        }
        if (!constTimeEquals(recvState, state)) {
          // Reject stray/spoofed local callbacks without aborting the active sign-in.
          req.response.statusCode = HttpStatus.badRequest;
          req.response.write(_statusHtml('Verification failed', 'Invalid OAuth state. Please try connecting again in Rental ERP.'));
          await req.response.close();
        } else if (err != null && err.isNotEmpty) {
          req.response.write(_statusHtml('Sign-in cancelled', 'You can close this tab and return to Rental ERP.'));
          await req.response.close();
          if (!completer.isCompleted) completer.complete(null);
        } else if (code == null || code.isEmpty) {
          req.response.statusCode = HttpStatus.badRequest;
          req.response.write(_statusHtml('Verification failed', 'Missing authorization code. Please try connecting again in Rental ERP.'));
          await req.response.close();
        } else {
          req.response.write(_statusHtml('Connected to Rental ERP', 'Google Drive sign-in succeeded. You can close this browser tab and return to Rental ERP.'));
          await req.response.close();
          if (!completer.isCompleted) completer.complete(code);
        }
      } catch (e) {
        if (!completer.isCompleted) completer.completeError(e);
      }
    });

    final client = httpClient ?? http.Client();
    final owns = httpClient == null;
    try {
      final launched = await launchUrl(authUri, mode: LaunchMode.externalApplication);
      if (!launched) {
        throw Exception('Could not open default browser for Google sign-in.');
      }

      final code = await completer.future.timeout(
        _authTimeout,
        onTimeout: () => null,
      );
      if (code == null || code.isEmpty) return null;

      final body = <String, String>{
        'client_id': clientId,
        'code': code,
        'code_verifier': verifier,
        'redirect_uri': redirectUri,
        'grant_type': 'authorization_code',
      };
      if (clientSecret.isNotEmpty) {
        body['client_secret'] = clientSecret;
      }

      final tokenResp = await client.post(
        Uri.parse(_tokenEndpoint),
        headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body,
      ).timeout(const Duration(seconds: 30));

      if (tokenResp.statusCode != 200) {
        String detail = 'Token exchange failed (${tokenResp.statusCode}).';
        try {
          final parsed = jsonDecode(tokenResp.body) as Map<String, dynamic>;
          final errDesc = (parsed['error_description'] ?? parsed['error'] ?? '').toString().trim();
          if (errDesc.isNotEmpty) detail = errDesc;
        } catch (_) {}
        throw Exception('Google sign-in failed: $detail');
      }

      final tokenJson = jsonDecode(tokenResp.body) as Map<String, dynamic>;
      final accessToken = (tokenJson['access_token'] as String? ?? '').trim();
      final refreshToken = (tokenJson['refresh_token'] as String? ?? '').trim();
      final expiresIn = (tokenJson['expires_in'] as num?)?.toInt() ?? 3600;
      if (accessToken.isEmpty) {
        throw Exception('Google did not return an access token.');
      }

      final prefs = await SharedPreferences.getInstance();
      final expiresAt = DateTime.now().toUtc().add(Duration(seconds: max(60, expiresIn - 60)));
      await _writeSecret(prefAccessToken, accessToken);
      await prefs.setString(prefExpiresAtUtc, expiresAt.toIso8601String());
      if (refreshToken.isNotEmpty) {
        await _writeSecret(prefRefreshToken, refreshToken);
      }

      // Fetch account email for display
      var email = 'Connected Google Account';
      try {
        final uiResp = await client.get(
          Uri.parse(_userinfoEndpoint),
          headers: {'Authorization': 'Bearer $accessToken'},
        ).timeout(const Duration(seconds: 15));
        if (uiResp.statusCode == 200) {
          final ui = jsonDecode(uiResp.body) as Map<String, dynamic>;
          final e = (ui['email'] as String? ?? '').trim();
          if (e.isNotEmpty) email = e;
        }
      } catch (_) {}

      return email;
    } finally {
      await sub.cancel();
      await server.close(force: true);
      if (owns) client.close();
    }
  }

  /// Drops cached access token so the next request forces a silent refresh.
  static Future<void> clearAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    await _writeSecret(prefAccessToken, '');
    await prefs.remove(prefExpiresAtUtc);
  }

  /// Best-effort revokes stored desktop OAuth tokens with Google and clears them
  /// locally (keeps Client ID config so the user can easily reconnect later).
  static Future<void> signOut({http.Client? httpClient}) async {
    final prefs = await SharedPreferences.getInstance();
    final rt = await _readSecret(prefRefreshToken);
    final at = await _readSecret(prefAccessToken);
    final revokeToken = rt.isNotEmpty ? rt : at;
    if (revokeToken.isNotEmpty) {
      final client = httpClient ?? http.Client();
      final owns = httpClient == null;
      try {
        await client.post(
          Uri.parse(_revokeEndpoint),
          headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
          body: {'token': revokeToken},
        ).timeout(const Duration(seconds: 8));
      } catch (_) {
        // Best-effort revocation; always clear local tokens below.
      } finally {
        if (owns) client.close();
      }
    }
    await _writeSecret(prefAccessToken, '');
    await _writeSecret(prefRefreshToken, '');
    await prefs.remove(prefExpiresAtUtc);
  }

  static String _htmlEscape(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');

  static String _statusHtml(String title, String message) {
    final t = _htmlEscape(title);
    final m = _htmlEscape(message);
    return '''<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>$t — Rental ERP</title>
<style>
  body { font-family: system-ui, -apple-system, Segoe UI, sans-serif; background: #0f131a; color: #f3f5f9;
         display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; }
  .card { background: #161b24; border: 1px solid #252d3b; border-radius: 14px; padding: 28px 34px; max-width: 420px; text-align: center; }
  h1 { font-size: 20px; color: #f59e0b; margin: 0 0 10px; }
  p { font-size: 14px; color: #cbd5e1; margin: 0; line-height: 1.5; }
</style></head>
<body><div class="card"><h1>$t</h1><p>$m</p></div></body></html>''';
  }
}
