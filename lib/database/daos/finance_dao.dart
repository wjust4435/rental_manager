//---------------------------------------------------------------------
// Rental Manager — A/R & A/P Payments, Expenses, Bad Debt & Attachments DAO
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../db_utils.dart';
import '../tables.dart';
import 'items_dao.dart';

part 'finance_dao.g.dart';

@DriftAccessor(
  tables: [
    PaymentLogs,
    VendorPaymentLogs,
    Orders,
    Rentals,
    PurchaseOrders,
    PurchaseOrderItems,
    Customers,
    Expenses,
    ExpenseCategories,
    Attachments,
    Sequences,
    BusinessInfos,
    CreditDebitNotes,
    NoteAllocations,
    CreditDebitNoteItems,
    Items,
    CashAccounts,
    AuditLogs,
  ],
)
class FinanceDao extends DatabaseAccessor<AppDatabase> with _$FinanceDaoMixin {
  FinanceDao(super.attachedDatabase);

  // ------------------------------------------
  // EXPENSES & NON-OPERATIONAL REVENUE
  // ------------------------------------------

  Future<List<Map<String, dynamic>>> getExpenses({String? search}) async {
    final q = select(expenses);
    if (search != null && search.isNotEmpty) {
      final pattern = '%$search%';
      q.where(
        (e) =>
            e.category.like(pattern) |
            e.subcategory.like(pattern) |
            e.vendor.like(pattern) |
            e.notes.like(pattern) |
            e.voucherNo.like(pattern),
      );
    }
    q.orderBy([(e) => OrderingTerm.desc(e.date), (e) => OrderingTerm.desc(e.id)]);
    final rows = await q.get();
    return rows.map((e) => e.toJson()).toList();
  }

  static const List<({String name, String iconKey, List<String> subs})> defaultExpenseTree = [
    (name: 'Fuel & Transport', iconKey: 'local_gas_station', subs: ['Diesel / Petrol', 'Tempo / Freight', 'Toll & Parking', 'Driver Allowance']),
    (name: 'Repairs & Maintenance', iconKey: 'build', subs: ['Welding & Fabrication', 'Spare Parts', 'Workshop / Labor', 'Painting / Coating']),
    (name: 'Warehouse & Rent', iconKey: 'warehouse', subs: ['Yard / Godown Rent', 'Office Rent', 'Storage / Security']),
    (name: 'Utilities', iconKey: 'bolt', subs: ['Electricity', 'Water', 'Internet & Phone']),
    (name: 'Staff & Payroll', iconKey: 'badge', subs: ['Salaries', 'Daily Wages', 'Advances / Bonus', 'Safety Gear']),
    (name: 'Marketing & Sales', iconKey: 'campaign', subs: ['Ads / Online', 'Flyers & Signage', 'Commissions']),
    (name: 'Office & Admin', iconKey: 'receipt_long', subs: ['Stationery', 'Software & Apps', 'Legal / CA Fees', 'Bank Charges']),
    (name: 'Other Expense', iconKey: 'category', subs: []),
  ];

  static const List<({String name, String iconKey, List<String> subs})> defaultRevenueTree = [
    (name: 'Retired Asset Sale', iconKey: 'trending_up', subs: ['Old Machinery', 'Used Scaffolding', 'Surplus Stock']),
    (name: 'Scrap Material', iconKey: 'recycling', subs: ['Iron / Steel Scrap', 'Timber / Wood', 'Mixed Scrap']),
    (name: 'Sub-leasing', iconKey: 'handshake', subs: ['Yard Space', 'Vehicle / Equipment']),
    (name: 'Consulting & Services', iconKey: 'engineering', subs: ['Site Inspection', 'Installation / Erection', 'Transport Charge']),
    (name: 'Interest & Rebates', iconKey: 'savings', subs: ['Bank Interest', 'Supplier Rebate', 'Cashback']),
    (name: 'Other Revenue', iconKey: 'attach_money', subs: []),
  ];

  /// Idempotently seeds default Main & Sub-Categories when empty and reconciles
  /// any legacy custom category strings already present in `expenses`.
  Future<void> seedDefaultExpenseCategoriesIfEmpty() async {
    final existing = await select(expenseCategories).get();
    if (existing.isEmpty) {
      int order = 0;
      for (final group in defaultExpenseTree) {
        final parentId = await into(expenseCategories).insert(
          ExpenseCategoriesCompanion.insert(
            type: 'Expense',
            name: group.name,
            parentId: const Value(null),
            iconKey: Value(group.iconKey),
            isSystem: const Value(1),
            sortOrder: Value(order++),
          ),
        );
        int subOrder = 0;
        for (final sub in group.subs) {
          await into(expenseCategories).insert(
            ExpenseCategoriesCompanion.insert(
              type: 'Expense',
              name: sub,
              parentId: Value(parentId),
              iconKey: Value(group.iconKey),
              isSystem: const Value(1),
              sortOrder: Value(subOrder++),
            ),
          );
        }
      }
      order = 0;
      for (final group in defaultRevenueTree) {
        final parentId = await into(expenseCategories).insert(
          ExpenseCategoriesCompanion.insert(
            type: 'Revenue',
            name: group.name,
            parentId: const Value(null),
            iconKey: Value(group.iconKey),
            isSystem: const Value(1),
            sortOrder: Value(order++),
          ),
        );
        int subOrder = 0;
        for (final sub in group.subs) {
          await into(expenseCategories).insert(
            ExpenseCategoriesCompanion.insert(
              type: 'Revenue',
              name: sub,
              parentId: Value(parentId),
              iconKey: Value(group.iconKey),
              isSystem: const Value(1),
              sortOrder: Value(subOrder++),
            ),
          );
        }
      }
    }

    // Reconcile any legacy custom categories from existing expenses rows
    final allCats = await select(expenseCategories).get();
    final knownMain = <String>{
      for (final c in allCats.where((c) => c.parentId == null))
        '${c.type}|${ItemsDao.normalizeCategory(c.name).toLowerCase()}',
    };
    final expRows = await select(expenses).get();
    for (final r in expRows) {
      final rawType = (r.type ?? 'Expense').trim();
      if (rawType == 'Transfer') continue;
      final normType = rawType == 'Revenue' ? 'Revenue' : 'Expense';
      final normName = ItemsDao.normalizeCategory(r.category);
      if (normName.isEmpty) continue;
      final key = '$normType|${normName.toLowerCase()}';
      if (!knownMain.contains(key)) {
        knownMain.add(key);
        await into(expenseCategories).insert(
          ExpenseCategoriesCompanion.insert(
            type: normType,
            name: normName,
            parentId: const Value(null),
            iconKey: Value(normType == 'Revenue' ? 'trending_up' : 'category'),
            isSystem: const Value(0),
            sortOrder: const Value(999),
          ),
        );
      }
    }
  }

  Future<List<Map<String, dynamic>>> getExpenseCategoryTree({String? type}) async {
    await seedDefaultExpenseCategoriesIfEmpty();
    final q = select(expenseCategories);
    if (type != null) {
      final normType = type == 'Revenue' ? 'Revenue' : 'Expense';
      q.where((c) => c.type.equals(normType));
    }
    q.orderBy([
      (c) => OrderingTerm.asc(c.sortOrder),
      (c) => OrderingTerm.asc(c.name),
    ]);
    final rows = await q.get();
    final mains = rows.where((r) => r.parentId == null).toList();
    final subsByParent = <int, List<Map<String, dynamic>>>{};
    for (final r in rows.where((r) => r.parentId != null)) {
      subsByParent.putIfAbsent(r.parentId!, () => []).add(r.toJson());
    }
    return mains.map((m) {
      final map = m.toJson();
      map['subcategories'] = subsByParent[m.id] ?? <Map<String, dynamic>>[];
      return map;
    }).toList();
  }

  Future<int> upsertExpenseCategory({
    int? id,
    required String type,
    required String name,
    int? parentId,
    required String iconKey,
  }) async {
    await seedDefaultExpenseCategoriesIfEmpty();
    final normType = type == 'Revenue' ? 'Revenue' : 'Expense';
    final normName = ItemsDao.normalizeCategory(name);
    final safeIcon = iconKey.trim().isEmpty ? 'category' : iconKey.trim();

    if (id != null) {
      final old = await (select(expenseCategories)..where((c) => c.id.equals(id))).getSingleOrNull();
      await (update(expenseCategories)..where((c) => c.id.equals(id))).write(
        ExpenseCategoriesCompanion(
          name: Value(normName),
          iconKey: Value(safeIcon),
        ),
      );
      if (old != null && old.name.toLowerCase() != normName.toLowerCase()) {
        if (old.parentId == null) {
          await renameExpenseCategory(normType, old.name, normName);
        } else {
          final parent = await (select(expenseCategories)..where((c) => c.id.equals(old.parentId!))).getSingleOrNull();
          if (parent != null) {
            final pKey = ItemsDao.normalizeCategory(parent.name).toLowerCase();
            final sKey = ItemsDao.normalizeCategory(old.name).toLowerCase();
            final rows = await select(expenses).get();
            final ids = rows
                .where((r) =>
                    ((r.type ?? 'Expense') == normType) &&
                    ItemsDao.normalizeCategory(r.category).toLowerCase() == pKey &&
                    ItemsDao.normalizeCategory(r.subcategory ?? '').toLowerCase() == sKey)
                .map((r) => r.id)
                .toList();
            if (ids.isNotEmpty) {
              await (update(expenses)..where((e) => e.id.isIn(ids))).write(
                ExpensesCompanion(subcategory: Value(normName)),
              );
            }
          }
        }
      }
      return id;
    }

    // Avoid duplicate names under same parent & type
    final siblings = await (select(expenseCategories)
          ..where((c) => c.type.equals(normType))
          ..where((c) => parentId == null ? c.parentId.isNull() : c.parentId.equals(parentId)))
        .get();
    for (final s in siblings) {
      if (ItemsDao.normalizeCategory(s.name).toLowerCase() == normName.toLowerCase()) {
        return s.id;
      }
    }

    return into(expenseCategories).insert(
      ExpenseCategoriesCompanion.insert(
        type: normType,
        name: normName,
        parentId: Value(parentId),
        iconKey: Value(safeIcon),
        isSystem: const Value(0),
        sortOrder: Value(siblings.length + 10),
      ),
    );
  }

  Future<void> deleteExpenseCategory(int id, {String? reassignToName}) async {
    final row = await (select(expenseCategories)..where((c) => c.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    if (row.parentId == null) {
      final target = (reassignToName ?? '').trim().isNotEmpty
          ? ItemsDao.normalizeCategory(reassignToName!)
          : (row.type == 'Revenue' ? 'Other Revenue' : 'Other Expense');
      await renameExpenseCategory(row.type, row.name, target);
      await (delete(expenseCategories)..where((c) => c.parentId.equals(id))).go();
    } else {
      final parent = await (select(expenseCategories)..where((c) => c.id.equals(row.parentId!))).getSingleOrNull();
      if (parent != null) {
        final pKey = ItemsDao.normalizeCategory(parent.name).toLowerCase();
        final sKey = ItemsDao.normalizeCategory(row.name).toLowerCase();
        final rows = await select(expenses).get();
        final ids = rows
            .where((r) =>
                ((r.type ?? 'Expense') == row.type) &&
                ItemsDao.normalizeCategory(r.category).toLowerCase() == pKey &&
                ItemsDao.normalizeCategory(r.subcategory ?? '').toLowerCase() == sKey)
            .map((r) => r.id)
            .toList();
        if (ids.isNotEmpty) {
          await (update(expenses)..where((e) => e.id.isIn(ids))).write(
            ExpensesCompanion(subcategory: Value((reassignToName ?? '').trim())),
          );
        }
      }
    }
    await (delete(expenseCategories)..where((c) => c.id.equals(id))).go();
  }

  Future<String> _resolveCanonicalExpenseCategory(String raw, String type) async {
    final normalized = ItemsDao.normalizeCategory(raw);
    final key = normalized.toLowerCase();
    final rows = await select(expenses).get();
    for (final r in rows) {
      final rowType = (r.type ?? 'Expense') == 'Revenue' ? 'Revenue' : 'Expense';
      if (rowType != type) continue;
      final existingNorm = ItemsDao.normalizeCategory(r.category);
      if (existingNorm.toLowerCase() == key) {
        return existingNorm;
      }
    }
    return normalized;
  }

  Future<List<String>> getExpenseCategories({String? type}) async {
    final targetType = type == null ? null : (type == 'Revenue' ? 'Revenue' : 'Expense');
    final rows = await select(expenses).get();
    final deduped = <String, String>{};
    for (final r in rows) {
      final rowType = (r.type ?? 'Expense') == 'Revenue' ? 'Revenue' : 'Expense';
      if (targetType != null && rowType != targetType) continue;
      final raw = r.category.trim();
      if (raw.isEmpty) continue;
      final norm = ItemsDao.normalizeCategory(raw);
      final key = norm.toLowerCase();
      if (!deduped.containsKey(key) || (raw == norm && deduped[key] != norm)) {
        deduped[key] = norm;
      }
    }
    final list = deduped.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  Future<int> renameExpenseCategory(
    String type,
    String oldCategory,
    String newCategory,
  ) async {
    final normType = type == 'Revenue' ? 'Revenue' : 'Expense';
    final oldKey = ItemsDao.normalizeCategory(oldCategory).toLowerCase();
    final target = await _resolveCanonicalExpenseCategory(newCategory, normType);
    final rows = await select(expenses).get();
    final idsToUpdate = rows
        .where((r) {
          final rowType = (r.type ?? 'Expense') == 'Revenue' ? 'Revenue' : 'Expense';
          return rowType == normType &&
              ItemsDao.normalizeCategory(r.category).toLowerCase() == oldKey;
        })
        .map((r) => r.id)
        .toList();
    if (idsToUpdate.isEmpty) return 0;
    await (update(expenses)..where((e) => e.id.isIn(idsToUpdate))).write(
      ExpensesCompanion(category: Value(target)),
    );
    return idsToUpdate.length;
  }

  static String inferAccountType(String method) {
    final m = method.trim().toLowerCase();
    return (m.isEmpty || m.contains('cash')) ? 'cash' : 'bank';
  }

  static String normalizeAccountType(String raw, {String fallbackMethod = ''}) {
    final r = raw.trim().toLowerCase();
    if (r == 'cash' || r == 'bank') return r;
    return inferAccountType(fallbackMethod);
  }

  Future<List<String>> getExpenseVendors() async {
    final expRows = await select(expenses).get();
    final supRows = await (select(customers)
          ..where((c) => c.partyType.equals('Supplier')))
        .get();
    final deduped = <String, String>{};
    void addVendor(String raw) {
      final t = raw.trim();
      if (t.isEmpty) return;
      final norm = ItemsDao.normalizeCategory(t);
      final key = norm.toLowerCase();
      if (!deduped.containsKey(key) || (t == norm && deduped[key] != norm)) {
        deduped[key] = norm;
      }
    }
    for (final e in expRows) {
      addVendor(e.vendor ?? '');
    }
    for (final s in supRows) {
      addVendor(s.name ?? '');
    }
    final list = deduped.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  Future<int> insertExpenseRevenue(
    String date,
    String type,
    String category,
    double amount,
    String method,
    String vendor,
    String notes, {
    String subcategory = '',
    String accountType = '',
    String toAccountType = '',
    int isReimbursement = 0,
    int? cashAccountId,
    int? toCashAccountId,
  }) async {
    final normType = type == 'Revenue'
        ? 'Revenue'
        : (type == 'Transfer' ? 'Transfer' : 'Expense');
    final normAcct = normalizeAccountType(accountType, fallbackMethod: method);
    final normToAcct = normType == 'Transfer'
        ? (toAccountType.trim().toLowerCase() == 'cash' || toAccountType.trim().toLowerCase() == 'bank'
            ? toAccountType.trim().toLowerCase()
            : (normAcct == 'cash' ? 'bank' : 'cash'))
        : '';
    final effectiveCat = normType == 'Transfer'
        ? (category.trim().isNotEmpty
            ? category.trim()
            : '${normAcct == 'cash' ? 'Cash' : 'Bank'} → ${normToAcct == 'cash' ? 'Cash' : 'Bank'}')
        : await _resolveCanonicalExpenseCategory(category, normType);
    final voucherPrefix = normType == 'Revenue'
        ? 'REV'
        : (normType == 'Transfer' ? 'TRF' : 'EXP');
    final voucherNo = await attachedDatabase.ordersDao.generateVoucherId(voucherPrefix, date);
    return into(expenses).insert(
      ExpensesCompanion.insert(
        date: date,
        category: effectiveCat,
        subcategory: Value(normType == 'Transfer' ? '' : subcategory.trim()),
        amount: amount,
        paymentMethod: Value(normType == 'Transfer' ? 'Transfer' : method),
        vendor: Value(vendor),
        notes: Value(notes),
        receiptPath: const Value(''),
        type: Value(normType),
        accountType: Value(normAcct),
        toAccountType: Value(normToAcct),
        isReimbursement: Value(normType == 'Expense' ? isReimbursement : 0),
        voucherNo: Value(voucherNo),
        cashAccountId: Value(cashAccountId),
        toCashAccountId: Value(normType == 'Transfer' ? toCashAccountId : null),
      ),
    );
  }

  Future<int> updateExpenseRevenue(
    int id,
    String date,
    String type,
    String category,
    double amount,
    String method,
    String vendor,
    String notes, {
    String subcategory = '',
    String accountType = '',
    String toAccountType = '',
    int isReimbursement = 0,
    int? cashAccountId,
    int? toCashAccountId,
  }) async {
    final normType = type == 'Revenue'
        ? 'Revenue'
        : (type == 'Transfer' ? 'Transfer' : 'Expense');
    final normAcct = normalizeAccountType(accountType, fallbackMethod: method);
    final normToAcct = normType == 'Transfer'
        ? (toAccountType.trim().toLowerCase() == 'cash' || toAccountType.trim().toLowerCase() == 'bank'
            ? toAccountType.trim().toLowerCase()
            : (normAcct == 'cash' ? 'bank' : 'cash'))
        : '';
    final effectiveCat = normType == 'Transfer'
        ? (category.trim().isNotEmpty
            ? category.trim()
            : '${normAcct == 'cash' ? 'Cash' : 'Bank'} → ${normToAcct == 'cash' ? 'Cash' : 'Bank'}')
        : await _resolveCanonicalExpenseCategory(category, normType);
    return (update(expenses)..where((e) => e.id.equals(id))).write(
      ExpensesCompanion(
        date: Value(date),
        type: Value(normType),
        category: Value(effectiveCat),
        subcategory: Value(normType == 'Transfer' ? '' : subcategory.trim()),
        amount: Value(amount),
        paymentMethod: Value(normType == 'Transfer' ? 'Transfer' : method),
        vendor: Value(vendor),
        notes: Value(notes),
        accountType: Value(normAcct),
        toAccountType: Value(normToAcct),
        isReimbursement: Value(normType == 'Expense' ? isReimbursement : 0),
        cashAccountId: Value(cashAccountId),
        toCashAccountId: Value(normType == 'Transfer' ? toCashAccountId : null),
      ),
    );
  }

  /// Computes CPA Cash-in-Hand (GL 1010), Bank & UPI (GL 1020), and per-account
  /// live balances using each account's own `openingBalanceDate` (falling back to
  /// legacy `business_info` opening values only if not yet migrated).
  Future<Map<String, dynamic>> getCashBankBalances() async {
    final biz = await (select(businessInfos)..where((b) => b.id.equals(1))).getSingleOrNull();
    final double openingCash = biz?.openingCashBalance ?? 0.0;
    final double openingBank = biz?.openingBankBalance ?? 0.0;
    final String legacyOpenDateRaw = (biz?.openingBalanceDate ?? '').trim();
    final String legacyOpenDate = legacyOpenDateRaw.length >= 10
        ? legacyOpenDateRaw.substring(0, 10)
        : legacyOpenDateRaw;

    bool onOrAfterDate(String? iso, String openDay) {
      if (openDay.isEmpty) return true;
      final d = (iso ?? '').trim();
      if (d.isEmpty) return false;
      final day = d.length >= 10 ? d.substring(0, 10) : d;
      return day.compareTo(openDay) >= 0;
    }

    String normDay(String? raw) {
      final t = (raw ?? '').trim();
      return t.length >= 10 ? t.substring(0, 10) : t;
    }

    final arLogs = await select(paymentLogs).get();
    await attachedDatabase.ensureVendorPaymentLogsTableExists();
    final apLogs = await select(vendorPaymentLogs).get();
    final expRows = await select(expenses).get();

    // Include ALL custom account opening balances in global totals so
    // deactivating an account never orphans its historical balance; display only active rows.
    final allCustomAcctRows = await (select(cashAccounts)
          ..orderBy([(a) => OrderingTerm.asc(a.id)]))
        .get();
    final customAcctRows = allCustomAcctRows.where((a) => (a.isActive ?? 1) == 1).toList();
    final acctOpenDays = <int, String>{
      for (final a in allCustomAcctRows) a.id: normDay(a.openingBalanceDate),
    };
    final customBalances = <int, double>{
      for (final a in allCustomAcctRows) a.id: a.openingBalance ?? 0.0,
    };

    double cash = openingCash;
    double bank = openingBank;
    double upi = 0.0;

    for (final a in allCustomAcctRows) {
      final sub = _normAccountSubtype(a.accountSubtype, a.baseType);
      final ob = a.openingBalance ?? 0.0;
      if (sub == 'cash') {
        cash += ob;
      } else if (sub == 'upi') {
        upi += ob;
      } else {
        bank += ob;
      }
    }

    final acctById = <int, CashAccount>{for (final a in allCustomAcctRows) a.id: a};
    void applyDelta(int? acctId, String fallbackBaseType, String? dateIso, double delta) {
      final acct = acctId != null ? acctById[acctId] : null;
      final openDay = acct != null ? (acctOpenDays[acct.id] ?? '') : legacyOpenDate;
      if (!onOrAfterDate(dateIso, openDay)) return;
      if (acct != null) {
        customBalances[acct.id] = (customBalances[acct.id] ?? 0.0) + delta;
        final sub = _normAccountSubtype(acct.accountSubtype, acct.baseType);
        if (sub == 'cash') {
          cash += delta;
        } else if (sub == 'upi') {
          upi += delta;
        } else {
          bank += delta;
        }
      } else {
        if (fallbackBaseType == 'cash') {
          cash += delta;
        } else {
          bank += delta;
        }
      }
    }

    // 1. A/R customer payment_logs (positive = inflow, negative = refund outflow; skip non-cash CN applications)
    for (final p in arLogs) {
      if (dbIsNonCashNoteMethod(p.method)) continue;
      applyDelta(p.cashAccountId, inferAccountType((p.method ?? '').trim()), p.paidAt, p.amount);
    }

    // 2. A/P vendor_payment_logs (positive = outflow, negative = vendor refund inflow; skip non-cash DN applications)
    for (final v in apLogs) {
      if (dbIsNonCashNoteMethod(v.method)) continue;
      applyDelta(v.cashAccountId, inferAccountType(v.method.trim()), v.paidAt, -v.amount);
    }

    // 3. Expenses, Non-operational Revenue, Reimbursements & Transfers
    for (final e in expRows) {
      if (e.category == 'Asset Procurement (PO)') continue;
      final t = (e.type ?? 'Expense').trim();
      final fromAcct = normalizeAccountType(e.accountType ?? '', fallbackMethod: e.paymentMethod ?? '');
      if (t == 'Transfer') {
        final toRaw = (e.toAccountType ?? '').trim().toLowerCase();
        final toAcct = (toRaw == 'cash' || toRaw == 'bank')
            ? toRaw
            : (fromAcct == 'cash' ? 'bank' : 'cash');
        applyDelta(e.cashAccountId, fromAcct, e.date, -e.amount);
        applyDelta(e.toCashAccountId, toAcct, e.date, e.amount);
      } else if (t == 'Revenue') {
        applyDelta(e.cashAccountId, fromAcct, e.date, e.amount);
      } else {
        final signed = (e.isReimbursement ?? 0) == 1 ? e.amount : -e.amount;
        applyDelta(e.cashAccountId, fromAcct, e.date, signed);
      }
    }

    return {
      'openingCash': openingCash,
      'openingBank': openingBank,
      'openingDate': legacyOpenDate,
      'cash': cash,
      'bank': bank,
      'upi': upi,
      'bankAndUpi': bank + upi,
      'total': cash + bank + upi,
      'accounts': customAcctRows
          .map((a) => {
                ...a.toJson(),
                'accountSubtype': _normAccountSubtype(a.accountSubtype, a.baseType),
                'balance': dbRoundMoney(customBalances[a.id] ?? (a.openingBalance ?? 0.0)),
              })
          .toList(),
    };
  }

  static String _normAccountSubtype(String? subtype, String? baseType) {
    final s = (subtype ?? '').trim().toLowerCase();
    if (s == 'cash' || s == 'bank' || s == 'upi') return s;
    return (baseType ?? '').trim().toLowerCase() == 'cash' ? 'cash' : 'bank';
  }

  // ---- Unified Cash / Bank / UPI Accounts ----

  Future<List<Map<String, dynamic>>> getCashAccounts({bool activeOnly = true}) async {
    final q = select(cashAccounts);
    if (activeOnly) q.where((a) => a.isActive.equals(1));
    q.orderBy([(a) => OrderingTerm.asc(a.id)]);
    final rows = await q.get();
    return rows
        .map((r) => {
              ...r.toJson(),
              'accountSubtype': _normAccountSubtype(r.accountSubtype, r.baseType),
            })
        .toList();
  }

  Future<void> _syncPdfPaymentFieldsToBusinessInfo() async {
    final bankPdf = await (select(cashAccounts)
          ..where((a) => a.accountSubtype.equals('bank'))
          ..where((a) => a.isActive.equals(1))
          ..where((a) => a.showOnPdf.equals(1))
          ..limit(1))
        .getSingleOrNull();
    final upiPdf = await (select(cashAccounts)
          ..where((a) => a.accountSubtype.equals('upi'))
          ..where((a) => a.isActive.equals(1))
          ..where((a) => a.showOnPdf.equals(1))
          ..limit(1))
        .getSingleOrNull();
    final effUpiId = (upiPdf?.upiId ?? '').trim().isNotEmpty
        ? upiPdf!.upiId!
        : (bankPdf?.upiId ?? '');
    final effUpiName = (upiPdf?.upiName ?? '').trim().isNotEmpty
        ? upiPdf!.upiName!
        : (bankPdf?.upiName ?? '');
    final effPayLink = (upiPdf?.paymentLink ?? '').trim().isNotEmpty
        ? upiPdf!.paymentLink!
        : (bankPdf?.paymentLink ?? '');
    await (update(businessInfos)..where((b) => b.id.equals(1))).write(
      BusinessInfosCompanion(
        bankName: Value(bankPdf?.bankName ?? ''),
        bankAccountName: Value(bankPdf?.bankAccountName ?? ''),
        bankAccountNo: Value(bankPdf?.bankAccountNo ?? ''),
        bankCode: Value(bankPdf?.bankCode ?? ''),
        bankExtra: Value(bankPdf?.bankExtra ?? ''),
        upiId: Value(effUpiId),
        upiName: Value(effUpiName),
        paymentLink: Value(effPayLink),
      ),
    );
  }

  /// Returns strictly the 1 active PDF Bank account fields and 1 active PDF UPI QR
  /// account fields (falling back to the PDF Bank account's linked UPI ID when no
  /// standalone UPI wallet is enabled for PDFs, or legacy `business_info` if no accounts exist).
  Future<Map<String, String>> getPdfPaymentDetails() async {
    final all = await select(cashAccounts).get();
    final active = all.where((a) => (a.isActive ?? 1) == 1).toList();
    final bankPdf = active
        .where((a) => _normAccountSubtype(a.accountSubtype, a.baseType) == 'bank' && (a.showOnPdf ?? 0) == 1)
        .firstOrNull;
    final upiPdf = active
        .where((a) => _normAccountSubtype(a.accountSubtype, a.baseType) == 'upi' && (a.showOnPdf ?? 0) == 1)
        .firstOrNull;
    if (all.isNotEmpty) {
      final effUpiId = (upiPdf?.upiId ?? '').trim().isNotEmpty
          ? (upiPdf!.upiId ?? '').trim()
          : (bankPdf?.upiId ?? '').trim();
      final effUpiName = (upiPdf?.upiName ?? '').trim().isNotEmpty
          ? (upiPdf!.upiName ?? '').trim()
          : (bankPdf?.upiName ?? '').trim();
      final effPayLink = (upiPdf?.paymentLink ?? '').trim().isNotEmpty
          ? (upiPdf!.paymentLink ?? '').trim()
          : (bankPdf?.paymentLink ?? '').trim();
      return {
        'bankName': (bankPdf?.bankName ?? '').trim(),
        'bankAccountName': (bankPdf?.bankAccountName ?? '').trim(),
        'bankAccountNo': (bankPdf?.bankAccountNo ?? '').trim(),
        'bankCode': (bankPdf?.bankCode ?? '').trim(),
        'bankExtra': (bankPdf?.bankExtra ?? '').trim(),
        'upiId': effUpiId,
        'upiName': effUpiName,
        'paymentLink': effPayLink,
      };
    }
    final biz = await (select(businessInfos)..where((b) => b.id.equals(1))).getSingleOrNull();
    return {
      'bankName': (biz?.bankName ?? '').trim(),
      'bankAccountName': (biz?.bankAccountName ?? '').trim(),
      'bankAccountNo': (biz?.bankAccountNo ?? '').trim(),
      'bankCode': (biz?.bankCode ?? '').trim(),
      'bankExtra': (biz?.bankExtra ?? '').trim(),
      'upiId': (biz?.upiId ?? '').trim(),
      'upiName': (biz?.upiName ?? '').trim(),
      'paymentLink': (biz?.paymentLink ?? '').trim(),
    };
  }

  Future<int> insertCashAccount({
    required String name,
    required String baseType,
    String? accountSubtype,
    double openingBalance = 0.0,
    String openingBalanceDate = '',
    String bankName = '',
    String bankAccountName = '',
    String bankAccountNo = '',
    String bankCode = '',
    String bankExtra = '',
    String upiId = '',
    String upiName = '',
    String paymentLink = '',
    bool showOnPdf = false,
    String notes = '',
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw Exception('Account name is required');
    final normSub = _normAccountSubtype(accountSubtype, baseType);
    final normBase = normSub == 'cash' ? 'cash' : 'bank';
    final effPdf = normSub != 'cash' && showOnPdf;
    return attachedDatabase.transaction(() async {
      if (effPdf) {
        await (update(cashAccounts)..where((a) => a.accountSubtype.equals(normSub)))
            .write(const CashAccountsCompanion(showOnPdf: Value(0)));
      }
      final id = await into(cashAccounts).insert(
        CashAccountsCompanion.insert(
          name: cleanName,
          baseType: Value(normBase),
          accountSubtype: Value(normSub),
          openingBalance: Value(openingBalance),
          openingBalanceDate: Value(openingBalanceDate.trim()),
          bankName: Value(bankName.trim()),
          bankAccountName: Value(bankAccountName.trim()),
          bankAccountNo: Value(bankAccountNo.trim()),
          bankCode: Value(bankCode.trim()),
          bankExtra: Value(bankExtra.trim()),
          upiId: Value(upiId.trim()),
          upiName: Value(upiName.trim()),
          paymentLink: Value(paymentLink.trim()),
          showOnPdf: Value(effPdf ? 1 : 0),
          isActive: const Value(1),
          notes: Value(notes.trim()),
        ),
      );
      if (effPdf) await _syncPdfPaymentFieldsToBusinessInfo();
      await into(auditLogs).insert(AuditLogsCompanion.insert(
        entityType: 'account',
        entityId: Value(id),
        action: 'create',
        summary: Value('Created $normSub account "$cleanName"'),
        createdAt: DateTime.now().toIso8601String(),
      ));
      return id;
    });
  }

  Future<void> updateCashAccount({
    required int id,
    required String name,
    required String baseType,
    String? accountSubtype,
    required double openingBalance,
    String openingBalanceDate = '',
    String bankName = '',
    String bankAccountName = '',
    String bankAccountNo = '',
    String bankCode = '',
    String bankExtra = '',
    String upiId = '',
    String upiName = '',
    String paymentLink = '',
    bool showOnPdf = false,
    bool isActive = true,
    String notes = '',
  }) async {
    final normSub = _normAccountSubtype(accountSubtype, baseType);
    final normBase = normSub == 'cash' ? 'cash' : 'bank';
    final effPdf = isActive && normSub != 'cash' && showOnPdf;
    await attachedDatabase.transaction(() async {
      if (effPdf) {
        await (update(cashAccounts)..where((a) => a.accountSubtype.equals(normSub)))
            .write(const CashAccountsCompanion(showOnPdf: Value(0)));
      }
      await (update(cashAccounts)..where((a) => a.id.equals(id))).write(
        CashAccountsCompanion(
          name: Value(name.trim()),
          baseType: Value(normBase),
          accountSubtype: Value(normSub),
          openingBalance: Value(openingBalance),
          openingBalanceDate: Value(openingBalanceDate.trim()),
          bankName: Value(bankName.trim()),
          bankAccountName: Value(bankAccountName.trim()),
          bankAccountNo: Value(bankAccountNo.trim()),
          bankCode: Value(bankCode.trim()),
          bankExtra: Value(bankExtra.trim()),
          upiId: Value(upiId.trim()),
          upiName: Value(upiName.trim()),
          paymentLink: Value(paymentLink.trim()),
          showOnPdf: Value(effPdf ? 1 : 0),
          isActive: Value(isActive ? 1 : 0),
          notes: Value(notes.trim()),
        ),
      );
      await _syncPdfPaymentFieldsToBusinessInfo();
    });
  }

  /// Atomically toggles `showOnPdf` for a Bank or UPI account (max 1 Bank + max 1 UPI).
  Future<void> setAccountShowOnPdf(int accountId, bool show) async {
    await attachedDatabase.transaction(() async {
      final row = await (select(cashAccounts)..where((a) => a.id.equals(accountId))).getSingleOrNull();
      if (row == null) return;
      final normSub = _normAccountSubtype(row.accountSubtype, row.baseType);
      if (normSub == 'cash') return;
      if (show && (row.isActive ?? 1) != 1) return;
      if (show) {
        await (update(cashAccounts)..where((a) => a.accountSubtype.equals(normSub)))
            .write(const CashAccountsCompanion(showOnPdf: Value(0)));
      }
      await (update(cashAccounts)..where((a) => a.id.equals(accountId)))
          .write(CashAccountsCompanion(showOnPdf: Value(show ? 1 : 0)));
      await _syncPdfPaymentFieldsToBusinessInfo();
    });
  }

  Future<void> deleteCashAccount(int id) async {
    await attachedDatabase.transaction(() async {
      await (delete(cashAccounts)..where((a) => a.id.equals(id))).go();
      await _syncPdfPaymentFieldsToBusinessInfo();
    });
  }

  /// Current Liability (A/R): net refundable customer security deposits held
  /// (`kind == 'deposit'` minus `'deposit_applied'`).
  Future<double> getSecurityDepositsHeld() async {
    final rows = await select(paymentLogs).get();
    double held = 0.0;
    for (final p in rows) {
      final k = (p.kind ?? 'payment').trim().toLowerCase();
      if (k == 'deposit') {
        held += p.amount;
      } else if (k == 'deposit_applied') {
        held -= p.amount.abs();
      }
    }
    return held < 0.0 ? 0.0 : held;
  }

  /// Current Asset (A/P mirror): net refundable security deposits paid to
  /// suppliers for hire-in rentals (`kind == 'deposit'` minus `'deposit_applied'`).
  Future<double> getSupplierDepositsPaid() async {
    await attachedDatabase.ensureVendorPaymentLogsTableExists();
    final rows = await select(vendorPaymentLogs).get();
    double paid = 0.0;
    for (final v in rows) {
      final k = (v.kind ?? 'payment').trim().toLowerCase();
      if (k == 'deposit') {
        paid += v.amount;
      } else if (k == 'deposit_applied') {
        paid -= v.amount.abs();
      }
    }
    return paid < 0.0 ? 0.0 : paid;
  }

  Future<({int deletedCount, List<String> attachmentPaths})> deleteExpense(int id) {
    return attachedDatabase.transaction(() async {
      final attRows = await (select(attachments)
            ..where((a) => a.entityType.equals('expense') & a.entityId.equals(id)))
          .get();
      final paths = attRows.map((a) => a.storedRelPath).where((p) => p.isNotEmpty).toList();
      await (delete(attachments)
            ..where((a) => a.entityType.equals('expense') & a.entityId.equals(id)))
          .go();
      final deleted = await (delete(expenses)..where((e) => e.id.equals(id))).go();
      return (deletedCount: deleted, attachmentPaths: paths);
    });
  }

  // ------------------------------------------
  // ACCOUNTS RECEIVABLE (A/R) PAYMENTS & BAD DEBT
  // ------------------------------------------

  Future<Map<String, List<Map<String, dynamic>>>> getPaymentLogsForGroups({
    required Set<int> orderIds,
    required Set<int> fallbackIds,
  }) async {
    if (orderIds.isEmpty && fallbackIds.isEmpty) return {};

    final rows = <Map<String, dynamic>>[];

    if (orderIds.isNotEmpty) {
      final result = await (select(paymentLogs)
            ..where((p) => p.orderId.isIn(orderIds))
            ..orderBy([(p) => OrderingTerm.asc(p.paidAt), (p) => OrderingTerm.asc(p.id)]))
          .get();
      rows.addAll(
        result.map((r) => {
              'id': r.id,
              'orderId': r.orderId,
              'fallbackRentalId': r.fallbackRentalId,
              'amount': r.amount,
              'method': r.method,
              'paidAt': r.paidAt,
            }),
      );
    }

    if (fallbackIds.isNotEmpty) {
      final result = await (select(paymentLogs)
            ..where((p) => p.fallbackRentalId.isIn(fallbackIds))
            ..orderBy([(p) => OrderingTerm.asc(p.paidAt), (p) => OrderingTerm.asc(p.id)]))
          .get();
      rows.addAll(
        result.map((r) => {
              'id': r.id,
              'orderId': r.orderId,
              'fallbackRentalId': r.fallbackRentalId,
              'amount': r.amount,
              'method': r.method,
              'paidAt': r.paidAt,
            }),
      );
    }

    rows.sort((a, b) {
      final byDate = (a['paidAt'] as String? ?? '').compareTo(b['paidAt'] as String? ?? '');
      if (byDate != 0) return byDate;
      return ((a['id'] as int?) ?? 0).compareTo((b['id'] as int?) ?? 0);
    });

    final map = <String, List<Map<String, dynamic>>>{};
    for (final r in rows) {
      final orderId = r['orderId'] as int?;
      final fallbackId = r['fallbackRentalId'] as int?;
      final key = orderId != null ? 'o:$orderId' : 'f:$fallbackId';
      map.putIfAbsent(key, () => []).add(r);
    }
    return map;
  }

  Future<List<Map<String, dynamic>>> getPaymentHistory({
    String search = '',
    String type = 'All',
    int? orderId,
    int? fallbackRentalId,
  }) async {
    final where = <String>[];
    final vars = <Variable<Object>>[];

    if (orderId != null) {
      where.add('p.orderId = ?');
      vars.add(Variable.withInt(orderId));
    } else if (fallbackRentalId != null) {
      where.add('p.fallbackRentalId = ?');
      vars.add(Variable.withInt(fallbackRentalId));
    }

    if (type == 'Payment') {
      where.add(
        "(LOWER(TRIM(COALESCE(p.method, ''))) NOT IN ('credit note', 'debit note') "
        "AND (p.amount > 0 OR (p.amount = 0 AND (COALESCE(p.discount, 0) > 0 OR COALESCE(p.roundOff, 0) != 0))))",
      );
    }
    if (type == 'Refund') {
      where.add("p.amount < 0 AND LOWER(TRIM(COALESCE(p.method, ''))) NOT IN ('credit note', 'debit note')");
    }
    if (type == 'CN / DN') {
      where.add("LOWER(TRIM(COALESCE(p.method, ''))) IN ('credit note', 'debit note')");
    }

    final s = search.trim();
    if (s.isNotEmpty) {
      const matchSql =
          "(COALESCE(o.customerName, r.contractor, '') LIKE ? "
          "OR COALESCE(o.proformaNumber, '') LIKE ? "
          "OR COALESCE(o.invoiceNumber, '') LIKE ? "
          "OR COALESCE(o.customerRefNo, '') LIKE ? "
          "OR COALESCE(p.method, '') LIKE ? "
          "OR COALESCE(p.batchId, '') LIKE ? "
          "OR COALESCE(p.referenceNo, '') LIKE ? "
          "OR COALESCE(p.notes, '') LIKE ? "
          "OR COALESCE(ca.name, '') LIKE ? "
          "OR CAST(COALESCE(p.orderId, p.fallbackRentalId) AS TEXT) LIKE ?)";
      const siblingMatchSql =
          "(COALESCE(p.batchId, '') != '' AND p.batchId IN ("
          "SELECT DISTINCT p3.batchId FROM payment_logs p3 "
          "LEFT JOIN orders o3 ON p3.orderId = o3.id "
          "LEFT JOIN rentals r3 ON p3.fallbackRentalId = r3.id "
          "LEFT JOIN cash_accounts ca3 ON p3.cashAccountId = ca3.id "
          "WHERE COALESCE(p3.batchId, '') != '' AND ("
          "COALESCE(o3.customerName, r3.contractor, '') LIKE ? "
          "OR COALESCE(o3.proformaNumber, '') LIKE ? "
          "OR COALESCE(o3.invoiceNumber, '') LIKE ? "
          "OR COALESCE(o3.customerRefNo, '') LIKE ? "
          "OR COALESCE(p3.method, '') LIKE ? "
          "OR COALESCE(p3.batchId, '') LIKE ? "
          "OR COALESCE(p3.referenceNo, '') LIKE ? "
          "OR COALESCE(p3.notes, '') LIKE ? "
          "OR COALESCE(ca3.name, '') LIKE ? "
          "OR CAST(COALESCE(p3.orderId, p3.fallbackRentalId) AS TEXT) LIKE ?)))";
      where.add('($matchSql OR $siblingMatchSql)');
      vars.addAll(List.filled(20, Variable.withString('%$s%')));
    }

    final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = await customSelect(
      "SELECT p.id, p.orderId, p.fallbackRentalId, p.amount, COALESCE(p.discount, 0) AS discount, COALESCE(p.roundOff, 0) AS roundOff, p.method, p.paidAt, "
      "COALESCE(p.batchId, '') AS batchId, COALESCE(p.referenceNo, '') AS referenceNo, COALESCE(p.notes, '') AS notes, "
      "p.cashAccountId, COALESCE(ca.name, '') AS cashAccountName, "
      "COALESCE(o.customerName, r.contractor, '') AS customerName, "
      "COALESCE(c.phone, '') AS partyPhone, COALESCE(c.email, '') AS partyEmail, "
      "COALESCE(c.address, '') AS partyAddress, COALESCE(c.taxRegNo, '') AS partyTaxRegNo, "
      "COALESCE(o.proformaNumber, '') AS proformaNumber, COALESCE(o.invoiceNumber, '') AS invoiceNumber, COALESCE(o.customerRefNo, '') AS customerRefNo, "
      "COALESCE(o.createdDate, r.checkoutDate, '') AS baseDate, "
      "COALESCE(r.isCancelled, (SELECT MAX(isCancelled) FROM rentals WHERE orderId = p.orderId), 0) AS isCancelled, "
      "(SELECT MIN(id) FROM payment_logs p2 WHERE COALESCE(p2.orderId, -1) = COALESCE(p.orderId, -1) AND COALESCE(p2.fallbackRentalId, -1) = COALESCE(p.fallbackRentalId, -1)) AS firstLogId "
      "FROM payment_logs p "
      "LEFT JOIN orders o ON p.orderId = o.id "
      "LEFT JOIN rentals r ON p.fallbackRentalId = r.id "
      "LEFT JOIN customers c ON COALESCE(o.customerId, r.customerId) = c.id "
      "LEFT JOIN cash_accounts ca ON p.cashAccountId = ca.id "
      "$whereSql "
      "ORDER BY p.paidAt DESC, p.id DESC",
      variables: vars,
      readsFrom: {paymentLogs, orders, rentals, customers, cashAccounts},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<int?> addPaymentToRentalGroup(
    int firstId,
    double amount,
    bool isFull,
    List<int> allIds, {
    String paymentMethod = '',
    double discountAmount = 0.0,
    double roundOff = 0.0,
    String? paidAt,
    String batchId = '',
    String referenceNo = '',
    String notes = '',
    int? cashAccountId,
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      int? insertedLogId;
      final head = await (select(rentals)..where((r) => r.id.equals(firstId)))
          .getSingleOrNull();
      final orderId = head?.orderId;

      if (amount.abs() > 0.0001 || discountAmount > 0.0001 || roundOff.abs() > 0.0001) {
        final effectivePaidAt = paidAt ?? dbIsoNow();
        final resolvedBatchId = await attachedDatabase.ordersDao.generatePaymentVoucherId(
          isVendor: false,
          paidAt: effectivePaidAt,
          isRefund: amount < -0.0001,
          customBatchId: batchId,
        );
        insertedLogId = await into(paymentLogs).insert(
          PaymentLogsCompanion.insert(
            orderId: Value(orderId),
            fallbackRentalId: Value(orderId == null ? firstId : null),
            amount: amount,
            method: Value(paymentMethod),
            paidAt: Value(effectivePaidAt),
            batchId: Value(resolvedBatchId),
            referenceNo: Value(referenceNo),
            notes: Value(notes.trim()),
            cashAccountId: Value(cashAccountId),
            discount: Value(discountAmount > 0.0001 ? discountAmount : 0.0),
            roundOff: Value(roundOff.abs() > 0.0001 ? roundOff : 0.0),
          ),
        );
      }

      if (head != null) {
        await (update(rentals)..where((r) => r.id.equals(firstId))).write(
          RentalsCompanion(
            advanceDeposit: Value((head.advanceDeposit ?? 0.0) + amount),
            discount: Value((head.discount ?? 0.0) + discountAmount),
            roundOff: Value((head.roundOff ?? 0.0) + roundOff),
            paymentMethod: Value(paymentMethod),
          ),
        );
      }

      await attachedDatabase.ordersDao.syncGroupSettlement(
        orderId: orderId,
        rentalId: firstId,
        isSettledFn: isSettledFn,
      );
      return insertedLogId;
    });
  }

  Future<({String batchId, List<int> logIds})> recordBulkOrderPayment({
    required List<Map<String, dynamic>> allocations,
    required String paymentMethod,
    required String paidAt,
    String referenceNo = '',
    String notes = '',
    int? cashAccountId,
    String customBatchId = '',
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      final batchId = await attachedDatabase.ordersDao.generatePaymentVoucherId(
        isVendor: false,
        paidAt: paidAt,
        customBatchId: customBatchId,
      );
      final logIds = <int>[];

      for (final alloc in allocations) {
        final firstId = alloc['firstId'] as int;
        final amount = (alloc['amount'] as num).toDouble();
        final disc = (alloc['discount'] as num?)?.toDouble() ?? 0.0;
        final ro = (alloc['roundOff'] as num?)?.toDouble() ?? 0.0;
        final isFull = alloc['isFull'] as bool? ?? false;
        if (amount.abs() <= 0.0001 && disc <= 0.0001 && ro.abs() <= 0.0001 && !isFull) {
          continue;
        }

        final head = await (select(rentals)..where((r) => r.id.equals(firstId)))
            .getSingleOrNull();
        final orderId = head?.orderId;
        if (amount.abs() > 0.0001 || disc > 0.0001 || ro.abs() > 0.0001) {
          final id = await into(paymentLogs).insert(
            PaymentLogsCompanion.insert(
              orderId: Value(orderId),
              fallbackRentalId: Value(orderId == null ? firstId : null),
              amount: amount,
              method: Value(paymentMethod),
              paidAt: Value(paidAt),
              batchId: Value(batchId),
              referenceNo: Value(referenceNo),
              notes: Value(notes.trim()),
              cashAccountId: Value(cashAccountId),
              discount: Value(disc > 0.0001 ? disc : 0.0),
              roundOff: Value(ro.abs() > 0.0001 ? ro : 0.0),
            ),
          );
          logIds.add(id);
        }

        if (head != null) {
          await (update(rentals)..where((r) => r.id.equals(firstId))).write(
            RentalsCompanion(
              advanceDeposit: Value((head.advanceDeposit ?? 0.0) + amount),
              discount: Value((head.discount ?? 0.0) + disc),
              roundOff: Value((head.roundOff ?? 0.0) + ro),
              paymentMethod: Value(paymentMethod),
            ),
          );
        }
        await attachedDatabase.ordersDao.syncGroupSettlement(
          orderId: orderId,
          rentalId: firstId,
          isSettledFn: isSettledFn,
        );
      }

      return (batchId: batchId, logIds: logIds);
    });
  }

  Future<({int deletedCount, List<String> attachmentPaths})> deleteOrderPaymentLog(
    int logId, {
    bool deleteWholeBatch = false,
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      final target = await (select(paymentLogs)..where((p) => p.id.equals(logId)))
          .getSingleOrNull();
      if (target == null) return (deletedCount: 0, attachmentPaths: <String>[]);

      final batchId = (target.batchId ?? '').trim();
      final logsToDelete = (deleteWholeBatch && batchId.isNotEmpty)
          ? await (select(paymentLogs)..where((p) => p.batchId.equals(batchId))).get()
          : [target];

      final Map<String, ({int? orderId, int? fallbackId, double sumAmt, double sumDisc, double sumRoundOff, double sumRecovery})> affected = {};
      final Set<int> touchedCnOrderIds = {};
      for (final row in logsToDelete) {
        final isCreditNoteRow = dbIsNonCashNoteMethod(row.method);
        if (isCreditNoteRow) {
          // Reverse the matching non-cash note_allocations entry without touching advanceDeposit
          final noteNo = (row.referenceNo ?? '').trim();
          final targetId = row.orderId;
          final absAmt = row.amount.abs();
          if (targetId != null && absAmt > 0.009) {
            final matchingNote = noteNo.isNotEmpty
                ? await (select(creditDebitNotes)
                      ..where((n) => n.side.equals('AR') & n.noteNumber.equals(noteNo)))
                    .getSingleOrNull()
                : null;
            final allocRows = await (select(noteAllocations)
                  ..where((a) =>
                      a.targetDocType.equals('order') &
                      a.targetDocId.equals(targetId) &
                      (matchingNote != null ? a.noteId.equals(matchingNote.id) : const Constant(true))))
                .get();
            final toRemove = allocRows.where((a) => (a.amount - absAmt).abs() <= 0.01).toList();
            if (toRemove.isNotEmpty) {
              await (delete(noteAllocations)..where((a) => a.id.equals(toRemove.last.id))).go();
            }
            touchedCnOrderIds.add(targetId);
          }
          continue;
        }
        // Detect CN cash-refund rows (negative cash/bank row tied to an issued A/R Credit Note)
        final refNo = (row.referenceNo ?? '').trim();
        if (row.amount < -0.009 && refNo.isNotEmpty && row.orderId != null) {
          final cn = await (select(creditDebitNotes)
                ..where((n) =>
                    n.side.equals('AR') &
                    n.noteNumber.equals(refNo) &
                    n.sourceDocId.equals(row.orderId!)))
              .getSingleOrNull();
          if (cn != null && (cn.refundedAmount ?? 0.0) > 0.009) {
            final nextRef = ((cn.refundedAmount ?? 0.0) - row.amount.abs())
                .clamp(0.0, double.infinity);
            await (update(creditDebitNotes)..where((n) => n.id.equals(cn.id))).write(
              CreditDebitNotesCompanion(
                refundedAmount: Value(double.parse(nextRef.toStringAsFixed(2))),
              ),
            );
            continue; // Do NOT touch rentals.advanceDeposit for a CN cash refund
          }
        }
        final oid = row.orderId;
        final fid = row.fallbackRentalId;
        final amt = row.amount;
        final disc = row.discount ?? 0.0;
        final ro = row.roundOff ?? 0.0;
        final isRec = (row.isRecovery ?? 0) == 1;
        final key = oid != null ? 'o:$oid' : 'f:${fid ?? 0}';
        final prev = affected[key];
        affected[key] = (
          orderId: oid,
          fallbackId: fid,
          sumAmt: (prev?.sumAmt ?? 0.0) + amt,
          sumDisc: (prev?.sumDisc ?? 0.0) + disc,
          sumRoundOff: (prev?.sumRoundOff ?? 0.0) + ro,
          sumRecovery: (prev?.sumRecovery ?? 0.0) + (isRec ? amt : 0.0),
        );
      }

      final ids = logsToDelete.map((r) => r.id).toList();
      final attRows = await (select(attachments)
            ..where((a) => a.entityType.equals('payment_log') & a.entityId.isIn(ids)))
          .get();
      final relPathsToDelete =
          attRows.map((a) => a.storedRelPath).where((p) => p.isNotEmpty).toList();

      await (delete(attachments)
            ..where((a) => a.entityType.equals('payment_log') & a.entityId.isIn(ids)))
          .go();
      await (delete(paymentLogs)..where((p) => p.id.isIn(ids))).go();

      for (final entry in affected.values) {
        int? headId;
        if (entry.orderId != null) {
          final head = await (select(rentals)
                ..where((r) => r.orderId.equals(entry.orderId!))
                ..orderBy([(r) => OrderingTerm.asc(r.id)])
                ..limit(1))
              .getSingleOrNull();
          headId = head?.id;
        } else {
          headId = entry.fallbackId;
        }
        if (headId == null) continue;

        final remLog = entry.orderId != null
            ? (await (select(paymentLogs)
                  ..where((p) => p.orderId.equals(entry.orderId!))
                  ..orderBy([(p) => OrderingTerm.desc(p.id)]))
                .get()).where((p) => !dbIsNonCashNoteMethod(p.method)).firstOrNull
            : (await (select(paymentLogs)
                  ..where((p) => p.fallbackRentalId.equals(headId!))
                  ..orderBy([(p) => OrderingTerm.desc(p.id)]))
                .get()).where((p) => !dbIsNonCashNoteMethod(p.method)).firstOrNull;
        final lastMethod = remLog?.method ?? '';

        final headRow = await (select(rentals)..where((r) => r.id.equals(headId!)))
            .getSingleOrNull();
        if (headRow != null) {
          await (update(rentals)..where((r) => r.id.equals(headId!))).write(
            RentalsCompanion(
              advanceDeposit: Value((headRow.advanceDeposit ?? 0.0) - entry.sumAmt),
              badDebt: Value((headRow.badDebt ?? 0.0) + entry.sumRecovery),
              discount: Value(((headRow.discount ?? 0.0) - entry.sumDisc).clamp(0.0, double.infinity)),
              roundOff: Value((headRow.roundOff ?? 0.0) - entry.sumRoundOff),
              paymentMethod: Value(lastMethod),
            ),
          );
        }

        await attachedDatabase.ordersDao.syncGroupSettlement(
          orderId: entry.orderId,
          rentalId: entry.orderId == null ? headId : null,
          isSettledFn: isSettledFn,
        );
        if (entry.orderId != null) touchedCnOrderIds.remove(entry.orderId);
      }

      for (final oid in touchedCnOrderIds) {
        await attachedDatabase.ordersDao.syncGroupSettlement(
          orderId: oid,
          isSettledFn: isSettledFn,
        );
      }
      return (deletedCount: ids.length, attachmentPaths: relPathsToDelete);
    });
  }

  Future<void> writeOffBadDebt(
    int firstId,
    double amount,
    List<int> allIds, {
    bool markSettled = true,
    double? maxAllowedBalance,
  }) {
    if (!amount.isFinite || amount <= 0.009) {
      throw ArgumentError.value(amount, 'amount', 'Write-off amount must be greater than zero.');
    }
    if (maxAllowedBalance != null && amount > maxAllowedBalance + 0.01) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Write-off amount (${amount.toStringAsFixed(2)}) exceeds open balance (${maxAllowedBalance.toStringAsFixed(2)}).',
      );
    }
    return attachedDatabase.transaction(() async {
      final head = await (select(rentals)..where((r) => r.id.equals(firstId)))
          .getSingleOrNull();
      if (head != null) {
        await (update(rentals)..where((r) => r.id.equals(firstId))).write(
          RentalsCompanion(badDebt: Value(dbRoundMoney((head.badDebt ?? 0.0) + amount))),
        );
      }
      if (markSettled && allIds.isNotEmpty) {
        await (update(rentals)..where((r) => r.id.isIn(allIds))).write(
          const RentalsCompanion(isSettled: Value(1)),
        );
      }
    });
  }

  Future<int> recoverBadDebt(
    int firstId,
    double amount,
    String method, {
    String? paidAt,
    String referenceNo = '',
    int? cashAccountId,
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      final head = await (select(rentals)..where((r) => r.id.equals(firstId)))
          .getSingleOrNull();
      final orderId = head?.orderId;
      final curBadDebt = head?.badDebt ?? 0.0;
      if (amount <= 0.009) {
        throw Exception('Recovery amount must be greater than zero.');
      }
      if (head != null && amount > curBadDebt + 0.01) {
        throw Exception('Recovery amount cannot exceed written-off bad debt (${curBadDebt.toStringAsFixed(2)}).');
      }

      final effectivePaidAt = paidAt ?? dbIsoNow();
      final voucherId = await attachedDatabase.ordersDao.generatePaymentVoucherId(
        isVendor: false,
        paidAt: effectivePaidAt,
      );
      final logId = await into(paymentLogs).insert(
        PaymentLogsCompanion.insert(
          orderId: Value(orderId),
          fallbackRentalId: Value(orderId == null ? firstId : null),
          amount: amount,
          method: Value(method),
          paidAt: Value(effectivePaidAt),
          batchId: Value(voucherId),
          referenceNo: Value(referenceNo),
          cashAccountId: Value(cashAccountId),
          isRecovery: const Value(1),
        ),
      );

      if (head != null) {
        await (update(rentals)..where((r) => r.id.equals(firstId))).write(
          RentalsCompanion(
            badDebt: Value((curBadDebt - amount).clamp(0.0, double.infinity)),
            advanceDeposit: Value((head.advanceDeposit ?? 0.0) + amount),
          ),
        );
      }
      await attachedDatabase.ordersDao.syncGroupSettlement(
        orderId: orderId,
        rentalId: firstId,
        isSettledFn: isSettledFn,
      );
      return logId;
    });
  }

  Future<List<Map<String, dynamic>>> getBadDebtRecoveries() async {
    final rows = await customSelect(
      '''
      SELECT p.id, p.orderId, p.fallbackRentalId, p.amount, p.method, p.paidAt,
             COALESCE(p.referenceNo, '') AS referenceNo,
             COALESCE(p.isRecovery, 0) AS isRecovery,
             COALESCE(o.proformaNumber, '') AS proformaNumber,
             COALESCE(o.invoiceNumber, r.invoiceNumber, '') AS invoiceNumber,
             COALESCE(o.customerRefNo, '') AS customerRefNo,
             COALESCE(o.orderType, r.orderType, 'rental') AS orderType,
             COALESCE(o.customerName, r.contractor, 'Unknown') AS contractor,
             COALESCE(r.phone, '') AS phone,
             COALESCE(r.phone2, '') AS phone2,
             COALESCE(r.customerId, o.customerId) AS customerId,
             COALESCE(r.id, p.fallbackRentalId) AS rentalId
      FROM payment_logs p
      LEFT JOIN orders o ON p.orderId = o.id
      LEFT JOIN rentals r ON r.id = COALESCE(
        p.fallbackRentalId,
        (SELECT MIN(id) FROM rentals r2 WHERE r2.orderId = p.orderId)
      )
      WHERE COALESCE(p.isRecovery, 0) = 1
      ORDER BY p.paidAt DESC, p.id DESC
      ''',
      readsFrom: {paymentLogs, orders, rentals},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<({bool reversed, List<String> attachmentPaths})> reverseBadDebtRecovery(
    int logId, {
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      final log = await (select(paymentLogs)..where((p) => p.id.equals(logId)))
          .getSingleOrNull();
      if (log == null || (log.isRecovery ?? 0) != 1) {
        return (reversed: false, attachmentPaths: const <String>[]);
      }

      int? targetRentalId = log.fallbackRentalId;
      if (targetRentalId == null && log.orderId != null) {
        final lines = await (select(rentals)
              ..where((r) => r.orderId.equals(log.orderId!))
              ..orderBy([(r) => OrderingTerm.asc(r.id)])
              ..limit(1))
            .get();
        if (lines.isNotEmpty) targetRentalId = lines.first.id;
      }

      if (targetRentalId != null) {
        final head = await (select(rentals)..where((r) => r.id.equals(targetRentalId!)))
            .getSingleOrNull();
        if (head != null) {
          await (update(rentals)..where((r) => r.id.equals(targetRentalId!))).write(
            RentalsCompanion(
              badDebt: Value((head.badDebt ?? 0.0) + log.amount),
              advanceDeposit: Value((head.advanceDeposit ?? 0.0) - log.amount),
            ),
          );
        }
      }

      final attRows = await (select(attachments)
            ..where((a) => a.entityType.equals('payment_log') & a.entityId.equals(logId)))
          .get();
      final paths = attRows.map((a) => a.storedRelPath).where((p) => p.isNotEmpty).toList();
      await (delete(attachments)
            ..where((a) => a.entityType.equals('payment_log') & a.entityId.equals(logId)))
          .go();
      await (delete(paymentLogs)..where((p) => p.id.equals(logId))).go();

      if (targetRentalId != null) {
        await attachedDatabase.ordersDao.syncGroupSettlement(
          orderId: log.orderId,
          rentalId: targetRentalId,
          isSettledFn: isSettledFn,
        );
      }
      return (reversed: true, attachmentPaths: paths);
    });
  }

  // ------------------------------------------
  // ACCOUNTS PAYABLE (A/P) PAYMENTS
  // ------------------------------------------

  Future<String?> getFirstVendorPaymentMethod(int poId) async {
    await attachedDatabase.ensureVendorPaymentLogsTableExists();
    final row = await (select(vendorPaymentLogs)
          ..where((v) => v.poId.equals(poId))
          ..orderBy([(v) => OrderingTerm.asc(v.id)])
          ..limit(1))
        .getSingleOrNull();
    return row?.method;
  }

  Future<List<Map<String, dynamic>>> getVendorPaymentLogsForPo(int poId) async {
    await attachedDatabase.ensureVendorPaymentLogsTableExists();
    final rows = await (select(vendorPaymentLogs)
          ..where((v) => v.poId.equals(poId))
          ..orderBy([(v) => OrderingTerm.asc(v.id)]))
        .get();
    return rows.map((v) => v.toJson()).toList();
  }

  Future<List<Map<String, dynamic>>> getVendorPaymentHistory({
    String? poNumber,
    int? poId,
  }) async {
    await attachedDatabase.ensureVendorPaymentLogsTableExists();
    String where = '';
    final vars = <Variable<Object>>[];
    if (poNumber != null && poNumber.isNotEmpty) {
      where = 'WHERE po.poNumber = ?';
      vars.add(Variable.withString(poNumber));
    } else if (poId != null) {
      where = 'WHERE po.id = ?';
      vars.add(Variable.withInt(poId));
    }

    final rows = await customSelect(
      '''
      SELECT v.*, COALESCE(v.notes, '') as notes, COALESCE(ca.name, '') as cashAccountName,
             po.poNumber, COALESCE(po.billNumber, '') as billNumber, COALESCE(po.vendorOrderRef, '') as vendorOrderRef, po.isCancelled,
             COALESCE(po.isReceived, 1) as isReceived, COALESCE(po.orderType, 'purchase') as orderType,
             c.name as supplierName,
             COALESCE(c.phone, '') as partyPhone, COALESCE(c.email, '') as partyEmail,
             COALESCE(c.address, '') as partyAddress, COALESCE(c.taxRegNo, '') as partyTaxRegNo,
             (SELECT MIN(id) FROM vendor_payment_logs v2 WHERE v2.poId = v.poId) AS firstLogId
      FROM vendor_payment_logs v
      JOIN purchase_orders po ON v.poId = po.id
      LEFT JOIN customers c ON po.supplierId = c.id
      LEFT JOIN cash_accounts ca ON v.cashAccountId = ca.id
      $where
      ORDER BY v.paidAt DESC, v.id DESC
      ''',
      variables: vars,
      readsFrom: {vendorPaymentLogs, purchaseOrders, customers, cashAccounts},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<int?> recordPOPayment(
    int poId,
    double amount,
    String method,
    String date, {
    double discountAmount = 0.0,
    double roundOff = 0.0,
    String batchId = '',
    String referenceNo = '',
    String notes = '',
    int? cashAccountId,
  }) {
    return attachedDatabase.transaction(() async {
      int? insertedLogId;
      final po = await (select(purchaseOrders)..where((p) => p.id.equals(poId)))
          .getSingleOrNull();
      if (amount.abs() > 0.0001 || discountAmount > 0.0001 || roundOff.abs() > 0.0001) {
        await attachedDatabase.ensureVendorPaymentLogsTableExists();
        final resolvedBatchId = await attachedDatabase.ordersDao.generatePaymentVoucherId(
          isVendor: true,
          paidAt: date,
          isRefund: amount < -0.0001,
          customBatchId: batchId,
        );
        insertedLogId = await into(vendorPaymentLogs).insert(
          VendorPaymentLogsCompanion.insert(
            poId: poId,
            amount: amount,
            method: method,
            paidAt: date,
            batchId: Value(resolvedBatchId),
            referenceNo: Value(referenceNo),
            notes: Value(notes.trim()),
            cashAccountId: Value(cashAccountId),
            discount: Value(discountAmount > 0.0001 ? discountAmount : 0.0),
            roundOff: Value(roundOff.abs() > 0.0001 ? roundOff : 0.0),
          ),
        );
      }

      if (po != null) {
        // Keep po.grandTotal & pre-bill po.discount strictly immutable after receipt;
        // post-bill settlement discounts live exclusively in vendor_payment_logs.discount.
        await (update(purchaseOrders)..where((p) => p.id.equals(poId))).write(
          PurchaseOrdersCompanion(
            amountPaid: amount.abs() > 0.0001
                ? Value((po.amountPaid ?? 0.0) + amount)
                : const Value.absent(),
            roundOff: roundOff.abs() > 0.0001
                ? Value((po.roundOff ?? 0.0) + roundOff)
                : const Value.absent(),
          ),
        );
      }
      return insertedLogId;
    });
  }

  Future<({String batchId, List<int> logIds})> recordBulkPOPayment({
    required List<Map<String, dynamic>> allocations,
    required String method,
    required String paidAt,
    String referenceNo = '',
    String notes = '',
    int? cashAccountId,
    String customBatchId = '',
  }) {
    return attachedDatabase.transaction(() async {
      await attachedDatabase.ensureVendorPaymentLogsTableExists();
      final batchId = await attachedDatabase.ordersDao.generatePaymentVoucherId(
        isVendor: true,
        paidAt: paidAt,
        customBatchId: customBatchId,
      );
      final logIds = <int>[];

      for (final alloc in allocations) {
        final poId = alloc['poId'] as int;
        final amount = (alloc['amount'] as num).toDouble();
        final disc = (alloc['discount'] as num?)?.toDouble() ?? 0.0;
        final ro = (alloc['roundOff'] as num?)?.toDouble() ?? 0.0;
        if (amount.abs() <= 0.0001 && disc <= 0.0001 && ro.abs() <= 0.0001) continue;

        final id = await into(vendorPaymentLogs).insert(
          VendorPaymentLogsCompanion.insert(
            poId: poId,
            amount: amount,
            method: method,
            paidAt: paidAt,
            batchId: Value(batchId),
            referenceNo: Value(referenceNo),
            notes: Value(notes.trim()),
            cashAccountId: Value(cashAccountId),
            discount: Value(disc > 0.0001 ? disc : 0.0),
            roundOff: Value(ro.abs() > 0.0001 ? ro : 0.0),
          ),
        );
        logIds.add(id);

        final po = await (select(purchaseOrders)..where((p) => p.id.equals(poId)))
            .getSingleOrNull();
        if (po != null) {
          // Keep po.grandTotal & pre-bill po.discount strictly immutable after receipt;
          // post-bill settlement discounts live exclusively in vendor_payment_logs.discount.
          await (update(purchaseOrders)..where((p) => p.id.equals(poId))).write(
            PurchaseOrdersCompanion(
              amountPaid: amount.abs() > 0.0001
                  ? Value((po.amountPaid ?? 0.0) + amount)
                  : const Value.absent(),
              roundOff: ro.abs() > 0.0001
                  ? Value((po.roundOff ?? 0.0) + ro)
                  : const Value.absent(),
            ),
          );
        }
      }
      return (batchId: batchId, logIds: logIds);
    });
  }

  Future<({int deletedCount, List<String> attachmentPaths})> deleteVendorPaymentLog(
    int logId, {
    bool deleteWholeBatch = false,
  }) {
    return attachedDatabase.transaction(() async {
      await attachedDatabase.ensureVendorPaymentLogsTableExists();
      final target = await (select(vendorPaymentLogs)..where((v) => v.id.equals(logId)))
          .getSingleOrNull();
      if (target == null) return (deletedCount: 0, attachmentPaths: <String>[]);

      final batchId = (target.batchId ?? '').trim();
      final logsToDelete = (deleteWholeBatch && batchId.isNotEmpty)
          ? await (select(vendorPaymentLogs)..where((v) => v.batchId.equals(batchId))).get()
          : [target];

      final Map<int, ({double amt, double disc, double ro})> byPo = {};
      for (final row in logsToDelete) {
        final isDebitNoteRow = dbIsNonCashNoteMethod(row.method);
        if (isDebitNoteRow) {
          // Reverse the matching non-cash note_allocations entry without touching amountPaid
          final noteNo = (row.referenceNo ?? '').trim();
          final targetId = row.poId;
          final absAmt = row.amount.abs();
          if (absAmt > 0.009) {
            final matchingNote = noteNo.isNotEmpty
                ? await (select(creditDebitNotes)
                      ..where((n) => n.side.equals('AP') & n.noteNumber.equals(noteNo)))
                    .getSingleOrNull()
                : null;
            final allocRows = await (select(noteAllocations)
                  ..where((a) =>
                      a.targetDocType.equals('purchase_order') &
                      a.targetDocId.equals(targetId) &
                      (matchingNote != null ? a.noteId.equals(matchingNote.id) : const Constant(true))))
                .get();
            final toRemove = allocRows.where((a) => (a.amount - absAmt).abs() <= 0.01).toList();
            if (toRemove.isNotEmpty) {
              await (delete(noteAllocations)..where((a) => a.id.equals(toRemove.last.id))).go();
            }
          }
          continue;
        }
        // Detect DN cash-refund rows (negative cash/bank row tied to an issued A/P Debit Note)
        final refNo = (row.referenceNo ?? '').trim();
        if (row.amount < -0.009 && refNo.isNotEmpty) {
          final dn = await (select(creditDebitNotes)
                ..where((n) =>
                    n.side.equals('AP') &
                    n.noteNumber.equals(refNo) &
                    n.sourceDocId.equals(row.poId)))
              .getSingleOrNull();
          if (dn != null && (dn.refundedAmount ?? 0.0) > 0.009) {
            final nextRef = ((dn.refundedAmount ?? 0.0) - row.amount.abs())
                .clamp(0.0, double.infinity);
            await (update(creditDebitNotes)..where((n) => n.id.equals(dn.id))).write(
              CreditDebitNotesCompanion(
                refundedAmount: Value(double.parse(nextRef.toStringAsFixed(2))),
              ),
            );
            continue; // Do NOT touch purchase_orders.amountPaid for a DN cash refund
          }
        }
        final poId = row.poId;
        final amt = row.amount;
        final disc = row.discount ?? 0.0;
        final ro = row.roundOff ?? 0.0;
        final prev = byPo[poId];
        byPo[poId] = (
          amt: (prev?.amt ?? 0.0) + amt,
          disc: (prev?.disc ?? 0.0) + disc,
          ro: (prev?.ro ?? 0.0) + ro,
        );
      }

      final ids = logsToDelete.map((r) => r.id).toList();
      final attRows = await (select(attachments)
            ..where((a) =>
                a.entityType.equals('vendor_payment_log') & a.entityId.isIn(ids)))
          .get();
      final relPathsToDelete =
          attRows.map((a) => a.storedRelPath).where((p) => p.isNotEmpty).toList();

      await (delete(attachments)
            ..where((a) =>
                a.entityType.equals('vendor_payment_log') & a.entityId.isIn(ids)))
          .go();
      await (delete(vendorPaymentLogs)..where((v) => v.id.isIn(ids))).go();

      for (final e in byPo.entries) {
        final po = await (select(purchaseOrders)..where((p) => p.id.equals(e.key)))
            .getSingleOrNull();
        if (po != null) {
          await (update(purchaseOrders)..where((p) => p.id.equals(e.key))).write(
            PurchaseOrdersCompanion(
              amountPaid: Value((po.amountPaid ?? 0.0) - e.value.amt),
              roundOff: Value((po.roundOff ?? 0.0) - e.value.ro),
            ),
          );
        }
      }
      return (deletedCount: ids.length, attachmentPaths: relPathsToDelete);
    });
  }

  // ------------------------------------------
  // VERIFIED ATTACHMENTS & MEDIA VAULT
  // ------------------------------------------

  Future<List<Map<String, dynamic>>> getAllAttachments() async {
    final rows = await select(attachments).get();
    return rows.map((a) => a.toJson()).toList();
  }

  Future<int> insertAttachment(AttachmentsCompanion row) {
    return into(attachments).insert(row);
  }

  Future<List<Map<String, dynamic>>> getAttachmentsForEntityRows(
    String entityType,
    int entityId,
  ) async {
    final rows = await (select(attachments)
          ..where((a) => a.entityType.equals(entityType) & a.entityId.equals(entityId))
          ..orderBy([(a) => OrderingTerm.desc(a.id)]))
        .get();
    return rows.map((a) => a.toJson()).toList();
  }

  Future<Map<int, int>> getAttachmentCountsByEntity(String entityType) async {
    final countExp = attachments.id.count();
    final q = selectOnly(attachments)
      ..addColumns([attachments.entityId, countExp])
      ..where(attachments.entityType.equals(entityType))
      ..groupBy([attachments.entityId]);
    final rows = await q.get();
    final map = <int, int>{};
    for (final r in rows) {
      final id = r.read(attachments.entityId);
      final c = r.read(countExp) ?? 0;
      if (id != null && c > 0) map[id] = c;
    }
    return map;
  }

  Future<String?> deleteAttachmentById(int attachmentId) async {
    final row = await (select(attachments)..where((a) => a.id.equals(attachmentId)))
        .getSingleOrNull();
    if (row == null) return null;
    await (delete(attachments)..where((a) => a.id.equals(attachmentId))).go();
    return row.storedRelPath;
  }

  Future<List<Map<String, dynamic>>> getBusinessLogoAttachments() async {
    final rows = await (select(attachments)
          ..where((a) => a.entityType.equals('business_logo') & a.entityId.equals(1))
          ..orderBy([(a) => OrderingTerm.desc(a.id)]))
        .get();
    return rows.map((a) => a.toJson()).toList();
  }

  Future<bool> attachmentParentExists(String entityType, int entityId) async {
    switch (entityType) {
      case 'purchase_order':
        return (await (select(purchaseOrders)..where((p) => p.id.equals(entityId))).getSingleOrNull()) != null;
      case 'order':
        return (await (select(orders)..where((o) => o.id.equals(entityId))).getSingleOrNull()) != null;
      case 'expense':
        return (await (select(expenses)..where((e) => e.id.equals(entityId))).getSingleOrNull()) != null;
      case 'party':
        return (await (select(customers)..where((c) => c.id.equals(entityId))).getSingleOrNull()) != null;
      case 'payment_log':
        return (await (select(paymentLogs)..where((p) => p.id.equals(entityId))).getSingleOrNull()) != null;
      case 'vendor_payment_log':
        await attachedDatabase.ensureVendorPaymentLogsTableExists();
        return (await (select(vendorPaymentLogs)..where((v) => v.id.equals(entityId))).getSingleOrNull()) != null;
      case 'business_logo':
      case 'business_account':
        return entityId == 1;
      case 'credit_debit_note':
        return (await (select(creditDebitNotes)..where((n) => n.id.equals(entityId))).getSingleOrNull()) != null;
      default:
        return false;
    }
  }

  // ------------------------------------------
  // CREDIT NOTES (A/R), DEBIT NOTES (A/P) & DEDUCTION CLAIMS
  // ------------------------------------------

  Future<String> _noteFiscalYear(String issueDate) async {
    final biz = await (select(businessInfos)..where((b) => b.id.equals(1))).getSingleOrNull();
    final fyStartMonth = (biz?.fyStartMonth ?? 4).clamp(1, 12);
    final dt = dbSafeParseDate(issueDate) ?? DateTime.now();
    return dbGetFiscalYear(dt, fyStartMonth);
  }

  Future<void> _insertNonCashNotePaymentLog({
    required String side,
    required int targetDocId,
    required double amount,
    required String noteNumber,
    required String effectiveDate,
    String batchId = '',
  }) async {
    final amt = dbRoundMoney(amount);
    if (amt <= 0.009) return;
    final fyPrefix = await _noteFiscalYear(effectiveDate);
    final resolvedBatchId = batchId.trim().isNotEmpty
        ? batchId.trim()
        : await attachedDatabase.ordersDao.generateNextSequence(
            side == 'AP' ? 'SPAY' : 'CPAY',
            fyPrefix,
          );
    if (side == 'AP') {
      await attachedDatabase.ensureVendorPaymentLogsTableExists();
      await into(vendorPaymentLogs).insert(
        VendorPaymentLogsCompanion.insert(
          poId: targetDocId,
          amount: -amt,
          method: 'Debit Note',
          paidAt: effectiveDate,
          batchId: Value(resolvedBatchId),
          referenceNo: Value(noteNumber),
        ),
      );
    } else {
      await into(paymentLogs).insert(
        PaymentLogsCompanion.insert(
          amount: -amt,
          orderId: Value(targetDocId),
          method: const Value('Credit Note'),
          paidAt: Value(effectiveDate),
          batchId: Value(resolvedBatchId),
          referenceNo: Value(noteNumber),
        ),
      );
    }
  }

  Future<void> _reconcileNoteItems({
    required int noteId,
    required double targetSub,
    required double targetTax,
    required bool affectsTax,
    double? targetTaxRate,
  }) async {
    final noteItems = await (select(creditDebitNoteItems)
          ..where((i) => i.noteId.equals(noteId))
          ..orderBy([(i) => OrderingTerm.asc(i.id)]))
        .get();
    if (noteItems.isEmpty) return;
    final oldBaseSum = noteItems.fold<double>(
      0.0,
      (s, i) => s + (i.lineTotal - (affectsTax ? (i.taxAmount ?? 0.0) : 0.0)).clamp(0.0, double.infinity),
    );
    double runningSub = 0.0;
    double runningTax = 0.0;
    for (var idx = 0; idx < noteItems.length; idx++) {
      final item = noteItems[idx];
      final isLast = idx == noteItems.length - 1;
      final itemOldBase = (item.lineTotal - (affectsTax ? (item.taxAmount ?? 0.0) : 0.0)).clamp(0.0, double.infinity);
      final weight = oldBaseSum > 0.0001 ? (itemOldBase / oldBaseSum) : (1.0 / noteItems.length);
      final newLineBase = isLast
          ? dbRoundMoney(targetSub - runningSub)
          : dbRoundMoney(targetSub * weight);
      final newLineTax = !affectsTax
          ? 0.0
          : (isLast ? dbRoundMoney(targetTax - runningTax) : dbRoundMoney(targetTax * weight));
      runningSub += newLineBase;
      runningTax += newLineTax;
      final qty = item.qty;
      final newUnitRate = qty.abs() > 0.0001 ? dbRoundMoney(newLineBase / qty) : newLineBase;
      final newLineTotal = dbRoundMoney(newLineBase + newLineTax);
      await (update(creditDebitNoteItems)..where((i) => i.id.equals(item.id))).write(
        CreditDebitNoteItemsCompanion(
          unitRate: Value(newUnitRate),
          lineTotal: Value(newLineTotal),
          taxRate: Value(affectsTax ? (targetTaxRate ?? item.taxRate) : 0.0),
          taxAmount: Value(newLineTax),
        ),
      );
    }
  }

  Future<String> peekNextCreditDebitNoteNumber(String side, String issueDate) async {
    final prefix = side == 'AP' ? 'DN' : 'CN';
    final fy = await _noteFiscalYear(issueDate);
    final seqKey = '${prefix}_$fy';
    final existing = await (select(sequences)..where((s) => s.seqKey.equals(seqKey))).getSingleOrNull();
    return '$prefix-$fy-${(existing?.seqValue ?? 0) + 1}';
  }

  Future<String> _nextNoteNumber(String side, String issueDate) async {
    final prefix = side == 'AP' ? 'DN' : 'CN';
    final fy = await _noteFiscalYear(issueDate);
    final seqKey = '${prefix}_$fy';
    final existing = await (select(sequences)..where((s) => s.seqKey.equals(seqKey))).getSingleOrNull();
    final nextVal = (existing?.seqValue ?? 0) + 1;
    await into(sequences).insertOnConflictUpdate(
      SequencesCompanion(
        seqKey: Value(seqKey),
        seqValue: Value(nextVal),
      ),
    );
    return '$prefix-$fy-$nextVal';
  }

  Future<int> createCreditDebitNote({
    required String side, // 'AR' | 'AP'
    required String sourceDocType, // 'order' | 'purchase_order'
    required int sourceDocId,
    int? partyId,
    String partyName = '',
    required String issueDate,
    String status = 'issued', // 'pending' | 'issued'
    String externalRefNo = '',
    String reasonCode = 'Other',
    bool affectsTax = true,
    required double subtotal,
    double taxRate = 0.0,
    double taxAmount = 0.0,
    double? grandTotalOverride,
    double autoAllocateCap = 0.0, // Kept for backward compatibility; UI always passes 0.0 (cleared via Bulk Settle)
    List<Map<String, dynamic>> lineItems = const [],
    String notes = '',
  }) {
    return attachedDatabase.transaction(() async {
      final normSide = side == 'AP' ? 'AP' : 'AR';
      final normSourceType = normSide == 'AP' ? 'purchase_order' : 'order';
      final normStatus = status == 'pending' ? 'pending' : 'issued';
      final effTaxAmt = affectsTax ? taxAmount : 0.0;
      final effTaxRate = affectsTax ? taxRate : 0.0;
      final grandTotal = double.parse(
        (grandTotalOverride ?? (subtotal + effTaxAmt)).toStringAsFixed(2),
      );
      final noteNum = normStatus == 'issued' ? await _nextNoteNumber(normSide, issueDate) : '';

      final noteId = await into(creditDebitNotes).insert(
        CreditDebitNotesCompanion.insert(
          noteNumber: Value(noteNum),
          side: Value(normSide),
          sourceDocType: Value(normSourceType),
          sourceDocId: sourceDocId,
          partyId: Value(partyId),
          partyName: Value(partyName),
          issueDate: issueDate,
          status: Value(normStatus),
          externalRefNo: Value(externalRefNo.trim()),
          reasonCode: Value(reasonCode.trim().isEmpty ? 'Other' : reasonCode.trim()),
          affectsTax: Value(affectsTax ? 1 : 0),
          subtotal: Value(double.parse(subtotal.toStringAsFixed(2))),
          taxRate: Value(effTaxRate),
          taxAmount: Value(double.parse(effTaxAmt.toStringAsFixed(2))),
          grandTotal: Value(grandTotal),
          refundedAmount: const Value(0.0),
          notes: Value(notes.trim()),
          voidedAt: const Value(''),
        ),
      );

      for (final li in lineItems) {
        final name = (li['itemName'] as String? ?? '').trim();
        if (name.isEmpty) continue;
        final qty = (li['qty'] as num?)?.toDouble() ?? 1.0;
        final rate = (li['unitRate'] as num?)?.toDouble() ?? 0.0;
        final tRate = affectsTax ? ((li['taxRate'] as num?)?.toDouble() ?? 0.0) : 0.0;
        final tAmt = affectsTax ? ((li['taxAmount'] as num?)?.toDouble() ?? 0.0) : 0.0;
        final tCode = (li['taxCode'] as String? ?? '').trim();
        final lTotal = (li['lineTotal'] as num?)?.toDouble() ?? (qty * rate);
        await into(creditDebitNoteItems).insert(
          CreditDebitNoteItemsCompanion.insert(
            noteId: noteId,
            itemId: Value(li['itemId'] as int?),
            itemName: name,
            qty: Value(qty),
            unitRate: Value(double.parse(rate.toStringAsFixed(2))),
            taxRate: Value(tRate),
            taxAmount: Value(double.parse(tAmt.toStringAsFixed(2))),
            taxCode: Value(tCode),
            lineTotal: Value(double.parse(lTotal.toStringAsFixed(2))),
          ),
        );
      }

      if (normStatus == 'issued' && autoAllocateCap > 0.009) {
        final allocAmt = dbRoundMoney(grandTotal < autoAllocateCap ? grandTotal : autoAllocateCap);
        if (allocAmt > 0.009) {
          final allocAt = issueDate;
          await into(noteAllocations).insert(
            NoteAllocationsCompanion.insert(
              noteId: noteId,
              targetDocType: Value(normSourceType),
              targetDocId: sourceDocId,
              amount: allocAmt,
              allocatedAt: allocAt,
            ),
          );
          await _insertNonCashNotePaymentLog(
            side: normSide,
            targetDocId: sourceDocId,
            amount: allocAmt,
            noteNumber: noteNum,
            effectiveDate: allocAt,
          );
        }
      }
      return noteId;
    });
  }

  /// Approves a pending deduction claim (full or partial).
  /// When [approvedAmount] < original claimed amount, the rejected remainder stays in notes & returns to invoice due.
  Future<String> approvePendingClaim(
    int noteId, {
    required double approvedAmount,
    required bool affectsTax,
    double taxRate = 0.0,
    double autoAllocateCap = 0.0,
    String? issueDate,
    String noteSuffix = '',
  }) {
    return attachedDatabase.transaction(() async {
      final row = await (select(creditDebitNotes)..where((n) => n.id.equals(noteId))).getSingleOrNull();
      if (row == null) throw Exception('Note not found.');
      if (row.status != 'pending') throw Exception('Only pending claims can be approved.');
      if (approvedAmount <= 0.009) throw Exception('Approved amount must be greater than zero.');
      if (approvedAmount > row.grandTotal + 0.01) {
        throw Exception('Approved amount cannot exceed claimed amount.');
      }

      final effDate = (issueDate ?? '').trim().isNotEmpty ? issueDate!.trim() : row.issueDate;
      final noteNum = await _nextNoteNumber(row.side, effDate);
      final double sub;
      final double taxAmt;
      if (affectsTax && taxRate > 0) {
        sub = double.parse((approvedAmount / (1 + taxRate / 100)).toStringAsFixed(2));
        taxAmt = double.parse((approvedAmount - sub).toStringAsFixed(2));
      } else {
        sub = double.parse(approvedAmount.toStringAsFixed(2));
        taxAmt = 0.0;
      }

      final isPartial = (row.grandTotal - approvedAmount) > 0.01;
      final rejectedPart = isPartial ? (row.grandTotal - approvedAmount) : 0.0;
      final parts = <String>[
        if ((row.notes ?? '').trim().isNotEmpty) row.notes!.trim(),
        if (isPartial) 'Partial approval: rejected ${rejectedPart.toStringAsFixed(2)} of ${row.grandTotal.toStringAsFixed(2)} claim.',
        if (noteSuffix.trim().isNotEmpty) noteSuffix.trim(),
      ];

      await (update(creditDebitNotes)..where((n) => n.id.equals(noteId))).write(
        CreditDebitNotesCompanion(
          noteNumber: Value(noteNum),
          status: const Value('issued'),
          issueDate: Value(effDate),
          affectsTax: Value(affectsTax ? 1 : 0),
          subtotal: Value(sub),
          taxRate: Value(affectsTax ? taxRate : 0.0),
          taxAmount: Value(taxAmt),
          grandTotal: Value(dbRoundMoney(approvedAmount)),
          notes: Value(parts.join(' | ')),
        ),
      );

      // Keep child credit_debit_note_items aligned with approved header totals.
      await _reconcileNoteItems(
        noteId: noteId,
        targetSub: sub,
        targetTax: taxAmt,
        affectsTax: affectsTax,
        targetTaxRate: affectsTax ? taxRate : 0.0,
      );

      if (autoAllocateCap > 0.009) {
        final allocAmt = dbRoundMoney(approvedAmount < autoAllocateCap ? approvedAmount : autoAllocateCap);
        if (allocAmt > 0.009) {
          await into(noteAllocations).insert(
            NoteAllocationsCompanion.insert(
              noteId: noteId,
              targetDocType: Value(row.sourceDocType),
              targetDocId: row.sourceDocId,
              amount: allocAmt,
              allocatedAt: effDate,
            ),
          );
          await _insertNonCashNotePaymentLog(
            side: row.side,
            targetDocId: row.sourceDocId,
            amount: allocAmt,
            noteNumber: noteNum,
            effectiveDate: effDate,
          );
        }
      }
      return noteNum;
    });
  }

  Future<void> rejectPendingClaim(int noteId, {String reason = ''}) async {
    final row = await (select(creditDebitNotes)..where((n) => n.id.equals(noteId))).getSingleOrNull();
    if (row == null) throw Exception('Note not found.');
    if (row.status != 'pending') throw Exception('Only pending claims can be rejected.');
    final updatedNotes = [
      if ((row.notes ?? '').trim().isNotEmpty) row.notes!.trim(),
      if (reason.trim().isNotEmpty) 'Rejected: ${reason.trim()}',
    ].join(' | ');
    await (update(creditDebitNotes)..where((n) => n.id.equals(noteId))).write(
      CreditDebitNotesCompanion(
        status: const Value('rejected'),
        notes: Value(updatedNotes),
        voidedAt: Value(dbIsoNow()),
      ),
    );
  }

  Future<void> updateCreditDebitNote(
    int noteId, {
    String? externalRefNo,
    String? notes,
    String? issueDate,
    bool? affectsTax,
    double? subtotal,
    double? taxRate,
    double? taxAmount,
    double? grandTotal,
  }) {
    return attachedDatabase.transaction(() async {
      final row = await (select(creditDebitNotes)..where((n) => n.id.equals(noteId))).getSingleOrNull();
      if (row == null) throw Exception('Note not found.');
      if (row.status == 'voided' || row.status == 'rejected') {
        throw Exception('Cannot edit a voided or rejected note.');
      }
      final existingAllocs = await (select(noteAllocations)..where((a) => a.noteId.equals(noteId))).get();
      final allocSum = existingAllocs.fold<double>(0.0, (s, a) => s + a.amount);
      if (allocSum > 0.009 || (row.refundedAmount ?? 0.0) > 0.009) {
        throw Exception('Cannot edit a note with active allocations or refunds. Void or un-allocate first.');
      }

      final effAffectsTax = affectsTax ?? (row.affectsTax == 1);
      final double effSub;
      if (subtotal != null) {
        effSub = dbRoundMoney(subtotal);
      } else if (!effAffectsTax && grandTotal != null) {
        effSub = dbRoundMoney(grandTotal);
      } else {
        effSub = row.subtotal;
      }
      final effTaxRate = effAffectsTax ? (taxRate ?? row.taxRate ?? 0.0) : 0.0;
      final effTax = effAffectsTax
          ? (taxAmount != null ? dbRoundMoney(taxAmount) : (row.taxAmount ?? 0.0))
          : 0.0;
      final computedGrand = dbRoundMoney(effSub + effTax);
      if (grandTotal != null && (dbRoundMoney(grandTotal) - computedGrand).abs() > 0.01) {
        throw ArgumentError.value(
          grandTotal,
          'grandTotal',
          'grandTotal (${grandTotal.toStringAsFixed(2)}) must equal subtotal + taxAmount (${computedGrand.toStringAsFixed(2)}).',
        );
      }
      final effGrand = (affectsTax != null || subtotal != null || taxAmount != null || grandTotal != null)
          ? computedGrand
          : row.grandTotal;

      await (update(creditDebitNotes)..where((n) => n.id.equals(noteId))).write(
        CreditDebitNotesCompanion(
          externalRefNo: externalRefNo != null ? Value(externalRefNo) : const Value.absent(),
          notes: notes != null ? Value(notes) : const Value.absent(),
          issueDate: issueDate != null ? Value(issueDate) : const Value.absent(),
          affectsTax: affectsTax != null ? Value(effAffectsTax ? 1 : 0) : const Value.absent(),
          subtotal: (subtotal != null || (!effAffectsTax && grandTotal != null)) ? Value(effSub) : const Value.absent(),
          taxRate: Value(effTaxRate),
          taxAmount: Value(effTax),
          grandTotal: Value(effGrand),
        ),
      );

      // Keep credit_debit_note_items reconciled with updated header totals so Tax/HSN summaries match.
      if (affectsTax != null || subtotal != null || taxAmount != null || taxRate != null || grandTotal != null) {
        await _reconcileNoteItems(
          noteId: noteId,
          targetSub: effSub,
          targetTax: effTax,
          affectsTax: effAffectsTax,
          targetTaxRate: effTaxRate,
        );
      }
    });
  }

  Future<void> voidCreditDebitNote(int noteId, {String reason = ''}) {
    return attachedDatabase.transaction(() async {
      final row = await (select(creditDebitNotes)..where((n) => n.id.equals(noteId))).getSingleOrNull();
      if (row == null) throw Exception('Note not found.');
      if (row.status == 'voided') return;
      if ((row.refundedAmount ?? 0.0) > 0.01) {
        throw Exception('Cannot void a note with active cash/bank refunds. Reverse the refund first.');
      }
      final existingAllocs = await (select(noteAllocations)..where((a) => a.noteId.equals(noteId))).get();
      final affectedDocIds = existingAllocs.map((a) => a.targetDocId).toSet();
      await (delete(noteAllocations)..where((a) => a.noteId.equals(noteId))).go();
      // Remove orphaned non-cash CN/DN offset rows from payment history
      final noteNo = (row.noteNumber ?? '').trim();
      if (noteNo.isNotEmpty && affectedDocIds.isNotEmpty) {
        if (row.side == 'AP') {
          await attachedDatabase.ensureVendorPaymentLogsTableExists();
          final vCandidates = await (select(vendorPaymentLogs)
                ..where((v) => v.poId.isIn(affectedDocIds.toList()) & v.referenceNo.equals(noteNo)))
              .get();
          final vIds = vCandidates.where((v) => dbIsDebitNoteMethod(v.method)).map((v) => v.id).toList();
          if (vIds.isNotEmpty) {
            await (delete(vendorPaymentLogs)..where((v) => v.id.isIn(vIds))).go();
          }
        } else {
          final pCandidates = await (select(paymentLogs)
                ..where((p) => p.orderId.isIn(affectedDocIds.toList()) & p.referenceNo.equals(noteNo)))
              .get();
          final pIds = pCandidates.where((p) => dbIsCreditNoteMethod(p.method)).map((p) => p.id).toList();
          if (pIds.isNotEmpty) {
            await (delete(paymentLogs)..where((p) => p.id.isIn(pIds))).go();
          }
        }
      }
      final updatedNotes = [
        if ((row.notes ?? '').trim().isNotEmpty) row.notes!.trim(),
        if (reason.trim().isNotEmpty) 'Voided: ${reason.trim()}',
      ].join(' | ');
      await (update(creditDebitNotes)..where((n) => n.id.equals(noteId))).write(
        CreditDebitNotesCompanion(
          status: const Value('voided'),
          notes: Value(updatedNotes),
          voidedAt: Value(dbIsoNow()),
        ),
      );
    });
  }

  Future<void> allocateCreditToTarget(
    int noteId, {
    required int targetDocId,
    required double amount,
  }) {
    return attachedDatabase.transaction(() async {
      final row = await (select(creditDebitNotes)..where((n) => n.id.equals(noteId))).getSingleOrNull();
      if (row == null || row.status != 'issued') {
        throw Exception('Only issued notes can be allocated.');
      }
      final existingAllocs = await (select(noteAllocations)..where((a) => a.noteId.equals(noteId))).get();
      final used = existingAllocs.fold<double>(0.0, (s, a) => s + a.amount);
      final available = (row.grandTotal - used - (row.refundedAmount ?? 0.0)).clamp(0.0, double.infinity);
      if (amount <= 0.009 || amount > available + 0.01) {
        throw Exception('Amount exceeds available credit (${available.toStringAsFixed(2)}).');
      }
      final allocAmt = dbRoundMoney(amount);
      final allocAt = dbIsoNow();
      await into(noteAllocations).insert(
        NoteAllocationsCompanion.insert(
          noteId: noteId,
          targetDocType: Value(row.sourceDocType),
          targetDocId: targetDocId,
          amount: allocAmt,
          allocatedAt: allocAt,
        ),
      );
      await _insertNonCashNotePaymentLog(
        side: row.side,
        targetDocId: targetDocId,
        amount: allocAmt,
        noteNumber: row.noteNumber ?? '',
        effectiveDate: allocAt,
      );
    });
  }

  Future<int> refundAvailableCredit(
    int noteId, {
    required double amount,
    required String method,
    String? paidAt,
    String referenceNo = '',
  }) {
    return attachedDatabase.transaction(() async {
      final row = await (select(creditDebitNotes)..where((n) => n.id.equals(noteId))).getSingleOrNull();
      if (row == null || row.status != 'issued') {
        throw Exception('Only issued notes can be refunded.');
      }
      final existingAllocs = await (select(noteAllocations)..where((a) => a.noteId.equals(noteId))).get();
      final used = existingAllocs.fold<double>(0.0, (s, a) => s + a.amount);
      final available = (row.grandTotal - used - (row.refundedAmount ?? 0.0)).clamp(0.0, double.infinity);
      if (amount <= 0.009 || amount > available + 0.01) {
        throw Exception('Refund exceeds available credit (${available.toStringAsFixed(2)}).');
      }
      final dt = (paidAt ?? '').trim().isNotEmpty ? paidAt!.trim() : dbIsoNow();
      final ref = referenceNo.trim().isNotEmpty
          ? referenceNo.trim()
          : (row.noteNumber ?? '');

      final voucherId = await attachedDatabase.ordersDao.generatePaymentVoucherId(
        isVendor: row.side == 'AP',
        paidAt: dt,
        isRefund: true,
      );
      final int logId;
      if (row.side == 'AP') {
        await attachedDatabase.ensureVendorPaymentLogsTableExists();
        logId = await into(vendorPaymentLogs).insert(
          VendorPaymentLogsCompanion.insert(
            poId: row.sourceDocId,
            amount: -amount, // Negative vendor payment = cash/bank inflow (refund from supplier)
            method: method,
            paidAt: dt,
            batchId: Value(voucherId),
            referenceNo: Value(ref),
          ),
        );
      } else {
        logId = await into(paymentLogs).insert(
          PaymentLogsCompanion.insert(
            orderId: Value(row.sourceDocId),
            amount: -amount, // Negative customer payment = cash/bank outflow (refund to customer)
            method: Value(method),
            paidAt: Value(dt),
            batchId: Value(voucherId),
            referenceNo: Value(ref),
          ),
        );
      }

      await (update(creditDebitNotes)..where((n) => n.id.equals(noteId))).write(
        CreditDebitNotesCompanion(
          refundedAmount: Value(double.parse(((row.refundedAmount ?? 0.0) + amount).toStringAsFixed(2))),
        ),
      );
      return logId;
    });
  }

  Future<Map<int, double>> getAllocatedCreditByTarget(String targetDocType) async {
    final rows = await customSelect(
      '''
      SELECT a.targetDocId, SUM(a.amount) AS totalAllocated
      FROM note_allocations a
      JOIN credit_debit_notes n ON a.noteId = n.id
      WHERE n.status = 'issued' AND a.targetDocType = ?
      GROUP BY a.targetDocId
      ''',
      variables: [Variable.withString(targetDocType)],
      readsFrom: {noteAllocations, creditDebitNotes},
    ).get();
    final map = <int, double>{};
    for (final r in rows) {
      final id = r.read<int>('targetDocId');
      final amt = r.read<double?>('totalAllocated') ?? 0.0;
      if (amt > 0.009) map[id] = amt;
    }
    return map;
  }

  /// Returns exact issued CN/DN allocations per target doc ID so UI cards and search bars
  /// can display and match note numbers (e.g. CN-2026-2 / DN-2026-4) without printing PDFs.
  Future<Map<int, List<({String noteNumber, double amount})>>> getAllocatedCreditDetailsByTarget(
    String targetDocType,
  ) async {
    final rows = await customSelect(
      '''
      SELECT a.targetDocId, COALESCE(n.noteNumber, '') AS noteNumber, SUM(a.amount) AS totalAmt
      FROM note_allocations a
      JOIN credit_debit_notes n ON a.noteId = n.id
      WHERE n.status = 'issued' AND a.targetDocType = ?
      GROUP BY a.targetDocId, n.noteNumber
      ORDER BY a.targetDocId ASC, MIN(a.id) ASC
      ''',
      variables: [Variable.withString(targetDocType)],
      readsFrom: {noteAllocations, creditDebitNotes},
    ).get();
    final map = <int, List<({String noteNumber, double amount})>>{};
    for (final r in rows) {
      final id = r.read<int>('targetDocId');
      final amt = r.read<double?>('totalAmt') ?? 0.0;
      if (amt <= 0.009) continue;
      final noteNo = r.read<String?>('noteNumber')?.trim() ?? '';
      map.putIfAbsent(id, () => []).add((noteNumber: noteNo, amount: amt));
    }
    return map;
  }

  Future<List<Map<String, dynamic>>> getCreditDebitNoteItems(int noteId) async {
    final rows = await customSelect(
      '''
      SELECT cdni.*, COALESCE(i.unit, '') as unit
      FROM credit_debit_note_items cdni
      LEFT JOIN items i ON cdni.itemId = i.id
      WHERE cdni.noteId = ?
      ORDER BY cdni.id ASC
      ''',
      variables: [Variable.withInt(noteId)],
      readsFrom: {creditDebitNoteItems, items},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  /// Batched loader avoiding N+1 queries when aggregating CN/DN line items.
  Future<Map<int, List<Map<String, dynamic>>>> getCreditDebitNoteItemsByNoteIds(
    Set<int> noteIds,
  ) async {
    final result = <int, List<Map<String, dynamic>>>{};
    if (noteIds.isEmpty) return result;
    final ids = noteIds.toList();
    final placeholders = List.filled(ids.length, '?').join(', ');
    final rows = await customSelect(
      '''
      SELECT cdni.*, COALESCE(i.unit, '') as unit
      FROM credit_debit_note_items cdni
      LEFT JOIN items i ON cdni.itemId = i.id
      WHERE cdni.noteId IN ($placeholders)
      ORDER BY cdni.noteId ASC, cdni.id ASC
      ''',
      variables: ids.map(Variable.withInt).toList(),
      readsFrom: {creditDebitNoteItems, items},
    ).get();
    for (final r in rows) {
      final m = Map<String, dynamic>.from(r.data);
      final nId = m['noteId'] as int?;
      if (nId != null) {
        result.putIfAbsent(nId, () => []).add(m);
      }
    }
    return result;
  }

  /// Atomically applies one or more open Credit/Debit Note amounts to target Invoices/Bills.
  /// Works even with zero Cash/Bank payment during Bulk Settle.
  Future<int> applyCreditsInBulk(
    List<({int noteId, int targetDocId, double amount})> allocations, {
    String batchId = '',
    String? paidAt,
  }) {
    return attachedDatabase.transaction(() async {
      final effectiveDate = (paidAt ?? '').trim().isNotEmpty ? paidAt!.trim() : dbIsoNow();
      final biz = await (select(businessInfos)..where((b) => b.id.equals(1)))
          .getSingleOrNull();
      final fyStartMonth = biz?.fyStartMonth ?? 4;
      final dt = dbSafeParseDate(effectiveDate) ?? DateTime.now();
      final fyPrefix = dbGetFiscalYear(dt, fyStartMonth);
      String resolvedBatchId = batchId.trim();
      int inserted = 0;
      for (final a in allocations) {
        if (a.amount <= 0.009) continue;
        final row = await (select(creditDebitNotes)..where((n) => n.id.equals(a.noteId))).getSingleOrNull();
        if (row == null || row.status != 'issued') {
          throw Exception('Only issued notes can be applied.');
        }
        if (resolvedBatchId.isEmpty) {
          resolvedBatchId = await attachedDatabase.ordersDao.generateNextSequence(
            row.side == 'AP' ? 'SPAY' : 'CPAY',
            fyPrefix,
          );
        }
        final existingAllocs = await (select(noteAllocations)..where((x) => x.noteId.equals(a.noteId))).get();
        final used = existingAllocs.fold<double>(0.0, (s, x) => s + x.amount);
        final available = (row.grandTotal - used - (row.refundedAmount ?? 0.0)).clamp(0.0, double.infinity);
        if (a.amount > available + 0.01) {
          throw Exception('${row.noteNumber} has only ${available.toStringAsFixed(2)} open credit available.');
        }
        final amt = double.parse((a.amount > available ? available : a.amount).toStringAsFixed(2));
        if (amt <= 0.009) continue;
        await into(noteAllocations).insert(
          NoteAllocationsCompanion.insert(
            noteId: a.noteId,
            targetDocType: Value(row.sourceDocType),
            targetDocId: a.targetDocId,
            amount: amt,
            allocatedAt: effectiveDate,
          ),
        );

        // Record non-cash audit entry in payment history for CN/DN settlement (even during 0-cash bulk settle)
        if (row.side == 'AP') {
          await attachedDatabase.ensureVendorPaymentLogsTableExists();
          await into(vendorPaymentLogs).insert(
            VendorPaymentLogsCompanion.insert(
              poId: a.targetDocId,
              amount: -amt,
              method: 'Debit Note',
              paidAt: effectiveDate,
              batchId: Value(resolvedBatchId),
              referenceNo: Value(row.noteNumber),
            ),
          );
        } else {
          await into(paymentLogs).insert(
            PaymentLogsCompanion.insert(
              amount: -amt,
              orderId: Value(a.targetDocId),
              method: const Value('Credit Note'),
              paidAt: Value(effectiveDate),
              batchId: Value(resolvedBatchId),
              referenceNo: Value(row.noteNumber),
            ),
          );
        }

        inserted++;
      }
      return inserted;
    });
  }

  Future<List<Map<String, dynamic>>> getCreditDebitNotes({
    String? side,
    String? status,
    int? sourceDocId,
  }) async {
    final clauses = <String>[];
    final vars = <Variable<Object>>[];
    if (side != null && side.isNotEmpty) {
      clauses.add('n.side = ?');
      vars.add(Variable.withString(side));
    }
    if (status != null && status.isNotEmpty) {
      clauses.add('n.status = ?');
      vars.add(Variable.withString(status));
    }
    if (sourceDocId != null) {
      clauses.add('n.sourceDocId = ?');
      vars.add(Variable.withInt(sourceDocId));
    }
    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';

    final rows = await customSelect(
      '''
      SELECT n.*,
             COALESCE((SELECT SUM(a.amount) FROM note_allocations a WHERE a.noteId = n.id), 0) AS allocatedAmount,
             CASE
               WHEN n.sourceDocType = 'purchase_order' THEN (
                 SELECT CASE WHEN COALESCE(p.billNumber, '') != '' THEN p.billNumber ELSE COALESCE(p.poNumber, 'PO-' || p.id) END
                 FROM purchase_orders p WHERE p.id = n.sourceDocId
               )
               ELSE (
                 SELECT CASE WHEN COALESCE(o.invoiceNumber, '') != '' THEN o.invoiceNumber ELSE COALESCE(o.proformaNumber, 'ORD-' || o.id) END
                 FROM orders o WHERE o.id = n.sourceDocId
               )
             END AS sourceDocLabel,
             CASE
               WHEN n.sourceDocType = 'purchase_order' THEN (SELECT COALESCE(p.receivedDate, p.orderDate, '') FROM purchase_orders p WHERE p.id = n.sourceDocId)
               ELSE (SELECT COALESCE(o.createdDate, '') FROM orders o WHERE o.id = n.sourceDocId)
             END AS sourceDocDate,
             COALESCE((SELECT COUNT(*) FROM credit_debit_note_items ci WHERE ci.noteId = n.id), 0) AS itemCount,
             COALESCE((SELECT COUNT(*) FROM attachments att WHERE att.entityType = 'credit_debit_note' AND att.entityId = n.id), 0) AS attachmentCount,
             COALESCE((
               SELECT GROUP_CONCAT(
                 CASE
                   WHEN a.targetDocType = 'purchase_order' THEN (
                     SELECT CASE WHEN COALESCE(p.billNumber, '') != '' THEN COALESCE(p.poNumber, '') || ' ' || p.billNumber ELSE COALESCE(p.poNumber, 'PO-' || p.id) END
                     FROM purchase_orders p WHERE p.id = a.targetDocId
                   )
                   ELSE (
                     SELECT CASE WHEN COALESCE(o.invoiceNumber, '') != '' THEN o.invoiceNumber ELSE COALESCE(o.proformaNumber, 'ORD-' || o.id) END
                     FROM orders o WHERE o.id = a.targetDocId
                   )
                 END,
                 ', '
               )
               FROM note_allocations a WHERE a.noteId = n.id
             ), '') AS allocatedTargetLabels
      FROM credit_debit_notes n
      $where
      ORDER BY n.issueDate DESC, n.id DESC
      ''',
      variables: vars,
      readsFrom: {creditDebitNotes, noteAllocations, creditDebitNoteItems, orders, purchaseOrders, attachments},
    ).get();

    return rows.map((r) {
      final m = Map<String, dynamic>.from(r.data);
      final gt = (m['grandTotal'] as num?)?.toDouble() ?? 0.0;
      final alloc = (m['allocatedAmount'] as num?)?.toDouble() ?? 0.0;
      final ref = (m['refundedAmount'] as num?)?.toDouble() ?? 0.0;
      m['availableCredit'] = (m['status'] == 'issued')
          ? (gt - alloc - ref).clamp(0.0, double.infinity)
          : 0.0;
      return m;
    }).toList();
  }

  Future<Map<String, dynamic>?> getCreditDebitNoteById(int noteId) async {
    final rows = await customSelect(
      '''
      SELECT n.*,
             COALESCE(c.taxRegNo, '') AS partyTaxRegNo,
             COALESCE(c.stateCode, '') AS partyStateCode,
             COALESCE(c.phone, '') AS partyPhone,
             COALESCE(c.email, '') AS partyEmail,
             COALESCE(c.address, '') AS partyAddress,
             COALESCE((SELECT SUM(a.amount) FROM note_allocations a WHERE a.noteId = n.id), 0) AS allocatedAmount,
             CASE
               WHEN n.sourceDocType = 'purchase_order' THEN (
                 SELECT CASE WHEN COALESCE(p.billNumber, '') != '' THEN p.billNumber ELSE COALESCE(p.poNumber, 'PO-' || p.id) END
                 FROM purchase_orders p WHERE p.id = n.sourceDocId
               )
               ELSE (
                 SELECT CASE WHEN COALESCE(o.invoiceNumber, '') != '' THEN o.invoiceNumber ELSE COALESCE(o.proformaNumber, 'ORD-' || o.id) END
                 FROM orders o WHERE o.id = n.sourceDocId
               )
             END AS sourceDocLabel,
             CASE
               WHEN n.sourceDocType = 'purchase_order' THEN (SELECT COALESCE(p.receivedDate, p.orderDate, '') FROM purchase_orders p WHERE p.id = n.sourceDocId)
               ELSE (SELECT COALESCE(o.createdDate, '') FROM orders o WHERE o.id = n.sourceDocId)
             END AS sourceDocDate,
             CASE
               WHEN n.sourceDocType = 'purchase_order' THEN (SELECT COALESCE(p.taxType, '') FROM purchase_orders p WHERE p.id = n.sourceDocId)
               ELSE (SELECT COALESCE(o.taxType, '') FROM orders o WHERE o.id = n.sourceDocId)
             END AS sourceTaxType,
             COALESCE((SELECT COUNT(*) FROM attachments att WHERE att.entityType = 'credit_debit_note' AND att.entityId = n.id), 0) AS attachmentCount
      FROM credit_debit_notes n
      LEFT JOIN customers c ON c.id = n.partyId
      WHERE n.id = ?
      ''',
      variables: [Variable.withInt(noteId)],
      readsFrom: {creditDebitNotes, noteAllocations, orders, purchaseOrders, attachments, customers},
    ).get();
    if (rows.isEmpty) return null;
    final m = Map<String, dynamic>.from(rows.first.data);
    final gt = (m['grandTotal'] as num?)?.toDouble() ?? 0.0;
    final alloc = (m['allocatedAmount'] as num?)?.toDouble() ?? 0.0;
    final ref = (m['refundedAmount'] as num?)?.toDouble() ?? 0.0;
    m['availableCredit'] = (m['status'] == 'issued')
        ? (gt - alloc - ref).clamp(0.0, double.infinity)
        : 0.0;
    final allocRows = await (select(noteAllocations)..where((a) => a.noteId.equals(noteId))).get();
    m['allocations'] = allocRows.map((a) => a.toJson()).toList();
    m['items'] = await getCreditDebitNoteItems(noteId);
    return m;
  }

  Future<List<Map<String, dynamic>>> getNoteAllocationsForTargetDoc(
    String targetDocType,
    int targetDocId,
  ) async {
    final rows = await customSelect(
      '''
      SELECT a.*, n.noteNumber, n.side
      FROM note_allocations a
      JOIN credit_debit_notes n ON n.id = a.noteId
      WHERE a.targetDocType = ? AND a.targetDocId = ? AND n.status = 'issued'
      ORDER BY a.id ASC
      ''',
      variables: [Variable.withString(targetDocType), Variable.withInt(targetDocId)],
      readsFrom: {noteAllocations, creditDebitNotes},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }
}
