//---------------------------------------------------------------------
// Rental Manager — .zip Backup & Restore Engine (v2 + AES-256-GCM)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart' hide Hmac;
import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as sq;

import '../database/database_helper.dart';

/// Thrown when an encrypted `.zip.enc` backup requires a password or the
/// supplied password fails AES-256-GCM authentication.
class BackupPasswordException implements Exception {
  final String message;
  final bool passwordRequired;
  const BackupPasswordException(this.message, {this.passwordRequired = false});
  @override
  String toString() => message;
}

class BackupBundle {
  final Uint8List bytes;
  final String fileName;
  final int mediaCount;
  final bool isEncrypted;
  final Map<String, dynamic> manifest;

  const BackupBundle({
    required this.bytes,
    required this.fileName,
    required this.mediaCount,
    required this.isEncrypted,
    required this.manifest,
  });
}

class LocalBackupEntry {
  final File? file;
  final String? safUri;
  final String fileName;
  final DateTime modifiedAt;
  final int byteSize;
  final bool isEncrypted;
  final bool isSafetySnapshot;
  final String deviceName;
  final String deviceId;
  final Map<String, int> recordCounts;

  const LocalBackupEntry({
    this.file,
    this.safUri,
    required this.fileName,
    required this.modifiedAt,
    required this.byteSize,
    required this.isEncrypted,
    required this.isSafetySnapshot,
    this.deviceName = '',
    this.deviceId = '',
    this.recordCounts = const {},
  });

  bool get isSaf => safUri != null && safUri!.isNotEmpty;

  Future<Uint8List> readBytes() async {
    if (isSaf) {
      return BackupService.readSafBackupBytes(safUri!);
    }
    if (file != null) {
      return file!.readAsBytes();
    }
    throw Exception('Backup file source is missing.');
  }
}

/// Self-contained SHA-256 verified `.zip` / `.zip.enc` (SQLite DB + media
/// attachments + `manifest.json` v2) and legacy `.db` backup & restore engine.
class BackupService {
  static const int currentManifestVersion = 2;
  static const String _prefDeviceId = 'backup_device_id';
  static const String _prefDeviceName = 'backup_device_name';
  static const String prefPassword = 'backup_encryption_password';
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );
  static const String prefLastLocalBackupAt = 'backup_last_local_at';
  static const String prefLastLocalBackupSize = 'backup_last_local_size';
  static const String prefCustomFolderUri = 'backup_custom_folder_uri';
  static const String prefCustomFolderName = 'backup_custom_folder_name';
  static const MethodChannel _safChannel = MethodChannel('com.wjust4435.rental_manager/backup_folder');

  // Magic headers for AES-256-GCM encrypted backup containers:
  //   RMENC1 (legacy): [8B magic][16B salt][12B nonce][ciphertext][16B tag] (100k PBKDF2)
  //   RMENC2 (current): [8B magic][4B BE uint32 iterations][16B salt][12B nonce][ciphertext][16B tag]
  static const List<int> _encMagicV1 = [0x52, 0x4D, 0x45, 0x4E, 0x43, 0x31, 0x00, 0x01];
  static const List<int> _encMagicV2 = [0x52, 0x4D, 0x45, 0x4E, 0x43, 0x32, 0x00, 0x02];
  static const int _iterLen = 4;
  static const int _saltLen = 16;
  static const int _nonceLen = 12;
  static const int _macLen = 16;
  static const int _pbkdf2IterationsV1 = 100000;
  static const int _pbkdf2IterationsV2 = 600000;
  static const int _minSafeIterations = 1000;
  static const int _maxSafeIterations = 5000000;

  static String sanitizeFileName(String raw) {
    final cleaned = raw
        .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F\x7F-\x9F]'), '_')
        .replaceAll(RegExp(r'\.\.+'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .trim();
    if (cleaned.isEmpty || RegExp(r'^[._]+$').hasMatch(cleaned)) return 'RentalERP_Backup';
    final lower = cleaned.toLowerCase();
    String ext = '';
    if (lower.endsWith('.zip.enc')) {
      ext = cleaned.substring(cleaned.length - 8);
    } else if (lower.endsWith('.zip')) {
      ext = cleaned.substring(cleaned.length - 4);
    } else if (lower.endsWith('.db')) {
      ext = cleaned.substring(cleaned.length - 3);
    }
    final stem = ext.isNotEmpty ? cleaned.substring(0, cleaned.length - ext.length) : cleaned;
    final maxStem = (96 - ext.length).clamp(16, 96);
    final safeStem = (stem.isEmpty || RegExp(r'^[._]+$').hasMatch(stem))
        ? 'RentalERP_Backup'
        : (stem.length > maxStem ? stem.substring(0, maxStem) : stem);
    return '$safeStem$ext';
  }

  static String _generateUuidV4() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0F) | 0x40;
    bytes[8] = (bytes[8] & 0x3F) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    final h = bytes.map(hex).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }

  /// Persistent unique identifier for this app install (used to warn on
  /// cross-device backup overwrites in Google Drive).
  static Future<String> getOrCreateDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = (prefs.getString(_prefDeviceId) ?? '').trim();
    if (existing.isNotEmpty) return existing;
    final id = _generateUuidV4();
    await prefs.setString(_prefDeviceId, id);
    return id;
  }

  static Future<String> getDeviceName() async {
    final prefs = await SharedPreferences.getInstance();
    final custom = (prefs.getString(_prefDeviceName) ?? '').trim();
    if (custom.isNotEmpty) return custom;
    try {
      final host = Platform.localHostname.trim();
      if (host.isNotEmpty && host.toLowerCase() != 'localhost') return host;
    } catch (_) {}
    if (Platform.isAndroid) return 'Android Device';
    if (Platform.isWindows) return 'Windows PC';
    return 'This Device';
  }

  static Future<void> setDeviceName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefDeviceName, name.trim());
  }

  /// Reads the backup encryption password from OS keychain (`flutter_secure_storage`:
  /// Android Keystore / Windows DPAPI). Performs a transparent one-time migration
  /// from legacy `SharedPreferences` and falls back safely in unit tests where
  /// platform channels are unavailable.
  static Future<String?> getSavedEncryptionPassword() async {
    try {
      final secureVal = await _secureStorage.read(key: prefPassword);
      if (secureVal != null && secureVal.isNotEmpty) return secureVal;
      final prefs = await SharedPreferences.getInstance();
      final legacyVal = prefs.getString(prefPassword);
      if (legacyVal != null && legacyVal.isNotEmpty) {
        await _secureStorage.write(key: prefPassword, value: legacyVal);
        await prefs.remove(prefPassword);
        return legacyVal;
      }
      return null;
    } on MissingPluginException {
      final prefs = await SharedPreferences.getInstance();
      final p = prefs.getString(prefPassword);
      return (p == null || p.isEmpty) ? null : p;
    } on PlatformException {
      // OS Keystore / DPAPI unavailable or corrupted — fail gracefully without plaintext fallback.
      return null;
    }
  }

  /// Writes or clears the backup encryption password in OS keychain, purging any
  /// legacy plaintext copy from `SharedPreferences`.
  static Future<void> setSavedEncryptionPassword(String? password) async {
    final prefs = await SharedPreferences.getInstance();
    final isClear = password == null || password.isEmpty;
    try {
      if (isClear) {
        await _secureStorage.delete(key: prefPassword);
      } else {
        await _secureStorage.write(key: prefPassword, value: password);
      }
      await prefs.remove(prefPassword);
    } on MissingPluginException {
      if (isClear) {
        await prefs.remove(prefPassword);
      } else {
        await prefs.setString(prefPassword, password);
      }
    } on PlatformException {
      if (isClear) {
        await prefs.remove(prefPassword);
      } else {
        throw Exception('Secure OS storage is unavailable. Backup password could not be saved safely.');
      }
    }
  }

  static bool _matchesPrefix(List<int> bytes, List<int> prefix) {
    if (bytes.length < prefix.length) return false;
    for (var i = 0; i < prefix.length; i++) {
      if (bytes[i] != prefix[i]) return false;
    }
    return true;
  }

  static bool isEncryptedBackupBytes(List<int> bytes) {
    if (_matchesPrefix(bytes, _encMagicV2)) {
      return bytes.length >= _encMagicV2.length + _iterLen + _saltLen + _nonceLen + _macLen;
    }
    if (_matchesPrefix(bytes, _encMagicV1)) {
      return bytes.length >= _encMagicV1.length + _saltLen + _nonceLen + _macLen;
    }
    return false;
  }

  static bool _hasSqliteHeader(List<int> bytes) {
    const header = 'SQLite format 3\x00';
    if (bytes.length < header.length) return false;
    return utf8.decode(bytes.sublist(0, header.length), allowMalformed: true) == header;
  }

  static bool _hasZipHeader(List<int> bytes) {
    return bytes.length >= 4 && bytes[0] == 0x50 && bytes[1] == 0x4B && bytes[2] == 0x03 && bytes[3] == 0x04;
  }

  /// Encrypts backup bytes using `RMENC2` (AES-256-GCM + PBKDF2-HMAC-SHA256)
  /// inside a background isolate so the UI stays responsive.
  /// Layout: `[8-byte magic][4-byte BE uint32 iterations][16-byte salt][12-byte nonce][ciphertext][16-byte tag]`
  static Future<Uint8List> encryptBackupBytes(
    Uint8List plainBytes,
    String password, {
    int iterations = _pbkdf2IterationsV2,
  }) async {
    if (password.isEmpty) throw ArgumentError('Encryption password cannot be empty.');
    if (iterations < _minSafeIterations || iterations > _maxSafeIterations) {
      throw ArgumentError('PBKDF2 iteration count out of safe bounds.');
    }
    final rng = Random.secure();
    final salt = Uint8List.fromList(List<int>.generate(_saltLen, (_) => rng.nextInt(256)));
    final nonce = Uint8List.fromList(List<int>.generate(_nonceLen, (_) => rng.nextInt(256)));
    return Isolate.run(() async {
      final pbkdf2 = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: iterations,
        bits: 256,
      );
      final secretKey = await pbkdf2.deriveKeyFromPassword(
        password: password,
        nonce: salt,
      );
      final iterBytes = ByteData(4)..setUint32(0, iterations, Endian.big);
      final aad = (BytesBuilder(copy: false)
            ..add(_encMagicV2)
            ..add(iterBytes.buffer.asUint8List())
            ..add(salt))
          .toBytes();
      final secretBox = await AesGcm.with256bits().encrypt(
        plainBytes,
        secretKey: secretKey,
        nonce: nonce,
        aad: aad,
      );
      final out = BytesBuilder(copy: false)
        ..add(aad)
        ..add(nonce)
        ..add(secretBox.cipherText)
        ..add(secretBox.mac.bytes);
      return out.toBytes();
    });
  }

  static bool _hasEncMagicPrefix(List<int> bytes) {
    return _matchesPrefix(bytes, _encMagicV2) || _matchesPrefix(bytes, _encMagicV1);
  }

  /// Decrypts an `RMENC2` (embedded iterations) or legacy `RMENC1` (100k)
  /// AES-256-GCM backup container inside a background isolate.
  static Future<Uint8List> decryptBackupBytes(
    Uint8List encryptedBytes,
    String password, {
    int iterations = _pbkdf2IterationsV1,
  }) async {
    final isV2 = _matchesPrefix(encryptedBytes, _encMagicV2);
    final isV1 = !isV2 && _matchesPrefix(encryptedBytes, _encMagicV1);
    if (_hasEncMagicPrefix(encryptedBytes) && !isEncryptedBackupBytes(encryptedBytes)) {
      throw const BackupPasswordException('Encrypted backup file is truncated or corrupted.');
    }
    if (!isV1 && !isV2) {
      throw const FormatException('Not an encrypted Rental ERP backup file.');
    }
    if (password.isEmpty) {
      throw const BackupPasswordException('Backup password required to decrypt this file.', passwordRequired: true);
    }

    var offset = isV2 ? _encMagicV2.length : _encMagicV1.length;
    int effectiveIterations = iterations;
    if (isV2) {
      effectiveIterations = ByteData.sublistView(encryptedBytes, offset, offset + _iterLen)
          .getUint32(0, Endian.big);
      offset += _iterLen;
      if (effectiveIterations < _minSafeIterations || effectiveIterations > _maxSafeIterations) {
        throw const BackupPasswordException('Encrypted backup header has an invalid iteration count.');
      }
    }
    final salt = encryptedBytes.sublist(offset, offset + _saltLen);
    offset += _saltLen;
    final nonce = encryptedBytes.sublist(offset, offset + _nonceLen);
    offset += _nonceLen;
    final cipherEnd = encryptedBytes.length - _macLen;
    final cipherText = encryptedBytes.sublist(offset, cipherEnd);
    final macBytes = encryptedBytes.sublist(cipherEnd);

    return Isolate.run(() async {
      final pbkdf2 = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: effectiveIterations,
        bits: 256,
      );
      final secretKey = await pbkdf2.deriveKeyFromPassword(
        password: password,
        nonce: salt,
      );
      final aad = isV2
          ? encryptedBytes.sublist(0, _encMagicV2.length + _iterLen + _saltLen)
          : const <int>[];
      try {
        final clear = await AesGcm.with256bits().decrypt(
          SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
          secretKey: secretKey,
          aad: aad,
        );
        return Uint8List.fromList(clear);
      } catch (_) {
        if (isV2) {
          // Compatibility fallback for older RMENC2 backups written without AAD.
          try {
            final clear = await AesGcm.with256bits().decrypt(
              SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes)),
              secretKey: secretKey,
            );
            return Uint8List.fromList(clear);
          } catch (_) {}
        }
        throw const BackupPasswordException('Incorrect backup password or corrupted encrypted file.');
      }
    });
  }

  static Future<void> _deleteDbSidecars(String dbPath) async {
    for (final suffix in ['-wal', '-shm', '-journal']) {
      final sidecar = File('$dbPath$suffix');
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }
  }

  /// Returns `<appDocs>/backups/` directory for internal fallback local backups
  /// and pre-restore safety snapshots.
  static Future<Directory> getLocalBackupsDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/backups');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Returns user-selected Android SAF backup folder (`uri`, `name`), or `null`
  /// when using the default app-internal folder.
  static Future<({String uri, String name})?> getCustomLocalFolder() async {
    final prefs = await SharedPreferences.getInstance();
    final uri = (prefs.getString(prefCustomFolderUri) ?? '').trim();
    if (uri.isEmpty) return null;
    final name = (prefs.getString(prefCustomFolderName) ?? '').trim();
    return (uri: uri, name: name.isNotEmpty ? name : 'Selected Folder');
  }

  /// True when [uri] is an Android SAF `content://` tree/document URI rather
  /// than a standard filesystem directory path (used on Windows/macOS/Linux).
  static bool isSafUri(String uri) => uri.startsWith('content://');

  /// Opens the platform folder picker:
  /// - Android: SAF `ACTION_OPEN_DOCUMENT_TREE` with persistent permissions.
  /// - Desktop (Windows/macOS/Linux): native `FilePicker.platform.getDirectoryPath()`.
  static Future<({String uri, String name})?> pickCustomLocalFolder() async {
    if (Platform.isAndroid) {
      final res = await _safChannel.invokeMapMethod<String, dynamic>('pickFolder');
      if (res == null) return null;
      final uri = (res['uri'] as String? ?? '').trim();
      final name = (res['displayName'] as String? ?? 'Selected Folder').trim();
      if (uri.isEmpty) return null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefCustomFolderUri, uri);
      await prefs.setString(prefCustomFolderName, name);
      return (uri: uri, name: name);
    }

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final pickedPath = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Choose Local Backup Folder',
      );
      final cleanPath = (pickedPath ?? '').trim();
      if (cleanPath.isEmpty) return null;
      final dir = Directory(cleanPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final parts = cleanPath.split(RegExp(r'[/\\]')).where((p) => p.isNotEmpty).toList();
      final displayName = parts.isNotEmpty ? (parts.length >= 2 ? '${parts[parts.length - 2]}/${parts.last}' : parts.last) : cleanPath;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefCustomFolderUri, cleanPath);
      await prefs.setString(prefCustomFolderName, displayName);
      return (uri: cleanPath, name: displayName);
    }

    return null;
  }

  static Future<void> clearCustomLocalFolder() async {
    final prefs = await SharedPreferences.getInstance();
    final oldUri = (prefs.getString(prefCustomFolderUri) ?? '').trim();
    if (Platform.isAndroid && isSafUri(oldUri)) {
      try {
        await _safChannel.invokeMethod<bool>('releaseUri', {'treeUri': oldUri});
      } catch (_) {}
    }
    await prefs.remove(prefCustomFolderUri);
    await prefs.remove(prefCustomFolderName);
  }

  static Future<Uint8List> readSafBackupBytes(String fileUri) async {
    final bytes = await _safChannel.invokeMethod<Uint8List>('readFile', {'fileUri': fileUri});
    if (bytes == null) throw Exception('Could not read backup file from selected folder.');
    return bytes;
  }

  /// Builds a consistent SHA-256 verified backup bundle using SQLite
  /// `VACUUM INTO` so active UI reads/writes are never disrupted (safe for
  /// midnight background `workmanager` execution).
  static Future<BackupBundle> createBackupBytesSafe({
    String filePrefix = '',
    String? password,
    bool useSavedPassword = true,
  }) async {
    final biz = await DatabaseHelper.getBusinessInfo();
    final bizName = (biz['name'] as String? ?? '').trim().isEmpty
        ? 'Rental_Manager'
        : sanitizeFileName((biz['name'] as String).trim());
    final timeStamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final effectivePrefix = filePrefix.isNotEmpty ? '${sanitizeFileName(filePrefix)}_' : '';

    final currentDbName = DatabaseHelper.activeDbFile;
    final deviceId = await getOrCreateDeviceId();
    final deviceName = await getDeviceName();

    final db = await DatabaseHelper.getDatabase();
    final attRows = await db.financeDao.getAllAttachments();
    final recordCounts = await db.reportsDao.getBackupRecordCounts();

    // Snapshot DB atomically with VACUUM INTO without closing the active handle
    final tempDir = await getTemporaryDirectory();
    final snapshotFile = File('${tempDir.path}/rm_snap_${DateTime.now().microsecondsSinceEpoch}.db');
    if (await snapshotFile.exists()) await snapshotFile.delete();
    final escapedPath = snapshotFile.path.replaceAll("'", "''");

    Uint8List dbBytes;
    try {
      await db.customStatement("VACUUM INTO '$escapedPath'");
      dbBytes = await snapshotFile.readAsBytes();
    } catch (_) {
      // Fallback for older SQLite builds without VACUUM INTO: checkpoint WAL before closing
      try {
        await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
      } catch (_) {}
      await DatabaseHelper.closeDatabase();
      final docsDir = await getApplicationDocumentsDirectory();
      final dbFile = File('${docsDir.path}/$currentDbName');
      if (!await dbFile.exists()) {
        throw Exception('Source database not found.');
      }
      dbBytes = await dbFile.readAsBytes();
    } finally {
      try {
        if (await snapshotFile.exists()) await snapshotFile.delete();
      } catch (_) {}
    }

    final dbHash = sha256.convert(dbBytes).toString();
    final archive = Archive();
    archive.addFile(ArchiveFile.bytes('database.db', dbBytes));

    final mediaDir = await DatabaseHelper.getBusinessMediaDir(currentDbName);
    final packedFiles = <String>{};
    final manifestMedia = <Map<String, dynamic>>[];

    for (final row in attRows) {
      final rel = (row['storedRelPath'] as String? ?? '').trim();
      if (rel.isEmpty) continue;
      final safeRel = rel.split(RegExp(r'[/\\]')).last;
      if (safeRel.isEmpty || safeRel == '.' || safeRel == '..' || packedFiles.contains(safeRel)) continue;
      final file = File('${mediaDir.path}/$safeRel');
      if (await file.exists()) {
        final fBytes = await file.readAsBytes();
        final fHash = sha256.convert(fBytes).toString();
        archive.addFile(ArchiveFile.bytes('media/$safeRel', fBytes));
        packedFiles.add(safeRel);
        manifestMedia.add({
          'relPath': safeRel,
          'sha256': fHash,
          'byteSize': fBytes.length,
          'entityType': row['entityType'] ?? '',
          'entityId': row['entityId'] ?? 0,
          'originalName': row['originalName'] ?? safeRel,
        });
      }
    }

    if (await mediaDir.exists()) {
      await for (final entity in mediaDir.list()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
        if (name.endsWith('.tmp') || packedFiles.contains(name)) continue;
        final fBytes = await entity.readAsBytes();
        final fHash = sha256.convert(fBytes).toString();
        archive.addFile(ArchiveFile.bytes('media/$name', fBytes));
        packedFiles.add(name);
        manifestMedia.add({
          'relPath': name,
          'sha256': fHash,
          'byteSize': fBytes.length,
        });
      }
    }

    final manifest = <String, dynamic>{
      'formatVersion': currentManifestVersion,
      'dbVersion': DatabaseHelper.dbVersion,
      'dbFile': currentDbName,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'deviceId': deviceId,
      'deviceName': deviceName,
      'recordCounts': recordCounts,
      'databaseSha256': dbHash,
      'databaseSize': dbBytes.length,
      'media': manifestMedia,
    };
    archive.addFile(ArchiveFile.string('manifest.json', jsonEncode(manifest)));

    var outBytes = Uint8List.fromList(ZipEncoder().encodeBytes(archive));
    final effectivePassword = password ?? (useSavedPassword ? await getSavedEncryptionPassword() : null);
    var isEncrypted = false;
    if (effectivePassword != null && effectivePassword.isNotEmpty) {
      outBytes = await encryptBackupBytes(outBytes, effectivePassword);
      isEncrypted = true;
    }

    final ext = isEncrypted ? 'zip.enc' : 'zip';
    final fileName = sanitizeFileName('$effectivePrefix${bizName}_Backup_$timeStamp.$ext');
    return BackupBundle(
      bytes: outBytes,
      fileName: fileName,
      mediaCount: packedFiles.length,
      isEncrypted: isEncrypted,
      manifest: manifest,
    );
  }

  /// Legacy entrypoint preserved for existing callers.
  static Future<({Uint8List bytes, String fileName, int mediaCount})> buildBackupBundle() async {
    final bundle = await createBackupBytesSafe();
    return (bytes: bundle.bytes, fileName: bundle.fileName, mediaCount: bundle.mediaCount);
  }

  static Future<String> exportBackup() async {
    try {
      final bundle = await createBackupBytesSafe();
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Database & Media Backup (.${bundle.isEncrypted ? 'zip.enc' : 'zip'})',
        fileName: bundle.fileName,
        type: FileType.any,
        bytes: bundle.bytes,
      );
      return path == null
          ? 'Backup cancelled'
          : 'Backup saved${bundle.isEncrypted ? ' (AES-256 encrypted)' : ''} (database + ${bundle.mediaCount} attachment/logo file${bundle.mediaCount == 1 ? '' : 's'})!';
    } catch (e) {
      return 'Backup failed: $e';
    }
  }

  /// Peeks `manifest.json` from an unencrypted (or decrypted) `.zip` backup.
  static Map<String, dynamic>? peekManifestFromBytes(Uint8List zipBytes) {
    if (!_hasZipHeader(zipBytes)) return null;
    try {
      final archive = ZipDecoder().decodeBytes(zipBytes);
      final manifestEntry = archive.findFile('manifest.json');
      if (manifestEntry == null) return null;
      final mBytes = manifestEntry.readBytes();
      if (mBytes == null) return null;
      final decoded = jsonDecode(utf8.decode(mBytes));
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  /// Runs a local rolling auto-backup.
  ///
  /// Writes to the user's chosen Android SAF folder when configured (visible in
  /// Files app & survives uninstall), falling back safely to `<appDocs>/backups/`
  /// if no custom folder is selected or when called from a headless background
  /// isolate where `MainActivity`'s channel is unavailable.
  /// Older `AutoBackup_*` files are pruned **only after** the new file is
  /// verified written and non-empty.
  static Future<String> runLocalAutoBackup({
    int maxBackups = 5,
    String? password,
    BackupBundle? prebuiltBundle,
  }) async {
    final bundle = prebuiltBundle ??
        await createBackupBytesSafe(
          filePrefix: 'AutoBackup',
          password: password,
        );
    final name = bundle.fileName.startsWith('AutoBackup_')
        ? bundle.fileName
        : sanitizeFileName('AutoBackup_${bundle.fileName}');

    var savedLocation = '';
    final customFolder = await getCustomLocalFolder();
    if (Platform.isAndroid && customFolder != null && isSafUri(customFolder.uri)) {
      try {
        final mime = bundle.isEncrypted ? 'application/octet-stream' : 'application/zip';
        final writeRes = await _safChannel.invokeMapMethod<String, dynamic>('writeFile', {
          'treeUri': customFolder.uri,
          'fileName': name,
          'bytes': bundle.bytes,
          'mimeType': mime,
        });
        final writtenUri = (writeRes?['uri'] as String? ?? '').trim();
        savedLocation = customFolder.name;
        // Wrap pruning separately so a prune failure never writes a duplicate internal copy
        try {
          await _pruneSafBackups(
            treeUri: customFolder.uri,
            maxBackups: maxBackups,
            protectedUri: writtenUri.isNotEmpty ? writtenUri : null,
          );
        } catch (_) {}
      } on MissingPluginException {
        // Headless Workmanager isolate fallback: still protect data internally
        savedLocation = '';
      } catch (_) {
        // Folder permission revoked/unmounted: fall back internally rather than losing backup
        savedLocation = '';
      }
    } else if (customFolder != null && !isSafUri(customFolder.uri)) {
      // Desktop / direct filesystem custom folder (works with Google Drive for Desktop too!)
      try {
        final customDir = Directory(customFolder.uri);
        if (!await customDir.exists()) {
          await customDir.create(recursive: true);
        }
        final safeName = sanitizeFileName(name);
        final sep = Platform.pathSeparator;
        final target = File('${customDir.path}$sep$safeName');
        final tmp = File('${target.path}.tmp');
        await tmp.writeAsBytes(bundle.bytes, flush: true);
        if (await tmp.length() == 0) {
          throw Exception('Written auto-backup file is empty.');
        }
        await tmp.rename(target.path);
        savedLocation = customFolder.name;
        try {
          await pruneLocalBackups(
            maxBackups: maxBackups,
            dirOverride: customDir,
            protectedFileName: safeName,
          );
        } catch (_) {}
      } catch (_) {
        // Unmounted drive or permission error: fall back safely to internal folder
        savedLocation = '';
      }
    }

    if (savedLocation.isEmpty) {
      final dir = await getLocalBackupsDir();
      final target = File('${dir.path}/$name');
      final tmp = File('${target.path}.tmp');
      await tmp.writeAsBytes(bundle.bytes, flush: true);
      if (await tmp.length() == 0) {
        throw Exception('Written auto-backup file is empty.');
      }
      await tmp.rename(target.path);
      await pruneLocalBackups(maxBackups: maxBackups, protectedFileName: name);
      savedLocation = 'Internal app folder';
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefLastLocalBackupAt, DateTime.now().toUtc().toIso8601String());
    await prefs.setInt(prefLastLocalBackupSize, bundle.bytes.length);
    return savedLocation;
  }

  static Future<int> _pruneSafBackups({
    required String treeUri,
    int maxBackups = 5,
    String? protectedUri,
  }) async {
    final raw = await _safChannel.invokeListMethod<dynamic>('listFiles', {'treeUri': treeUri}) ?? const [];
    final items = <({String uri, String name, int mod})>[];
    for (final r in raw) {
      if (r is! Map) continue;
      final name = (r['name'] as String? ?? '').trim();
      final uri = (r['uri'] as String? ?? '').trim();
      final lower = name.toLowerCase();
      if (uri.isEmpty || !name.startsWith('AutoBackup_')) continue;
      if (!(lower.endsWith('.zip') || lower.endsWith('.zip.enc'))) continue;
      final mod = (r['lastModified'] as num?)?.toInt() ?? 0;
      items.add((uri: uri, name: name, mod: mod));
    }
    items.sort((a, b) {
      final cmp = b.mod.compareTo(a.mod);
      return cmp != 0 ? cmp : b.name.compareTo(a.name);
    });
    final keep = maxBackups.clamp(1, 50);
    var deleted = 0;
    for (var i = keep; i < items.length; i++) {
      if (protectedUri != null && items[i].uri == protectedUri) continue;
      try {
        final ok = await _safChannel.invokeMethod<bool>('deleteFile', {'fileUri': items[i].uri});
        if (ok == true) deleted++;
      } catch (_) {}
    }
    return deleted;
  }

  /// Keeps only the newest [maxBackups] `AutoBackup_*` files in local storage.
  static Future<int> pruneLocalBackups({
    int maxBackups = 5,
    Directory? dirOverride,
    String? protectedFileName,
  }) async {
    final dir = dirOverride ?? await getLocalBackupsDir();
    if (!await dir.exists()) return 0;
    final files = <({File file, String name, DateTime mod})>[];
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
      final lower = name.toLowerCase();
      if (!name.startsWith('AutoBackup_')) continue;
      if (!(lower.endsWith('.zip') || lower.endsWith('.zip.enc'))) continue;
      final stat = await entity.stat();
      files.add((file: entity, name: name, mod: stat.modified));
    }
    files.sort((a, b) {
      final cmp = b.mod.compareTo(a.mod);
      return cmp != 0 ? cmp : b.name.compareTo(a.name);
    });
    var deleted = 0;
    final keep = maxBackups.clamp(1, 50);
    for (var i = keep; i < files.length; i++) {
      if (protectedFileName != null && files[i].name == protectedFileName) continue;
      try {
        await files[i].file.delete();
        deleted++;
      } catch (_) {}
    }
    return deleted;
  }

  static Future<List<LocalBackupEntry>> listLocalBackups() async {
    final entries = <LocalBackupEntry>[];

    // 1. User-selected visible folder backups (Android SAF or Desktop path)
    final customFolder = await getCustomLocalFolder();
    final seenPaths = <String>{};
    if (Platform.isAndroid && customFolder != null && isSafUri(customFolder.uri)) {
      try {
        final raw = await _safChannel.invokeListMethod<dynamic>('listFiles', {'treeUri': customFolder.uri}) ?? const [];
        for (final r in raw) {
          if (r is! Map) continue;
          final name = (r['name'] as String? ?? '').trim();
          final lowerName = name.toLowerCase();
          final uri = (r['uri'] as String? ?? '').trim();
          if (uri.isEmpty || !(lowerName.endsWith('.zip') || lowerName.endsWith('.zip.enc'))) continue;
          final size = (r['size'] as num?)?.toInt() ?? 0;
          final modMs = (r['lastModified'] as num?)?.toInt() ?? 0;
          entries.add(LocalBackupEntry(
            safUri: uri,
            fileName: name,
            modifiedAt: DateTime.fromMillisecondsSinceEpoch(modMs),
            byteSize: size,
            isEncrypted: lowerName.endsWith('.zip.enc'),
            isSafetySnapshot: lowerName.startsWith('prerestore_safety_'),
            deviceName: customFolder.name,
          ));
        }
      } catch (_) {}
    } else if (customFolder != null && !isSafUri(customFolder.uri)) {
      try {
        final customDir = Directory(customFolder.uri);
        if (await customDir.exists()) {
          await for (final entity in customDir.list()) {
            if (entity is! File) continue;
            final name = entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
            if (!(name.endsWith('.zip') || name.endsWith('.zip.enc'))) continue;
            final stat = await entity.stat();
            final isEnc = name.endsWith('.zip.enc');
            final isSafety = name.startsWith('PreRestore_Safety_');
            Map<String, dynamic>? manifest;
            if (!isEnc) {
              try {
                manifest = peekManifestFromBytes(await entity.readAsBytes());
              } catch (_) {}
            }
            final counts = <String, int>{};
            if (manifest != null && manifest['recordCounts'] is Map) {
              for (final e in (manifest['recordCounts'] as Map).entries) {
                counts[e.key.toString()] = (e.value as num?)?.toInt() ?? 0;
              }
            }
            seenPaths.add(entity.path.toLowerCase());
            entries.add(LocalBackupEntry(
              file: entity,
              fileName: name,
              modifiedAt: stat.modified,
              byteSize: stat.size,
              isEncrypted: isEnc,
              isSafetySnapshot: isSafety,
              deviceName: (manifest?['deviceName'] as String? ?? customFolder.name).trim(),
              deviceId: (manifest?['deviceId'] as String? ?? '').trim(),
              recordCounts: counts,
            ));
          }
        }
      } catch (_) {}
    }

    // 2. Internal app folder backups & pre-restore safety snapshots
    final dir = await getLocalBackupsDir();
    if (await dir.exists()) {
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        if (seenPaths.contains(entity.path.toLowerCase())) continue;
        final name = entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
        if (!(name.endsWith('.zip') || name.endsWith('.zip.enc'))) continue;
        final stat = await entity.stat();
        final isEnc = name.endsWith('.zip.enc');
        final isSafety = name.startsWith('PreRestore_Safety_');
        Map<String, dynamic>? manifest;
        if (!isEnc) {
          try {
            manifest = peekManifestFromBytes(await entity.readAsBytes());
          } catch (_) {}
        }
        final counts = <String, int>{};
        final rawCounts = manifest?['recordCounts'];
        if (rawCounts is Map) {
          rawCounts.forEach((k, v) {
            if (v is num) counts[k.toString()] = v.toInt();
          });
        }
        entries.add(LocalBackupEntry(
          file: entity,
          fileName: name,
          modifiedAt: stat.modified,
          byteSize: stat.size,
          isEncrypted: isEnc,
          isSafetySnapshot: isSafety,
          deviceName: (manifest?['deviceName'] as String? ?? '').trim(),
          deviceId: (manifest?['deviceId'] as String? ?? '').trim(),
          recordCounts: counts,
        ));
      }
    }

    entries.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return entries;
  }

  /// Writes a local safety snapshot atomically before overwriting the active DB on Restore.
  static Future<File?> createPreRestoreSafetySnapshot() async {
    try {
      final bundle = await createBackupBytesSafe(
        filePrefix: 'PreRestore_Safety',
        useSavedPassword: false, // Safety snapshot stays locally readable
      );
      final dir = await getLocalBackupsDir();
      final target = File('${dir.path}/${bundle.fileName}');
      final tmp = File('${target.path}.tmp');
      await tmp.writeAsBytes(bundle.bytes, flush: true);
      if (await tmp.length() == 0) {
        try { await tmp.delete(); } catch (_) {}
        return null;
      }
      await tmp.rename(target.path);

      // Keep at most 3 valid safety snapshots so disk stays tidy
      final safetyFiles = <({File file, String name, DateTime mod})>[];
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
        final lower = name.toLowerCase();
        if (!name.startsWith('PreRestore_Safety_')) continue;
        if (!(lower.endsWith('.zip') || lower.endsWith('.zip.enc'))) continue;
        safetyFiles.add((file: entity, name: name, mod: (await entity.stat()).modified));
      }
      safetyFiles.sort((a, b) {
        final cmp = b.mod.compareTo(a.mod);
        return cmp != 0 ? cmp : b.name.compareTo(a.name);
      });
      for (var i = 3; i < safetyFiles.length; i++) {
        if (safetyFiles[i].name == bundle.fileName) continue;
        try { await safetyFiles[i].file.delete(); } catch (_) {}
      }
      return target;
    } catch (_) {
      return null;
    }
  }

  static void _verifySqliteIntegrity(String dbPath) {
    final probe = sq.sqlite3.open(dbPath, mode: sq.OpenMode.readOnly);
    try {
      final rows = probe.select('PRAGMA integrity_check;');
      if (rows.isEmpty || rows.first.values.first.toString().toLowerCase() != 'ok') {
        throw Exception('Backup SQLite database failed integrity check.');
      }
    } finally {
      probe.close();
    }
  }

  /// Atomically swaps [stagedDb] (and optional [stagedMedia]) over the live DB
  /// with full rollback on any error.
  static Future<void> _swapDatabaseAtomically({
    required File dbTarget,
    required File stagedDb,
    Directory? mediaDir,
    Directory? stagedMedia,
    required SharedPreferences prefs,
    required String targetDbName,
  }) async {
    final bakSuffix = '.rollback_${DateTime.now().millisecondsSinceEpoch}';
    final dbBak = File('${dbTarget.path}$bakSuffix');
    final sidecarBaks = <({String orig, String bak})>[];
    final mediaBak = mediaDir != null ? Directory('${mediaDir.path}$bakSuffix') : null;
    var swappedDb = false;
    var swappedMedia = false;

    try {
      await DatabaseHelper.closeDatabase();

      if (await dbTarget.exists()) {
        await dbTarget.rename(dbBak.path);
      }
      for (final suffix in ['-wal', '-shm', '-journal']) {
        final sPath = '${dbTarget.path}$suffix';
        final sidecar = File(sPath);
        if (await sidecar.exists()) {
          final bPath = '$sPath$bakSuffix';
          await sidecar.rename(bPath);
          sidecarBaks.add((orig: sPath, bak: bPath));
        }
      }

      await stagedDb.rename(dbTarget.path);
      swappedDb = true;

      if (mediaDir != null && stagedMedia != null) {
        if (await mediaDir.exists()) {
          await mediaDir.rename(mediaBak!.path);
        }
        await stagedMedia.rename(mediaDir.path);
        swappedMedia = true;
      }

      DatabaseHelper.clearBizInfoCache();
      final restoredBiz = await DatabaseHelper.getBusinessInfo();
      final restoredName = (restoredBiz['name'] as String? ?? '').trim();
      if (restoredName.isNotEmpty) {
        await prefs.setString('display_name_$targetDbName', restoredName);
      }

      // Success — clean up rollback copies
      try { if (await dbBak.exists()) await dbBak.delete(); } catch (_) {}
      for (final sb in sidecarBaks) {
        try { final f = File(sb.bak); if (await f.exists()) await f.delete(); } catch (_) {}
      }
      if (mediaBak != null) {
        try { if (await mediaBak.exists()) await mediaBak.delete(recursive: true); } catch (_) {}
      }
    } catch (_) {
      // Roll back live DB & media to pre-restore state
      try { await DatabaseHelper.closeDatabase(); } catch (_) {}
      if (swappedDb) {
        try { if (await dbTarget.exists()) await dbTarget.delete(); } catch (_) {}
        await _deleteDbSidecars(dbTarget.path);
      }
      try { if (await dbBak.exists()) await dbBak.rename(dbTarget.path); } catch (_) {}
      for (final sb in sidecarBaks) {
        try { final f = File(sb.bak); if (await f.exists()) await f.rename(sb.orig); } catch (_) {}
      }
      if (swappedMedia && mediaDir != null && mediaBak != null) {
        try { if (await mediaDir.exists()) await mediaDir.delete(recursive: true); } catch (_) {}
        try { if (await mediaBak.exists()) await mediaBak.rename(mediaDir.path); } catch (_) {}
      }
      DatabaseHelper.clearBizInfoCache();
      rethrow;
    }
  }

  /// Restores from raw backup bytes (plain `.zip`, AES-256-GCM `.zip.enc`, or
  /// legacy `.db`). Verifies SHA-256 checksums, schema compatibility, SQLite
  /// `PRAGMA integrity_check`, sanitizes paths, and swaps atomically with
  /// rollback + pre-restore safety snapshot.
  static const int maxBackupArchiveBytes = 100 * 1024 * 1024; // 100 MB compressed/raw cap
  static const int maxBackupUncompressedBytes = 500 * 1024 * 1024; // 500 MB ZIP-bomb cap
  static const int maxBackupEntryCount = 5000;

  static Future<File?> acquireBackupLock() async {
    if (!Platform.isAndroid && !Platform.isWindows && !Platform.isLinux && !Platform.isMacOS) {
      return null;
    }
    final dir = await getLocalBackupsDir();
    final candidate = File('${dir.path}/.autobackup.lock');
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await candidate.create(exclusive: true);
        final token = '${DateTime.now().toUtc().toIso8601String()}|$pid';
        await candidate.writeAsString(token, flush: true);
        return candidate;
      } on FileSystemException {
        if (!await candidate.exists()) continue;
        final age = DateTime.now().difference((await candidate.stat()).modified);
        if (age < const Duration(minutes: 10)) {
          throw Exception('A background backup is currently running. Please wait a moment and try restoring again.');
        }
        try {
          await candidate.delete();
        } catch (_) {}
      }
    }
    throw Exception('Could not acquire backup lock. Please try again.');
  }

  static Future<String> restoreFromBytes(
    Uint8List inputBytes, {
    String? password,
    bool createSafetySnapshot = true,
  }) async {
    if (inputBytes.length > maxBackupArchiveBytes) {
      throw Exception('Backup file exceeds maximum allowed size (${maxBackupArchiveBytes ~/ (1024 * 1024)} MB).');
    }
    File? lockFile;
    try {
      lockFile = await acquireBackupLock();
      return await _restoreFromBytesLocked(
        inputBytes,
        password: password,
        createSafetySnapshot: createSafetySnapshot,
      );
    } finally {
      if (lockFile != null) {
        try { await lockFile.delete(); } catch (_) {}
      }
    }
  }

  static Future<String> _restoreFromBytesLocked(
    Uint8List inputBytes, {
    String? password,
    bool createSafetySnapshot = true,
  }) async {
    Uint8List rawBytes = inputBytes;
    if (_hasEncMagicPrefix(rawBytes)) {
      final effectivePwd = password ?? (await getSavedEncryptionPassword() ?? '');
      rawBytes = await decryptBackupBytes(rawBytes, effectivePwd);
    }

    final prefs = await SharedPreferences.getInstance();
    final targetDbName = prefs.getString('active_db_file') ?? DatabaseHelper.activeDbFile;
    final docsDir = await getApplicationDocumentsDirectory();
    final dbTarget = File('${docsDir.path}/$targetDbName');

    // Case 1: Legacy raw .db backup
    if (_hasSqliteHeader(rawBytes)) {
      final stagedDb = File('${dbTarget.path}.restore_tmp');
      try {
        await stagedDb.writeAsBytes(rawBytes, flush: true);
        _verifySqliteIntegrity(stagedDb.path);
        File? snapshot;
        if (createSafetySnapshot && await dbTarget.exists()) {
          snapshot = await createPreRestoreSafetySnapshot();
          if (snapshot == null) {
            throw Exception('Could not save pre-restore safety snapshot. Restore aborted to protect your current data.');
          }
        }
        await _swapDatabaseAtomically(
          dbTarget: dbTarget,
          stagedDb: stagedDb,
          prefs: prefs,
          targetDbName: targetDbName,
        );
        final snapNote = snapshot != null ? ' (safety snapshot saved locally)' : '';
        return 'Legacy .db backup restored$snapNote.';
      } finally {
        try { if (await stagedDb.exists()) await stagedDb.delete(); } catch (_) {}
      }
    }

    // Case 2: Self-contained .zip bundle (DB + media + manifest v1 or v2)
    if (!_hasZipHeader(rawBytes)) {
      throw Exception('Selected file is neither a valid .zip/.zip.enc backup nor a SQLite .db file.');
    }

    final archive = ZipDecoder().decodeBytes(rawBytes);
    if (archive.length > maxBackupEntryCount) {
      throw Exception('Backup archive contains too many entries (${archive.length} > $maxBackupEntryCount).');
    }
    int totalUncompressed = 0;
    for (final e in archive) {
      if (e.isFile) {
        totalUncompressed += e.size;
        if (totalUncompressed > maxBackupUncompressedBytes) {
          throw Exception('Backup archive exceeds safe uncompressed size limit (${maxBackupUncompressedBytes ~/ (1024 * 1024)} MB).');
        }
      }
    }
    final dbEntry = archive.findFile('database.db');
    if (dbEntry == null) {
      throw Exception('Backup archive is missing database.db.');
    }
    final dbBytes = dbEntry.readBytes();
    if (dbBytes == null || !_hasSqliteHeader(dbBytes)) {
      throw Exception('database.db inside backup is corrupted.');
    }
    int actualDecodedBytes = dbBytes.length;
    if (actualDecodedBytes > maxBackupUncompressedBytes) {
      throw Exception('Backup archive exceeds safe uncompressed size limit (${maxBackupUncompressedBytes ~/ (1024 * 1024)} MB).');
    }

    // Verify manifest checksums & schema compatibility if present (v1 & v2)
    final manifestEntry = archive.findFile('manifest.json');
    final expectedHashes = <String, String>{};
    if (manifestEntry != null) {
      final mBytes = manifestEntry.readBytes();
      if (mBytes != null) {
        actualDecodedBytes += mBytes.length;
        if (actualDecodedBytes > maxBackupUncompressedBytes) {
          throw Exception('Backup archive exceeds safe uncompressed size limit (${maxBackupUncompressedBytes ~/ (1024 * 1024)} MB).');
        }
        final mJson = jsonDecode(utf8.decode(mBytes)) as Map<String, dynamic>;
        final backupDbVer = (mJson['dbVersion'] as num?)?.toInt() ?? 0;
        if (backupDbVer > DatabaseHelper.dbVersion) {
          throw Exception(
            'This backup requires a newer app version (backup schema v$backupDbVer > installed v${DatabaseHelper.dbVersion}). Update the app first.',
          );
        }
        if (backupDbVer > 0 && backupDbVer < DatabaseHelper.minSupportedDbVersion) {
          throw Exception(
            'This backup is from a pre-v3.0.0 release (schema v$backupDbVer < minimum supported v${DatabaseHelper.minSupportedDbVersion}). Restore it in v3.5.0 first, then create a fresh backup.',
          );
        }
        final expectedDbHash = mJson['databaseSha256'] as String? ?? '';
        if (expectedDbHash.isNotEmpty && sha256.convert(dbBytes).toString() != expectedDbHash) {
          throw Exception('database.db checksum mismatch (backup may be corrupted).');
        }
        final mediaList = mJson['media'] as List<dynamic>? ?? [];
        for (final item in mediaList) {
          if (item is Map<String, dynamic>) {
            final rel = (item['relPath'] as String? ?? '').trim().split(RegExp(r'[/\\]')).last;
            final h = (item['sha256'] as String? ?? '').trim();
            if (rel.isNotEmpty && h.isNotEmpty) expectedHashes[rel] = h;
          }
        }
      }
    }

    // Stage and verify DB + all media BEFORE touching live data
    final mediaDir = await DatabaseHelper.getBusinessMediaDir(targetDbName);
    final stagingDir = Directory('${mediaDir.path}_staging_${DateTime.now().millisecondsSinceEpoch}');
    final stagedDb = File('${dbTarget.path}.restore_tmp');
    await stagingDir.create(recursive: true);

    var restoredMedia = 0;
    final seenMediaNames = <String>{};
    try {
      await stagedDb.writeAsBytes(dbBytes, flush: true);
      _verifySqliteIntegrity(stagedDb.path);

      for (final entry in archive) {
        if (!entry.isFile) continue;
        final normalized = entry.name.replaceAll('\\', '/');
        if (!normalized.startsWith('media/')) continue;
        final relName = normalized
            .substring('media/'.length)
            .split('/')
            .last
            .replaceAll(RegExp(r'[\x00-\x1F\x7F-\x9F]'), '');
        if (relName.isEmpty || relName == '.' || relName == '..') continue;
        if (!seenMediaNames.add(relName.toLowerCase())) {
          throw Exception('Duplicate attachment filename detected inside backup: $relName');
        }
        final fBytes = entry.readBytes();
        if (fBytes == null) continue;
        actualDecodedBytes += fBytes.length;
        if (actualDecodedBytes > maxBackupUncompressedBytes) {
          throw Exception('Backup archive exceeds safe uncompressed size limit (${maxBackupUncompressedBytes ~/ (1024 * 1024)} MB).');
        }
        final expectedHash = expectedHashes[relName];
        if (expectedHash != null && sha256.convert(fBytes).toString() != expectedHash) {
          throw Exception('Checksum mismatch for attachment $relName');
        }
        await File('${stagingDir.path}/$relName').writeAsBytes(fBytes, flush: true);
        restoredMedia++;
      }

      File? snapshot;
      if (createSafetySnapshot && await dbTarget.exists()) {
        snapshot = await createPreRestoreSafetySnapshot();
        if (snapshot == null) {
          throw Exception('Could not save pre-restore safety snapshot. Restore aborted to protect your current data.');
        }
      }

      await _swapDatabaseAtomically(
        dbTarget: dbTarget,
        stagedDb: stagedDb,
        mediaDir: mediaDir,
        stagedMedia: stagingDir,
        prefs: prefs,
        targetDbName: targetDbName,
      );

      final snapNote = snapshot != null ? ' (safety snapshot saved locally)' : '';
      return 'Restored database + $restoredMedia verified media file${restoredMedia == 1 ? '' : 's'}$snapNote.';
    } finally {
      try { if (await stagedDb.exists()) await stagedDb.delete(); } catch (_) {}
      try { if (await stagingDir.exists()) await stagingDir.delete(recursive: true); } catch (_) {}
    }
  }

  static Future<String> importBackup({String? password}) async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.any);
      if (result == null || result.files.single.path == null) return 'No file selected';
      final pickedFile = File(result.files.single.path!);
      final rawBytes = await pickedFile.readAsBytes();
      return await restoreFromBytes(rawBytes, password: password);
    } catch (e) {
      return 'Restore failed: $e';
    }
  }
}
