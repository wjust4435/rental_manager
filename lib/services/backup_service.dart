//---------------------------------------------------------------------
// Rental Manager — .zip Backup & Restore Engine
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';

/// Self-contained SHA-256 verified `.zip` (SQLite DB + media attachments +
/// `manifest.json`) and legacy `.db` backup & restore engine.
class BackupService {
  static Future<({Uint8List bytes, String fileName, int mediaCount})> buildBackupBundle() async {
    final biz = await DatabaseHelper.getBusinessInfo();
    final bizName = (biz['name'] as String? ?? '').trim().isEmpty
        ? 'Rental_Manager'
        : (biz['name'] as String).trim().replaceAll(RegExp(r'[^\w\s]+'), '').replaceAll(' ', '_');
    final timeStamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final zipFileName = '${bizName}_Backup_$timeStamp.zip';

    final prefs = await SharedPreferences.getInstance();
    final currentDbName = prefs.getString('active_db_file') ?? DatabaseHelper.activeDbFile;

    // Collect attachment metadata before closing DB
    final db = await DatabaseHelper.getDatabase();
    final attRows = await db.financeDao.getAllAttachments();

    // Close DB to flush all SQLite WAL/journal frames before reading raw DB bytes
    await DatabaseHelper.closeDatabase();

    final dir = await getApplicationDocumentsDirectory();
    final dbFile = File('${dir.path}/$currentDbName');
    if (!await dbFile.exists()) {
      throw Exception('Source database not found.');
    }

    final dbBytes = await dbFile.readAsBytes();
    final dbHash = sha256.convert(dbBytes).toString();

    final archive = Archive();
    archive.addFile(ArchiveFile.bytes('database.db', dbBytes));

    final mediaDir = await DatabaseHelper.getBusinessMediaDir(currentDbName);
    final packedFiles = <String>{};
    final manifestMedia = <Map<String, dynamic>>[];

    // Pack all DB-referenced attachment files with checksums
    for (final row in attRows) {
      final rel = (row['storedRelPath'] as String? ?? '').trim();
      if (rel.isEmpty || packedFiles.contains(rel)) continue;
      final file = File('${mediaDir.path}/$rel');
      if (await file.exists()) {
        final fBytes = await file.readAsBytes();
        final fHash = sha256.convert(fBytes).toString();
        archive.addFile(ArchiveFile.bytes('media/$rel', fBytes));
        packedFiles.add(rel);
        manifestMedia.add({
          'relPath': rel,
          'sha256': fHash,
          'byteSize': fBytes.length,
          'entityType': row['entityType'] ?? '',
          'entityId': row['entityId'] ?? 0,
          'originalName': row['originalName'] ?? rel,
        });
      }
    }

    // Also include any unreferenced files in the business media folder for safety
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

    final manifest = {
      'formatVersion': 1,
      'dbVersion': DatabaseHelper.dbVersion,
      'dbFile': currentDbName,
      'createdAt': DateTime.now().toIso8601String(),
      'databaseSha256': dbHash,
      'databaseSize': dbBytes.length,
      'media': manifestMedia,
    };
    archive.addFile(ArchiveFile.string('manifest.json', jsonEncode(manifest)));

    final zipBytes = ZipEncoder().encodeBytes(archive);
    return (bytes: zipBytes, fileName: zipFileName, mediaCount: packedFiles.length);
  }

  static Future<String> exportBackup() async {
    try {
      final bundle = await buildBackupBundle();
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Database & Media Backup (.zip)',
        fileName: bundle.fileName,
        type: FileType.any,
        bytes: bundle.bytes,
      );
      return path == null
          ? 'Backup cancelled'
          : 'Backup saved (database + ${bundle.mediaCount} attachment/logo file${bundle.mediaCount == 1 ? '' : 's'})!';
    } catch (e) {
      return 'Backup failed: $e';
    }
  }

  static bool _hasSqliteHeader(List<int> bytes) {
    const header = 'SQLite format 3\x00';
    if (bytes.length < header.length) return false;
    return utf8.decode(bytes.sublist(0, header.length), allowMalformed: true) == header;
  }

  static bool _hasZipHeader(List<int> bytes) {
    return bytes.length >= 4 && bytes[0] == 0x50 && bytes[1] == 0x4B && bytes[2] == 0x03 && bytes[3] == 0x04;
  }

  static Future<void> _deleteDbSidecars(String dbPath) async {
    for (final suffix in ['-wal', '-shm', '-journal']) {
      final sidecar = File('$dbPath$suffix');
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }
  }

  static Future<String> importBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.any);
      if (result == null || result.files.single.path == null) return 'No file selected';

      final pickedFile = File(result.files.single.path!);
      final rawBytes = await pickedFile.readAsBytes();
      final prefs = await SharedPreferences.getInstance();
      final targetDbName = prefs.getString('active_db_file') ?? DatabaseHelper.activeDbFile;
      final docsDir = await getApplicationDocumentsDirectory();
      final dbTarget = File('${docsDir.path}/$targetDbName');

      // Case 1: Legacy raw .db backup
      if (_hasSqliteHeader(rawBytes)) {
        await DatabaseHelper.closeDatabase();
        await _deleteDbSidecars(dbTarget.path);
        final tmpDb = File('${dbTarget.path}.restore_tmp');
        await tmpDb.writeAsBytes(rawBytes, flush: true);
        await tmpDb.rename(dbTarget.path);
        DatabaseHelper.clearBizInfoCache();
        final restoredBiz = await DatabaseHelper.getBusinessInfo();
        final restoredName = (restoredBiz['name'] as String? ?? '').trim();
        if (restoredName.isNotEmpty) {
          await prefs.setString('display_name_$targetDbName', restoredName);
        }
        return 'Legacy .db backup restored.';
      }

      // Case 2: Self-contained .zip bundle (DB + media + manifest)
      if (!_hasZipHeader(rawBytes)) {
        return 'Restore failed: Selected file is neither a valid .zip backup nor a SQLite .db file.';
      }

      final archive = ZipDecoder().decodeBytes(rawBytes);
      final dbEntry = archive.findFile('database.db');
      if (dbEntry == null) {
        return 'Restore failed: Backup archive is missing database.db.';
      }
      final dbBytes = dbEntry.readBytes();
      if (dbBytes == null || !_hasSqliteHeader(dbBytes)) {
        return 'Restore failed: database.db inside backup is corrupted.';
      }

      // Verify manifest checksums if present
      final manifestEntry = archive.findFile('manifest.json');
      Map<String, String> expectedHashes = {};
      if (manifestEntry != null) {
        final mBytes = manifestEntry.readBytes();
        if (mBytes != null) {
          final mJson = jsonDecode(utf8.decode(mBytes)) as Map<String, dynamic>;
          final expectedDbHash = mJson['databaseSha256'] as String? ?? '';
          if (expectedDbHash.isNotEmpty && sha256.convert(dbBytes).toString() != expectedDbHash) {
            return 'Restore aborted: database.db checksum mismatch (backup may be corrupted).';
          }
          final mediaList = mJson['media'] as List<dynamic>? ?? [];
          for (final item in mediaList) {
            if (item is Map<String, dynamic>) {
              final rel = item['relPath'] as String? ?? '';
              final h = item['sha256'] as String? ?? '';
              if (rel.isNotEmpty && h.isNotEmpty) expectedHashes[rel] = h;
            }
          }
        }
      }

      final mediaDir = await DatabaseHelper.getBusinessMediaDir(targetDbName);
      final stagingDir = Directory('${mediaDir.path}_staging_${DateTime.now().millisecondsSinceEpoch}');
      await stagingDir.create(recursive: true);

      int restoredMedia = 0;
      try {
        for (final entry in archive) {
          if (!entry.isFile) continue;
          final normalized = entry.name.replaceAll('\\', '/');
          if (!normalized.startsWith('media/')) continue;
          final relName = normalized.substring('media/'.length).split('/').last;
          if (relName.isEmpty || relName == '.' || relName == '..') continue;
          final fBytes = entry.readBytes();
          if (fBytes == null) continue;
          final expectedHash = expectedHashes[relName];
          if (expectedHash != null && sha256.convert(fBytes).toString() != expectedHash) {
            throw Exception('Checksum mismatch for attachment $relName');
          }
          await File('${stagingDir.path}/$relName').writeAsBytes(fBytes, flush: true);
          restoredMedia++;
        }

        await DatabaseHelper.closeDatabase();
        await _deleteDbSidecars(dbTarget.path);
        final tmpDb = File('${dbTarget.path}.restore_tmp');
        await tmpDb.writeAsBytes(dbBytes, flush: true);
        await tmpDb.rename(dbTarget.path);

        if (await mediaDir.exists()) {
          await mediaDir.delete(recursive: true);
        }
        await stagingDir.rename(mediaDir.path);
        DatabaseHelper.clearBizInfoCache();
        final restoredBiz = await DatabaseHelper.getBusinessInfo();
        final restoredName = (restoredBiz['name'] as String? ?? '').trim();
        if (restoredName.isNotEmpty) {
          await prefs.setString('display_name_$targetDbName', restoredName);
        }
      } catch (e) {
        try { if (await stagingDir.exists()) await stagingDir.delete(recursive: true); } catch (_) {}
        rethrow;
      }

      return 'Restored database + $restoredMedia verified media file${restoredMedia == 1 ? '' : 's'}.';
    } catch (e) {
      return 'Restore failed: $e';
    }
  }
}
