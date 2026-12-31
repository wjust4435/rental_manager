//---------------------------------------------------------------------
// Rental Manager — Cloud Backup Provider & Google Drive REST v3 Service
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'backup_service.dart';
import 'desktop_google_oauth.dart';

/// Web OAuth 2.0 Client ID required on Android by `google_sign_in` v7
/// (Credential Manager API). Can be overridden via:
/// `--dart-define=GOOGLE_SERVER_CLIENT_ID=<your-web-client-id.apps.googleusercontent.com>`
const String _kGoogleServerClientIdOverride = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue: '',
);
const String _kFlavorRaw = String.fromEnvironment('FLAVOR', defaultValue: 'github');
bool get _kIsFdroidEnv => _kFlavorRaw.trim().toLowerCase() == 'fdroid';
const String _kDefaultGoogleServerClientId =
    '267588831798-h97cf399ju9fbq852qtbnjl0ssnlagh9.apps.googleusercontent.com';

String get kGoogleServerClientId {
  if (_kIsFdroidEnv) return '';
  final override = _kGoogleServerClientIdOverride.trim();
  return override.isNotEmpty ? override : _kDefaultGoogleServerClientId;
}

class CloudBackupEntry {
  final String id;
  final String name;
  final DateTime createdAt;
  final int byteSize;
  final bool isEncrypted;
  final String deviceId;
  final String deviceName;
  final String recordCountsSummary;

  const CloudBackupEntry({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.byteSize,
    required this.isEncrypted,
    this.deviceId = '',
    this.deviceName = '',
    this.recordCountsSummary = '',
  });

  factory CloudBackupEntry.fromDriveJson(Map<String, dynamic> json) {
    final name = (json['name'] as String? ?? '').trim();
    final appProps = (json['appProperties'] is Map)
        ? Map<String, dynamic>.from(json['appProperties'] as Map)
        : const <String, dynamic>{};
    // Prefer Drive server createdTime for ordering/pruning so a device with a
    // skewed clock cannot cause its brand-new upload to sort oldest & get pruned.
    final createdRaw = (json['createdTime'] as String? ?? appProps['createdAt'] as String? ?? '').trim();
    final dt = DateTime.tryParse(createdRaw)?.toUtc() ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final size = int.tryParse((json['size'] ?? '0').toString()) ?? 0;
    return CloudBackupEntry(
      id: (json['id'] as String? ?? '').trim(),
      name: name,
      createdAt: dt,
      byteSize: size,
      isEncrypted: name.endsWith('.zip.enc') || appProps['encrypted'] == 'true',
      deviceId: (appProps['deviceId'] as String? ?? '').trim(),
      deviceName: (appProps['deviceName'] as String? ?? '').trim(),
      recordCountsSummary: (appProps['recordCounts'] as String? ?? '').trim(),
    );
  }
}

/// Abstract cloud storage backend so future providers (e.g., WebDAV / S3)
/// can plug in without modifying the scheduler or Settings UI.
abstract class CloudBackupProvider {
  Future<String?> getConnectedEmail();
  Future<String?> signIn();
  Future<void> signOut();
  Future<List<CloudBackupEntry>> listBackups();
  Future<CloudBackupEntry> uploadBackup(BackupBundle bundle, {required int maxBackups});
  Future<Uint8List> downloadBackup(String fileId);
  Future<int> pruneOldBackups({required int maxBackups});
}

/// Visible Google Drive backup provider (`drive.file` scope).
///
/// Stores snapshots inside a visible **`Rental Manager Backups`** folder.
/// With `drive.file`, a second device can read these backups only when both
/// installs share the same app identity (`applicationId`, signing key, and
/// Google OAuth client).
class GoogleDriveBackupService implements CloudBackupProvider {
  static const String folderName = 'Rental Manager Backups';
  static const String driveScope = 'https://www.googleapis.com/auth/drive.file';
  static const String prefConnectedEmail = 'cloud_backup_email';
  static const String prefLastCloudBackupAt = 'cloud_backup_last_at';
  static const String prefLastCloudBackupSize = 'cloud_backup_last_size';
  static const String prefLastCloudDeviceName = 'cloud_backup_last_device';
  static const String prefConflictWarning = 'cloud_backup_conflict_warning';
  static const String prefConflictDevice = 'cloud_backup_conflict_device';
  static const String prefConflictTime = 'cloud_backup_conflict_time';

  static const String _driveFilesUrl = 'https://www.googleapis.com/drive/v3/files';
  static const String _driveUploadUrl = 'https://www.googleapis.com/upload/drive/v3/files?uploadType=multipart';

  static const Duration _metaTimeout = Duration(seconds: 30);
  static const Duration _binaryTimeout = Duration(seconds: 120);

  static Future<void>? _initFuture;
  static GoogleSignInAccount? _cachedAccount;

  final http.Client _http;
  final bool _ownsHttpClient;
  final Future<Map<String, String>?> Function({required bool interactive})? _authHeadersOverride;

  GoogleDriveBackupService({
    http.Client? httpClient,
    Future<Map<String, String>?> Function({required bool interactive})? authHeadersOverride,
  })  : _http = httpClient ?? http.Client(),
        _ownsHttpClient = httpClient == null,
        _authHeadersOverride = authHeadersOverride;

  void close() {
    if (_ownsHttpClient) _http.close();
  }

  static bool get isConfiguredOnPlatform {
    if (DesktopGoogleOAuth.isSupportedPlatform) {
      return !_kIsFdroidEnv;
    }
    return !Platform.isAndroid || kGoogleServerClientId.trim().isNotEmpty;
  }

  /// True when the current platform uses the browser-based Desktop OAuth 2.0
  /// PKCE loopback flow instead of the native `google_sign_in` plugin.
  static bool get usesDesktopOAuth => DesktopGoogleOAuth.isSupportedPlatform;

  static Future<void> _ensureInitialized() {
    return _initFuture ??= GoogleSignIn.instance.initialize(
      serverClientId: kGoogleServerClientId.trim().isEmpty
          ? null
          : kGoogleServerClientId.trim(),
    ).catchError((Object e) {
      _initFuture = null;
      throw e;
    });
  }

  static String _escapeDriveQuery(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll("'", r"\'");

  /// Resolves Google Drive OAuth headers.
  ///
  /// **Critical:** When [interactive] is `false`, this NEVER calls
  /// `attemptLightweightAuthentication()` or `authenticate()`, because on
  /// Android `google_sign_in` v7 (Credential Manager API) those calls display
  /// the bottom-sheet sign-in dialog — which caused an infinite `onResume`
  /// popup loop outside the Backup & Restore screen.
  Future<Map<String, String>?> _getHeaders({required bool interactive}) async {
    if (_authHeadersOverride != null) {
      return _authHeadersOverride(interactive: interactive);
    }
    if (!isConfiguredOnPlatform) return null;

    if (DesktopGoogleOAuth.isSupportedPlatform) {
      var token = await DesktopGoogleOAuth.getValidAccessToken(httpClient: _http);
      if (token != null && token.isNotEmpty) {
        return {'Authorization': 'Bearer $token'};
      }
      if (!interactive) return null;
      final email = await DesktopGoogleOAuth.signInInteractive(
        scopes: const [driveScope],
        httpClient: _http,
      );
      if (email == null) return null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefConnectedEmail, email);
      token = await DesktopGoogleOAuth.getValidAccessToken(httpClient: _http);
      return (token != null && token.isNotEmpty) ? {'Authorization': 'Bearer $token'} : null;
    }

    await _ensureInitialized();

    final prefs = await SharedPreferences.getInstance();
    if (!interactive) {
      // Purely silent check: never shows Credential Manager UI.
      final savedEmail = (prefs.getString(prefConnectedEmail) ?? '').trim();
      if (_cachedAccount == null && savedEmail.isEmpty) return null;
      final authClient = _cachedAccount?.authorizationClient ?? GoogleSignIn.instance.authorizationClient;
      try {
        return await authClient.authorizationHeaders([driveScope], promptIfNecessary: false);
      } on GoogleSignInException {
        return null;
      }
    }

    // Interactive path (only from explicit user taps: Connect / Back Up / Restore)
    try {
      if (_cachedAccount == null) {
        if (!GoogleSignIn.instance.supportsAuthenticate()) return null;
        _cachedAccount = await GoogleSignIn.instance.authenticate(scopeHint: [driveScope]);
        await prefs.setString(prefConnectedEmail, _cachedAccount!.email);
      }
      final headers = await _cachedAccount!.authorizationClient.authorizationHeaders(
        [driveScope],
        promptIfNecessary: true,
      );
      return headers;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError) {
        throw Exception(
          'Google Drive sign-in is not configured for this build (check OAuth Client ID & SHA-1). Local backup still works.',
        );
      }
      throw Exception(e.description ?? 'Google Drive sign-in failed.');
    }
  }

  Future<void> _handleUnauthorized(Map<String, String> headers) async {
    if (DesktopGoogleOAuth.isSupportedPlatform) {
      await DesktopGoogleOAuth.clearAccessToken();
      return;
    }
    final auth = headers['Authorization'] ?? '';
    if (auth.startsWith('Bearer ')) {
      final token = auth.substring('Bearer '.length).trim();
      if (token.isNotEmpty) {
        try {
          final authClient = _cachedAccount?.authorizationClient ?? GoogleSignIn.instance.authorizationClient;
          await authClient.clearAuthorizationToken(accessToken: token);
        } catch (_) {}
      }
    }
  }

  /// Checks whether [entries] contains a snapshot created strictly after
  /// [lastLocalBackupAt] by a **different** [localDeviceId].
  ///
  /// Used before auto-upload to avoid making a stale device look like the
  /// newest source of truth when the user opened the same Google account on
  /// two devices.
  static CloudBackupEntry? findNewerBackupFromOtherDevice({
    required List<CloudBackupEntry> entries,
    required String localDeviceId,
    DateTime? lastLocalBackupAt,
  }) {
    final localId = localDeviceId.trim();
    if (localId.isEmpty) return null;
    final refTime = lastLocalBackupAt?.toUtc() ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    CloudBackupEntry? newestForeign;
    for (final e in entries) {
      if (e.deviceId.isEmpty || e.deviceId == localId) continue;
      if (!e.createdAt.toUtc().isAfter(refTime)) continue;
      if (newestForeign == null || e.createdAt.isAfter(newestForeign.createdAt)) {
        newestForeign = e;
      }
    }
    return newestForeign;
  }

  /// Formats a compact record-counts summary string stored inside Drive `appProperties`.
  static String formatCountsSummary(Map<String, dynamic> manifest) {
    final raw = manifest['recordCounts'];
    if (raw is! Map) return '';
    final orders = (raw['orders'] as num?)?.toInt() ?? 0;
    final pos = (raw['purchaseOrders'] as num?)?.toInt() ?? 0;
    final pays = (raw['payments'] as num?)?.toInt() ?? 0;
    return '$orders orders · $pos POs · $pays pays';
  }

  @override
  Future<String?> getConnectedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final email = (prefs.getString(prefConnectedEmail) ?? '').trim();
    return email.isEmpty ? null : email;
  }

  @override
  Future<String?> signIn() async {
    if (!isConfiguredOnPlatform) {
      throw Exception(
        'Google Drive is not configured in this build yet (missing OAuth Web Client ID). Local backup still works.',
      );
    }
    if (DesktopGoogleOAuth.isSupportedPlatform) {
      final email = await DesktopGoogleOAuth.signInInteractive(
        scopes: const [driveScope],
        httpClient: _http,
      );
      if (email != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(prefConnectedEmail, email);
      }
      return email;
    }
    try {
      await _ensureInitialized();
      final account = await GoogleSignIn.instance.authenticate(scopeHint: [driveScope]);
      await account.authorizationClient.authorizeScopes([driveScope]);
      _cachedAccount = account;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefConnectedEmail, account.email);
      return account.email;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError) {
        throw Exception(
          'Google Drive sign-in is not configured for this build (check OAuth Client ID & SHA-1). Local backup still works.',
        );
      }
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      throw Exception(e.description ?? 'Google Drive sign-in failed.');
    }
  }

  @override
  Future<void> signOut() async {
    _cachedAccount = null;
    if (DesktopGoogleOAuth.isSupportedPlatform) {
      await DesktopGoogleOAuth.signOut();
    } else {
      try {
        await _ensureInitialized();
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(prefConnectedEmail);
    await prefs.remove(prefConflictWarning);
    await prefs.remove(prefConflictDevice);
    await prefs.remove(prefConflictTime);
  }

  Future<http.Response> _sendWithAuthRetry(
    Future<http.Response> Function(Map<String, String> headers) send, {
    required Map<String, String> headers,
    required bool interactive,
  }) async {
    var resp = await send(headers);
    if (resp.statusCode == 401) {
      await _handleUnauthorized(headers);
      final freshHeaders = await _getHeaders(interactive: interactive);
      if (freshHeaders != null) {
        resp = await send(freshHeaders);
      }
      if (resp.statusCode == 401) {
        throw Exception('Google Drive session expired. Please reconnect Google Drive.');
      }
    }
    return resp;
  }

  Future<String> _findOrCreateFolderId(
    Map<String, String> headers, {
    required bool interactive,
  }) async {
    final escapedName = _escapeDriveQuery(folderName);
    final q = Uri.encodeQueryComponent(
      "name = '$escapedName' and mimeType = 'application/vnd.google-apps.folder' and trashed = false",
    );
    final listResp = await _sendWithAuthRetry(
      (h) => _http
          .get(
            Uri.parse('$_driveFilesUrl?q=$q&fields=files(id,name)&spaces=drive'),
            headers: h,
          )
          .timeout(_metaTimeout),
      headers: headers,
      interactive: interactive,
    );
    if (listResp.statusCode >= 200 && listResp.statusCode < 300) {
      final data = jsonDecode(listResp.body) as Map<String, dynamic>;
      final files = data['files'] as List<dynamic>? ?? const [];
      if (files.isNotEmpty) {
        return (files.first as Map<String, dynamic>)['id'] as String;
      }
    } else {
      throw Exception('Drive folder lookup failed (HTTP ${listResp.statusCode}). Please check your connection and Google Drive access.');
    }

    final createResp = await _sendWithAuthRetry(
      (h) => _http
          .post(
            Uri.parse('$_driveFilesUrl?fields=id'),
            headers: {
              ...h,
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode({
              'name': folderName,
              'mimeType': 'application/vnd.google-apps.folder',
            }),
          )
          .timeout(_metaTimeout),
      headers: headers,
      interactive: interactive,
    );
    if (createResp.statusCode < 200 || createResp.statusCode >= 300) {
      throw Exception('Drive folder creation failed (HTTP ${createResp.statusCode}).');
    }
    final created = jsonDecode(createResp.body) as Map<String, dynamic>;
    return created['id'] as String;
  }

  Future<List<CloudBackupEntry>> _listBackupsWithHeaders(
    Map<String, String> headers, {
    String? folderId,
    bool interactive = false,
  }) async {
    final resolvedFolderId = folderId ?? await _findOrCreateFolderId(headers, interactive: interactive);
    final escapedFolder = _escapeDriveQuery(resolvedFolderId);
    final q = Uri.encodeQueryComponent("'$escapedFolder' in parents and trashed = false");
    const fields = 'nextPageToken,files(id,name,size,createdTime,appProperties)';
    final entries = <CloudBackupEntry>[];
    String? pageToken;
    var pages = 0;

    do {
      final tokenParam = (pageToken != null && pageToken.isNotEmpty)
          ? '&pageToken=${Uri.encodeQueryComponent(pageToken)}'
          : '';
      final resp = await _sendWithAuthRetry(
        (h) => _http
            .get(
              Uri.parse('$_driveFilesUrl?q=$q&fields=$fields&orderBy=createdTime%20desc&pageSize=100$tokenParam'),
              headers: h,
            )
            .timeout(_metaTimeout),
        headers: headers,
        interactive: interactive,
      );
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('Failed to list Drive backups (${resp.statusCode}).');
      }
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final files = data['files'] as List<dynamic>? ?? const [];
      entries.addAll(
        files
            .whereType<Map<String, dynamic>>()
            .map(CloudBackupEntry.fromDriveJson)
            .where((e) {
              final l = e.name.toLowerCase();
              return l.endsWith('.zip') || l.endsWith('.zip.enc');
            }),
      );
      pageToken = data['nextPageToken'] as String?;
      pages++;
    } while (pageToken != null && pageToken.isNotEmpty && pages < 10);

    entries.sort((a, b) {
      final cmp = b.createdAt.compareTo(a.createdAt);
      return cmp != 0 ? cmp : b.name.compareTo(a.name);
    });
    return entries;
  }

  @override
  Future<List<CloudBackupEntry>> listBackups({bool interactive = false}) async {
    final headers = await _getHeaders(interactive: interactive);
    if (headers == null) {
      throw Exception('Google Drive is not signed in.');
    }
    return _listBackupsWithHeaders(headers, interactive: interactive);
  }

  Future<int> _pruneOldBackupsWithHeaders(
    Map<String, String> headers, {
    required int maxBackups,
    String? folderId,
    String? protectedFileId,
    bool interactive = false,
  }) async {
    final entries = await _listBackupsWithHeaders(headers, folderId: folderId, interactive: interactive);
    final keep = maxBackups.clamp(1, 50);
    var deleted = 0;
    for (var i = keep; i < entries.length; i++) {
      if (protectedFileId != null && entries[i].id == protectedFileId) continue;
      final fileId = Uri.encodeComponent(entries[i].id);
      final resp = await _sendWithAuthRetry(
        (h) => _http
            .delete(Uri.parse('$_driveFilesUrl/$fileId'), headers: h)
            .timeout(_metaTimeout),
        headers: headers,
        interactive: interactive,
      );
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        deleted++;
      }
    }
    return deleted;
  }

  @override
  Future<CloudBackupEntry> uploadBackup(
    BackupBundle bundle, {
    required int maxBackups,
    bool interactive = false,
  }) async {
    final headers = await _getHeaders(interactive: interactive);
    if (headers == null) {
      throw Exception('Google Drive is not signed in.');
    }
    final folderId = await _findOrCreateFolderId(headers, interactive: interactive);
    final safeName = BackupService.sanitizeFileName(bundle.fileName);
    final appProps = <String, String>{
      'deviceId': (bundle.manifest['deviceId'] as String? ?? '').trim(),
      'deviceName': (bundle.manifest['deviceName'] as String? ?? '').trim(),
      'createdAt': (bundle.manifest['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String()).trim(),
      'encrypted': bundle.isEncrypted ? 'true' : 'false',
      'recordCounts': formatCountsSummary(bundle.manifest),
    };

    final metadataJson = jsonEncode({
      'name': safeName,
      'parents': [folderId],
      'appProperties': appProps,
    });

    final boundary = 'rm_backup_${DateTime.now().microsecondsSinceEpoch}';
    final bodyBuilder = BytesBuilder(copy: false)
      ..add(utf8.encode('--$boundary\r\n'))
      ..add(utf8.encode('Content-Type: application/json; charset=UTF-8\r\n\r\n'))
      ..add(utf8.encode(metadataJson))
      ..add(utf8.encode('\r\n--$boundary\r\n'))
      ..add(utf8.encode('Content-Type: application/octet-stream\r\n\r\n'))
      ..add(bundle.bytes)
      ..add(utf8.encode('\r\n--$boundary--\r\n'));
    final payloadBytes = bodyBuilder.toBytes();

    final resp = await _sendWithAuthRetry(
      (h) => _http
          .post(
            Uri.parse('$_driveUploadUrl&fields=id,name,size,createdTime,appProperties'),
            headers: {
              ...h,
              'Content-Type': 'multipart/related; boundary=$boundary',
            },
            body: payloadBytes,
          )
          .timeout(_binaryTimeout),
      headers: headers,
      interactive: interactive,
    );

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Drive upload failed (HTTP ${resp.statusCode}). Please try again.');
    }
    final uploaded = CloudBackupEntry.fromDriveJson(jsonDecode(resp.body) as Map<String, dynamic>);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefLastCloudBackupAt, uploaded.createdAt.toUtc().toIso8601String());
    await prefs.setInt(prefLastCloudBackupSize, uploaded.byteSize > 0 ? uploaded.byteSize : bundle.bytes.length);
    await prefs.setString(prefLastCloudDeviceName, uploaded.deviceName);
    await prefs.setBool(prefConflictWarning, false);

    // Best-effort pruning AFTER upload succeeds so a transient prune error never
    // tricks callers into re-uploading a duplicate backup.
    try {
      await _pruneOldBackupsWithHeaders(
        headers,
        maxBackups: maxBackups,
        folderId: folderId,
        protectedFileId: uploaded.id,
        interactive: interactive,
      );
    } catch (_) {}
    return uploaded;
  }

  @override
  Future<Uint8List> downloadBackup(String fileId, {bool interactive = false}) async {
    final headers = await _getHeaders(interactive: interactive);
    if (headers == null) {
      throw Exception('Google Drive is not signed in.');
    }
    final resp = await _sendWithAuthRetry(
      (h) => _http
          .get(
            Uri.parse('$_driveFilesUrl/${Uri.encodeComponent(fileId)}?alt=media'),
            headers: h,
          )
          .timeout(_binaryTimeout),
      headers: headers,
      interactive: interactive,
    );
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('Drive download failed (${resp.statusCode}).');
    }
    if (resp.bodyBytes.length > BackupService.maxBackupArchiveBytes) {
      throw Exception('Backup exceeds maximum allowed size (${BackupService.maxBackupArchiveBytes ~/ (1024 * 1024)} MB).');
    }
    return resp.bodyBytes;
  }

  @override
  Future<int> pruneOldBackups({required int maxBackups, bool interactive = false}) async {
    final headers = await _getHeaders(interactive: interactive);
    if (headers == null) return 0;
    return _pruneOldBackupsWithHeaders(headers, maxBackups: maxBackups, interactive: interactive);
  }
}
