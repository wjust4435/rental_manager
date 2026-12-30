//---------------------------------------------------------------------
// Rental Manager — Opt-In ERP Dialogs & Sheets (Progressive Complexity)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../main.dart' show AppProvider, AppUI, formatMoney, kTabularStyle;
import '../services/erp_ledger_service.dart';
import 'adaptive_layout.dart';

/// Self-contained opt-in ERP sheets & report tabs (hidden unless enabled in Settings):
///  - Serialized Asset Units (`asset_units`)
///  - Multi-Account Cash/Bank Register (`cash_accounts`)
///  - Double-Entry Financial Report Tabs (`ErpTrialBalanceTab`, `ErpBalanceSheetTab`)
class ErpAdvancedSheets {
  // -----------------------------------------------------------------
  // 1. Optional Serialized Asset Units Manager
  // -----------------------------------------------------------------
  static Future<void> showSerializedUnitsSheet(
    BuildContext context,
    Map<String, dynamic> item,
  ) async {
    final itemId = item['id'] as int;
    final itemName = (item['name'] as String? ?? 'Item').trim();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => _SerializedUnitsSheet(itemId: itemId, itemName: itemName),
    );
  }

  // -----------------------------------------------------------------
  // 2. Opt-In Multi-Account Cash/Bank Register
  // -----------------------------------------------------------------
  static Future<void> showCashAccountsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => const _CashAccountsSheet(),
    );
  }

}

class _SerializedUnitsSheet extends StatefulWidget {
  final int itemId;
  final String itemName;
  const _SerializedUnitsSheet({required this.itemId, required this.itemName});

  @override
  State<_SerializedUnitsSheet> createState() => _SerializedUnitsSheetState();
}

class _SerializedUnitsSheetState extends State<_SerializedUnitsSheet> {
  List<Map<String, dynamic>> _units = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final rows = await DatabaseHelper.getAssetUnits(widget.itemId);
    if (!mounted) return;
    setState(() {
      _units = rows;
      _loading = false;
    });
  }

  Future<void> _addUnit() async {
    final serialC = TextEditingController();
    final costC = TextEditingController();
    final notesC = TextEditingController();
    String status = 'available';
    await AppUI.showFormDialog(
      context,
      title: 'Add Serialized Unit',
      saveLabel: 'Add Unit',
      onSave: () async {
        await DatabaseHelper.addAssetUnit(
          itemId: widget.itemId,
          serialNo: serialC.text.trim(),
          status: status,
          purchaseCost: double.tryParse(costC.text.trim()) ?? 0.0,
          notes: notesC.text.trim(),
        );
        await _load();
      },
      children: [
        StatefulBuilder(
          builder: (ctx, setSt) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppUI.buildTextField(
                controller: serialC,
                label: 'Serial # / Asset Tag *',
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: AppUI.inputDecoration('Status'),
                items: const [
                  DropdownMenuItem(value: 'available', child: Text('Available')),
                  DropdownMenuItem(value: 'rented', child: Text('Rented')),
                  DropdownMenuItem(value: 'repair', child: Text('Under Repair')),
                  DropdownMenuItem(value: 'lost', child: Text('Lost')),
                  DropdownMenuItem(value: 'sold', child: Text('Sold')),
                ],
                onChanged: (v) => setSt(() => status = v ?? 'available'),
              ),
              const SizedBox(height: 10),
              AppUI.buildTextField(
                controller: costC,
                label: 'Unit Cost (optional)',
                type: const TextInputType.numberWithOptions(decimal: true),
              ),
              AppUI.buildTextField(controller: notesC, label: 'Notes (optional)'),
            ],
          ),
        ),
      ],
    );
    AppUI.disposeAfterDialog([serialC, costC, notesC]);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = AppProvider.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: Padding(
        padding: EdgeInsets.all(s.pagePadding.left),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Serialized Units', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cs.onSurface)),
                      Text(widget.itemName, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add'),
                  onPressed: _addUnit,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_loading)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
            else if (_units.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No individual serial numbers tracked yet.',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _units.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: cs.outlineVariant),
                  itemBuilder: (_, i) {
                    final u = _units[i];
                    final id = u['id'] as int;
                    final st = (u['status'] as String? ?? 'available').toLowerCase();
                    final Color badgeCol = switch (st) {
                      'available' => Colors.green,
                      'rented' => cs.primary,
                      'repair' => Colors.blueGrey,
                      'lost' => Colors.redAccent,
                      _ => cs.onSurfaceVariant,
                    };
                    final cost = (u['purchaseCost'] as num?)?.toDouble() ?? 0.0;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(u['serialNo'] as String? ?? '', style: kTabularStyle.copyWith(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        [if (cost > 0) formatMoney(cost), if ((u['notes'] as String? ?? '').isNotEmpty) u['notes']].join(' • '),
                        style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppUI.tag(st.toUpperCase(), badgeCol, bordered: false, fontSize: 10, radius: 5),
                          PopupMenuButton<String>(
                            tooltip: 'Unit options',
                            icon: const Icon(Icons.more_vert, size: 18),
                            onSelected: (val) async {
                              if (val == 'delete') {
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (dCtx) => AlertDialog(
                                    title: const Text('Delete Unit?'),
                                    content: Text('Remove serial "${u['serialNo'] ?? ''}"?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Cancel')),
                                      FilledButton(onPressed: () => Navigator.pop(dCtx, true), child: const Text('Delete')),
                                    ],
                                  ),
                                );
                                if (ok != true) return;
                                await DatabaseHelper.deleteAssetUnit(id);
                              } else {
                                await DatabaseHelper.updateAssetUnitStatus(id, val);
                              }
                              await _load();
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'available', child: Text('Mark Available')),
                              PopupMenuItem(value: 'rented', child: Text('Mark Rented')),
                              PopupMenuItem(value: 'repair', child: Text('Mark Under Repair')),
                              PopupMenuItem(value: 'lost', child: Text('Mark Lost')),
                              PopupMenuItem(value: 'delete', child: Text('Delete Unit')),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CashAccountsSheet extends StatefulWidget {
  const _CashAccountsSheet();
  @override
  State<_CashAccountsSheet> createState() => _CashAccountsSheetState();
}

class _CashAccountsSheetState extends State<_CashAccountsSheet> {
  List<Map<String, dynamic>> _accounts = [];
  double _cashTotal = 0.0;
  double _bankTotal = 0.0;
  double _grandTotal = 0.0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final bal = await DatabaseHelper.getCashBankBalances();
    if (!mounted) return;
    setState(() {
      _accounts = List<Map<String, dynamic>>.from(bal['accounts'] as List? ?? const []);
      _cashTotal = (bal['cash'] as num?)?.toDouble() ?? 0.0;
      _bankTotal = (bal['bank'] as num?)?.toDouble() ?? 0.0;
      _grandTotal = (bal['total'] as num?)?.toDouble() ?? (_cashTotal + _bankTotal);
      _loading = false;
    });
  }

  Future<void> _showAccountDialog({Map<String, dynamic>? existing}) async {
    final nameC = TextEditingController(text: existing?['name'] as String? ?? '');
    final openC = TextEditingController(text: ((existing?['openingBalance'] as num?)?.toDouble() ?? 0.0).toString());
    final notesC = TextEditingController(text: existing?['notes'] as String? ?? '');
    String baseType = (existing?['baseType'] as String? ?? 'bank') == 'cash' ? 'cash' : 'bank';
    await AppUI.showFormDialog(
      context,
      title: existing == null ? 'Add Cash / Bank Account' : 'Edit Account',
      saveLabel: 'Save',
      onSave: () async {
        final opening = double.tryParse(openC.text.trim()) ?? 0.0;
        if (existing == null) {
          await DatabaseHelper.insertCashAccount(
            name: nameC.text.trim(),
            baseType: baseType,
            openingBalance: opening,
            notes: notesC.text.trim(),
          );
        } else {
          await DatabaseHelper.updateCashAccount(
            id: existing['id'] as int,
            name: nameC.text.trim(),
            baseType: baseType,
            openingBalance: opening,
            notes: notesC.text.trim(),
          );
        }
        await _load();
      },
      children: [
        StatefulBuilder(
          builder: (ctx, setSt) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppUI.buildTextField(
                controller: nameC,
                label: 'Account Name *',
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              DropdownButtonFormField<String>(
                initialValue: baseType,
                decoration: AppUI.inputDecoration('Account Type'),
                items: const [
                  DropdownMenuItem(value: 'bank', child: Text('Bank / Digital / UPI')),
                  DropdownMenuItem(value: 'cash', child: Text('Cash / Petty Cash')),
                ],
                onChanged: (v) => setSt(() => baseType = v ?? 'bank'),
              ),
              const SizedBox(height: 10),
              AppUI.buildTextField(
                controller: openC,
                label: 'Opening Balance',
                type: const TextInputType.numberWithOptions(decimal: true, signed: true),
              ),
              AppUI.buildTextField(controller: notesC, label: 'Notes (optional)'),
            ],
          ),
        ),
      ],
    );
    AppUI.disposeAfterDialog([nameC, openC, notesC]);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = AppProvider.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: Padding(
        padding: EdgeInsets.all(s.pagePadding.left),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cash & Bank Accounts', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cs.onSurface)),
                      Text('Default Cash & Bank stay active automatically.', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                    ],
                  ),
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add'),
                  onPressed: () => _showAccountDialog(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (!_loading) ...[
              AppUI.finSummaryBox(
                context,
                children: [
                  AppUI.finRow('Cash', formatMoney(_cashTotal)),
                  AppUI.finRow('Bank / Digital', formatMoney(_bankTotal)),
                  AppUI.finRow('Total', formatMoney(_grandTotal), bold: true),
                ],
              ),
              const SizedBox(height: 10),
            ],
            if (_loading)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
            else if (_accounts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No extra sub-accounts yet. Add HDFC, UPI Wallet, or Petty Cash.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _accounts.length,
                  separatorBuilder: (_, __) => Divider(height: 1, color: cs.outlineVariant),
                  itemBuilder: (_, i) {
                    final a = _accounts[i];
                    final bal = (a['balance'] as num?)?.toDouble() ?? 0.0;
                    final type = (a['baseType'] as String? ?? 'bank').toUpperCase();
                    final acctNotes = (a['notes'] as String? ?? '').trim();
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(a['name'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        acctNotes.isNotEmpty ? '$type • $acctNotes' : type,
                        style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(formatMoney(bal), style: kTabularStyle.copyWith(fontWeight: FontWeight.w700)),
                          IconButton(
                            tooltip: 'Edit account',
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            onPressed: () => _showAccountDialog(existing: a),
                          ),
                          IconButton(
                            tooltip: 'Delete account',
                            icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (dCtx) => AlertDialog(
                                  title: const Text('Delete Account?'),
                                  content: Text('Remove "${a['name'] ?? ''}"? Historical transactions remain in Cash/Bank totals.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Cancel')),
                                    FilledButton(onPressed: () => Navigator.pop(dCtx, true), child: const Text('Delete')),
                                  ],
                                ),
                              );
                              if (ok != true) return;
                              await DatabaseHelper.deleteCashAccount(a['id'] as int);
                              await _load();
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Reusable Trial Balance tab embedded directly inside `FinancialReportsScreen`.
/// Point-in-time cumulative snapshot derived from authoritative sub-ledgers.
class ErpTrialBalanceTab extends StatelessWidget {
  final TrialBalanceReport? report;
  final VoidCallback onRefresh;

  const ErpTrialBalanceTab({
    super.key,
    required this.report,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final tb = report;
    if (tb == null || tb.rows.isEmpty) {
      return Center(
        child: Text(
          'No ledger postings yet.',
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      );
    }

    final isWide = AdaptiveLayout.of(context).isWide;
    final statusColor = tb.isBalanced ? Colors.green : Colors.redAccent;

    return ListView(
      padding: s.pagePadding,
      children: [
        Card(
          margin: EdgeInsets.only(bottom: s.gapSm),
          child: Padding(
            padding: s.cardPadding,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    AppUI.tag(
                      tb.isBalanced ? 'Balanced (DR = CR)' : 'Variance Detected',
                      statusColor,
                    ),
                    AppUI.tag('As of ${DatabaseHelper.formatDateFromDt(tb.generatedAt)} (Cumulative)', cs.onSurfaceVariant),
                  ],
                ),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      'DR ${formatMoney(tb.totalDebits)}  •  CR ${formatMoney(tb.totalCredits)}',
                      style: kTabularStyle.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, size: 18),
                      tooltip: 'Refresh Trial Balance',
                      visualDensity: VisualDensity.compact,
                      onPressed: onRefresh,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
                padding: EdgeInsets.symmetric(
                  horizontal: s.isCompact ? 10 : 14,
                  vertical: 9,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: isWide ? 4 : 3,
                      child: Text(
                        'ACCOUNT',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (isWide)
                      Expanded(
                        flex: 2,
                        child: Text(
                          'CLASS',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'DEBIT (DR)',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        'CREDIT (CR)',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              for (int i = 0; i < tb.rows.length; i++) ...[
                if (i > 0) Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.5)),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: s.isCompact ? 10 : 14,
                    vertical: s.isCompact ? 8 : 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: isWide ? 4 : 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${tb.rows[i].code}  ${tb.rows[i].name}',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                            if (!isWide)
                              Text(
                                tb.rows[i].type.toUpperCase(),
                                style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant),
                              ),
                          ],
                        ),
                      ),
                      if (isWide)
                        Expanded(
                          flex: 2,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: AppUI.tag(
                              tb.rows[i].type.toUpperCase(),
                              cs.onSurfaceVariant,
                              fontSize: 9,
                              radius: 4,
                            ),
                          ),
                        ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          tb.rows[i].debit > 0.005 ? formatMoney(tb.rows[i].debit) : '—',
                          textAlign: TextAlign.right,
                          style: kTabularStyle.copyWith(
                            fontSize: 12.5,
                            fontWeight: tb.rows[i].debit > 0.005 ? FontWeight.w600 : FontWeight.w400,
                            color: tb.rows[i].debit > 0.005 ? cs.onSurface : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          tb.rows[i].credit > 0.005 ? formatMoney(tb.rows[i].credit) : '—',
                          textAlign: TextAlign.right,
                          style: kTabularStyle.copyWith(
                            fontSize: 12.5,
                            fontWeight: tb.rows[i].credit > 0.005 ? FontWeight.w600 : FontWeight.w400,
                            color: tb.rows[i].credit > 0.005 ? cs.onSurface : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Divider(height: 1, thickness: 1.2, color: cs.outlineVariant),
              Container(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                padding: EdgeInsets.symmetric(
                  horizontal: s.isCompact ? 10 : 14,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: isWide ? 6 : 3,
                      child: const Text(
                        'TOTAL',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        formatMoney(tb.totalDebits),
                        textAlign: TextAlign.right,
                        style: kTabularStyle.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        formatMoney(tb.totalCredits),
                        textAlign: TextAlign.right,
                        style: kTabularStyle.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Reusable Balance Sheet tab embedded directly inside `FinancialReportsScreen`.
/// Point-in-time accounting equation snapshot: Assets = Liabilities + Equity.
class ErpBalanceSheetTab extends StatelessWidget {
  final BalanceSheetReport? report;
  final VoidCallback onRefresh;

  const ErpBalanceSheetTab({
    super.key,
    required this.report,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppProvider.of(context);
    final cs = Theme.of(context).colorScheme;
    final bs = report;
    if (bs == null) {
      return Center(
        child: Text(
          'No balance sheet data yet.',
          style: TextStyle(color: cs.onSurfaceVariant),
        ),
      );
    }

    final isWide = AdaptiveLayout.of(context).isWide;
    final statusColor = bs.isBalanced ? Colors.green : Colors.redAccent;
    final leTotal = bs.totalLiabilities + bs.totalEquity;

    Widget sectionCard(
      String title,
      List<TrialBalanceRow> rows,
      double total, {
      bool isAsset = false,
    }) {
      return Card(
        margin: EdgeInsets.only(bottom: s.gapSm),
        child: Padding(
          padding: s.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: cs.primary,
                    ),
                  ),
                  Text(
                    formatMoney(total),
                    style: kTabularStyle.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const Divider(height: 16),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text('No balances recorded', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                )
              else
                for (final r in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Text(
                          r.code,
                          style: kTabularStyle.copyWith(fontSize: 11, color: cs.onSurfaceVariant),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            r.name,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatMoney(isAsset ? r.debit : r.credit),
                          style: kTabularStyle.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total $title', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  Text(formatMoney(total), style: kTabularStyle.copyWith(fontWeight: FontWeight.w800, fontSize: 13.5)),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final assetsCard = sectionCard('Assets', bs.assets, bs.totalAssets, isAsset: true);
    final liabEquityCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sectionCard('Liabilities', bs.liabilities, bs.totalLiabilities),
        sectionCard('Equity', bs.equity, bs.totalEquity),
        Card(
          margin: EdgeInsets.only(bottom: s.gapSm),
          child: Padding(
            padding: s.cardPadding,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Total Liabilities + Equity',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
                Text(
                  formatMoney(leTotal),
                  style: kTabularStyle.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return ListView(
      padding: s.pagePadding,
      children: [
        Card(
          margin: EdgeInsets.only(bottom: s.gapSm),
          child: Padding(
            padding: s.cardPadding,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    AppUI.tag(
                      bs.isBalanced
                          ? 'Balanced: A = L + E'
                          : 'Variance: A ${formatMoney(bs.totalAssets)} vs L+E ${formatMoney(leTotal)}',
                      statusColor,
                    ),
                    AppUI.tag('As of ${DatabaseHelper.formatDateFromDt(bs.generatedAt)} (Cumulative)', cs.onSurfaceVariant),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 18),
                  tooltip: 'Refresh Balance Sheet',
                  visualDensity: VisualDensity.compact,
                  onPressed: onRefresh,
                ),
              ],
            ),
          ),
        ),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: assetsCard),
              SizedBox(width: s.gapMd),
              Expanded(child: liabEquityCol),
            ],
          )
        else ...[
          assetsCard,
          liabEquityCol,
        ],
      ],
    );
  }
}
