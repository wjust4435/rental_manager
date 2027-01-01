//---------------------------------------------------------------------
// Rental Manager — Settings: Backup & Restore Tile + Dedicated Screen
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart' show AppProvider, AppUI, DatabaseHelper, MainShell, formatTimeByPreference, kIsFdroidBuild;
import '../services/auto_backup_scheduler.dart';
import '../services/backup_service.dart';
import '../services/cloud_backup_service.dart';
import '../services/desktop_google_oauth.dart';
import 'adaptive_layout.dart';

String _formatBytesCompact(int bytes) {
  if (bytes <= 0) return '';
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
}

String _formatBackupTimestamp(String? iso) {
  if (iso == null || iso.trim().isEmpty) return 'Never';
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return iso;
  return '${DatabaseHelper.formatDateFromDt(dt)} ${formatTimeByPreference(dt)}';
}

String _formatScheduleTime(int hour, int minute) {
  return formatTimeByPreference(DateTime(2026, 1, 1, hour, minute));
}

String _destShortLabel(BackupDestination d) {
  switch (d) {
    case BackupDestination.off:
      return 'Manual only';
    case BackupDestination.local:
      return 'Local';
    case BackupDestination.drive:
      return 'Google Drive';
    case BackupDestination.both:
      return 'Local + Drive';
  }
}

/// Compact **1-row** Settings entry tile that opens [BackupRestoreScreen].
/// Keeps the main Settings menu clean while preserving full access to all
/// backup, folder, schedule, retention, encryption, and restore controls.
class BackupRestoreSection extends StatefulWidget {
  final bool isCompact;
  final bool? isFdroid;

  const BackupRestoreSection({
    super.key,
    required this.isCompact,
    this.isFdroid,
  });

  @override
  State<BackupRestoreSection> createState() => _BackupRestoreSectionState();
}

class _BackupRestoreSectionState extends State<BackupRestoreSection> {
  bool get _isFdroid => widget.isFdroid ?? kIsFdroidBuild;

  AutoBackupConfig _config = const AutoBackupConfig();
  String? _lastBackupAt;
  bool _hasConflict = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final cfg = await AutoBackupScheduler.loadConfig(isFdroid: _isFdroid);
    final prefs = await SharedPreferences.getInstance();
    final localAt = prefs.getString(BackupService.prefLastLocalBackupAt);
    final cloudAt = _isFdroid ? null : prefs.getString(GoogleDriveBackupService.prefLastCloudBackupAt);
    final localDt = localAt != null ? DateTime.tryParse(localAt) : null;
    final cloudDt = cloudAt != null ? DateTime.tryParse(cloudAt) : null;
    String? latest;
    if (localDt != null && cloudDt != null) {
      latest = cloudDt.isAfter(localDt) ? cloudAt : localAt;
    } else {
      latest = cloudAt ?? localAt;
    }
    if (!mounted) return;
    setState(() {
      _config = cfg;
      _lastBackupAt = latest;
      _hasConflict = !_isFdroid && (prefs.getBool(GoogleDriveBackupService.prefConflictWarning) ?? false);
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    if (!_loaded) return const SizedBox.shrink();

    final sched = (_config.enabled && _config.destination != BackupDestination.off)
        ? '${_config.frequency == 'weekly' ? 'Weekly' : 'Daily'} ${_formatScheduleTime(_config.hour, _config.minute)}'
        : 'Auto off';
    final last = _lastBackupAt == null ? 'Last: Never' : 'Last: ${_formatBackupTimestamp(_lastBackupAt)}';
    final summary = _hasConflict
        ? 'Action needed • Newer backup on another device'
        : '${_destShortLabel(_config.destination)} • $sched • $last';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(s.pagePadding.left, widget.isCompact ? 10 : 14, s.pagePadding.right, 4),
          child: Text(
            'BACKUP & RESTORE',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.7,
              color: cs.primary,
            ),
          ),
        ),
        ListTile(
          dense: widget.isCompact,
          visualDensity: widget.isCompact ? VisualDensity.compact : VisualDensity.standard,
          leading: Icon(
            _hasConflict ? Icons.warning_amber_rounded : Icons.backup_outlined,
            size: widget.isCompact ? 20 : 22,
            color: _hasConflict ? Colors.orange : null,
          ),
          title: Text(
            'Backup & Restore',
            style: TextStyle(fontSize: widget.isCompact ? 13.5 : 14.5),
          ),
          subtitle: Text(
            summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: widget.isCompact ? 11.5 : 12.5,
              color: _hasConflict ? Colors.orange : null,
            ),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BackupRestoreScreen(isFdroid: widget.isFdroid),
              ),
            );
            if (mounted) await _loadSummary();
          },
        ),
      ],
    );
  }
}

/// Dedicated full-page **Backup & Restore** screen (whole-database snapshots —
/// not live multi-device sync). On `FLAVOR=fdroid`, Google Drive options are
/// hidden while local rolling auto-backup (with user-selectable folder) remains
/// available across all flavors.
class BackupRestoreScreen extends StatefulWidget {
  final bool? isFdroid;
  const BackupRestoreScreen({super.key, this.isFdroid});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  bool get _isFdroid => widget.isFdroid ?? kIsFdroidBuild;

  AutoBackupConfig _config = const AutoBackupConfig();
  String? _connectedEmail;
  String? _customFolderName;
  String? _lastLocalAt;
  int _lastLocalSize = 0;
  String? _lastCloudAt;
  int _lastCloudSize = 0;
  String _lastCloudDevice = '';
  bool _hasPassword = false;
  bool _conflictWarning = false;
  String _conflictDevice = '';
  String _conflictTime = '';
  bool _hasDesktopOAuthConfig = false;
  bool _busy = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadState();
  }

  Future<void> _loadState() async {
    final cfg = await AutoBackupScheduler.loadConfig(isFdroid: _isFdroid);
    final prefs = await SharedPreferences.getInstance();
    try {
      await prefs.reload();
    } catch (_) {}
    final pwd = await BackupService.getSavedEncryptionPassword();
    final folder = await BackupService.getCustomLocalFolder();
    final desktopConfigured = DesktopGoogleOAuth.isSupportedPlatform && await DesktopGoogleOAuth.hasClientConfig();
    if (!mounted) return;
    setState(() {
      _config = cfg;
      _customFolderName = folder?.name;
      _hasDesktopOAuthConfig = desktopConfigured;
      _connectedEmail = _isFdroid ? null : (prefs.getString(GoogleDriveBackupService.prefConnectedEmail) ?? '').trim();
      if (_connectedEmail != null && _connectedEmail!.isEmpty) _connectedEmail = null;
      _lastLocalAt = prefs.getString(BackupService.prefLastLocalBackupAt);
      _lastLocalSize = prefs.getInt(BackupService.prefLastLocalBackupSize) ?? 0;
      _lastCloudAt = prefs.getString(GoogleDriveBackupService.prefLastCloudBackupAt);
      _lastCloudSize = prefs.getInt(GoogleDriveBackupService.prefLastCloudBackupSize) ?? 0;
      _lastCloudDevice = prefs.getString(GoogleDriveBackupService.prefLastCloudDeviceName) ?? '';
      _hasPassword = pwd != null && pwd.isNotEmpty;
      _conflictWarning = !_isFdroid && (prefs.getBool(GoogleDriveBackupService.prefConflictWarning) ?? false);
      _conflictDevice = prefs.getString(GoogleDriveBackupService.prefConflictDevice) ?? '';
      _conflictTime = prefs.getString(GoogleDriveBackupService.prefConflictTime) ?? '';
      _loaded = true;
    });
  }

  Future<void> _updateConfig(AutoBackupConfig next) async {
    await AutoBackupScheduler.saveConfig(next, isFdroid: _isFdroid);
    await _loadState();
  }

  String _destLabel(BackupDestination d) {
    switch (d) {
      case BackupDestination.off:
        return 'Off (Manual only)';
      case BackupDestination.local:
        return 'Local Folder (Offline)';
      case BackupDestination.drive:
        return 'Google Drive (Rental Manager Backups/)';
      case BackupDestination.both:
        return 'Local Folder + Google Drive';
    }
  }

  Future<void> _pickDestination() async {
    final options = <(BackupDestination, String, String)>[
      (BackupDestination.off, 'Off', 'Manual backups only'),
      (BackupDestination.local, 'Local Folder (Offline)', 'Rolling snapshots in your chosen folder'),
      if (!_isFdroid) ...[
        (BackupDestination.drive, 'Google Drive', 'Visible "Rental Manager Backups/" folder'),
        (BackupDestination.both, 'Both (Local + Google Drive)', 'Best protection for single-device use'),
      ],
    ];
    await AppUI.showSelectionDialog<BackupDestination>(
      context,
      title: 'Backup Destination',
      currentValue: _config.destination,
      options: options
          .map((o) => (value: o.$1, title: o.$2, subtitle: o.$3, icon: null, iconColor: null))
          .toList(),
      onSelected: (dest) async {
        final enableAuto = dest != BackupDestination.off ? _config.enabled : false;
        await _updateConfig(AutoBackupConfig(
          destination: dest,
          enabled: enableAuto,
          frequency: _config.frequency,
          hour: _config.hour,
          minute: _config.minute,
          maxBackups: _config.maxBackups,
        ));
      },
    );
  }

  Future<void> _chooseLocalFolder() async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final picked = await BackupService.pickCustomLocalFolder();
      if (picked != null) {
        if (mounted) {
          messenger.showSnackBar(SnackBar(content: Text('Local backups will save to "${picked.name}".')));
        }
        await _loadState();
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text('Could not select folder: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetLocalFolder() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await BackupService.clearCustomLocalFolder();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reset to default internal app folder.')),
        );
        await _loadState();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickScheduleTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _config.hour, minute: _config.minute),
    );
    if (picked == null) return;
    await _updateConfig(AutoBackupConfig(
      destination: _config.destination,
      enabled: _config.enabled,
      frequency: _config.frequency,
      hour: picked.hour,
      minute: picked.minute,
      maxBackups: _config.maxBackups,
    ));
  }

  Future<void> _pickRetention() async {
    await AppUI.showSelectionDialog<int>(
      context,
      title: 'Keep Last N Backups',
      currentValue: _config.maxBackups,
      options: const [
        (value: 3, title: 'Keep last 3 backups', subtitle: 'Lowest storage usage', icon: null, iconColor: null),
        (value: 5, title: 'Keep last 5 backups (Default)', subtitle: 'Recommended balance', icon: null, iconColor: null),
        (value: 7, title: 'Keep last 7 backups', subtitle: 'One full week of daily snapshots', icon: null, iconColor: null),
        (value: 10, title: 'Keep last 10 backups', subtitle: 'Extended recovery history', icon: null, iconColor: null),
      ],
      onSelected: (n) => _updateConfig(AutoBackupConfig(
        destination: _config.destination,
        enabled: _config.enabled,
        frequency: _config.frequency,
        hour: _config.hour,
        minute: _config.minute,
        maxBackups: n,
      )),
    );
  }

  Future<void> _managePassword() async {
    final pwdCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    var obscureNew = true;
    var obscureConfirm = true;
    String? errorMsg;

    final result = await showDialog<String?>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(_hasPassword ? 'Change Backup Password' : 'Set Backup Password'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Encrypts new backups with AES-256-GCM (.zip.enc).\n\nIf you restore on another device, you MUST enter this exact password. Forgotten passwords cannot be recovered.',
                  style: TextStyle(fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: pwdCtrl,
                  obscureText: obscureNew,
                  onChanged: (_) {
                    if (errorMsg != null) setDlg(() => errorMsg = null);
                  },
                  decoration: AppUI.inputDecoration('New Password').copyWith(
                    suffixIcon: IconButton(
                      tooltip: obscureNew ? 'Show password' : 'Hide password',
                      icon: Icon(obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setDlg(() => obscureNew = !obscureNew),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: confirmCtrl,
                  obscureText: obscureConfirm,
                  onChanged: (_) {
                    if (errorMsg != null) setDlg(() => errorMsg = null);
                  },
                  decoration: AppUI.inputDecoration('Confirm Password').copyWith(
                    suffixIcon: IconButton(
                      tooltip: obscureConfirm ? 'Show password' : 'Hide password',
                      icon: Icon(obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setDlg(() => obscureConfirm = !obscureConfirm),
                    ),
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMsg!,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            if (_hasPassword)
              TextButton(
                onPressed: () => Navigator.pop(ctx, '__REMOVE__'),
                child: const Text('Remove', style: TextStyle(color: Colors.redAccent)),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final p = pwdCtrl.text;
                final c = confirmCtrl.text;
                if (p.length < 6) {
                  setDlg(() => errorMsg = 'Password must be at least 6 characters.');
                  return;
                }
                if (p != c) {
                  setDlg(() => errorMsg = 'Passwords do not match.');
                  return;
                }
                Navigator.pop(ctx, p);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    AppUI.disposeAfterDialog([pwdCtrl, confirmCtrl]);
    if (result == null) return;
    if (result == '__REMOVE__') {
      await BackupService.setSavedEncryptionPassword(null);
      messenger.showSnackBar(const SnackBar(content: Text('Backup encryption disabled. Future backups will be plain .zip.')));
    } else {
      await BackupService.setSavedEncryptionPassword(result);
      messenger.showSnackBar(const SnackBar(content: Text('AES-256 backup password saved.')));
    }
    await _loadState();
  }

  Future<bool> _promptDesktopOAuthConfig() async {
    final idCtrl = TextEditingController(text: await DesktopGoogleOAuth.getClientId());
    final secCtrl = TextEditingController(text: await DesktopGoogleOAuth.getClientSecret());
    var obscure = true;
    String? errorMsg;
    if (!mounted) {
      idCtrl.dispose();
      secCtrl.dispose();
      return false;
    }
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Windows Google Drive Setup'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Enter your Google Cloud "Desktop app" OAuth Client ID (and Client Secret if shown). '
                    'Tip: You can also skip this and choose your Google Drive for Desktop folder under Local Backup Folder.',
                    style: TextStyle(fontSize: 12, color: Theme.of(ctx).colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: idCtrl,
                    decoration: AppUI.inputDecoration('Desktop OAuth Client ID'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: secCtrl,
                    obscureText: obscure,
                    decoration: AppUI.inputDecoration('Client Secret (optional)').copyWith(
                      suffixIcon: IconButton(
                        tooltip: obscure ? 'Show secret' : 'Hide secret',
                        icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        onPressed: () => setDlg(() => obscure = !obscure),
                      ),
                    ),
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(errorMsg!, style: const TextStyle(fontSize: 12, color: Colors.redAccent)),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (idCtrl.text.trim().isEmpty) {
                  setDlg(() => errorMsg = 'Client ID is required.');
                  return;
                }
                await DesktopGoogleOAuth.saveClientConfig(
                  clientId: idCtrl.text,
                  clientSecret: secCtrl.text,
                );
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: const Text('Save & Connect'),
            ),
          ],
        ),
      ),
    );
    AppUI.disposeAfterDialog([idCtrl, secCtrl]);
    return saved == true;
  }

  Future<void> _connectGoogleDrive() async {
    if (_busy || _isFdroid) return;
    final messenger = ScaffoldMessenger.of(context);
    if (DesktopGoogleOAuth.isSupportedPlatform && !await DesktopGoogleOAuth.hasClientConfig()) {
      final ok = await _promptDesktopOAuthConfig();
      if (!ok || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      final drive = GoogleDriveBackupService();
      final email = await drive.signIn();
      if (email != null && mounted) {
        messenger.showSnackBar(SnackBar(content: Text('Connected Google Drive: $email')));
      }
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _loadState();
      }
    }
  }

  Future<void> _disconnectGoogleDrive() async {
    if (_busy || _isFdroid) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await GoogleDriveBackupService().signOut();
      messenger.showSnackBar(const SnackBar(content: Text('Google Drive disconnected.')));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _loadState();
      }
    }
  }

  Future<void> _backupNow({bool forceDriveUpload = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (_config.destination == BackupDestination.off) {
        final msg = await BackupService.exportBackup();
        messenger.showSnackBar(SnackBar(content: Text(msg)));
      } else {
        final outcome = await AutoBackupScheduler.executeScheduledBackup(
          isFdroid: _isFdroid,
          isAutoRun: false,
          forceDriveUpload: forceDriveUpload,
          interactiveAuth: true,
        );
        messenger.showSnackBar(SnackBar(content: Text(outcome.message)));
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Backup failed: $e')));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _loadState();
      }
    }
  }

  Future<String?> _promptPasswordForRestore() async {
    final ctrl = TextEditingController();
    var obscure = true;
    final pwd = await showDialog<String?>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Enter Backup Password'),
          content: TextField(
            controller: ctrl,
            obscureText: obscure,
            autofocus: true,
            decoration: AppUI.inputDecoration('AES-256 Backup Password').copyWith(
              suffixIcon: IconButton(
                tooltip: obscure ? 'Show password' : 'Hide password',
                icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                onPressed: () => setDlg(() => obscure = !obscure),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (ctrl.text.isEmpty) return;
                Navigator.pop(ctx, ctrl.text);
              },
              child: const Text('Decrypt & Restore'),
            ),
          ],
        ),
      ),
    );
    AppUI.disposeAfterDialog([ctrl]);
    return pwd;
  }

  Future<void> _restoreFromSheet() async {
    if (_busy) return;
    setState(() => _busy = true);
    List<LocalBackupEntry> localBackups = const [];
    List<CloudBackupEntry> cloudBackups = const [];
    String? cloudError;
    try {
      localBackups = await BackupService.listLocalBackups();
      if (!_isFdroid && _connectedEmail != null) {
        try {
          cloudBackups = await GoogleDriveBackupService().listBackups(interactive: true);
        } catch (e) {
          cloudError = '$e'.replaceFirst('Exception: ', '');
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        final s = AppProvider.of(sheetCtx);
        final cs = Theme.of(sheetCtx).colorScheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              s.pagePadding.left,
              0,
              s.pagePadding.right,
              16 + MediaQuery.viewInsetsOf(sheetCtx).bottom,
            ),
            child: ListView(
              shrinkWrap: true,
            children: [
              Row(
                children: [
                  Icon(Icons.restore, color: cs.primary),
                  SizedBox(width: s.gapSm),
                  Text('Restore from Backup', style: Theme.of(sheetCtx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(height: s.gapSm),
              Text(
                'A local safety snapshot of your current data is saved automatically before restoring.',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
              SizedBox(height: s.gapSm),
              OutlinedButton.icon(
                onPressed: () async {
                  Navigator.pop(sheetCtx);
                  await _pickAndRestoreManualFile();
                },
                icon: const Icon(Icons.folder_open_outlined),
                label: const Text('Pick .zip / .zip.enc / .db File'),
              ),
              if (!_isFdroid && _connectedEmail != null) ...[
                SizedBox(height: s.gapMd),
                Text('Google Drive Backups', style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
                if (cloudError != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text('Could not load Drive backups: $cloudError', style: const TextStyle(fontSize: 12)),
                  )
                else if (cloudBackups.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text('No backups found in Rental Manager Backups/.', style: TextStyle(fontSize: 12)),
                  )
                else
                  for (final cb in cloudBackups)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(cb.isEncrypted ? Icons.lock_outline : Icons.cloud_done_outlined, size: 20),
                      title: Text(
                        '${cb.deviceName.isNotEmpty ? cb.deviceName : 'Device'} • ${_formatBackupTimestamp(cb.createdAt.toIso8601String())}',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        [
                          _formatBytesCompact(cb.byteSize),
                          if (cb.recordCountsSummary.isNotEmpty) cb.recordCountsSummary,
                          if (cb.isEncrypted) 'Encrypted',
                        ].where((x) => x.isNotEmpty).join(' • '),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onTap: () async {
                        Navigator.pop(sheetCtx);
                        await _performCloudRestore(cb);
                      },
                    ),
              ],
              SizedBox(height: s.gapMd),
              Text('Local Snapshots', style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
              if (localBackups.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Text('No local auto-backups yet.', style: TextStyle(fontSize: 12)),
                )
              else
                for (final lb in localBackups)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      lb.isSafetySnapshot
                          ? Icons.health_and_safety_outlined
                          : (lb.isEncrypted ? Icons.lock_outline : Icons.inventory_2_outlined),
                      size: 20,
                    ),
                    title: Text(
                      '${lb.isSafetySnapshot ? 'Safety Snapshot' : (lb.deviceName.isNotEmpty ? lb.deviceName : 'Local')} • ${_formatBackupTimestamp(lb.modifiedAt.toIso8601String())}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      [
                        _formatBytesCompact(lb.byteSize),
                        if (lb.recordCounts.isNotEmpty)
                          '${lb.recordCounts['orders'] ?? 0} orders · ${lb.recordCounts['payments'] ?? 0} pays',
                        if (lb.isEncrypted) 'Encrypted',
                      ].where((x) => x.isNotEmpty).join(' • '),
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    onTap: () async {
                      Navigator.pop(sheetCtx);
                      await _performLocalRestore(lb);
                    },
                  ),
            ],
          ),
        ),
        );
      },
    );
  }

  Future<void> _restoreBytesWithPrompt(
    Future<Uint8List> Function() loadBytes, {
    bool clearConflict = false,
  }) async {
    if (!mounted || _busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    Uint8List? cachedBytes;
    try {
      final bytes = await loadBytes();
      cachedBytes = bytes;
      String? pwd;
      if (BackupService.isEncryptedBackupBytes(bytes)) {
        pwd = await BackupService.getSavedEncryptionPassword();
        if (pwd == null && mounted) {
          pwd = await _promptPasswordForRestore();
          if (pwd == null) return;
        }
      } else if (_hasPassword && mounted) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Unencrypted Backup'),
            content: const Text(
              'Backup encryption is currently enabled, but the selected backup file is unencrypted. Restore it anyway?',
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Restore')),
            ],
          ),
        );
        if (proceed != true || !mounted) return;
      }
      final msg = await BackupService.restoreFromBytes(bytes, password: pwd);
      if (clearConflict) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(GoogleDriveBackupService.prefConflictWarning, false);
      }
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(msg)));
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainShell()),
          (route) => false,
        );
      }
    } on BackupPasswordException catch (_) {
      if (mounted && cachedBytes != null) {
        final retry = await _promptPasswordForRestore();
        if (retry != null) {
          try {
            final msg = await BackupService.restoreFromBytes(cachedBytes, password: retry);
            if (clearConflict) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool(GoogleDriveBackupService.prefConflictWarning, false);
            }
            if (mounted) {
              messenger.showSnackBar(SnackBar(content: Text(msg)));
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const MainShell()),
                (route) => false,
              );
            }
          } catch (e2) {
            if (mounted) messenger.showSnackBar(SnackBar(content: Text('Restore failed: $e2')));
          }
        }
      }
    } catch (e) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text('Restore failed: $e')));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _loadState();
      }
    }
  }

  Future<void> _pickAndRestoreManualFile() async {
    if (_busy) return;
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (!mounted) return;
    final path = (result == null || result.files.isEmpty) ? null : result.files.first.path;
    if (path == null) return;
    final file = File(path);
    final size = await file.length();
    if (size > BackupService.maxBackupArchiveBytes) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup file exceeds ${BackupService.maxBackupArchiveBytes ~/ (1024 * 1024)} MB limit.')),
        );
      }
      return;
    }
    await _restoreBytesWithPrompt(() => file.readAsBytes());
  }

  Future<void> _performCloudRestore(CloudBackupEntry entry) =>
      _restoreBytesWithPrompt(
        () => GoogleDriveBackupService().downloadBackup(entry.id, interactive: true),
        clearConflict: true,
      );

  Future<void> _performLocalRestore(LocalBackupEntry entry) =>
      _restoreBytesWithPrompt(() => entry.readBytes());

  Widget _tile({
    required bool compact,
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) =>
      ListTile(
        dense: compact,
        visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
        leading: Icon(icon, size: compact ? 20 : 22),
        title: Text(title, style: TextStyle(fontSize: compact ? 13.5 : 14.5)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: compact ? 11.5 : 12.5)),
        trailing: trailing,
        onTap: onTap,
      );

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final compact = s.isCompact;

    final lastLocalStr = _lastLocalAt == null
        ? 'Never'
        : '${_formatBackupTimestamp(_lastLocalAt)}${_lastLocalSize > 0 ? ' (${_formatBytesCompact(_lastLocalSize)})' : ''}';
    final lastCloudStr = _lastCloudAt == null
        ? 'Never'
        : '${_formatBackupTimestamp(_lastCloudAt)}${_lastCloudSize > 0 ? ' (${_formatBytesCompact(_lastCloudSize)})' : ''}${_lastCloudDevice.isNotEmpty ? ' • $_lastCloudDevice' : ''}';

    return Scaffold(
      appBar: AppUI.shouldHideShellChrome(context)
          ? null
          : AppBar(title: const Text('Backup & Restore')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : AdaptivePageFrame(
              maxWidth: 880,
              child: ListView(
              padding: EdgeInsets.only(bottom: 24 + MediaQuery.of(context).padding.bottom),
              children: [
                // Top action & status card
                Padding(
                  padding: EdgeInsets.fromLTRB(s.pagePadding.left, 12, s.pagePadding.right, 6),
                  child: Card(
                    color: cs.surfaceContainerHighest,
                    child: Padding(
                      padding: s.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _isFdroid
                                ? 'Last local: $lastLocalStr'
                                : 'Last local: $lastLocalStr\nLast Drive: $lastCloudStr',
                            style: TextStyle(fontSize: 12.5, color: cs.onSurface),
                          ),
                          SizedBox(height: s.gapSm),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: _busy ? null : () => _backupNow(),
                                  icon: _busy
                                      ? SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: cs.onPrimary),
                                        )
                                      : const Icon(Icons.save_outlined, size: 18),
                                  label: Text(_busy ? 'Working...' : 'Back Up Now', maxLines: 1, overflow: TextOverflow.ellipsis),
                                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                                ),
                              ),
                              SizedBox(width: s.gapSm),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _busy ? null : _restoreFromSheet,
                                  icon: const Icon(Icons.restore, size: 18),
                                  label: const Text('Restore', maxLines: 1, overflow: TextOverflow.ellipsis),
                                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Saves whole-database snapshots for recovery or sequential handoff — not live multi-device sync.',
                            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (_conflictWarning)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: s.pagePadding.left, vertical: 6),
                    child: Card(
                      color: cs.surfaceContainerHighest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: Colors.orange, width: 1.0),
                      ),
                      child: Padding(
                        padding: s.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                                SizedBox(width: s.gapSm),
                                Expanded(
                                  child: Text(
                                    'Newer backup from ${_conflictDevice.isNotEmpty ? _conflictDevice : 'another device'}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Uploaded ${_formatBackupTimestamp(_conflictTime)}. Auto-backup paused Drive uploads to avoid overriding it.',
                              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                            ),
                            SizedBox(height: s.gapSm),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                TextButton(
                                  onPressed: _busy ? null : _restoreFromSheet,
                                  child: const Text('Restore Latest'),
                                ),
                                FilledButton.tonal(
                                  onPressed: _busy ? null : () => _backupNow(forceDriveUpload: true),
                                  child: const Text('Back Up Anyway'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                const Divider(height: 16),
                _tile(
                  compact: compact,
                  icon: Icons.backup_outlined,
                  title: 'Backup Destination',
                  subtitle: _destLabel(_config.destination),
                  onTap: _busy ? null : _pickDestination,
                ),
                if (_config.includesLocal)
                  _tile(
                    compact: compact,
                    icon: Icons.folder_outlined,
                    title: 'Local Backup Folder',
                    subtitle: _customFolderName == null
                        ? 'App internal folder (tap to choose a visible folder)'
                        : 'Visible folder: $_customFolderName',
                    onTap: _busy ? null : _chooseLocalFolder,
                    trailing: _customFolderName == null
                        ? const Icon(Icons.chevron_right)
                        : IconButton(
                            tooltip: 'Reset to internal folder',
                            icon: const Icon(Icons.restart_alt, size: 20),
                            onPressed: _busy ? null : _resetLocalFolder,
                          ),
                  ),
                if (!_isFdroid && _config.includesDrive)
                  _tile(
                    compact: compact,
                    icon: Icons.account_circle_outlined,
                    title: _connectedEmail == null ? 'Connect Google Drive' : 'Google Drive Connected',
                    subtitle: _connectedEmail ??
                        (DesktopGoogleOAuth.isSupportedPlatform
                            ? (_hasDesktopOAuthConfig
                                ? 'Browser sign-in ready (Desktop OAuth PKCE)'
                                : 'Tap to configure Desktop OAuth (or use Google Drive for Desktop via Local Folder)')
                            : (GoogleDriveBackupService.isConfiguredOnPlatform
                                ? 'Uses visible "Rental Manager Backups/" folder'
                                : 'OAuth Web Client ID not configured in this build')),
                    onTap: _busy ? null : (_connectedEmail == null ? _connectGoogleDrive : _disconnectGoogleDrive),
                    trailing: _connectedEmail == null
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (DesktopGoogleOAuth.isSupportedPlatform)
                                IconButton(
                                  tooltip: 'Configure Desktop OAuth',
                                  icon: const Icon(Icons.tune, size: 19),
                                  onPressed: _busy ? null : () async {
                                    await _promptDesktopOAuthConfig();
                                    await _loadState();
                                  },
                                ),
                              const Icon(Icons.chevron_right),
                            ],
                          )
                        : const Icon(Icons.logout, size: 18),
                  ),

                if (_config.destination != BackupDestination.off) ...[
                  const Divider(height: 16),
                  SwitchListTile(
                    dense: compact,
                    secondary: Icon(Icons.schedule_outlined, size: compact ? 20 : 22),
                    title: Text('Auto-Backup', style: TextStyle(fontSize: compact ? 13.5 : 14.5)),
                    subtitle: Text(
                      _config.enabled ? 'Runs automatically on schedule' : 'Off — manual backups only',
                      style: TextStyle(fontSize: compact ? 11.5 : 12.5),
                    ),
                    value: _config.enabled,
                    onChanged: _busy
                        ? null
                        : (v) => _updateConfig(AutoBackupConfig(
                              destination: _config.destination,
                              enabled: v,
                              frequency: _config.frequency,
                              hour: _config.hour,
                              minute: _config.minute,
                              maxBackups: _config.maxBackups,
                            )),
                  ),
                  if (_config.enabled)
                    _tile(
                      compact: compact,
                      icon: Icons.access_time,
                      title: 'Schedule',
                      subtitle: '${_config.frequency == 'weekly' ? 'Weekly' : 'Daily'} at ${_formatScheduleTime(_config.hour, _config.minute)}',
                      onTap: _busy
                          ? null
                          : () async {
                              await AppUI.showSelectionDialog<String>(
                                context,
                                title: 'Auto-Backup Frequency',
                                currentValue: _config.frequency,
                                options: const [
                                  (value: 'daily', title: 'Daily (Recommended)', subtitle: 'Default 12:00 AM midnight', icon: null, iconColor: null),
                                  (value: 'weekly', title: 'Weekly', subtitle: 'Every 7 days', icon: null, iconColor: null),
                                ],
                                onSelected: (f) async {
                                  await _updateConfig(AutoBackupConfig(
                                    destination: _config.destination,
                                    enabled: _config.enabled,
                                    frequency: f,
                                    hour: _config.hour,
                                    minute: _config.minute,
                                    maxBackups: _config.maxBackups,
                                  ));
                                  if (mounted) await _pickScheduleTime();
                                },
                              );
                            },
                    ),
                  _tile(
                    compact: compact,
                    icon: Icons.layers_outlined,
                    title: 'Keep Last N Backups',
                    subtitle: 'Retain newest ${_config.maxBackups} snapshots per destination',
                    onTap: _busy ? null : _pickRetention,
                  ),
                ],

                const Divider(height: 16),
                _tile(
                  compact: compact,
                  icon: _hasPassword ? Icons.lock_outline : Icons.lock_open_outlined,
                  title: 'Backup Password',
                  subtitle: _hasPassword
                      ? 'AES-256-GCM encryption enabled (.zip.enc)'
                      : 'Off — plain .zip backups (tap to protect)',
                  onTap: _busy ? null : _managePassword,
                ),
              ],
            ),
            ),
    );
  }
}
