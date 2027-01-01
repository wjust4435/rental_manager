//---------------------------------------------------------------------
// Rental Manager — Opt-In ERP Dialogs & Sheets (Progressive Complexity)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../main.dart' show AppProvider, AppUI, formatMoney, kTabularStyle, regionMeta;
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
  // 2. Unified Cash / Bank / UPI Account Manager & Editor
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

  /// Opens the unified editor dialog for creating or editing a Cash, Bank,
  /// or UPI / Digital Wallet account with per-account opening balance date
  /// and exclusive PDF visibility toggle. Returns `true` if saved.
  static Future<bool> showAccountEditorDialog(
    BuildContext context, {
    Map<String, dynamic>? existing,
    String countryCode = 'IN',
  }) async {
    final isEdit = existing != null;
    final rMeta = regionMeta(countryCode);
    final supportsUpi = rMeta['supportsUpi'] == true;
    final initialBase = (existing?['baseType'] as String? ?? 'bank').trim().toLowerCase();
    final rawSub = (existing?['accountSubtype'] as String? ?? '').trim().toLowerCase();
    String subtype = (rawSub == 'cash' || rawSub == 'bank' || rawSub == 'upi')
        ? rawSub
        : (initialBase == 'cash' ? 'cash' : 'bank');
    String openDate = (existing?['openingBalanceDate'] as String? ?? '').trim();
    bool showOnPdf = subtype != 'cash' && (((existing?['showOnPdf'] as num?)?.toInt() ?? 0) == 1);

    final initOpen = (existing?['openingBalance'] as num?)?.toDouble() ?? 0.0;
    final nameC = TextEditingController(text: (existing?['name'] as String? ?? '').trim());
    final openC = TextEditingController(text: initOpen == 0.0 ? '' : initOpen.toStringAsFixed(2));
    final notesC = TextEditingController(text: (existing?['notes'] as String? ?? '').trim());
    final bankNameC = TextEditingController(text: (existing?['bankName'] as String? ?? '').trim());
    final bankAcctNameC = TextEditingController(text: (existing?['bankAccountName'] as String? ?? '').trim());
    final bankAcctNoC = TextEditingController(text: (existing?['bankAccountNo'] as String? ?? '').trim());
    final bankCodeC = TextEditingController(text: (existing?['bankCode'] as String? ?? '').trim());
    final bankExtraC = TextEditingController(text: (existing?['bankExtra'] as String? ?? '').trim());
    final upiIdC = TextEditingController(text: (existing?['upiId'] as String? ?? '').trim());
    final upiNameC = TextEditingController(text: (existing?['upiName'] as String? ?? '').trim());
    final paymentLinkC = TextEditingController(text: (existing?['paymentLink'] as String? ?? '').trim());

    bool saved = false;
    await AppUI.showFormDialog(
      context,
      title: isEdit ? 'Edit Account' : 'Add Account',
      saveLabel: isEdit ? 'Save' : 'Add Account',
      onSave: () async {
        final opening = double.tryParse(openC.text.trim()) ?? 0.0;
        final baseType = subtype == 'cash' ? 'cash' : 'bank';
        final effPdf = subtype != 'cash' && showOnPdf;
        if (!isEdit) {
          await DatabaseHelper.insertCashAccount(
            name: nameC.text.trim(),
            baseType: baseType,
            accountSubtype: subtype,
            openingBalance: opening,
            openingBalanceDate: openDate,
            bankName: subtype == 'bank' ? bankNameC.text.trim() : '',
            bankAccountName: subtype == 'bank' ? bankAcctNameC.text.trim() : '',
            bankAccountNo: subtype == 'bank' ? bankAcctNoC.text.trim() : '',
            bankCode: subtype == 'bank' ? bankCodeC.text.trim() : '',
            bankExtra: subtype == 'bank' ? bankExtraC.text.trim() : '',
            upiId: (subtype == 'upi' || subtype == 'bank') ? upiIdC.text.trim() : '',
            upiName: (subtype == 'upi' || subtype == 'bank') ? upiNameC.text.trim() : '',
            paymentLink: (subtype == 'upi' || subtype == 'bank') ? paymentLinkC.text.trim() : '',
            showOnPdf: effPdf,
            notes: notesC.text.trim(),
          );
        } else {
          await DatabaseHelper.updateCashAccount(
            id: existing['id'] as int,
            name: nameC.text.trim(),
            baseType: baseType,
            accountSubtype: subtype,
            openingBalance: opening,
            openingBalanceDate: openDate,
            bankName: subtype == 'bank' ? bankNameC.text.trim() : '',
            bankAccountName: subtype == 'bank' ? bankAcctNameC.text.trim() : '',
            bankAccountNo: subtype == 'bank' ? bankAcctNoC.text.trim() : '',
            bankCode: subtype == 'bank' ? bankCodeC.text.trim() : '',
            bankExtra: subtype == 'bank' ? bankExtraC.text.trim() : '',
            upiId: (subtype == 'upi' || subtype == 'bank') ? upiIdC.text.trim() : '',
            upiName: (subtype == 'upi' || subtype == 'bank') ? upiNameC.text.trim() : '',
            paymentLink: (subtype == 'upi' || subtype == 'bank') ? paymentLinkC.text.trim() : '',
            showOnPdf: effPdf,
            notes: notesC.text.trim(),
          );
        }
        saved = true;
      },
      children: [
        StatefulBuilder(
          builder: (ctx, setSt) {
            final cs = Theme.of(ctx).colorScheme;
            final dateLabel = openDate.isEmpty
                ? 'All history'
                : DatabaseHelper.formatDateString(openDate);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppUI.pillToggle<String>(
                  ctx,
                  selected: subtype,
                  expand: true,
                  enabled: !isEdit,
                  onChanged: (v) => setSt(() {
                    subtype = v;
                    if (subtype == 'cash') showOnPdf = false;
                  }),
                  options: const [
                    (value: 'cash', label: 'Cash', icon: Icons.payments_outlined, activeColor: Colors.green, tooltip: null),
                    (value: 'bank', label: 'Bank', icon: Icons.account_balance_outlined, activeColor: Colors.blueAccent, tooltip: null),
                    (value: 'upi', label: 'Wallet / UPI', icon: Icons.qr_code_2, activeColor: Colors.deepPurpleAccent, tooltip: null),
                  ],
                ),
                const SizedBox(height: 12),
                AppUI.buildTextField(
                  controller: nameC,
                  label: subtype == 'cash'
                      ? 'Account Name (e.g. Main Cash) *'
                      : (subtype == 'upi'
                          ? 'Account Name (e.g. PhonePe QR) *'
                          : 'Account Name (e.g. HDFC Current) *'),
                  icon: subtype == 'cash'
                      ? Icons.payments_outlined
                      : (subtype == 'upi' ? Icons.qr_code_2 : Icons.account_balance_outlined),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Account name is required' : null,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: AppUI.buildTextField(
                        controller: openC,
                        label: 'Opening Balance',
                        type: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        validator: (v) {
                          final t = (v ?? '').trim();
                          if (t.isEmpty) return null;
                          final n = double.tryParse(t);
                          if (n == null || !n.isFinite) return 'Invalid amount';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () async {
                          final now = DateTime.now();
                          final minDt = DateTime(2000);
                          final rawInit = DateTime.tryParse(openDate) ?? now;
                          final initial = rawInit.isBefore(minDt)
                              ? minDt
                              : (rawInit.isAfter(now) ? now : rawInit);
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: initial,
                            firstDate: minDt,
                            lastDate: now,
                          );
                          if (!ctx.mounted) return;
                          if (picked != null) {
                            setSt(() => openDate = DatabaseHelper.isoDate(picked));
                          }
                        },
                        child: InputDecorator(
                          decoration: AppUI.inputDecoration('As-Of Date').copyWith(
                            suffixIcon: openDate.isEmpty
                                ? const Icon(Icons.calendar_month_outlined, size: 18)
                                : IconButton(
                                    icon: const Icon(Icons.clear, size: 16),
                                    tooltip: 'Clear opening date',
                                    onPressed: () => setSt(() => openDate = ''),
                                  ),
                          ),
                          child: Text(
                            dateLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: openDate.isEmpty ? cs.onSurfaceVariant : cs.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (subtype == 'bank') ...[
                  AppUI.buildTextField(controller: bankNameC, label: 'Bank Name', icon: Icons.account_balance_outlined),
                  AppUI.buildTextField(controller: bankAcctNameC, label: 'Account Holder Name', icon: Icons.person_outline),
                  AppUI.buildTextField(controller: bankAcctNoC, label: rMeta['bankAccountLabel'] as String, icon: Icons.numbers),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppUI.buildTextField(controller: bankCodeC, label: rMeta['bankCodeLabel'] as String, icon: Icons.pin_outlined),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppUI.buildTextField(controller: bankExtraC, label: rMeta['bankExtraLabel'] as String, icon: Icons.info_outline),
                      ),
                    ],
                  ),
                  if (supportsUpi) ...[
                    AppUI.buildTextField(
                      controller: upiIdC,
                      label: 'Linked UPI ID (Optional — settles to this bank)',
                      icon: Icons.qr_code_2,
                    ),
                    AppUI.buildTextField(
                      controller: upiNameC,
                      label: 'UPI Display Name (Optional)',
                      icon: Icons.person_outline,
                    ),
                  ],
                  AppUI.buildTextField(
                    controller: paymentLinkC,
                    label: 'Payment Link / QR URL (Optional)',
                    icon: Icons.link_outlined,
                    type: TextInputType.url,
                  ),
                ],
                if (subtype == 'upi') ...[
                  if (supportsUpi)
                    AppUI.buildTextField(controller: upiIdC, label: 'UPI ID (e.g. 9999999999@ybl)', icon: Icons.qr_code_2),
                  AppUI.buildTextField(
                    controller: upiNameC,
                    label: supportsUpi ? 'UPI Account Name' : 'Wallet / Merchant Name',
                    icon: Icons.person_outline,
                  ),
                  AppUI.buildTextField(
                    controller: paymentLinkC,
                    label: 'Payment Link / QR URL (Optional)',
                    icon: Icons.link_outlined,
                    type: TextInputType.url,
                  ),
                ],
                if (subtype != 'cash') ...[
                  const SizedBox(height: 2),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: Text(
                      subtype == 'upi' ? 'Show QR on PDFs' : 'Show Bank Details on PDFs',
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      subtype == 'upi'
                          ? 'Only 1 UPI / QR prints on invoices at a time.'
                          : 'Only 1 Bank account prints on invoices at a time.',
                      style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                    ),
                    value: showOnPdf,
                    onChanged: (v) => setSt(() => showOnPdf = v),
                  ),
                ],
                AppUI.buildTextField(controller: notesC, label: 'Notes (optional)'),
              ],
            );
          },
        ),
      ],
    );
    AppUI.disposeAfterDialog([
      nameC,
      openC,
      notesC,
      bankNameC,
      bankAcctNameC,
      bankAcctNoC,
      bankCodeC,
      bankExtraC,
      upiIdC,
      upiNameC,
      paymentLinkC,
    ]);
    return saved;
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
    if (!mounted) return;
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
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return null;
                  final n = double.tryParse(t);
                  if (n == null) return 'Enter a valid number';
                  if (n < 0) return 'Cannot be negative';
                  return null;
                },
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
                                if (ok != true || !mounted) return;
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
  double _upiTotal = 0.0;
  double _grandTotal = 0.0;
  String _countryCode = 'IN';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    final bal = await DatabaseHelper.getCashBankBalances();
    final biz = await DatabaseHelper.getBusinessInfo();
    if (!mounted) return;
    setState(() {
      _accounts = List<Map<String, dynamic>>.from(bal['accounts'] as List? ?? const []);
      _cashTotal = (bal['cash'] as num?)?.toDouble() ?? 0.0;
      _bankTotal = (bal['bank'] as num?)?.toDouble() ?? 0.0;
      _upiTotal = (bal['upi'] as num?)?.toDouble() ?? 0.0;
      _grandTotal = (bal['total'] as num?)?.toDouble() ?? (_cashTotal + _bankTotal + _upiTotal);
      _countryCode = (biz['countryCode'] as String? ?? 'IN').trim();
      _loading = false;
    });
  }

  Future<void> _showAccountDialog({Map<String, dynamic>? existing}) async {
    final saved = await ErpAdvancedSheets.showAccountEditorDialog(
      context,
      existing: existing,
      countryCode: _countryCode,
    );
    if (saved && mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = AppProvider.of(context);
    final hasUpi = _accounts.any((a) => (a['accountSubtype'] as String? ?? '') == 'upi');
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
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
                      Text('Accounts & Payments', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: cs.onSurface)),
                      Text('Max 1 Bank & 1 UPI QR show on PDFs at a time.', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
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
                  AppUI.finRow('Bank', formatMoney(_bankTotal)),
                  if (hasUpi) AppUI.finRow('UPI / Wallet', formatMoney(_upiTotal)),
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
                    'No accounts yet. Add Cash, Bank Account, or UPI / Wallet.',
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
                    final id = a['id'] as int;
                    final bal = (a['balance'] as num?)?.toDouble() ?? 0.0;
                    final subtype = (a['accountSubtype'] as String? ?? a['baseType'] as String? ?? 'bank').toLowerCase();
                    final openDate = (a['openingBalanceDate'] as String? ?? '').trim();
                    final showOnPdf = ((a['showOnPdf'] as num?)?.toInt() ?? 0) == 1;
                    final subLabel = subtype == 'cash' ? 'CASH' : (subtype == 'upi' ? 'UPI' : 'BANK');
                    final metaParts = <String>[
                      if (openDate.isNotEmpty) 'As of ${DatabaseHelper.formatDateString(openDate)}' else 'All history',
                      if ((a['notes'] as String? ?? '').trim().isNotEmpty) (a['notes'] as String).trim(),
                    ];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    Text(a['name'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                                    AppUI.tag(subLabel, cs.onSurfaceVariant, fontSize: 9.5, radius: 5),
                                    if (subtype != 'cash' && showOnPdf)
                                      AppUI.tag('PDF', cs.primary, fontSize: 9.5, radius: 5),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(formatMoney(bal), style: kTabularStyle.copyWith(fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  metaParts.join(' • '),
                                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (subtype != 'cash')
                                Tooltip(
                                  message: showOnPdf ? 'Shown on PDFs' : 'Show on PDFs',
                                  child: IconButton(
                                    icon: Icon(
                                      showOnPdf ? Icons.picture_as_pdf : Icons.picture_as_pdf_outlined,
                                      size: 18,
                                      color: showOnPdf ? cs.primary : cs.onSurfaceVariant,
                                    ),
                                    onPressed: () async {
                                      await DatabaseHelper.setAccountShowOnPdf(id, !showOnPdf);
                                      await _load();
                                    },
                                  ),
                                ),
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
                                  if (ok != true || !mounted) return;
                                  await DatabaseHelper.deleteCashAccount(id);
                                  await _load();
                                },
                              ),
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
