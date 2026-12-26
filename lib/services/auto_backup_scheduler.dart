//---------------------------------------------------------------------
// Rental Manager — Daily Midnight Auto-Backup Scheduler (Workmanager)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'backup_service.dart';
import 'cloud_backup_service.dart';

enum BackupDestination {
  off,
  local,
  drive,
  both;

  static BackupDestination fromString(String? raw, {required bool isFdroid}) {
    final v = (raw ?? 'off').trim().toLowerCase();
    switch (v) {
      case 'local':
        return BackupDestination.local;
      case 'drive':
        return isFdroid ? BackupDestination.local : BackupDestination.drive;
      case 'both':
        return isFdroid ? BackupDestination.local : BackupDestination.both;
      case 'off':
      default:
        return BackupDestination.off;
    }
  }
}

class AutoBackupConfig {
  final BackupDestination destination;
  final bool enabled;
  final String frequency; // 'daily' | 'weekly'
  final int hour; // Default 0 (12:00 AM midnight)
  final int minute; // Default 0
  final int maxBackups; // Default 5 (3 / 5 / 7 / 10)

  const AutoBackupConfig({
    this.destination = BackupDestination.off,
    this.enabled = false,
    this.frequency = 'daily',
    this.hour = 0,
    this.minute = 0,
    this.maxBackups = 5,
  });

  bool get includesLocal =>
      destination == BackupDestination.local || destination == BackupDestination.both;
  bool get includesDrive =>
      destination == BackupDestination.drive || destination == BackupDestination.both;
}

class BackupRunOutcome {
  final bool localSaved;
  final bool driveUploaded;
  final bool skippedDriveDueToNewerDevice;
  final CloudBackupEntry? newerForeignEntry;
  final String message;

  const BackupRunOutcome({
    this.localSaved = false,
    this.driveUploaded = false,
    this.skippedDriveDueToNewerDevice = false,
    this.newerForeignEntry,
    required this.message,
  });
}

const String kAutoBackupUniqueName = 'rental_manager_auto_backup';
const String kAutoBackupTaskName = 'rentalManagerAutoBackupTask';
const String _kFlavorRaw = String.fromEnvironment('FLAVOR', defaultValue: 'github');
bool get _kIsFdroidEnv => _kFlavorRaw.trim().toLowerCase() == 'fdroid';

@pragma('vm:entry-point')
void autoBackupCallbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName != kAutoBackupTaskName) return true;
    try {
      final outcome = await AutoBackupScheduler.executeScheduledBackup(
        isFdroid: _kIsFdroidEnv,
        isAutoRun: true,
      );
      debugPrint('AutoBackup finished: ${outcome.message}');
      return true;
    } catch (e) {
      debugPrint('AutoBackup error: $e');
      return false;
    }
  });
}

class AutoBackupScheduler {
  static const String prefDestination = 'auto_backup_destination';
  static const String prefEnabled = 'auto_backup_enabled';
  static const String prefFrequency = 'auto_backup_frequency';
  static const String prefHour = 'auto_backup_hour';
  static const String prefMinute = 'auto_backup_minute';
  static const String prefMaxBackups = 'auto_backup_max_backups';
  static const String prefLastAttemptDate = 'auto_backup_last_date';
  static const String prefLastLocalDate = 'auto_backup_last_local_date';
  static const String prefLastDriveDate = 'auto_backup_last_drive_date';
  static const String prefLastAutoAttemptAt = 'auto_backup_last_attempt_at';
  static const String prefScheduleFingerprint = 'auto_backup_schedule_fp';

  static bool _initialized = false;
  static bool _isCheckingResume = false;
  static DateTime? _lastResumeCheckAt;
  static Future<BackupRunOutcome>? _activeRun;

  static Future<void> initialize() async {
    if (_initialized || !Platform.isAndroid) return;
    try {
      await Workmanager().initialize(autoBackupCallbackDispatcher);
      _initialized = true;
    } catch (e) {
      debugPrint('Workmanager init skipped: $e');
    }
  }

  static Future<AutoBackupConfig> loadConfig({bool? isFdroid}) async {
    final effectiveFdroid = isFdroid ?? _kIsFdroidEnv;
    final prefs = await SharedPreferences.getInstance();
    try {
      await prefs.reload();
    } catch (_) {}
    return AutoBackupConfig(
      destination: BackupDestination.fromString(prefs.getString(prefDestination), isFdroid: effectiveFdroid),
      enabled: prefs.getBool(prefEnabled) ?? false,
      frequency: prefs.getString(prefFrequency) ?? 'daily',
      hour: (prefs.getInt(prefHour) ?? 0).clamp(0, 23),
      minute: (prefs.getInt(prefMinute) ?? 0).clamp(0, 59),
      maxBackups: (prefs.getInt(prefMaxBackups) ?? 5).clamp(1, 50),
    );
  }

  static Future<void> saveConfig(AutoBackupConfig config, {bool? isFdroid}) async {
    final effectiveFdroid = isFdroid ?? _kIsFdroidEnv;
    final prefs = await SharedPreferences.getInstance();
    final effectiveDest = effectiveFdroid && config.includesDrive
        ? (config.includesLocal ? BackupDestination.local : BackupDestination.off)
        : config.destination;
    await prefs.setString(prefDestination, effectiveDest.name);
    await prefs.setBool(prefEnabled, config.enabled && effectiveDest != BackupDestination.off);
    await prefs.setString(prefFrequency, config.frequency);
    await prefs.setInt(prefHour, config.hour.clamp(0, 23));
    await prefs.setInt(prefMinute, config.minute.clamp(0, 59));
    await prefs.setInt(prefMaxBackups, config.maxBackups.clamp(1, 50));
    await syncSchedule(isFdroid: effectiveFdroid, forceReplace: true);
  }

  /// Calculates delay until the next calendar-day occurrence of [hour]:[minute]
  /// local time (DST-safe via calendar construction rather than adding 24h).
  static Duration computeInitialDelay({
    required DateTime now,
    required int hour,
    required int minute,
  }) {
    var next = DateTime(now.year, now.month, now.day, hour.clamp(0, 23), minute.clamp(0, 59));
    if (!next.isAfter(now)) {
      next = DateTime(now.year, now.month, now.day + 1, hour.clamp(0, 23), minute.clamp(0, 59));
    }
    return next.difference(now);
  }

  static int _calendarDayDiff(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  static Future<void> syncSchedule({bool? isFdroid, bool forceReplace = false}) async {
    if (!Platform.isAndroid) return;
    await initialize();
    if (!_initialized) return;

    final effectiveFdroid = isFdroid ?? _kIsFdroidEnv;
    final config = await loadConfig(isFdroid: effectiveFdroid);
    final prefs = await SharedPreferences.getInstance();
    if (!config.enabled || config.destination == BackupDestination.off) {
      await Workmanager().cancelByUniqueName(kAutoBackupUniqueName);
      await prefs.remove(prefScheduleFingerprint);
      return;
    }

    final fingerprint = '${config.destination.name}|${config.frequency}|${config.hour}|${config.minute}|${config.maxBackups}';
    final prevFp = prefs.getString(prefScheduleFingerprint) ?? '';
    final policy = (forceReplace || prevFp != fingerprint)
        ? ExistingPeriodicWorkPolicy.replace
        : ExistingPeriodicWorkPolicy.keep;

    final initialDelay = computeInitialDelay(
      now: DateTime.now(),
      hour: config.hour,
      minute: config.minute,
    );
    final frequency = config.frequency == 'weekly'
        ? const Duration(days: 7)
        : const Duration(days: 1);

    // Run regardless of Wi-Fi status: local (and Local + Drive) always execute
    // even offline; Drive-only uses any active connection (Wi-Fi or mobile data).
    final networkType = (config.includesDrive && !config.includesLocal)
        ? NetworkType.connected
        : NetworkType.notRequired;

    await Workmanager().registerPeriodicTask(
      kAutoBackupUniqueName,
      kAutoBackupTaskName,
      frequency: frequency,
      initialDelay: initialDelay,
      existingWorkPolicy: policy,
      constraints: Constraints(networkType: networkType),
    );
    await prefs.setString(prefScheduleFingerprint, fingerprint);
  }

  /// Executes a backup run to Local, Google Drive, or Both (mutex-guarded so
  /// concurrent manual + resume calls never create duplicate snapshots).
  ///
  /// When [isAutoRun] is `true` and Drive is enabled, checks whether Drive
  /// already contains a newer backup from a **different** `deviceId`. If so,
  /// skips the Drive upload and sets the non-blocking conflict warning banner
  /// flag instead of silently superseding the other device's snapshot.
  static Future<BackupRunOutcome> executeScheduledBackup({
    bool? isFdroid,
    bool isAutoRun = false,
    bool forceDriveUpload = false,
    bool interactiveAuth = false,
    GoogleDriveBackupService? driveService,
  }) {
    if (_activeRun != null) return _activeRun!;
    final future = _runBackupInternal(
      isFdroid: isFdroid ?? _kIsFdroidEnv,
      isAutoRun: isAutoRun,
      forceDriveUpload: forceDriveUpload,
      interactiveAuth: interactiveAuth,
      driveService: driveService,
    );
    _activeRun = future;
    future.whenComplete(() {
      if (identical(_activeRun, future)) _activeRun = null;
    });
    return future;
  }

  static Future<BackupRunOutcome> _runBackupInternal({
    required bool isFdroid,
    required bool isAutoRun,
    required bool forceDriveUpload,
    required bool interactiveAuth,
    GoogleDriveBackupService? driveService,
  }) async {
    final config = await loadConfig(isFdroid: isFdroid);
    if (config.destination == BackupDestination.off) {
      return const BackupRunOutcome(message: 'Auto-backup destination is Off.');
    }

    final prefs = await SharedPreferences.getInstance();
    try {
      await prefs.reload();
    } catch (_) {}
    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // Cross-isolate lock file prevents WorkManager + UI isolate overlapping
    File? lockFile;
    if (Platform.isAndroid || Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      try {
        final dir = await BackupService.getLocalBackupsDir();
        final candidate = File('${dir.path}/.autobackup.lock');
        if (await candidate.exists()) {
          final age = DateTime.now().difference((await candidate.stat()).modified);
          if (age < const Duration(minutes: 10)) {
            return const BackupRunOutcome(message: 'Backup already running in background.');
          }
          try { await candidate.delete(); } catch (_) {}
        }
        await candidate.writeAsString(DateTime.now().toUtc().toIso8601String(), flush: true);
        lockFile = candidate;
      } catch (_) {}
    }

    try {
      // Skip building Drive-only bundle if Drive isn't even connected
      final drive = (config.includesDrive && !isFdroid)
          ? (driveService ?? GoogleDriveBackupService())
          : null;
      final driveEmail = drive != null ? await drive.getConnectedEmail() : null;
      if (config.includesDrive && !config.includesLocal && driveEmail == null) {
        return const BackupRunOutcome(message: 'Google Drive skipped (not signed in).');
      }

      // Build once so Local & Drive receive the exact same verified snapshot
      final bundle = await BackupService.createBackupBytesSafe(filePrefix: 'AutoBackup');
      var localSaved = false;
      var driveUploaded = false;
      var skippedDriveConflict = false;
      CloudBackupEntry? newerForeign;
      final notes = <String>[];

      if (config.includesLocal) {
        await BackupService.runLocalAutoBackup(
          maxBackups: config.maxBackups,
          prebuiltBundle: bundle,
        );
        localSaved = true;
        await prefs.setString(prefLastLocalDate, todayKey);
        notes.add('Local backup saved${bundle.isEncrypted ? ' (AES-256)' : ''}');
      }

      if (drive != null) {
        if (driveEmail == null) {
          notes.add('Google Drive skipped (not signed in)');
        } else {
          try {
            if (isAutoRun && !forceDriveUpload) {
              final existing = await drive.listBackups(interactive: false);
              final localDeviceId = await BackupService.getOrCreateDeviceId();
              final lastLocalRaw = prefs.getString(GoogleDriveBackupService.prefLastCloudBackupAt);
              final lastLocalAt = lastLocalRaw != null ? DateTime.tryParse(lastLocalRaw) : null;
              newerForeign = GoogleDriveBackupService.findNewerBackupFromOtherDevice(
                entries: existing,
                localDeviceId: localDeviceId,
                lastLocalBackupAt: lastLocalAt,
              );
              if (newerForeign != null) {
                skippedDriveConflict = true;
                await prefs.setBool(GoogleDriveBackupService.prefConflictWarning, true);
                await prefs.setString(
                  GoogleDriveBackupService.prefConflictDevice,
                  newerForeign.deviceName.isNotEmpty ? newerForeign.deviceName : 'Another device',
                );
                await prefs.setString(
                  GoogleDriveBackupService.prefConflictTime,
                  newerForeign.createdAt.toUtc().toIso8601String(),
                );
                notes.add('Drive upload paused: newer backup found from ${newerForeign.deviceName.isNotEmpty ? newerForeign.deviceName : 'another device'}');
              }
            }

            if (!skippedDriveConflict) {
              await drive.uploadBackup(
                bundle,
                maxBackups: config.maxBackups,
                interactive: interactiveAuth,
              );
              driveUploaded = true;
              await prefs.setString(prefLastDriveDate, todayKey);
              notes.add('Uploaded to Google Drive');
            }
          } catch (e) {
            if (!isAutoRun || !config.includesLocal) rethrow;
            notes.add('Drive skipped (${e.toString().replaceFirst('Exception: ', '')})');
          }
        }
      }

      final allDone = (!config.includesLocal || localSaved) &&
          (!config.includesDrive || isFdroid || driveUploaded || skippedDriveConflict || driveEmail == null);
      if (allDone && (localSaved || driveUploaded)) {
        await prefs.setString(prefLastAttemptDate, todayKey);
      }

      return BackupRunOutcome(
        localSaved: localSaved,
        driveUploaded: driveUploaded,
        skippedDriveDueToNewerDevice: skippedDriveConflict,
        newerForeignEntry: newerForeign,
        message: notes.isEmpty ? 'No backup actions performed.' : notes.join(' • '),
      );
    } finally {
      if (lockFile != null) {
        try { await lockFile.delete(); } catch (_) {}
      }
    }
  }

  /// App-resume fallback: if Android Doze deferred the midnight backup, run
  /// silently at most once per calendar day (with a 15-minute in-memory and
  /// 30-minute persisted cooldown so rapid dialog/focus resumes never loop).
  static Future<void> checkMissedBackupOnResume({bool? isFdroid}) async {
    if (_isCheckingResume || _activeRun != null) return;
    final effectiveFdroid = isFdroid ?? _kIsFdroidEnv;
    final now = DateTime.now();
    if (_lastResumeCheckAt != null &&
        now.difference(_lastResumeCheckAt!) < const Duration(minutes: 15)) {
      return;
    }
    _isCheckingResume = true;
    try {
      final config = await loadConfig(isFdroid: effectiveFdroid);
      if (!config.enabled || config.destination == BackupDestination.off) return;
      final scheduledToday = DateTime(now.year, now.month, now.day, config.hour, config.minute);
      if (!now.isAfter(scheduledToday)) return;

      _lastResumeCheckAt = now;
      final prefs = await SharedPreferences.getInstance();
      final todayKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final lastDate = prefs.getString(prefLastAttemptDate) ?? '';
      if (lastDate == todayKey) return;

      final lastAttemptRaw = prefs.getString(prefLastAutoAttemptAt);
      if (lastAttemptRaw != null) {
        final lastAttempt = DateTime.tryParse(lastAttemptRaw);
        if (lastAttempt != null && now.toUtc().difference(lastAttempt.toUtc()) < const Duration(minutes: 30)) {
          return;
        }
      }

      if (config.frequency == 'weekly' && lastDate.isNotEmpty) {
        final lastDt = DateTime.tryParse(lastDate);
        if (lastDt != null && _calendarDayDiff(lastDt, now) < 7) return;
      }

      await prefs.setString(prefLastAutoAttemptAt, now.toUtc().toIso8601String());
      await executeScheduledBackup(isFdroid: effectiveFdroid, isAutoRun: true);
    } catch (e) {
      debugPrint('Missed backup resume check skipped: $e');
    } finally {
      _isCheckingResume = false;
    }
  }
}
