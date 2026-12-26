//---------------------------------------------------------------------
// Rental Manager — Universal Scoped Export Bottom Sheet (XLSX + PDF)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:flutter/material.dart';

import '../main.dart' show AppProvider, DatabaseHelper;
import '../services/export_service.dart';

/// Scoped, zero-clutter export bottom sheet:
/// - **1 report** (`allowedReports.length == 1`): clean title header, no dropdown.
/// - **2–5 reports**: crisp selectable chips for only that screen's reports.
/// - **All reports** (Drawer → Export Center): category pills (`A/R`, `A/P`,
///   `Parties`, `Cash`, `Tax`, `Assets`) + selectable report chips.
/// - **Period**: horizontal `ChoiceChip`s with per-report smart defaults
///   (`All Time` for live snapshots, `This Quarter` for Tax, `This Month` for
///   period ledgers).
class ExportSheet extends StatefulWidget {
  final ExportReportType? initialReport;
  final List<ExportReportType>? allowedReports;
  final String? sheetTitle;
  final String? initialPeriod;
  final DateTime? initialCustomStart;
  final DateTime? initialCustomEnd;
  final int? partyId;
  final String? partyType;
  final String? partyName;

  const ExportSheet({
    super.key,
    this.initialReport,
    this.allowedReports,
    this.sheetTitle,
    this.initialPeriod,
    this.initialCustomStart,
    this.initialCustomEnd,
    this.partyId,
    this.partyType,
    this.partyName,
  });

  static Future<void> show(
    BuildContext context, {
    ExportReportType? initialReport,
    List<ExportReportType>? allowedReports,
    String? sheetTitle,
    String? initialPeriod,
    DateTime? initialCustomStart,
    DateTime? initialCustomEnd,
    int? partyId,
    String? partyType,
    String? partyName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ExportSheet(
        initialReport: initialReport,
        allowedReports: allowedReports,
        sheetTitle: sheetTitle,
        initialPeriod: initialPeriod,
        initialCustomStart: initialCustomStart,
        initialCustomEnd: initialCustomEnd,
        partyId: partyId,
        partyType: partyType,
        partyName: partyName,
      ),
    );
  }

  @override
  State<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends State<ExportSheet> {
  static const List<String> _periods = [
    'All Time',
    'This Month',
    'Last Month',
    'This Quarter',
    'This Year',
    'This Financial Year',
    'Custom Range',
  ];

  static const List<String> _categoryOrder = [
    'A/R',
    'A/P',
    'Parties',
    'Cash',
    'Tax',
    'Assets',
  ];

  late final List<ExportReportType> _availableReports;
  late ExportReportType _reportType;
  late String _selectedCategory;
  late ExportFormat _format;
  late String _period;
  bool _periodManuallyChanged = false;
  DateTime? _customStart;
  DateTime? _customEnd;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _availableReports = (widget.allowedReports != null && widget.allowedReports!.isNotEmpty)
        ? widget.allowedReports!
        : ExportReportType.values;
    _reportType = (widget.initialReport != null && _availableReports.contains(widget.initialReport))
        ? widget.initialReport!
        : _availableReports.first;
    _selectedCategory = _reportType.category;
    _format = ExportFormat.xlsx;

    if (widget.initialPeriod != null && _periods.contains(widget.initialPeriod)) {
      _period = widget.initialPeriod!;
      _periodManuallyChanged = true;
    } else {
      _period = _reportType.defaultPeriod;
    }
    _customStart = widget.initialCustomStart;
    _customEnd = widget.initialCustomEnd;
  }

  bool get _isSingleReport => _availableReports.length == 1;
  bool get _showCategoryTabs => _availableReports.length > 5;

  void _selectReport(ExportReportType rt) {
    setState(() {
      _reportType = rt;
      _selectedCategory = rt.category;
      if (!_periodManuallyChanged) {
        _period = rt.defaultPeriod;
      }
    });
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final initial = (_customStart != null && _customEnd != null)
        ? DateTimeRange(start: _customStart!, end: _customEnd!)
        : DateTimeRange(start: DateTime(now.year, now.month, 1), end: now);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 2),
      initialDateRange: initial,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _period = 'Custom Range';
      _periodManuallyChanged = true;
      _customStart = picked.start;
      _customEnd = picked.end;
    });
  }

  String _periodChipLabel(String p) {
    switch (p) {
      case 'This Financial Year':
        return 'This FY';
      case 'Custom Range':
        return 'Custom';
      default:
        return p;
    }
  }

  Future<void> _runExport({required bool share}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      final res = await ExportService.generateReport(
        reportType: _reportType,
        format: _format,
        period: _period,
        customStart: _customStart,
        customEnd: _customEnd,
        partyId: widget.partyId,
        partyType: widget.partyType,
        partyName: widget.partyName,
      );
      if (share) {
        await ExportService.shareExport(res);
        if (mounted) nav.pop();
      } else {
        final msg = await ExportService.saveExport(res);
        if (mounted) nav.pop();
        messenger.showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text('Export failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final headerTitle = widget.sheetTitle ??
        (_isSingleReport
            ? (widget.partyName?.isNotEmpty == true
                ? 'Export ${widget.partyName} Statement'
                : 'Export ${_reportType.label}')
            : 'Excel & PDF Reports');

    final visibleReports = _showCategoryTabs
        ? _availableReports.where((r) => r.category == _selectedCategory).toList()
        : _availableReports;

    return Padding(
      padding: EdgeInsets.fromLTRB(s.pagePadding.left, 0, s.pagePadding.right, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.file_download_outlined, color: cs.primary),
                SizedBox(width: s.gapSm),
                Expanded(
                  child: Text(
                    headerTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            // Category pills (only in full Drawer Export Center)
            if (_showCategoryTabs) ...[
              SizedBox(height: s.gapSm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final cat in _categoryOrder)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: _selectedCategory == cat,
                          onSelected: _busy
                              ? null
                              : (_) {
                                  final matches = _availableReports.where((r) => r.category == cat).toList();
                                  if (matches.isEmpty) return;
                                  setState(() {
                                    _selectedCategory = cat;
                                    if (!matches.contains(_reportType)) {
                                      _reportType = matches.first;
                                      if (!_periodManuallyChanged) {
                                        _period = _reportType.defaultPeriod;
                                      }
                                    }
                                  });
                                },
                        ),
                      ),
                  ],
                ),
              ),
            ],

            // Always show the Report section & selected chip so users know
            // exactly which report they are downloading.
            SizedBox(height: s.gapSm),
            Text(
              'Report',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final rt in visibleReports)
                  ChoiceChip(
                    label: Text(rt.label),
                    selected: _reportType == rt,
                    onSelected: (_busy || _isSingleReport) ? null : (_) => _selectReport(rt),
                  ),
              ],
            ),

            // Period selector (smart snapshot indicator vs period chips)
            SizedBox(height: s.gapMd),
            Row(
              children: [
                Text(
                  'Period',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                if (_reportType.isSnapshot && _period == 'All Time') ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Snapshot as of today',
                      style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final p in _periods)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(_periodChipLabel(p)),
                        selected: _period == p,
                        onSelected: _busy
                            ? null
                            : (_) {
                                if (p == 'Custom Range') {
                                  _pickCustomRange();
                                } else {
                                  setState(() {
                                    _period = p;
                                    _periodManuallyChanged = true;
                                  });
                                }
                              },
                      ),
                    ),
                ],
              ),
            ),

            if (_period == 'Custom Range' && _customStart != null && _customEnd != null) ...[
              const SizedBox(height: 6),
              InkWell(
                onTap: _busy ? null : _pickCustomRange,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Row(
                    children: [
                      Icon(Icons.date_range, size: 16, color: cs.primary),
                      SizedBox(width: s.gapSm),
                      Expanded(
                        child: Text(
                          '${DatabaseHelper.formatDateFromDt(_customStart!)} – ${DatabaseHelper.formatDateFromDt(_customEnd!)}',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text('Change', style: TextStyle(fontSize: 12, color: cs.primary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],

            SizedBox(height: s.gapMd),
            Text(
              'Format',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 6),
            SegmentedButton<ExportFormat>(
              segments: const [
                ButtonSegment(
                  value: ExportFormat.xlsx,
                  icon: Icon(Icons.table_chart_outlined),
                  label: Text('Excel (.xlsx)'),
                ),
                ButtonSegment(
                  value: ExportFormat.pdf,
                  icon: Icon(Icons.picture_as_pdf_outlined),
                  label: Text('PDF (.pdf)'),
                ),
              ],
              selected: {_format},
              onSelectionChanged: _busy ? null : (val) => setState(() => _format = val.first),
            ),

            SizedBox(height: s.gapMd),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _runExport(share: false),
                    icon: const Icon(Icons.save_alt_outlined),
                    label: const Text('Save'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  ),
                ),
                SizedBox(width: s.gapSm),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy ? null : () => _runExport(share: true),
                    icon: _busy
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: cs.onPrimary),
                          )
                        : const Icon(Icons.share_outlined),
                    label: Text(_busy ? 'Exporting...' : 'Share'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
