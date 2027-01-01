//---------------------------------------------------------------------
// Rental Manager — Silent Audit Trail & Double-Entry General Ledger
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../database/app_database.dart';
import '../database/database_helper.dart';
import '../database/db_utils.dart' show dbIsNonCashNoteMethod, dbRoundMoney;
import '../main.dart' show groupRentalsByInvoice;

class TrialBalanceRow {
  final String code;
  final String name;
  final String type; // asset | liability | equity | income | expense
  final double debit;
  final double credit;

  const TrialBalanceRow({
    required this.code,
    required this.name,
    required this.type,
    required this.debit,
    required this.credit,
  });
}

class TrialBalanceReport {
  final List<TrialBalanceRow> rows;
  final double totalDebits;
  final double totalCredits;
  final DateTime generatedAt;

  const TrialBalanceReport({
    required this.rows,
    required this.totalDebits,
    required this.totalCredits,
    required this.generatedAt,
  });

  bool get isBalanced =>
      (totalDebits - totalCredits).abs() <= 0.01 &&
      !rows.any((r) => r.code == '9999' && (r.debit.abs() > 0.01 || r.credit.abs() > 0.01));

  double get unreconciledVariance {
    for (final r in rows) {
      if (r.code == '9999') return r.debit - r.credit;
    }
    return 0.0;
  }
}

class BalanceSheetReport {
  final List<TrialBalanceRow> assets;
  final List<TrialBalanceRow> liabilities;
  final List<TrialBalanceRow> equity;
  final double totalAssets;
  final double totalLiabilities;
  final double totalEquity;
  final DateTime generatedAt;

  const BalanceSheetReport({
    required this.assets,
    required this.liabilities,
    required this.equity,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.totalEquity,
    required this.generatedAt,
  });

  bool get isBalanced =>
      (totalAssets - (totalLiabilities + totalEquity)).abs() <= 0.01 &&
      !equity.any((r) => r.code == '9999' && (r.debit.abs() > 0.01 || r.credit.abs() > 0.01));
}

/// Manages append-only `audit_logs` and an idempotent, CPA-balanced double-entry
/// General Ledger (`chart_of_accounts`, `journal_entries`, `journal_lines`).
///
/// The GL stays hidden in the UI until `enableAdvancedGL` is enabled in Settings,
/// and `rebuildGeneralLedger()` derives balanced postings directly from authoritative
/// source vouchers so edits/deletions can never cause shadow-table drift.
class ErpLedgerService {
  static double _r2(double v) => dbRoundMoney(v);

  static const List<({String code, String name, String type})> defaultAccounts = [
    (code: '1010', name: 'Cash on Hand', type: 'asset'),
    (code: '1020', name: 'Bank & Digital Accounts', type: 'asset'),
    (code: '1200', name: 'Accounts Receivable (A/R)', type: 'asset'),
    (code: '1400', name: 'Inventory / Rental Assets (Net Book Value)', type: 'asset'),
    (code: '1500', name: 'Input Tax Credit (Tax Asset)', type: 'asset'),
    (code: '2000', name: 'Accounts Payable (A/P)', type: 'liability'),
    (code: '2100', name: 'Customer Advance Deposits', type: 'liability'),
    (code: '2200', name: 'Output Tax Payable (Tax Liability)', type: 'liability'),
    (code: '3000', name: 'Owner\'s Equity & Opening Balance', type: 'equity'),
    (code: '3100', name: 'Retained Earnings / Current Net Income', type: 'equity'),
    (code: '4000', name: 'Rental & Sales Revenue', type: 'income'),
    (code: '4100', name: 'Other Operational Revenue', type: 'income'),
    (code: '5000', name: 'Cost of Goods Sold (COGS)', type: 'expense'),
    (code: '5200', name: 'Hire-In Equipment Expense', type: 'expense'),
    (code: '6100', name: 'Operating Expenses & Repairs', type: 'expense'),
    (code: '6200', name: 'Bad Debt & Asset Loss Write-Offs', type: 'expense'),
    (code: '9999', name: 'Unreconciled Suspense / Variance', type: 'equity'),
  ];

  /// Records an append-only audit trail entry silently (never throws to callers).
  static Future<void> logAudit({
    required String entityType,
    int? entityId,
    required String action,
    String summary = '',
    Map<String, dynamic>? before,
    Map<String, dynamic>? after,
  }) async {
    try {
      final db = await DatabaseHelper.getDatabase();
      await db.into(db.auditLogs).insert(
            AuditLogsCompanion.insert(
              entityType: entityType,
              entityId: Value(entityId),
              action: action,
              summary: Value(summary),
              beforeJson: Value(before != null ? jsonEncode(before) : ''),
              afterJson: Value(after != null ? jsonEncode(after) : ''),
              createdAt: DateTime.now().toIso8601String(),
            ),
          );
    } catch (e) {
      debugPrint('ErpLedgerService.logAudit skipped: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getAuditLogs({int limit = 200}) async {
    final db = await DatabaseHelper.getDatabase();
    final rows = await (db.select(db.auditLogs)
          ..orderBy([(a) => OrderingTerm.desc(a.id)])
          ..limit(limit))
        .get();
    return rows.map((r) => r.toJson()).toList();
  }

  static Future<void> seedChartOfAccounts(AppDatabase db) async {
    for (final a in defaultAccounts) {
      await db.into(db.chartOfAccounts).insert(
            ChartOfAccountsCompanion.insert(
              code: a.code,
              name: a.name,
              type: a.type,
              isSystem: const Value(1),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  static Future<List<Map<String, dynamic>>> getChartOfAccounts() async {
    final db = await DatabaseHelper.getDatabase();
    await seedChartOfAccounts(db);
    final rows = await (db.select(db.chartOfAccounts)
          ..orderBy([(c) => OrderingTerm.asc(c.code)]))
        .get();
    return rows.map((r) => r.toJson()).toList();
  }

  static Future<void> _postEntry(
    AppDatabase db, {
    required String entryNo,
    required String entryDate,
    required String sourceType,
    int? sourceId,
    required String memo,
    required List<({String code, double debit, double credit, String memo})> lines,
  }) async {
    final nonZero = lines.where((l) => l.debit.abs() > 0.005 || l.credit.abs() > 0.005).toList();
    if (nonZero.isEmpty) return;
    final entryId = await db.into(db.journalEntries).insert(
          JournalEntriesCompanion.insert(
            entryNo: Value(entryNo),
            entryDate: entryDate,
            sourceType: Value(sourceType),
            sourceId: Value(sourceId),
            memo: Value(memo),
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
    for (final l in nonZero) {
      await db.into(db.journalLines).insert(
            JournalLinesCompanion.insert(
              journalEntryId: entryId,
              accountCode: l.code,
              debit: Value(_r2(l.debit)),
              credit: Value(_r2(l.credit)),
              memo: Value(l.memo),
            ),
          );
    }
  }

  /// Rebuilds balanced double-entry journal postings strictly from authoritative
  /// sub-ledgers (Cash/Bank, A/R, A/P, Inventory Valuation, Tax, Revenue, Expenses).
  /// Guarantees SUM(debit) == SUM(credit) identically to the penny.
  static Future<TrialBalanceReport> rebuildGeneralLedger({DateTime? asOfDate}) async {
    final db = await DatabaseHelper.getDatabase();
    await seedChartOfAccounts(db);
    final DateTime effectiveAsOf = asOfDate != null
        ? DateTime(asOfDate.year, asOfDate.month, asOfDate.day, 23, 59, 59)
        : DateTime.now();
    final String cutoffDay = effectiveAsOf.toIso8601String().substring(0, 10);
    bool onOrBeforeCutoff(String? raw) {
      if (asOfDate == null) return true;
      final t = (raw ?? '').trim();
      if (t.isEmpty) return true;
      final day = t.length >= 10 ? t.substring(0, 10) : t;
      return day.compareTo(cutoffDay) <= 0;
    }

    final cashBank = await db.financeDao.getCashBankBalances();
    double cashBal = _r2((cashBank['cash'] as num?)?.toDouble() ?? 0.0);
    double bankBal = _r2((cashBank['bankAndUpi'] as num?)?.toDouble() ?? (cashBank['bank'] as num?)?.toDouble() ?? 0.0);

    final bizRow = await (db.select(db.businessInfos)..where((b) => b.id.equals(1))).getSingleOrNull();
    final openDateRaw = (bizRow?.openingBalanceDate ?? '').trim();
    final openDay = openDateRaw.length >= 10 ? openDateRaw.substring(0, 10) : openDateRaw;
    final allCashAccts = await db.select(db.cashAccounts).get();
    final acctOpenDays = <int, String>{
      for (final a in allCashAccts)
        a.id: ((a.openingBalanceDate ?? '').trim().length >= 10
            ? (a.openingBalanceDate ?? '').trim().substring(0, 10)
            : (a.openingBalanceDate ?? '').trim()),
    };
    final acctBaseTypes = <int, String>{
      for (final a in allCashAccts)
        a.id: ((a.accountSubtype ?? '').trim().toLowerCase() == 'cash' ||
                ((a.accountSubtype ?? '').trim().isEmpty && a.baseType.trim().toLowerCase() == 'cash'))
            ? 'cash'
            : 'bank',
    };
    bool inOpenWindow(String? iso, {int? acctId}) {
      final acctDay = (acctId != null && acctOpenDays.containsKey(acctId))
          ? acctOpenDays[acctId]!
          : openDay;
      if (acctDay.isEmpty) return true;
      final t = (iso ?? '').trim();
      if (t.isEmpty) return false;
      final d = t.length >= 10 ? t.substring(0, 10) : t;
      return d.compareTo(acctDay) >= 0;
    }

    // If an explicit historical asOfDate cutoff is requested, back out post-cutoff cash/bank movements.
    if (asOfDate != null) {
      final arLogs = await db.select(db.paymentLogs).get();
      for (final p in arLogs) {
        if (!inOpenWindow(p.paidAt, acctId: p.cashAccountId) || onOrBeforeCutoff(p.paidAt)) continue;
        final m = (p.method ?? '').trim();
        if (dbIsNonCashNoteMethod(m)) continue;
        final bucket = p.cashAccountId != null
            ? (acctBaseTypes[p.cashAccountId!] ?? DatabaseHelper.inferAccountType(m))
            : DatabaseHelper.inferAccountType(m);
        if (bucket == 'cash') {
          cashBal -= p.amount;
        } else {
          bankBal -= p.amount;
        }
      }
      final apLogs = await db.select(db.vendorPaymentLogs).get();
      for (final v in apLogs) {
        if (!inOpenWindow(v.paidAt, acctId: v.cashAccountId) || onOrBeforeCutoff(v.paidAt)) continue;
        final m = v.method.trim();
        if (dbIsNonCashNoteMethod(m)) continue;
        final bucket = v.cashAccountId != null
            ? (acctBaseTypes[v.cashAccountId!] ?? DatabaseHelper.inferAccountType(m))
            : DatabaseHelper.inferAccountType(m);
        if (bucket == 'cash') {
          cashBal += v.amount;
        } else {
          bankBal += v.amount;
        }
      }
      final expAll = await db.select(db.expenses).get();
      for (final e in expAll) {
        if (e.category == 'Asset Procurement (PO)') continue;
        if (onOrBeforeCutoff(e.date)) continue;
        final t = e.type ?? 'Expense';
        final fallbackFrom = DatabaseHelper.normalizeAccountType(e.accountType ?? '', fallbackMethod: e.paymentMethod ?? '');
        final fromA = e.cashAccountId != null ? (acctBaseTypes[e.cashAccountId!] ?? fallbackFrom) : fallbackFrom;
        if (t == 'Transfer') {
          final toRaw = (e.toAccountType ?? '').trim().toLowerCase();
          final fallbackTo = (toRaw == 'cash' || toRaw == 'bank') ? toRaw : (fromA == 'cash' ? 'bank' : 'cash');
          final toA = e.toCashAccountId != null ? (acctBaseTypes[e.toCashAccountId!] ?? fallbackTo) : fallbackTo;
          if (inOpenWindow(e.date, acctId: e.cashAccountId)) {
            if (fromA == 'cash') { cashBal += e.amount; } else { bankBal += e.amount; }
          }
          if (inOpenWindow(e.date, acctId: e.toCashAccountId)) {
            if (toA == 'cash') { cashBal -= e.amount; } else { bankBal -= e.amount; }
          }
        } else if (t == 'Revenue') {
          if (!inOpenWindow(e.date, acctId: e.cashAccountId)) continue;
          if (fromA == 'cash') { cashBal -= e.amount; } else { bankBal -= e.amount; }
        } else {
          if (!inOpenWindow(e.date, acctId: e.cashAccountId)) continue;
          final signed = (e.isReimbursement ?? 0) == 1 ? e.amount : -e.amount;
          if (fromA == 'cash') { cashBal -= signed; } else { bankBal -= signed; }
        }
      }
      cashBal = _r2(cashBal);
      bankBal = _r2(bankBal);
    }

    // Build cutoff-aware payment & allocation maps when an explicit historical asOfDate is requested.
    final arAllLogs = asOfDate != null ? await db.select(db.paymentLogs).get() : const <PaymentLog>[];
    final apAllLogs = asOfDate != null ? await db.select(db.vendorPaymentLogs).get() : const <VendorPaymentLog>[];
    final postCutoffArCash = <int, double>{};
    final postCutoffApCash = <int, double>{};
    if (asOfDate != null) {
      for (final p in arAllLogs) {
        if (onOrBeforeCutoff(p.paidAt)) continue;
        if (dbIsNonCashNoteMethod(p.method)) continue;
        if (p.orderId != null) {
          final settleEff = p.amount + (p.discount ?? 0.0) - (p.roundOff ?? 0.0);
          postCutoffArCash[p.orderId!] = _r2((postCutoffArCash[p.orderId!] ?? 0.0) + settleEff);
        }
      }
      for (final v in apAllLogs) {
        if (onOrBeforeCutoff(v.paidAt)) continue;
        if (dbIsNonCashNoteMethod(v.method)) continue;
        final settleEff = v.amount + (v.discount ?? 0.0) - (v.roundOff ?? 0.0);
        postCutoffApCash[v.poId] = _r2((postCutoffApCash[v.poId] ?? 0.0) + settleEff);
      }
    }

    Future<Map<int, double>> allocsUpToCutoff(String targetDocType) async {
      if (asOfDate == null) return db.financeDao.getAllocatedCreditByTarget(targetDocType);
      final rows = await db.rawQuery(
        '''
        SELECT na.targetDocId, COALESCE(SUM(na.amount), 0) AS total
        FROM note_allocations na
        INNER JOIN credit_debit_notes n ON n.id = na.noteId
        WHERE na.targetDocType = ? AND n.status = 'issued'
          AND substr(COALESCE(n.issueDate, ''), 1, 10) <= ?
        GROUP BY na.targetDocId
        ''',
        [targetDocType, cutoffDay],
      );
      return {
        for (final r in rows)
          if (r['targetDocId'] != null) (r['targetDocId'] as int): (r['total'] as num?)?.toDouble() ?? 0.0,
      };
    }

    // Authoritative A/R receivable, customer advance deposits & CN/DN allocations
    final allLines = await db.reportsDao.getNonCancelledRentalRows(includeItemName: false);
    final filteredLines = asOfDate == null
        ? allLines
        : allLines.where((r) => onOrBeforeCutoff(r['checkoutDate'] as String?)).toList();
    final groups = groupRentalsByInvoice(filteredLines);
    final arAlloc = await allocsUpToCutoff('order');
    double arReceivable = 0.0;
    double custAdvances = 0.0;
    double totalRevenue = 0.0;
    double totalCogs = 0.0;
    double totalBadDebt = 0.0;
    for (final g in groups) {
      final allocCredit = g.orderId != null ? (arAlloc[g.orderId!] ?? 0.0) : 0.0;
      final laterCash = g.orderId != null ? (postCutoffArCash[g.orderId!] ?? 0.0) : 0.0;
      // Undelivered direct sales defer revenue/COGS, yet customer advances already received
      // MUST sit in 2100 Customer Advance Deposits instead of inflating 3000 Owner's Equity.
      if (g.isSale && !g.isFullyReturned) {
        final netPaidOnPending = _r2((g.advance - laterCash) + allocCredit);
        if (netPaidOnPending > 0.005) {
          custAdvances += netPaidOnPending;
        }
        continue;
      }
      final fin = g.calculateFinancialBreakdown();
      final base = _r2((fin['rentalBase'] as num?)?.toDouble() ?? 0.0);
      final pen = _r2((fin['penaltyBase'] as num?)?.toDouble() ?? 0.0);
      totalRevenue += (base + pen - g.discount + g.roundOff);
      totalBadDebt += g.badDebt;
      if (g.isSale) {
        for (final r in g.items) {
          if ((r['isCancelled'] as int? ?? 0) == 1) continue;
          final unitCost = (r['costBasis'] as num?)?.toDouble() ?? 0.0;
          final q = (r['qty'] as num?)?.toInt() ?? 0;
          if (unitCost > 0 && q > 0) totalCogs += unitCost * q;
        }
      }
      final bal = _r2(g.balance + laterCash - allocCredit);
      if (bal > 0.005) {
        arReceivable += bal;
      } else if (bal < -0.005) {
        custAdvances += bal.abs();
      }
    }
    arReceivable = _r2(arReceivable);
    custAdvances = _r2(custAdvances);

    // Adjust revenue with issued A/R Credit Notes (taxable + non-tax) & hire-in A/P Debit Notes (P&L parity)
    final poRows = await db.purchaseOrdersDao.getPurchaseOrders();
    final hireInPoIds = poRows
        .where((p) => (p['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental')
        .map((p) => p['id'] as int?)
        .whereType<int>()
        .toSet();
    final issuedNotes = asOfDate == null
        ? await db.rawQuery(
            "SELECT n.side, n.sourceDocId, COALESCE(n.affectsTax, 1) AS affectsTax, COALESCE(n.subtotal, 0) AS subtotal, COALESCE(n.grandTotal, 0) AS grandTotal, "
            "COALESCE((SELECT SUM(a.amount) FROM note_allocations a WHERE a.noteId = n.id), 0) AS allocatedAmount, "
            "COALESCE(n.refundedAmount, 0) AS refundedAmount "
            "FROM credit_debit_notes n WHERE n.status = 'issued'",
          )
        : await db.rawQuery(
            "SELECT n.side, n.sourceDocId, COALESCE(n.affectsTax, 1) AS affectsTax, COALESCE(n.subtotal, 0) AS subtotal, COALESCE(n.grandTotal, 0) AS grandTotal, "
            "COALESCE((SELECT SUM(a.amount) FROM note_allocations a WHERE a.noteId = n.id AND substr(COALESCE(a.allocatedAt, ''), 1, 10) <= ?), 0) AS allocatedAmount, "
            "COALESCE(n.refundedAmount, 0) AS refundedAmount "
            "FROM credit_debit_notes n WHERE n.status = 'issued' AND substr(COALESCE(n.issueDate, ''), 1, 10) <= ?",
            [cutoffDay, cutoffDay],
          );
    double unappliedApDebitNotes = 0.0;
    for (final n in issuedNotes) {
      final affectsTax = (n['affectsTax'] as num? ?? 1).toInt() == 1;
      final amt = affectsTax
          ? ((n['subtotal'] as num?)?.toDouble() ?? 0.0)
          : ((n['grandTotal'] as num?)?.toDouble() ?? 0.0);
      final openNoteBal = _r2(
        ((n['grandTotal'] as num?)?.toDouble() ?? 0.0) -
            ((n['allocatedAmount'] as num?)?.toDouble() ?? 0.0) -
            ((n['refundedAmount'] as num?)?.toDouble() ?? 0.0),
      );
      if (n['side'] == 'AP') {
        final srcPoId = n['sourceDocId'] as int?;
        if (srcPoId == null || hireInPoIds.contains(srcPoId)) {
          totalRevenue += amt;
        }
        if (openNoteBal > 0.005) unappliedApDebitNotes += openNoteBal;
      } else {
        totalRevenue -= amt;
        if (openNoteBal > 0.005) custAdvances += openNoteBal;
      }
    }
    custAdvances = _r2(custAdvances);
    totalRevenue = _r2(totalRevenue);

    // Authoritative A/P payable (received bills only, net of allocated Debit Notes)
    final apAlloc = await allocsUpToCutoff('purchase_order');
    double apPayable = 0.0;
    for (final po in poRows) {
      if ((po['isCancelled'] as int? ?? 0) == 1) continue;
      if ((po['isReceived'] as int? ?? 1) != 1) continue;
      if (!onOrBeforeCutoff((po['receivedDate'] as String?)?.isNotEmpty == true ? po['receivedDate'] as String? : po['orderDate'] as String?)) continue;
      final poId = po['id'] as int?;
      final allocCredit = poId != null ? (apAlloc[poId] ?? 0.0) : 0.0;
      final laterCash = poId != null ? (postCutoffApCash[poId] ?? 0.0) : 0.0;
      final bal = _r2(DatabaseHelper.poBalance(po) + laterCash - allocCredit);
      if (bal > 0.005) apPayable += bal;
    }
    apPayable = _r2(apPayable - unappliedApDebitNotes);

    // Inventory net book value (cost * serviceable qty)
    final itemRows = (await db.reportsDao.getAllItemsRows())
        .where((it) => (it['itemType'] as String? ?? 'goods').toLowerCase() != 'service')
        .toList();
    double inventoryValue = 0.0;
    for (final it in itemRows) {
      final total = (it['total'] as num?)?.toInt() ?? 0;
      final lost = (it['lostQty'] as num?)?.toInt() ?? 0;
      final cost = (it['purchasePrice'] as num?)?.toDouble() ?? 0.0;
      final qty = (total - lost).clamp(0, total);
      inventoryValue += qty * cost;
    }
    inventoryValue = _r2(inventoryValue);

    // Tax asset / liability (aligned with DatabaseHelper.getTaxLiability keys)
    final taxMap = asOfDate == null
        ? await DatabaseHelper.getTaxLiability('All Time')
        : await DatabaseHelper.getTaxLiability('Custom Range', customStart: DateTime(2000, 1, 1), customEnd: effectiveAsOf);
    final outputTax = _r2((taxMap['collected'] as num?)?.toDouble() ?? 0.0);
    final inputTax = _r2((taxMap['inputTax'] as num?)?.toDouble() ?? 0.0);

    // Operating expenses (excluding capitalized PO asset procurement), hire-in rentals & other revenues
    final expRows = await db.reportsDao.getNonPoExpenses();
    double otherIncome = 0.0;
    double opex = 0.0;
    for (final e in expRows) {
      if (!onOrBeforeCutoff(e['date'] as String?)) continue;
      final t = (e['type'] as String? ?? 'Expense').trim();
      final amt = (e['amount'] as num?)?.toDouble() ?? 0.0;
      if (t == 'Transfer') continue;
      if (t == 'Revenue') {
        otherIncome += amt;
      } else {
        final isReimb = (e['isReimbursement'] as int? ?? 0) == 1;
        opex += isReimb ? -amt : amt;
      }
    }
    // Hire-in vendor rental accruals (aligned with DatabaseHelper.getProfitAndLoss)
    final vendorRentalRows = await db.reportsDao.getVendorRentalAccrualRows();
    double vendorRentalExp = 0.0;
    for (final po in vendorRentalRows) {
      final isRec = (po['isReceived'] as int? ?? 0) == 1;
      final dtStr = isRec && (po['receivedDate'] as String? ?? '').trim().isNotEmpty
          ? po['receivedDate'] as String?
          : po['orderDate'] as String?;
      if (!onOrBeforeCutoff(dtStr)) continue;
      final eff = DatabaseHelper.effectivePOFinancials(po);
      final penalty = isRec ? 0.0 : ((po['penaltyFee'] as num?)?.toDouble() ?? 0.0);
      final poDisc = (po['discount'] as num?)?.toDouble() ?? 0.0;
      final poSetDisc = (po['settlementDiscount'] as num?)?.toDouble() ?? 0.0;
      final poRo = (po['roundOff'] as num?)?.toDouble() ?? 0.0;
      vendorRentalExp += ((eff.subtotal + penalty - poDisc - poSetDisc) + poRo).clamp(0.0, double.infinity);
    }
    otherIncome = _r2(otherIncome);
    opex = _r2(opex);
    vendorRentalExp = _r2(vendorRentalExp);
    totalCogs = _r2(totalCogs);
    totalBadDebt = _r2(totalBadDebt);

    // Derive Opening & Owner's Equity independently from configured opening cash/bank/custom accounts
    // and un-PO'd opening stock contribution — NEVER as a blind plug absorbing sub-ledger errors!
    final allCustomAccts = await db.select(db.cashAccounts).get();
    final openingCustomTotal = allCustomAccts.fold<double>(
      0.0,
      (s, a) => s + (a.openingBalance ?? 0.0),
    );
    double netCapPoBase = 0.0;
    for (final po in poRows) {
      if ((po['isCancelled'] as int? ?? 0) == 1) continue;
      if ((po['isReceived'] as int? ?? 1) != 1) continue;
      if ((po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental') continue;
      final dtStr = (po['receivedDate'] as String?)?.isNotEmpty == true
          ? po['receivedDate'] as String?
          : po['orderDate'] as String?;
      if (!onOrBeforeCutoff(dtStr)) continue;
      final eff = DatabaseHelper.effectivePOFinancials(po);
      final poDisc = (po['discount'] as num?)?.toDouble() ?? 0.0;
      final poSetDisc = (po['settlementDiscount'] as num?)?.toDouble() ?? 0.0;
      final poRo = (po['roundOff'] as num?)?.toDouble() ?? 0.0;
      netCapPoBase += ((eff.subtotal - poDisc - poSetDisc) + poRo);
    }
    // Subtract issued A/P Debit Notes tied to capitalized 'purchase' POs
    for (final n in issuedNotes) {
      if (n['side'] != 'AP') continue;
      final srcPoId = n['sourceDocId'] as int?;
      if (srcPoId == null || hireInPoIds.contains(srcPoId)) continue;
      final affectsTax = (n['affectsTax'] as num? ?? 1).toInt() == 1;
      final amt = affectsTax
          ? ((n['subtotal'] as num?)?.toDouble() ?? 0.0)
          : ((n['grandTotal'] as num?)?.toDouble() ?? 0.0);
      netCapPoBase -= amt;
    }
    final openingStockEquity = _r2((inventoryValue + totalCogs - netCapPoBase).clamp(0.0, double.infinity));
    final openingEquity = _r2(
      (bizRow?.openingCashBalance ?? 0.0) +
          (bizRow?.openingBankBalance ?? 0.0) +
          openingCustomTotal +
          openingStockEquity,
    );

    final entryDate = cutoffDay;

    await db.transaction(() async {
      await db.delete(db.journalLines).go();
      await db.delete(db.journalEntries).go();

      final lines = <({String code, double debit, double credit, String memo})>[
        (code: '1010', debit: cashBal >= 0 ? cashBal : 0, credit: cashBal < 0 ? -cashBal : 0, memo: 'Cash on Hand'),
        (code: '1020', debit: bankBal >= 0 ? bankBal : 0, credit: bankBal < 0 ? -bankBal : 0, memo: 'Bank & Digital Accounts'),
        (code: '1200', debit: arReceivable, credit: 0, memo: 'Open Customer Receivables'),
        (code: '1400', debit: inventoryValue, credit: 0, memo: 'Serviceable Inventory Cost'),
        (code: '1500', debit: inputTax >= 0 ? inputTax : 0, credit: inputTax < 0 ? -inputTax : 0, memo: 'Input Tax Credit'),
        (code: '2000', debit: apPayable < 0 ? -apPayable : 0, credit: apPayable >= 0 ? apPayable : 0, memo: 'Open Supplier Payables'),
        (code: '2100', debit: 0, credit: custAdvances, memo: 'Customer Credit / Advances'),
        (code: '2200', debit: outputTax < 0 ? -outputTax : 0, credit: outputTax >= 0 ? outputTax : 0, memo: 'Output Tax Liability'),
        (code: '3000', debit: openingEquity < 0 ? -openingEquity : 0, credit: openingEquity >= 0 ? openingEquity : 0, memo: 'Opening & Owner\'s Equity'),
        (code: '4000', debit: totalRevenue < 0 ? -totalRevenue : 0, credit: totalRevenue >= 0 ? totalRevenue : 0, memo: 'Net Rental & Sales Revenue'),
        (code: '4100', debit: otherIncome < 0 ? -otherIncome : 0, credit: otherIncome >= 0 ? otherIncome : 0, memo: 'Other Operational Revenue'),
        (code: '5000', debit: totalCogs >= 0 ? totalCogs : 0, credit: totalCogs < 0 ? -totalCogs : 0, memo: 'Direct Sale COGS'),
        (code: '5200', debit: vendorRentalExp >= 0 ? vendorRentalExp : 0, credit: vendorRentalExp < 0 ? -vendorRentalExp : 0, memo: 'Hire-In Vendor Rentals'),
        (code: '6100', debit: opex >= 0 ? opex : 0, credit: opex < 0 ? -opex : 0, memo: 'Operating Expenses & Repairs'),
        (code: '6200', debit: totalBadDebt >= 0 ? totalBadDebt : 0, credit: totalBadDebt < 0 ? -totalBadDebt : 0, memo: 'Bad Debt Write-Offs'),
      ];

      final sumDr = _r2(lines.fold<double>(0.0, (s, l) => s + l.debit));
      final sumCr = _r2(lines.fold<double>(0.0, (s, l) => s + l.credit));
      final variance = _r2(sumDr - sumCr);
      if (variance.abs() > 0.01) {
        // Explicit variance line — never silently absorbed into 3000 Owner's Equity!
        lines.add((
          code: '9999',
          debit: variance < 0 ? -variance : 0,
          credit: variance > 0 ? variance : 0,
          memo: 'Unreconciled Sub-Ledger Variance',
        ));
      }

      await _postEntry(
        db,
        entryNo: 'GL-SYNC-${entryDate.replaceAll('-', '')}',
        entryDate: entryDate,
        sourceType: 'manual',
        memo: 'Balanced Double-Entry GL Snapshot',
        lines: lines,
      );
    });

    return getTrialBalance(dbOverride: db, asOfDate: effectiveAsOf);
  }

  static Future<TrialBalanceReport> getTrialBalance({AppDatabase? dbOverride, DateTime? asOfDate}) async {
    final db = dbOverride ?? await DatabaseHelper.getDatabase();
    await seedChartOfAccounts(db);
    final accts = await (db.select(db.chartOfAccounts)
          ..orderBy([(c) => OrderingTerm.asc(c.code)]))
        .get();
    final sums = await db.rawQuery('''
      SELECT accountCode, COALESCE(SUM(debit), 0) AS dr, COALESCE(SUM(credit), 0) AS cr
      FROM journal_lines
      GROUP BY accountCode
    ''');
    final map = <String, ({double dr, double cr})>{};
    for (final s in sums) {
      final code = s['accountCode']?.toString() ?? '';
      map[code] = (
        dr: _r2((s['dr'] as num?)?.toDouble() ?? 0.0),
        cr: _r2((s['cr'] as num?)?.toDouble() ?? 0.0),
      );
    }

    final rows = <TrialBalanceRow>[];
    double totDr = 0.0, totCr = 0.0;
    for (final a in accts) {
      final pair = map[a.code];
      if (pair == null) continue;
      if (pair.dr.abs() < 0.005 && pair.cr.abs() < 0.005) continue;
      rows.add(TrialBalanceRow(
        code: a.code,
        name: a.name,
        type: a.type,
        debit: pair.dr,
        credit: pair.cr,
      ));
      totDr += pair.dr;
      totCr += pair.cr;
    }

    return TrialBalanceReport(
      rows: rows,
      totalDebits: _r2(totDr),
      totalCredits: _r2(totCr),
      generatedAt: asOfDate ?? DateTime.now(),
    );
  }

  static Future<BalanceSheetReport> getBalanceSheet({DateTime? asOfDate}) async {
    final tb = await rebuildGeneralLedger(asOfDate: asOfDate);
    final assets = <TrialBalanceRow>[];
    final liabilities = <TrialBalanceRow>[];
    final equity = <TrialBalanceRow>[];
    double tAssets = 0.0, tLiab = 0.0, tEq = 0.0, incomeNet = 0.0, expNet = 0.0;

    for (final r in tb.rows) {
      switch (r.type) {
        case 'asset':
          final bal = _r2(r.debit - r.credit);
          assets.add(TrialBalanceRow(code: r.code, name: r.name, type: r.type, debit: bal, credit: 0));
          tAssets += bal;
          break;
        case 'liability':
          final bal = _r2(r.credit - r.debit);
          liabilities.add(TrialBalanceRow(code: r.code, name: r.name, type: r.type, debit: 0, credit: bal));
          tLiab += bal;
          break;
        case 'equity':
          final bal = _r2(r.credit - r.debit);
          equity.add(TrialBalanceRow(code: r.code, name: r.name, type: r.type, debit: 0, credit: bal));
          tEq += bal;
          break;
        case 'income':
          incomeNet += (r.credit - r.debit);
          break;
        case 'expense':
          expNet += (r.debit - r.credit);
          break;
      }
    }

    final retained = _r2(incomeNet - expNet);
    if (retained.abs() > 0.005) {
      equity.add(TrialBalanceRow(
        code: '3100',
        name: 'Retained Earnings / Current Net Income',
        type: 'equity',
        debit: 0,
        credit: retained,
      ));
      tEq += retained;
    }

    return BalanceSheetReport(
      assets: assets,
      liabilities: liabilities,
      equity: equity,
      totalAssets: _r2(tAssets),
      totalLiabilities: _r2(tLiab),
      totalEquity: _r2(tEq),
      generatedAt: asOfDate ?? DateTime.now(),
    );
  }
}
