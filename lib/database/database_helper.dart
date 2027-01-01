//---------------------------------------------------------------------
// Rental Manager — DatabaseHelper Facade & Accounting Queries
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../demo_business_seeder.dart';
import '../main.dart';
import 'daos/finance_dao.dart';
import 'daos/items_dao.dart';
import 'db_utils.dart';

// ========Database Helper========
class DatabaseHelper {
  static const int dbVersion = AppDatabase.currentSchemaVersion;
  static const int minSupportedDbVersion = AppDatabase.minSupportedSchemaVersion;
  static AppDatabase? _db;
  static Future<AppDatabase>? _dbFuture;
  static String _activeDbFile = 'rental_manager_v1.db';
  static String get activeDbFile => _activeDbFile;

  static void clearBizInfoCache() {
    _cachedBizInfo = null;
  }

  @visibleForTesting
  static Future<void> setTestDatabase(AppDatabase db) async {
    _dbFuture = null;
    _cachedBizInfo = null;
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = db;
  }

  static bool _isGroupSettled(
    List<Map<String, dynamic>> lines,
    int? orderId,
    int? rentalId, {
    double allocatedCredit = 0.0,
  }) {
    final grp = RentalGroup(
      orderId: orderId,
      fallbackId: orderId == null ? rentalId : null,
      items: lines,
    );
    final netBal = grp.isCancelled ? grp.balance : (grp.balance - allocatedCredit);
    return (grp.isCancelled || grp.isFullyReturned) && netBal.abs() <= 0.01;
  }

  static Future<({int rentalCount, int poCount})> getOverdueNotificationCounts(int days) async {
    final db = await getDatabase();
    final rentalCount = await db.ordersDao.getOverdueRentalCount(days);
    final poCount = await db.purchaseOrdersDao.getOverduePoCount();
    return (rentalCount: rentalCount, poCount: poCount);
  }

  static Future<String?> getFirstVendorPaymentMethod(int poId) async {
    final db = await getDatabase();
    return db.financeDao.getFirstVendorPaymentMethod(poId);
  }

  static Future<void> updatePurchaseOrder({
    required int poId,
    required bool isVendorRental,
    required bool isReceivedBill,
    required bool allowFinalInvoiceEditing,
    required String billNumber,
    String? vendorOrderRef,
    required String orderDateIso,
    required String expectedDeliveryIso,
    required String notes,
    required double newAmountPaid,
    required String paymentMethod,
    required String fallbackReceivedDate,
    int? newTermDays,
    required String Function(double amount) formatMoneyFn,
  }) async {
    final db = await getDatabase();
    await db.purchaseOrdersDao.updatePurchaseOrder(
      poId: poId,
      isVendorRental: isVendorRental,
      isReceivedBill: isReceivedBill,
      allowFinalInvoiceEditing: allowFinalInvoiceEditing,
      billNumber: billNumber,
      vendorOrderRef: vendorOrderRef,
      orderDateIso: orderDateIso,
      expectedDeliveryIso: expectedDeliveryIso,
      notes: notes,
      newAmountPaid: newAmountPaid,
      paymentMethod: paymentMethod,
      fallbackReceivedDate: fallbackReceivedDate,
      newTermDays: newTermDays,
      formatMoneyFn: formatMoneyFn,
    );
  }

  static double poBalance(Map<String, dynamic> po) {
    final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
    if (isCancelled) {
      final ap = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
      return -ap;
    }
    return effectivePOFinancials(po).balance;
  }

  static List<Map<String, dynamic>> parsePoItemsSummary(Map<String, dynamic> po) {
    final isReceived = (po['isReceived'] as int? ?? 1) == 1;
    final itemsSummary = po['itemsSummary'] as String? ?? '';
    final List<Map<String, dynamic>> parsedItems = [];
    if (itemsSummary.isEmpty) return parsedItems;
    for (final line in itemsSummary.split('^')) {
      final parts = line.split('|');
      if (parts.length < 4) continue;
      final qty = int.tryParse(parts[1]) ?? 0;
      final recQty = parts.length >= 8
          ? (int.tryParse(parts[7]) ?? (isReceived ? qty : 0))
          : (isReceived ? qty : 0);
      parsedItems.add({
        'id': parts.length >= 9 ? (int.tryParse(parts[8]) ?? 0) : 0,
        'itemId': parts.length >= 10 ? (int.tryParse(parts[9]) ?? 0) : 0,
        'itemName': parts[0],
        'qty': qty,
        'receivedQty': recQty,
        'damagedQty': parts.length >= 11 ? (int.tryParse(parts[10]) ?? 0) : 0,
        'unitCost': double.tryParse(parts[2]) ?? 0.0,
        'lineTotal': double.tryParse(parts[3]) ?? 0.0,
        'taxRate': parts.length >= 5 ? (double.tryParse(parts[4]) ?? 0.0) : 0.0,
        'taxAmount': parts.length >= 6 ? (double.tryParse(parts[5]) ?? 0.0) : 0.0,
        'taxCode': parts.length >= 7 ? parts[6] : '',
        'receivedDate': parts.length >= 12 ? parts[11].trim() : '',
        'billingUnit': parts.length >= 13 && parts[12].trim() == 'month' ? 'month' : 'day',
        'unit': parts.length >= 14 ? parts[13].trim() : '',
        'itemType': parts.length >= 15 && parts[14].trim().toLowerCase() == 'service' ? 'service' : 'goods',
      });
    }
    parsedItems.sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
    return parsedItems;
  }

  static ({
    bool isRental,
    bool isDayZero,
    int dayCount,
    double subtotal,
    double taxAmount,
    double grandTotal,
    double balance,
  }) effectivePOFinancials(Map<String, dynamic> po, {List<Map<String, dynamic>>? explicitItems}) {
    final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
    final isReceived = (po['isReceived'] as int? ?? 1) == 1;
    final isRental = (po['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
    final ap = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
    final setDisc = isCancelled ? 0.0 : ((po['settlementDiscount'] as num?)?.toDouble() ?? 0.0);
    final ro = isCancelled ? 0.0 : ((po['roundOff'] as num?)?.toDouble() ?? 0.0);

    if (isCancelled) {
      return (
        isRental: isRental,
        isDayZero: false,
        dayCount: 0,
        subtotal: 0.0,
        taxAmount: 0.0,
        grandTotal: 0.0,
        balance: -ap,
      );
    }

    if (!isRental || isReceived) {
      final sub = (po['subtotal'] as num?)?.toDouble() ?? 0.0;
      final tax = (po['taxAmount'] as num?)?.toDouble() ?? 0.0;
      final gt = (po['grandTotal'] as num?)?.toDouble() ?? 0.0;
      return (
        isRental: isRental,
        isDayZero: false,
        dayCount: isRental
            ? RentalUtils.calculateChargeDays(po['orderDate'] as String?, po['receivedDate'] as String?, 1)
            : 0,
        subtotal: sub,
        taxAmount: tax,
        grandTotal: gt,
        balance: (gt + ro) - ap - setDisc,
      );
    }

    final orderDateStr = po['orderDate'] as String? ?? '';
    final orderDt = DateTime.tryParse(orderDateStr);
    final nowDt = DateTime.now();
    final pureToday = DateTime(nowDt.year, nowDt.month, nowDt.day);
    final pureOrder = orderDt != null ? DateTime(orderDt.year, orderDt.month, orderDt.day) : pureToday;
    final isDayZero = !pureToday.isAfter(pureOrder);
    final dayCount = isDayZero ? 0 : RentalUtils.calculateChargeDays(orderDateStr, null, 0);

    final items = explicitItems ?? parsePoItemsSummary(po);
    if (items.isEmpty) {
      final sub = (po['subtotal'] as num?)?.toDouble() ?? 0.0;
      final tax = (po['taxAmount'] as num?)?.toDouble() ?? 0.0;
      final gt = (po['grandTotal'] as num?)?.toDouble() ?? 0.0;
      return (
        isRental: true,
        isDayZero: isDayZero,
        dayCount: dayCount,
        subtotal: isDayZero ? 0.0 : sub,
        taxAmount: isDayZero ? 0.0 : tax,
        grandTotal: isDayZero ? 0.0 : gt,
        balance: ((isDayZero ? 0.0 : gt) + ro) - ap,
      );
    }

    final taxType = (po['taxType'] as String? ?? 'none').trim().toLowerCase();
    final taxMode = (po['taxMode'] as String? ?? 'exclusive').toLowerCase();
    final discount = (po['discount'] as num?)?.toDouble() ?? 0.0;
    final penalty = (po['penaltyFee'] as num?)?.toDouble() ?? 0.0;
    double sub = 0.0;
    double tax = 0.0;
    double preDiscGrand = 0.0;
    double maxLineTaxRate = 0.0;

    for (final it in items) {
      final qty = (it['qty'] as num?)?.toInt() ?? 0;
      final rate = (it['unitCost'] as num?)?.toDouble() ?? 0.0;
      final unit = ((it['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';
      final tRate = (it['taxRate'] as num?)?.toDouble() ?? 0.0;
      final itemType = ((it['itemType'] as String?) ?? 'goods').toLowerCase();
      if (tRate > maxLineTaxRate) maxLineTaxRate = tRate;
      if (isDayZero && itemType != 'service') continue;
      final lineRaw = RentalUtils.calculateLineRent({
        'qty': qty,
        'rentalRate': rate,
        'billingUnit': unit,
        'itemType': itemType,
        'checkoutDate': orderDateStr,
        'returnDate': null,
        'returned': 0,
      });
      if (tRate <= 0) {
        sub += lineRaw;
        preDiscGrand += lineRaw;
      } else if (taxMode == 'inclusive') {
        final base = lineRaw / (1.0 + tRate / 100.0);
        sub += base;
        tax += (lineRaw - base);
        preDiscGrand += lineRaw;
      } else {
        final t = lineRaw * (tRate / 100.0);
        sub += lineRaw;
        tax += t;
        preDiscGrand += lineRaw + t;
      }
    }

    double penBase = penalty;
    double penTax = 0.0;
    double penGrand = penalty;
    if (penalty > 0.0 && taxType != 'none' && maxLineTaxRate > 0.0) {
      if (taxMode == 'inclusive') {
        penBase = penalty / (1.0 + maxLineTaxRate / 100.0);
        penTax = penalty - penBase;
        penGrand = penalty;
      } else {
        penTax = penalty * (maxLineTaxRate / 100.0);
        penGrand = penalty + penTax;
      }
    }
    sub += penBase;
    tax += penTax;
    final gt = (preDiscGrand + penGrand - discount).clamp(0.0, double.infinity);
    return (
      isRental: true,
      isDayZero: isDayZero,
      dayCount: dayCount,
      subtotal: sub,
      taxAmount: tax,
      grandTotal: gt,
      balance: (gt + ro) - ap,
    );
  }

  static Future<void> cancelPurchaseOrder(int poId) async {
    final db = await getDatabase();
    await db.purchaseOrdersDao.cancelPurchaseOrder(poId);
  }

  static Future<List<Map<String, dynamic>>> getVendorPaymentHistory({String? poNumber, int? poId}) async {
    final db = await getDatabase();
    return db.financeDao.getVendorPaymentHistory(poNumber: poNumber, poId: poId);
  }

  static Future<String> getActiveDbFile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
  }

  static Future<void> loadOrResetDemoBusiness({bool reset = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await closeDatabase();
    final dir = await getApplicationDocumentsDirectory();
    final demoFile = File('${dir.path}/${DemoBusinessSeeder.dbFileName}');
    final mediaDir = await getBusinessMediaDir(DemoBusinessSeeder.dbFileName);

    if (reset) {
      for (final suffix in ['', '-wal', '-shm', '-journal']) {
        final f = File('${demoFile.path}$suffix');
        if (await f.exists()) {
          try { await f.delete(); } catch (_) {}
        }
      }
      if (await mediaDir.exists()) {
        try { await mediaDir.delete(recursive: true); } catch (_) {}
      }
    }

    _activeDbFile = DemoBusinessSeeder.dbFileName;
    await prefs.setString('active_db_file', DemoBusinessSeeder.dbFileName);
    await prefs.setString('display_name_${DemoBusinessSeeder.dbFileName}', DemoBusinessSeeder.displayName);

    final db = await getDatabase();
    if (reset || await db.partiesDao.needsDemoSeeding()) {
      await DemoBusinessSeeder.seedDatabase(db, mediaDir);
    }
    await getBusinessInfo();
  }

  static Future<bool> deleteBusinessAccount(String dbFileName) async {
    if (dbFileName == DemoBusinessSeeder.dbFileName) return false;
    final prefs = await SharedPreferences.getInstance();
    final currentActive = prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
    if (dbFileName == currentActive) return false;

    final accounts = (prefs.getStringList('registered_accounts') ?? ['rental_manager_v1.db'])
        .where((f) => f != DemoBusinessSeeder.dbFileName)
        .toList();
    if (accounts.isEmpty) accounts.add('rental_manager_v1.db');
    if (accounts.length <= 1) return false;

    final docs = await getApplicationDocumentsDirectory();
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      final f = File('${docs.path}/$dbFileName$suffix');
      if (await f.exists()) {
        try { await f.delete(); } catch (_) {}
      }
    }
    final mediaDir = Directory('${docs.path}/media/${_dbMediaKey(dbFileName)}');
    if (await mediaDir.exists()) {
      try { await mediaDir.delete(recursive: true); } catch (_) {}
    }

    accounts.remove(dbFileName);
    await prefs.setStringList('registered_accounts', accounts);
    await prefs.remove('display_name_$dbFileName');
    return true;
  }

  static Future<void> closeDatabase() async {
    _cachedBizInfo = null;
    final pending = _dbFuture;
    _dbFuture = null;
    if (pending != null) {
      try {
        final opened = await pending;
        if (opened.isOpen) await opened.close();
      } catch (_) {}
    }
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
  }

  static Future<AppDatabase> getDatabase() {
    if (_db != null && _db!.isOpen) return Future.value(_db!);
    return _dbFuture ??= _openDatabaseInternal().catchError((Object e) {
      _dbFuture = null;
      throw e;
    });
  }

  static Future<AppDatabase> _openDatabaseInternal() async {
    final prefs = await SharedPreferences.getInstance();
    _activeDbFile = prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/$_activeDbFile';
    final db = AppDatabase.openFile(File(path));
    await db.doWhenOpened((_) {});
    _db = db;
    return db;
  }

  // --- EXPENSE TRACKING LOGIC ---
  static Future<List<Map<String, dynamic>>> getExpenses({String? search}) async {
    final db = await getDatabase();
    return db.financeDao.getExpenses(search: search);
  }

  static Future<List<String>> getExpenseCategories({String? type}) async {
    final db = await getDatabase();
    return db.financeDao.getExpenseCategories(type: type);
  }

  static Future<List<Map<String, dynamic>>> getExpenseCategoryTree({String? type}) async {
    final db = await getDatabase();
    return db.financeDao.getExpenseCategoryTree(type: type);
  }

  static Future<int> upsertExpenseCategory({
    int? id,
    required String type,
    required String name,
    int? parentId,
    required String iconKey,
  }) async {
    final db = await getDatabase();
    return db.financeDao.upsertExpenseCategory(
      id: id,
      type: type,
      name: name,
      parentId: parentId,
      iconKey: iconKey,
    );
  }

  static Future<void> deleteExpenseCategory(int id, {String? reassignToName}) async {
    final db = await getDatabase();
    return db.financeDao.deleteExpenseCategory(id, reassignToName: reassignToName);
  }

  static Future<int> renameExpenseCategory(
    String type,
    String oldCategory,
    String newCategory,
  ) async {
    final db = await getDatabase();
    return db.financeDao.renameExpenseCategory(type, oldCategory, newCategory);
  }

  static String inferAccountType(String method) =>
      FinanceDao.inferAccountType(method);

  static String normalizeAccountType(String raw, {String fallbackMethod = ''}) =>
      FinanceDao.normalizeAccountType(raw, fallbackMethod: fallbackMethod);

  static Future<List<String>> getExpenseVendors() async {
    final db = await getDatabase();
    return db.financeDao.getExpenseVendors();
  }

  static Future<Map<String, dynamic>> getCashBankBalances() async {
    final db = await getDatabase();
    return db.financeDao.getCashBankBalances();
  }

  static Future<int> insertExpenseRevenue(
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
    final db = await getDatabase();
    return db.financeDao.insertExpenseRevenue(
      date,
      type,
      category,
      amount,
      method,
      vendor,
      notes,
      subcategory: subcategory,
      accountType: accountType,
      toAccountType: toAccountType,
      isReimbursement: isReimbursement,
      cashAccountId: cashAccountId,
      toCashAccountId: toCashAccountId,
    );
  }

  static Future<int> updateExpenseRevenue(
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
    final db = await getDatabase();
    return db.financeDao.updateExpenseRevenue(
      id,
      date,
      type,
      category,
      amount,
      method,
      vendor,
      notes,
      subcategory: subcategory,
      accountType: accountType,
      toAccountType: toAccountType,
      isReimbursement: isReimbursement,
      cashAccountId: cashAccountId,
      toCashAccountId: toCashAccountId,
    );
  }

  static Future<int> deleteExpense(int id) async {
    final db = await getDatabase();
    final res = await db.financeDao.deleteExpense(id);
    for (final rel in res.attachmentPaths) {
      final f = await resolveAttachmentFile(rel);
      if (f != null) {
        try { if (await f.exists()) await f.delete(); } catch (_) {}
      }
    }
    return res.deletedCount;
  }

  // ------------------------------------------
  // PROCUREMENT & SUPPLIER LOGISTICS
  // ------------------------------------------

  static Future<List<Map<String, dynamic>>> getSuppliers() async {
    final db = await getDatabase();
    return db.partiesDao.getCustomers(partyType: 'Supplier');
  }

  static Future<int> createPurchaseOrder(
    Map<String, dynamic> poData,
    List<Map<String, dynamic>> items,
  ) async {
    final db = await getDatabase();
    return db.purchaseOrdersDao.createPurchaseOrder(poData, items);
  }

  static Future<void> receivePOItemsPartial(
    int poId,
    List<Map<String, dynamic>> receipts,
    String receivedDate, {
    String billNumber = '',
  }) async {
    final db = await getDatabase();
    await db.purchaseOrdersDao.receivePOItemsPartial(
      poId,
      receipts,
      receivedDate,
      billNumber: billNumber,
    );
  }

  static Future<void> returnVendorRental(
    int poId,
    String returnDate, {
    String billNumber = '',
    double penaltyFee = 0.0,
    double discount = 0.0,
  }) async {
    final db = await getDatabase();
    await db.purchaseOrdersDao.returnVendorRental(
      poId,
      returnDate,
      billNumber: billNumber,
      penaltyFee: penaltyFee,
      discount: discount,
      calcLineRentFn: RentalUtils.calculateLineRent,
    );
  }

  static Future<List<Map<String, dynamic>>> getPurchaseOrders({bool? isReceived}) async {
    final db = await getDatabase();
    return db.purchaseOrdersDao.getPurchaseOrders(isReceived: isReceived);
  }

  // ------------------------------------------
  // ACCOUNTS PAYABLE (A/P) LEDGER
  // ------------------------------------------
  static Future<int?> recordPOPayment(
    int poId,
    double amount,
    String method,
    String date,
    String poNumber,
    String supplierName, {
    double discountAmount = 0.0,
    double roundOff = 0.0,
    String batchId = '',
    String referenceNo = '',
    String notes = '',
    int? cashAccountId,
  }) async {
    final db = await getDatabase();
    return db.financeDao.recordPOPayment(
      poId,
      amount,
      method,
      date,
      discountAmount: discountAmount,
      roundOff: roundOff,
      batchId: batchId,
      referenceNo: referenceNo,
      notes: notes,
      cashAccountId: cashAccountId,
    );
  }

  static Future<({String batchId, List<int> logIds})> recordBulkPOPayment({
    required List<Map<String, dynamic>> allocations,
    required String method,
    required String paidAt,
    String referenceNo = '',
    String notes = '',
    int? cashAccountId,
    String customBatchId = '',
  }) async {
    final db = await getDatabase();
    return db.financeDao.recordBulkPOPayment(
      allocations: allocations,
      method: method,
      paidAt: paidAt,
      referenceNo: referenceNo,
      notes: notes,
      cashAccountId: cashAccountId,
      customBatchId: customBatchId,
    );
  }

  static Future<int> deleteVendorPaymentLog(int logId, {bool deleteWholeBatch = false}) async {
    final db = await getDatabase();
    final res = await db.financeDao.deleteVendorPaymentLog(
      logId,
      deleteWholeBatch: deleteWholeBatch,
    );
    for (final rel in res.attachmentPaths) {
      final f = await resolveAttachmentFile(rel);
      if (f != null) {
        try { if (await f.exists()) await f.delete(); } catch (_) {}
      }
    }
    return res.deletedCount;
  }

  static Future<void> writeOffBadDebt(
    int firstId,
    double amount,
    List<int> allIds, {
    double? maxAllowedBalance,
  }) async {
    final db = await getDatabase();
    await db.financeDao.writeOffBadDebt(
      firstId,
      amount,
      allIds,
      maxAllowedBalance: maxAllowedBalance,
    );
  }

  static Future<int> recoverBadDebt(
    int firstId,
    double amount,
    String method, {
    String? paidAt,
    String referenceNo = '',
    int? cashAccountId,
  }) async {
    final db = await getDatabase();
    return db.financeDao.recoverBadDebt(
      firstId,
      amount,
      method,
      paidAt: paidAt,
      referenceNo: referenceNo,
      cashAccountId: cashAccountId,
      isSettledFn: _isGroupSettled,
    );
  }

  static Future<List<Map<String, dynamic>>> getBadDebtRecoveries() async {
    final db = await getDatabase();
    return db.financeDao.getBadDebtRecoveries();
  }

  static Future<bool> reverseBadDebtRecovery(int logId) async {
    final db = await getDatabase();
    final res = await db.financeDao.reverseBadDebtRecovery(
      logId,
      isSettledFn: _isGroupSettled,
    );
    for (final rel in res.attachmentPaths) {
      final f = await resolveAttachmentFile(rel);
      if (f != null) {
        try { if (await f.exists()) await f.delete(); } catch (_) {}
      }
    }
    return res.reversed;
  }

  // ------------------------------------------
  // CREDIT NOTES (A/R), DEBIT NOTES (A/P) & DEDUCTION CLAIMS
  // ------------------------------------------

  static Future<String> peekNextCreditDebitNoteNumber(String side, DateTime issueDate) async {
    final db = await getDatabase();
    return db.financeDao.peekNextCreditDebitNoteNumber(side, isoDate(issueDate));
  }

  static Future<int> createCreditDebitNote({
    required String side,
    required String sourceDocType,
    required int sourceDocId,
    int? partyId,
    String partyName = '',
    required String issueDate,
    String status = 'issued',
    String externalRefNo = '',
    String reasonCode = 'Other',
    bool affectsTax = true,
    required double subtotal,
    double taxRate = 0.0,
    double taxAmount = 0.0,
    double? grandTotalOverride,
    double autoAllocateCap = 0.0,
    List<Map<String, dynamic>> lineItems = const [],
    String notes = '',
  }) async {
    final db = await getDatabase();
    return db.financeDao.createCreditDebitNote(
      side: side,
      sourceDocType: sourceDocType,
      sourceDocId: sourceDocId,
      partyId: partyId,
      partyName: partyName,
      issueDate: issueDate,
      status: status,
      externalRefNo: externalRefNo,
      reasonCode: reasonCode,
      affectsTax: affectsTax,
      subtotal: subtotal,
      taxRate: taxRate,
      taxAmount: taxAmount,
      grandTotalOverride: grandTotalOverride,
      autoAllocateCap: autoAllocateCap,
      lineItems: lineItems,
      notes: notes,
    );
  }

  static Future<String> approvePendingClaim(
    int noteId, {
    required double approvedAmount,
    required bool affectsTax,
    double taxRate = 0.0,
    double autoAllocateCap = 0.0,
    String? issueDate,
    String noteSuffix = '',
  }) async {
    final db = await getDatabase();
    return db.financeDao.approvePendingClaim(
      noteId,
      approvedAmount: approvedAmount,
      affectsTax: affectsTax,
      taxRate: taxRate,
      autoAllocateCap: autoAllocateCap,
      issueDate: issueDate,
      noteSuffix: noteSuffix,
    );
  }

  static Future<void> rejectPendingClaim(int noteId, {String reason = ''}) async {
    final db = await getDatabase();
    return db.financeDao.rejectPendingClaim(noteId, reason: reason);
  }

  static Future<void> updateCreditDebitNote(
    int noteId, {
    String? externalRefNo,
    String? notes,
    String? issueDate,
    double? subtotal,
    double? taxRate,
    double? taxAmount,
    double? grandTotal,
  }) async {
    final db = await getDatabase();
    return db.financeDao.updateCreditDebitNote(
      noteId,
      externalRefNo: externalRefNo,
      notes: notes,
      issueDate: issueDate,
      subtotal: subtotal,
      taxRate: taxRate,
      taxAmount: taxAmount,
      grandTotal: grandTotal,
    );
  }

  static Future<List<Map<String, dynamic>>> getNoteAllocationsForTargetDoc(
    String targetDocType,
    int targetDocId,
  ) async {
    final db = await getDatabase();
    return db.financeDao.getNoteAllocationsForTargetDoc(targetDocType, targetDocId);
  }

  static Future<void> voidCreditDebitNote(int noteId, {String reason = ''}) async {
    final db = await getDatabase();
    final affectedAllocs = await (db.select(db.noteAllocations)
          ..where((a) => a.noteId.equals(noteId)))
        .get();
    final arOrderIds = affectedAllocs
        .where((a) => a.targetDocType == 'order')
        .map((a) => a.targetDocId)
        .toSet();
    await db.financeDao.voidCreditDebitNote(noteId, reason: reason);
    if (arOrderIds.isNotEmpty) {
      final allocMap = await db.financeDao.getAllocatedCreditByTarget('order');
      for (final oid in arOrderIds) {
        final cn = allocMap[oid] ?? 0.0;
        await db.ordersDao.syncGroupSettlement(
          orderId: oid,
          isSettledFn: (lines, oId, rId) => _isGroupSettled(lines, oId, rId, allocatedCredit: cn),
        );
      }
    }
  }

  static Future<void> allocateCreditToTarget(
    int noteId, {
    required int targetDocId,
    required double amount,
  }) async {
    final db = await getDatabase();
    return db.financeDao.allocateCreditToTarget(
      noteId,
      targetDocId: targetDocId,
      amount: amount,
    );
  }

  static Future<int> refundAvailableCredit(
    int noteId, {
    required double amount,
    required String method,
    String? paidAt,
    String referenceNo = '',
  }) async {
    final db = await getDatabase();
    return db.financeDao.refundAvailableCredit(
      noteId,
      amount: amount,
      method: method,
      paidAt: paidAt,
      referenceNo: referenceNo,
    );
  }

  static Future<Map<int, double>> getAllocatedCreditByTarget(String targetDocType) async {
    final db = await getDatabase();
    return db.financeDao.getAllocatedCreditByTarget(targetDocType);
  }

  static Future<Map<int, List<({String noteNumber, double amount})>>> getAllocatedCreditDetailsByTarget(
    String targetDocType,
  ) async {
    final db = await getDatabase();
    return db.financeDao.getAllocatedCreditDetailsByTarget(targetDocType);
  }

  static Future<List<Map<String, dynamic>>> getCreditDebitNoteItems(int noteId) async {
    final db = await getDatabase();
    return db.financeDao.getCreditDebitNoteItems(noteId);
  }

  static Future<int> applyCreditsInBulk(
    List<({int noteId, int targetDocId, double amount})> allocations, {
    String batchId = '',
    String? paidAt,
  }) async {
    final db = await getDatabase();
    return db.financeDao.applyCreditsInBulk(allocations, batchId: batchId, paidAt: paidAt);
  }

  static Future<List<Map<String, dynamic>>> getCreditDebitNotes({
    String? side,
    String? status,
    int? sourceDocId,
  }) async {
    final db = await getDatabase();
    return db.financeDao.getCreditDebitNotes(
      side: side,
      status: status,
      sourceDocId: sourceDocId,
    );
  }

  static Future<Map<String, dynamic>?> getCreditDebitNoteById(int noteId) async {
    final db = await getDatabase();
    return db.financeDao.getCreditDebitNoteById(noteId);
  }

  static Future<Uint8List> generatePdfCreditDebitNote(
    int noteId, {
    String pageSize = 'A4',
  }) {
    return PdfService.generatePdfCreditDebitNote(noteId, pageSize: pageSize);
  }

  static String formatDateFromDt(DateTime dt) => formatDateByPreference(dt);

  static String formatDateString(String? s) {
    if (s == null || s.isEmpty) return '';
    try {
      return formatDateFromDt(DateTime.parse(s));
    } catch (_) {
      return s;
    }
  }

  static String isoDate(DateTime dt) => dbIsoDate(dt);
  static String isoNow() => dbIsoNow();

  static String formatPaymentTerms(int? days) {
    if (days == null || days < 0) return 'Off';
    if (days == 0) return 'Due on Receipt';
    return 'NET $days';
  }

  static String computeDueDate(String baseIso, int? termDays) =>
      dbComputeDueDate(baseIso, termDays);

  // ------------------------------------------
  // SQL SCALABILITY & PAGINATION ENGINE
  // ------------------------------------------
  static Future<Map<String, dynamic>> getDashboardData() async {
    final db = await getDatabase();
    final rows = await db.reportsDao.getNonCancelledRentalRows(includeItemName: true);
    final arAlloc = await db.financeDao.getAllocatedCreditByTarget('order');
    final apAlloc = await db.financeDao.getAllocatedCreditByTarget('purchase_order');
    final groups = groupRentalsByInvoice(rows);

    double pendingCollections = 0.0;
    final custStats = <String, ({int invoices, double revenue})>{};

    for (final g in groups) {
      final cn = g.orderId != null ? (arAlloc[g.orderId!] ?? 0.0) : 0.0;
      final netBal = g.isCancelled ? g.balance : (g.balance - cn);
      if (!g.isCancelled && g.isFullyReturned && !g.isSettled && netBal > 0.01) {
        pendingCollections += netBal;
      }
      final name = g.contractor.trim();
      if (name.isNotEmpty && (!g.isSale || g.isFullyReturned)) {
        final prev = custStats[name] ?? (invoices: 0, revenue: 0.0);
        custStats[name] = (
          invoices: prev.invoices + 1,
          revenue: prev.revenue + g.calculateTotalCost(),
        );
      }
    }

    final topList = custStats.entries
        .map((e) => {'name': e.key, 'invoices': e.value.invoices, 'revenue': e.value.revenue})
        .toList()
      ..sort((a, b) => (b['revenue'] as double).compareTo(a['revenue'] as double));

    final pos = await db.reportsDao.getReceivedActivePurchaseOrders();
    double pendingPayables = 0.0;
    for (final po in pos) {
      final poId = po['id'] as int?;
      final dn = poId != null ? (apAlloc[poId] ?? 0.0) : 0.0;
      final bal = poBalance(po) - dn;
      if (bal > 0.01) pendingPayables += bal;
    }

    return {
      'pendingCollections': pendingCollections,
      'pendingPayables': pendingPayables,
      'topCustomers': topList.take(5).toList(),
    };
  }

  /// Pure CPA-aligned dashboard analytics calculator covering Week, Month, and Quarter
  /// in a single pass so UI period toggles are instant and unit-testable without SQLite.
  static Map<String, dynamic> computeDashboardAnalytics({
    required List<Map<String, dynamic>> rentalRows,
    required List<Map<String, dynamic>> receivedActivePOs,
    required List<Map<String, dynamic>> vendorRentalRows,
    required List<Map<String, dynamic>> nonPoExpenses,
    required List<Map<String, dynamic>> issuedNotes,
    Map<int, double> arAllocMap = const {},
    Map<int, double> apAllocMap = const {},
    Set<int>? rentalPoIds,
    int fyStartMonth = 4,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final hireInPoIds = rentalPoIds ??
        vendorRentalRows
            .map((p) => p['id'])
            .whereType<int>()
            .toSet();

    // 1. A/R, A/P, active customers & top customers
    final allGroups = groupRentalsByInvoice(rentalRows);
    double pendingCollections = 0.0;
    double refundDueTotal = 0.0;
    int openArCount = 0;
    final activeCustKeys = <String>{};
    final custStats = <String, ({int invoices, double revenue})>{};

    final activeGroups = <RentalGroup>[];
    for (final g in allGroups) {
      final cn = g.orderId != null ? (arAllocMap[g.orderId!] ?? 0.0) : 0.0;
      final netBal = g.isCancelled ? g.balance : (g.balance - cn);
      if ((g.isFullyReturned || g.isCancelled) && !g.isSettled) {
        if (!g.isCancelled && netBal > 0.01) {
          pendingCollections += netBal;
          openArCount++;
        } else if (netBal < -0.01) {
          refundDueTotal += -netBal;
        }
      }
      if (!g.isCancelled) {
        activeGroups.add(g);
        if (!g.isFullyReturned) {
          final key = g.customerId != null
              ? 'id:${g.customerId}'
              : 'n:${g.contractor.trim().toLowerCase()}';
          if (key != 'n:') activeCustKeys.add(key);
        }
        final name = g.contractor.trim();
        if (name.isNotEmpty && (!g.isSale || g.isFullyReturned)) {
          final prev = custStats[name] ?? (invoices: 0, revenue: 0.0);
          custStats[name] = (
            invoices: prev.invoices + 1,
            revenue: prev.revenue + g.calculateTotalCost(),
          );
        }
      }
    }

    final topList = custStats.entries
        .map((e) => {'name': e.key, 'invoices': e.value.invoices, 'revenue': e.value.revenue})
        .toList()
      ..sort((a, b) => (b['revenue'] as double).compareTo(a['revenue'] as double));

    double pendingPayables = 0.0;
    double overpaidPoTotal = 0.0;
    int openPoCount = 0;
    for (final po in receivedActivePOs) {
      final poId = po['id'] as int?;
      final dn = poId != null ? (apAllocMap[poId] ?? 0.0) : 0.0;
      final bal = poBalance(po) - dn;
      if (bal > 0.01) {
        pendingPayables += bal;
        openPoCount++;
      } else if (bal < -0.01) {
        overpaidPoTotal += -bal;
      }
    }

    // 2. Period window helper matching Financial Reports -> P&L accrual rules
    const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    DateTime? pureDate(dynamic raw) {
      final d = dbSafeParseDate(raw);
      return d == null ? null : DateTime(d.year, d.month, d.day);
    }

    Map<String, dynamic> buildPeriod({
      required DateTime curStart,
      required DateTime curEnd,
      required DateTime prevStart,
      required DateTime prevEnd,
      required List<String> labels,
      required int Function(DateTime d) bucketIndexOf,
    }) {
      bool inRange(DateTime d, DateTime s, DateTime e) => !d.isBefore(s) && !d.isAfter(e);

      final buckets = List.generate(
        labels.length,
        (i) => {'label': labels[i], 'rentals': 0.0, 'sales': 0.0, 'expenses': 0.0},
      );

      double cRental = 0.0, cSales = 0.0, cCogs = 0.0, cPen = 0.0, cOther = 0.0, cDisc = 0.0, cBd = 0.0, cRo = 0.0, cExp = 0.0, cVrent = 0.0, cCn = 0.0, cDn = 0.0;
      double pRental = 0.0, pSales = 0.0, pCogs = 0.0, pPen = 0.0, pOther = 0.0, pDisc = 0.0, pBd = 0.0, pRo = 0.0, pExp = 0.0, pVrent = 0.0, pCn = 0.0, pDn = 0.0;

      for (final g in activeGroups) {
        if (g.isSale && !g.isFullyReturned) continue;
        final d = pureDate(_groupAccrualDate(g));
        if (d == null) continue;
        final isCur = inRange(d, curStart, curEnd);
        final isPrev = !isCur && inRange(d, prevStart, prevEnd);
        if (!isCur && !isPrev) continue;

        final fin = g.calculateFinancialBreakdown();
        final base = (fin['rentalBase'] as num?)?.toDouble() ?? 0.0;
        final pen = (fin['penaltyBase'] as num?)?.toDouble() ?? 0.0;
        double gCogs = 0.0;
        if (g.isSale) {
          for (final r in g.items) {
            if ((r['isCancelled'] as int? ?? 0) == 1) continue;
            final unitCost = (r['costBasis'] as num?)?.toDouble() ?? 0.0;
            final q = (r['qty'] as num?)?.toInt() ?? 0;
            if (unitCost > 0 && q > 0) gCogs += unitCost * q;
          }
        }
        if (isCur) {
          if (g.isSale) {
            cSales += base;
            cCogs += gCogs;
          } else {
            cRental += base;
          }
          cPen += pen;
          cDisc += g.discount;
          cBd += g.badDebt;
          cRo += g.roundOff;
          final idx = bucketIndexOf(d);
          if (idx >= 0 && idx < buckets.length) {
            if (g.isSale) {
              buckets[idx]['sales'] = (buckets[idx]['sales'] as double) + base;
            } else {
              buckets[idx]['rentals'] = (buckets[idx]['rentals'] as double) + base;
            }
          }
        } else {
          if (g.isSale) {
            pSales += base;
            pCogs += gCogs;
          } else {
            pRental += base;
          }
          pPen += pen;
          pDisc += g.discount;
          pBd += g.badDebt;
          pRo += g.roundOff;
        }
      }

      for (final po in vendorRentalRows) {
        final recStr = (po['receivedDate'] as String? ?? '').trim();
        final d = pureDate(recStr.isNotEmpty ? recStr : po['orderDate']);
        if (d == null) continue;
        final isCur = inRange(d, curStart, curEnd);
        final isPrev = !isCur && inRange(d, prevStart, prevEnd);
        if (!isCur && !isPrev) continue;

        final eff = effectivePOFinancials(po);
        final isRec = (po['isReceived'] as int? ?? 1) == 1;
        // returnVendorRental already folds penaltyBase into po.subtotal when received.
        final penalty = isRec ? 0.0 : ((po['penaltyFee'] as num?)?.toDouble() ?? 0.0);
        final poDisc = (po['discount'] as num?)?.toDouble() ?? 0.0;
        final poRo = (po['roundOff'] as num?)?.toDouble() ?? 0.0;
        final amt = ((eff.subtotal + penalty - poDisc) + poRo).clamp(0.0, double.infinity);
        if (isCur) {
          cVrent += amt;
          final idx = bucketIndexOf(d);
          if (idx >= 0 && idx < buckets.length) {
            buckets[idx]['expenses'] = (buckets[idx]['expenses'] as double) + amt;
          }
        } else {
          pVrent += amt;
        }
      }

      for (final e in nonPoExpenses) {
        final d = pureDate(e['date']);
        if (d == null) continue;
        final type = (e['type'] as String? ?? 'Expense');
        if (type == 'Transfer') continue;
        final isCur = inRange(d, curStart, curEnd);
        final isPrev = !isCur && inRange(d, prevStart, prevEnd);
        if (!isCur && !isPrev) continue;

        final amt = (e['amount'] as num?)?.toDouble() ?? 0.0;
        final isReimb = (e['isReimbursement'] as int? ?? 0) == 1;
        if (isCur) {
          if (type == 'Revenue') {
            cOther += amt;
          } else if (isReimb) {
            cExp -= amt;
            final idx = bucketIndexOf(d);
            if (idx >= 0 && idx < buckets.length) {
              buckets[idx]['expenses'] = (buckets[idx]['expenses'] as double) - amt;
            }
          } else {
            cExp += amt;
            final idx = bucketIndexOf(d);
            if (idx >= 0 && idx < buckets.length) {
              buckets[idx]['expenses'] = (buckets[idx]['expenses'] as double) + amt;
            }
          }
        } else {
          if (type == 'Revenue') {
            pOther += amt;
          } else if (isReimb) {
            pExp -= amt;
          } else {
            pExp += amt;
          }
        }
      }

      for (final n in issuedNotes) {
        final d = pureDate(n['issueDate']);
        if (d == null) continue;
        final isCur = inRange(d, curStart, curEnd);
        final isPrev = !isCur && inRange(d, prevStart, prevEnd);
        if (!isCur && !isPrev) continue;

        final affectsTax = (n['affectsTax'] as int? ?? 1) == 1;
        final amt = affectsTax
            ? ((n['subtotal'] as num?)?.toDouble() ?? 0.0)
            : ((n['grandTotal'] as num?)?.toDouble() ?? 0.0);
        if (isCur) {
          if (n['side'] == 'AP') {
            final srcPoId = n['sourceDocId'] as int?;
            if (srcPoId == null || hireInPoIds.contains(srcPoId)) {
              cDn += amt;
            }
          } else {
            cCn += amt;
          }
        } else {
          if (n['side'] == 'AP') {
            final srcPoId = n['sourceDocId'] as int?;
            if (srcPoId == null || hireInPoIds.contains(srcPoId)) {
              pDn += amt;
            }
          } else {
            pCn += amt;
          }
        }
      }

      for (final b in buckets) {
        if ((b['expenses'] as double) < 0) b['expenses'] = 0.0;
      }

      final netProfit = (cRental + cSales + cPen + cOther + cRo + cDn) - cCogs - cDisc - cCn - cExp - cVrent - cBd;
      final prevNetProfit = (pRental + pSales + pPen + pOther + pRo + pDn) - pCogs - pDisc - pCn - pExp - pVrent - pBd;
      final double? deltaPercent = prevNetProfit.abs() < 0.01
          ? null
          : ((netProfit - prevNetProfit) / prevNetProfit.abs()) * 100.0;

      return {
        'netProfit': netProfit,
        'prevNetProfit': prevNetProfit,
        'deltaPercent': deltaPercent,
        'totalRentals': cRental,
        'totalSales': cSales,
        'totalExpenses': (cExp + cVrent).clamp(0.0, double.infinity),
        'buckets': buckets,
      };
    }

    // Week: last 7 calendar days ending today
    final weekStart = today.subtract(const Duration(days: 6));
    final prevWeekEnd = weekStart.subtract(const Duration(days: 1));
    final prevWeekStart = prevWeekEnd.subtract(const Duration(days: 6));
    final weekLabels = List.generate(7, (i) => weekdayNames[weekStart.add(Duration(days: i)).weekday - 1]);
    final weekData = buildPeriod(
      curStart: weekStart,
      curEnd: today,
      prevStart: prevWeekStart,
      prevEnd: prevWeekEnd,
      labels: weekLabels,
      bucketIndexOf: (d) => d.difference(weekStart).inDays,
    );

    // Month: current calendar month (W1: 1-7, W2: 8-14, W3: 15-21, W4: 22-end)
    final monthStart = DateTime(today.year, today.month, 1);
    final monthEnd = DateTime(today.year, today.month + 1, 0);
    final prevMonthStart = DateTime(today.year, today.month - 1, 1);
    final prevMonthEnd = DateTime(today.year, today.month, 0);
    final monthData = buildPeriod(
      curStart: monthStart,
      curEnd: monthEnd,
      prevStart: prevMonthStart,
      prevEnd: prevMonthEnd,
      labels: const ['W1', 'W2', 'W3', 'W4'],
      bucketIndexOf: (d) => d.day <= 7 ? 0 : (d.day <= 14 ? 1 : (d.day <= 21 ? 2 : 3)),
    );

    // Quarter: current calendar quarter (3 actual months)
    final qStartMonth = ((today.month - 1) ~/ 3) * 3 + 1;
    final qStart = DateTime(today.year, qStartMonth, 1);
    final qEnd = DateTime(today.year, qStartMonth + 3, 0);
    final prevQStart = DateTime(today.year, qStartMonth - 3, 1);
    final prevQEnd = DateTime(today.year, qStartMonth, 0);
    final qLabels = List.generate(3, (i) => monthNames[DateTime(today.year, qStartMonth + i, 1).month - 1]);
    final quarterData = buildPeriod(
      curStart: qStart,
      curEnd: qEnd,
      prevStart: prevQStart,
      prevEnd: prevQEnd,
      labels: qLabels,
      bucketIndexOf: (d) => (d.year - qStart.year) * 12 + (d.month - qStart.month),
    );

    // Year (FY): current fiscal year (12 monthly buckets) anchored to biz.fyStartMonth
    final effFyStartMonth = fyStartMonth.clamp(1, 12);
    final fyStartYear = today.month >= effFyStartMonth ? today.year : today.year - 1;
    final fyStart = DateTime(fyStartYear, effFyStartMonth, 1);
    final fyEnd = DateTime(fyStartYear + 1, effFyStartMonth, 0);
    final prevFyStart = DateTime(fyStartYear - 1, effFyStartMonth, 1);
    final prevFyEnd = DateTime(fyStartYear, effFyStartMonth, 0);
    final fyLabels = List.generate(12, (i) => monthNames[DateTime(fyStartYear, effFyStartMonth + i, 1).month - 1]);
    final yearData = buildPeriod(
      curStart: fyStart,
      curEnd: fyEnd,
      prevStart: prevFyStart,
      prevEnd: prevFyEnd,
      labels: fyLabels,
      bucketIndexOf: (d) => (d.year - fyStart.year) * 12 + (d.month - fyStart.month),
    );

    return {
      'pendingCollections': pendingCollections,
      'openArCount': openArCount,
      'refundDueTotal': refundDueTotal,
      'pendingPayables': pendingPayables,
      'openPoCount': openPoCount,
      'overpaidPoTotal': overpaidPoTotal,
      'activeCustomers': activeCustKeys.length,
      'topCustomers': topList.take(5).toList(),
      'periods': {
        'week': weekData,
        'month': monthData,
        'quarter': quarterData,
        'year': yearData,
      },
    };
  }

  static Future<Map<String, dynamic>> getDashboardAnalytics({DateTime? now}) async {
    final db = await getDatabase();
    final rentalRows = await db.ordersDao.getFilteredLedgerRawLines();
    final receivedActivePOs = await db.reportsDao.getReceivedActivePurchaseOrders();
    final vendorRentalRows = await db.reportsDao.getVendorRentalAccrualRows();
    final nonPoExpenses = await db.reportsDao.getNonPoExpenses();
    final issuedNotes = await db.financeDao.getCreditDebitNotes(status: 'issued');
    final arAllocMap = await db.financeDao.getAllocatedCreditByTarget('order');
    final apAllocMap = await db.financeDao.getAllocatedCreditByTarget('purchase_order');
    final biz = await getBusinessInfo();
    final fyStartMonth = ((biz['fyStartMonth'] as num?)?.toInt() ?? 4).clamp(1, 12);
    return computeDashboardAnalytics(
      rentalRows: rentalRows,
      receivedActivePOs: receivedActivePOs,
      vendorRentalRows: vendorRentalRows,
      nonPoExpenses: nonPoExpenses,
      issuedNotes: issuedNotes,
      arAllocMap: arAllocMap,
      apAllocMap: apAllocMap,
      fyStartMonth: fyStartMonth,
      now: now,
    );
  }

  static Future<List<Map<String, dynamic>>> getOverdueRentals(int overdueDays) async {
    final db = await getDatabase();
    return db.ordersDao.getOverdueRentals(overdueDays);
  }

  static Future<List<Map<String, dynamic>>> getOverduePurchaseOrders() async {
    final db = await getDatabase();
    return db.purchaseOrdersDao.getOverduePurchaseOrders();
  }

  // ------------------------------------------
  // Ledger Search & Filtering (Outstanding tab)
  // ------------------------------------------
  static bool _isLedgerIdIntent(String rawSearch) {
    final trimmed = rawSearch.trim();
    if (trimmed.isEmpty) return false;
    return RegExp(r'^\s*#?\s*\d+\s*$').hasMatch(trimmed);
  }

  static String _normalizeLedgerText(String input) => input
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]'), '');

  static int? _ledgerGroupIdOf(RentalGroup group) =>
      group.orderId ?? group.fallbackId ?? (group.items.firstOrNull?['id'] as int?);

  static bool _ledgerMatchesSearch(
    RentalGroup group,
    String rawSearch, {
    List<({String noteNumber, double amount})> allocatedNotes = const [],
  }) {
    final trimmed = rawSearch.trim();
    if (trimmed.isEmpty) return true;

    final lower = trimmed.toLowerCase();
    final normalized = _normalizeLedgerText(trimmed);
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    final parsedSearchId = int.tryParse(digitsOnly);
    final groupId = _ledgerGroupIdOf(group);

    if (_isLedgerIdIntent(trimmed) && parsedSearchId != null && groupId == parsedSearchId) {
      return true;
    }

    final fields = <String>[
      group.contractor,
      group.phone,
      group.phone2,
      group.address,
      group.proformaNumber,
      group.invoiceNumber,
      group.customerRefNo,
      ...allocatedNotes.map((n) => n.noteNumber),
      if (groupId != null) groupId.toString(),
      ...group.items.map((i) => i['orderCustomerName'] as String? ?? ''),
    ];

    for (final f in fields) {
      final v = f.toLowerCase();
      if (v.contains(lower)) return true;
      if (normalized.isNotEmpty && _normalizeLedgerText(v).contains(normalized)) return true;
    }

    if (parsedSearchId != null && groupId != null && groupId.toString().contains(parsedSearchId.toString())) {
      return true;
    }
    return false;
  }

  static Future<List<RentalGroup>> getFilteredLedgerGroups({
    required String filterMode,
    required String search,
    int? orderId,
    int? fallbackRentalId,
  }) async {
    final db = await getDatabase();
    final lines = await db.ordersDao.getFilteredLedgerRawLines();
    var groups = groupRentalsByInvoice(lines);

    final trimmedSearch = search.trim();
    final digitsOnly = trimmedSearch.replaceAll(RegExp(r'[^0-9]'), '');
    final parsedSearchId = int.tryParse(digitsOnly);
    final scopedGroupId = orderId ??
        fallbackRentalId ??
        ((_isLedgerIdIntent(trimmedSearch) && parsedSearchId != null) ? parsedSearchId : null);

    final arAlloc = await db.financeDao.getAllocatedCreditByTarget('order');
    double netBalOf(RentalGroup g) {
      final cn = g.orderId != null ? (arAlloc[g.orderId!] ?? 0.0) : 0.0;
      return g.isCancelled ? g.balance : (g.balance - cn);
    }

    if (scopedGroupId != null) {
      groups = groups.where((g) => _ledgerGroupIdOf(g) == scopedGroupId).toList();
      groups = groups.where((g) {
        final nb = netBalOf(g);
        return !g.isSettled && (g.isCancelled ? nb < -0.01 : nb.abs() > 0.01);
      }).toList();
      return groups;
    }

    groups = groups.where((g) => (g.isFullyReturned || g.isCancelled) && !g.isSettled).toList();
    if (filterMode == 'Amount Due') {
      groups = groups.where((g) => !g.isCancelled && netBalOf(g) > 0.01).toList();
    } else if (filterMode == 'Refund Due') {
      groups = groups.where((g) => netBalOf(g) < -0.01).toList();
    } else {
      groups = groups.where((g) {
        final nb = netBalOf(g);
        return (!g.isCancelled && nb > 0.01) || nb < -0.01;
      }).toList();
    }

    if (trimmedSearch.isNotEmpty) {
      final allocDetails = await db.financeDao.getAllocatedCreditDetailsByTarget('order');
      groups = groups.where((g) {
        final notes = g.orderId != null ? (allocDetails[g.orderId!] ?? const []) : const <({String noteNumber, double amount})>[];
        return _ledgerMatchesSearch(g, trimmedSearch, allocatedNotes: notes);
      }).toList();
    }

    groups.sort((a, b) {
      final byDate = b.checkoutDate.compareTo(a.checkoutDate);
      if (byDate != 0) return byDate;
      return (_ledgerGroupIdOf(b) ?? 0).compareTo(_ledgerGroupIdOf(a) ?? 0);
    });
    return groups;
  }

  static Future<Map<String, double>> getLedgerTotals({
    required String filterMode,
    required String search,
    int? orderId,
    int? fallbackRentalId,
  }) async {
    final db = await getDatabase();
    final arAlloc = await db.financeDao.getAllocatedCreditByTarget('order');
    final groups = await getFilteredLedgerGroups(
      filterMode: filterMode,
      search: search,
      orderId: orderId,
      fallbackRentalId: fallbackRentalId,
    );
    double totalDue = 0.0;
    double totalRefund = 0.0;
    for (final g in groups) {
      final cn = g.orderId != null ? (arAlloc[g.orderId!] ?? 0.0) : 0.0;
      final nb = g.isCancelled ? g.balance : (g.balance - cn);
      if (!g.isCancelled && nb > 0.01) totalDue += nb;
      if (nb < -0.01) totalRefund += nb.abs();
    }
    return {
      'totalDue': totalDue,
      'totalRefund': totalRefund,
      'count': groups.length.toDouble(),
    };
  }

  static Future<List<RentalGroup>> getPaginatedLedgerGroups({
    required int offset,
    required int limit,
    required String filterMode,
    required String search,
    String sortMode = 'Date (Newest)',
    int? orderId,
    int? fallbackRentalId,
  }) async {
    final groups = List<RentalGroup>.from(
      await getFilteredLedgerGroups(
        filterMode: filterMode,
        search: search,
        orderId: orderId,
        fallbackRentalId: fallbackRentalId,
      ),
    );
    switch (sortMode) {
      case 'Date (Oldest)':
        groups.sort((a, b) => a.checkoutDate.compareTo(b.checkoutDate));
        break;
      case 'Highest Due':
      case 'Highest Balance':
        groups.sort((a, b) => b.balance.abs().compareTo(a.balance.abs()));
        break;
      case 'Lowest Due':
        groups.sort((a, b) => a.balance.abs().compareTo(b.balance.abs()));
        break;
      case 'Date (Newest)':
      default:
        groups.sort((a, b) => b.checkoutDate.compareTo(a.checkoutDate));
        break;
    }
    if (offset >= groups.length || limit <= 0) return [];
    final end = (offset + limit) > groups.length ? groups.length : (offset + limit);
    return groups.sublist(offset, end);
  }

  static void invalidateFontCache() => PdfService.invalidateFontCache();

  static Future<Map<String, int>> getDashboardStats({int overdueDays = 30}) async {
    final db = await getDatabase();
    final overduePoCount = await db.purchaseOrdersDao.getOverduePoCount();
    final pendingPoCount = await db.purchaseOrdersDao.getPendingPoCount();
    return db.ordersDao.getDashboardStats(
      overdueDays: overdueDays,
      overduePoCount: overduePoCount,
      pendingPoCount: pendingPoCount,
    );
  }

  static Future<List<Map<String, dynamic>>> getActiveHoldersForItem(int itemId) async {
    final db = await getDatabase();
    return db.itemsDao.getActiveHoldersForItem(itemId);
  }

  static String normalizeCategory(String raw) => ItemsDao.normalizeCategory(raw);

  static Future<List<Map<String, dynamic>>> getItems({String? search, String? category}) async {
    final db = await getDatabase();
    return db.itemsDao.getItems(search: search, category: category);
  }

  static Future<List<String>> getCategories() async {
    final db = await getDatabase();
    return db.itemsDao.getCategories();
  }

  static Future<int> renameItemCategory(String oldCategory, String newCategory) async {
    final db = await getDatabase();
    return db.itemsDao.renameCategory(oldCategory, newCategory);
  }

  static Future<void> insertItem(
    String name,
    int total,
    String category,
    String notes, {
    double purchasePrice = 0.0,
    String purchaseDate = '',
    int expectedLifeMonths = 0,
    double? defaultTaxRate,
    String taxCode = '',
    String billingUnit = 'day',
    String unit = '',
    double? defaultRentalRate,
    double? defaultSalePrice,
    int lostQty = 0,
    int underRepairQty = 0,
    int trackSerials = 0,
    String itemType = 'goods',
    String rentalTaxCode = '',
  }) async {
    final db = await getDatabase();
    await db.itemsDao.insertItem(
      name,
      total,
      category,
      notes,
      purchasePrice: purchasePrice,
      purchaseDate: purchaseDate,
      expectedLifeMonths: expectedLifeMonths,
      defaultTaxRate: defaultTaxRate,
      taxCode: taxCode,
      billingUnit: billingUnit,
      unit: unit,
      defaultRentalRate: defaultRentalRate,
      defaultSalePrice: defaultSalePrice,
      lostQty: lostQty,
      underRepairQty: underRepairQty,
      trackSerials: trackSerials,
      itemType: itemType,
      rentalTaxCode: rentalTaxCode,
    );
  }

  static Future<void> updateItem(
    int id,
    String name,
    int total,
    String category,
    String notes, {
    double purchasePrice = 0.0,
    String purchaseDate = '',
    int expectedLifeMonths = 0,
    double? defaultTaxRate,
    String taxCode = '',
    String billingUnit = 'day',
    String unit = '',
    double? defaultRentalRate,
    double? defaultSalePrice,
    int? lostQty,
    int? underRepairQty,
    int? trackSerials,
    String? itemType,
    String? rentalTaxCode,
  }) async {
    final db = await getDatabase();
    await db.itemsDao.updateItem(
      id,
      name,
      total,
      category,
      notes,
      purchasePrice: purchasePrice,
      purchaseDate: purchaseDate,
      expectedLifeMonths: expectedLifeMonths,
      defaultTaxRate: defaultTaxRate,
      taxCode: taxCode,
      billingUnit: billingUnit,
      unit: unit,
      defaultRentalRate: defaultRentalRate,
      defaultSalePrice: defaultSalePrice,
      lostQty: lostQty,
      underRepairQty: underRepairQty,
      trackSerials: trackSerials,
      itemType: itemType,
      rentalTaxCode: rentalTaxCode,
    );
  }

  static Future<List<Map<String, dynamic>>> getAllRentals({String? search, int? limit, int? offset}) async {
    final db = await getDatabase();
    return db.ordersDao.getAllRentals(search: search, limit: limit, offset: offset);
  }

  static Future<void> updateRentalGroup(
    RentalGroup group, {
    required String contractor,
    required String phone,
    required String phone2,
    required String address,
    required double advanceDeposit,
    required String paymentMethod,
    required String checkoutDate,
    required String notes,
    String expectedReturnDate = '',
    String? customerRefNo,
    bool updatePaymentTerms = false,
    int? paymentTermDays,
  }) async {
    final db = await getDatabase();
    await db.ordersDao.updateRentalGroup(
      orderId: group.orderId,
      fallbackId: group.fallbackId,
      groupItems: group.items,
      isCancelled: group.isCancelled,
      groupCheckoutDate: group.checkoutDate,
      contractor: contractor,
      phone: phone,
      phone2: phone2,
      address: address,
      advanceDeposit: advanceDeposit,
      paymentMethod: paymentMethod,
      checkoutDate: checkoutDate,
      notes: notes,
      expectedReturnDate: expectedReturnDate,
      customerRefNo: customerRefNo,
      updatePaymentTerms: updatePaymentTerms,
      paymentTermDays: paymentTermDays,
      allowFinalInvoiceEditing: appSettingsNotifier.allowFinalInvoiceEditing,
      formatMoneyFn: formatMoney,
      isSettledFn: _isGroupSettled,
    );
  }

  static Future<void> returnOrderGroup(
    List<Map<String, dynamic>> items,
    String returnDate, {
    String? customerRefNo,
  }) async {
    final db = await getDatabase();
    await db.ordersDao.returnOrderGroup(
      items,
      returnDate,
      customerRefNo: customerRefNo,
      isSettledFn: _isGroupSettled,
    );
  }

  static Future<void> returnMultiplePartial(
    List<Map<String, dynamic>> returns,
    String returnDate, {
    String? customerRefNo,
  }) async {
    final db = await getDatabase();
    await db.ordersDao.returnMultiplePartial(
      returns,
      returnDate,
      customerRefNo: customerRefNo,
      isSettledFn: _isGroupSettled,
    );
  }

  static Future<int?> addPaymentToRentalGroup(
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
  }) async {
    final db = await getDatabase();
    return db.financeDao.addPaymentToRentalGroup(
      firstId,
      amount,
      isFull,
      allIds,
      paymentMethod: paymentMethod,
      discountAmount: discountAmount,
      roundOff: roundOff,
      paidAt: paidAt,
      batchId: batchId,
      referenceNo: referenceNo,
      notes: notes,
      cashAccountId: cashAccountId,
      isSettledFn: _isGroupSettled,
    );
  }

  static Future<({String batchId, List<int> logIds})> recordBulkOrderPayment({
    required List<Map<String, dynamic>> allocations,
    required String paymentMethod,
    required String paidAt,
    String referenceNo = '',
    String notes = '',
    int? cashAccountId,
    String customBatchId = '',
  }) async {
    final db = await getDatabase();
    return db.financeDao.recordBulkOrderPayment(
      allocations: allocations,
      paymentMethod: paymentMethod,
      paidAt: paidAt,
      referenceNo: referenceNo,
      notes: notes,
      cashAccountId: cashAccountId,
      customBatchId: customBatchId,
      isSettledFn: _isGroupSettled,
    );
  }

  /// Atomically applies non-cash CN/DN credit offsets and records the companion
  /// cash/bank bulk settlement in a single SQLite transaction so a failure in
  /// either step rolls back both cleanly.
  static Future<({String batchId, List<int> logIds})> settleBulkAtomically({
    required bool isVendor,
    required List<({int noteId, int targetDocId, double amount})> creditAllocs,
    required List<Map<String, dynamic>> cashAllocations,
    required String method,
    required String paidAt,
    required String batchId,
    String referenceNo = '',
    String notes = '',
    int? cashAccountId,
  }) async {
    final db = await getDatabase();
    return db.transaction(() async {
      if (creditAllocs.isNotEmpty) {
        await db.financeDao.applyCreditsInBulk(
          creditAllocs,
          batchId: batchId,
          paidAt: paidAt,
        );
      }
      if (cashAllocations.isNotEmpty) {
        return isVendor
            ? await db.financeDao.recordBulkPOPayment(
                allocations: cashAllocations,
                method: method,
                paidAt: paidAt,
                referenceNo: referenceNo,
                notes: notes,
                cashAccountId: cashAccountId,
                customBatchId: batchId,
              )
            : await db.financeDao.recordBulkOrderPayment(
                allocations: cashAllocations,
                paymentMethod: method,
                paidAt: paidAt,
                referenceNo: referenceNo,
                notes: notes,
                cashAccountId: cashAccountId,
                customBatchId: batchId,
                isSettledFn: _isGroupSettled,
              );
      }
      return (batchId: batchId, logIds: const <int>[]);
    });
  }

  static Future<int> deleteOrderPaymentLog(int logId, {bool deleteWholeBatch = false}) async {
    final db = await getDatabase();
    final res = await db.financeDao.deleteOrderPaymentLog(
      logId,
      deleteWholeBatch: deleteWholeBatch,
      isSettledFn: _isGroupSettled,
    );
    for (final rel in res.attachmentPaths) {
      final f = await resolveAttachmentFile(rel);
      if (f != null) {
        try { if (await f.exists()) await f.delete(); } catch (_) {}
      }
    }
    return res.deletedCount;
  }

  static Future<void> cancelRentalGroup(List<int> rentalIds) async {
    final db = await getDatabase();
    await db.ordersDao.cancelRentalGroup(rentalIds);
  }

  static Future<List<Map<String, dynamic>>> getCustomers({String? search, String partyType = 'Customer'}) async {
    final db = await getDatabase();
    return db.partiesDao.getCustomers(search: search, partyType: partyType);
  }

  static Future<int> getNextPartySequence({required String partyType, required String prefix}) async {
    final db = await getDatabase();
    return db.partiesDao.getNextPartySequence(partyType: partyType, prefix: prefix);
  }

  static Future<void> setNextPartySequence({required String partyType, required int nextSeq}) async {
    final db = await getDatabase();
    return db.partiesDao.setNextPartySequence(partyType: partyType, nextSeq: nextSeq);
  }

  static Future<String> consumeNextPartyNumber({required String partyType, required String prefix}) async {
    final db = await getDatabase();
    return db.partiesDao.consumeNextPartyNumber(partyType: partyType, prefix: prefix);
  }

  static Future<int> insertCustomer(
    String name,
    String phone,
    String phone2,
    String email,
    String address, {
    String notes = '',
    String joinedDate = '',
    String partyType = 'Customer',
    String taxRegNo = '',
    String stateCode = '',
    String customerNumber = '',
    String bankName = '',
    String bankAccountName = '',
    String bankAccountNo = '',
    String bankCode = '',
    String bankExtra = '',
    String upiId = '',
    String upiName = '',
    String paymentLink = '',
    int? paymentTermDays,
    int taxExempt = 0,
    String exemptionCertNo = '',
  }) async {
    final db = await getDatabase();
    return db.partiesDao.insertCustomer(
      name,
      phone,
      phone2,
      email,
      address,
      notes: notes,
      joinedDate: joinedDate,
      partyType: partyType,
      taxRegNo: taxRegNo,
      stateCode: stateCode,
      customerNumber: customerNumber,
      bankName: bankName,
      bankAccountName: bankAccountName,
      bankAccountNo: bankAccountNo,
      bankCode: bankCode,
      bankExtra: bankExtra,
      upiId: upiId,
      upiName: upiName,
      paymentLink: paymentLink,
      paymentTermDays: paymentTermDays,
      taxExempt: taxExempt,
      exemptionCertNo: exemptionCertNo,
    );
  }

  static Future<void> updateCustomer(
    int id,
    String name,
    String phone,
    String phone2,
    String email,
    String address, {
    String notes = '',
    String joinedDate = '',
    int isBlacklisted = 0,
    String? partyType,
    String taxRegNo = '',
    String? stateCode,
    String customerNumber = '',
    String? bankName,
    String? bankAccountName,
    String? bankAccountNo,
    String? bankCode,
    String? bankExtra,
    String? upiId,
    String? upiName,
    String? paymentLink,
    bool updatePaymentTerms = false,
    int? paymentTermDays,
    int? taxExempt,
    String? exemptionCertNo,
  }) async {
    final db = await getDatabase();
    await db.partiesDao.updateCustomer(
      id,
      name,
      phone,
      phone2,
      email,
      address,
      notes: notes,
      joinedDate: joinedDate,
      isBlacklisted: isBlacklisted,
      partyType: partyType,
      taxRegNo: taxRegNo,
      stateCode: stateCode,
      customerNumber: customerNumber,
      bankName: bankName,
      bankAccountName: bankAccountName,
      bankAccountNo: bankAccountNo,
      bankCode: bankCode,
      bankExtra: bankExtra,
      upiId: upiId,
      upiName: upiName,
      paymentLink: paymentLink,
      updatePaymentTerms: updatePaymentTerms,
      paymentTermDays: paymentTermDays,
      taxExempt: taxExempt,
      exemptionCertNo: exemptionCertNo,
    );
  }

  static Future<void> toggleBlacklist(int id, bool blacklist) async {
    final db = await getDatabase();
    await db.partiesDao.toggleBlacklist(id, blacklist);
  }

  static Future<double> getCustomerOwedBalance(int customerId, String customerName) async {
    final db = await getDatabase();
    final rows = await db.partiesDao.getCustomerRentalRows(customerId, customerName, descending: false);
    final arAlloc = await db.financeDao.getAllocatedCreditByTarget('order');
    return groupRentalsByInvoice(rows).fold<double>(0.0, (s, g) {
      if (g.isCancelled || !g.isFullyReturned || g.isSettled) return s;
      final cn = g.orderId != null ? (arAlloc[g.orderId!] ?? 0.0) : 0.0;
      final nb = g.balance - cn;
      return nb > 0.01 ? s + nb : s;
    });
  }

  static Future<double> getSupplierOwedBalance(int supplierId, String supplierName) async {
    final db = await getDatabase();
    final rows = await db.partiesDao.getSupplierBalanceRows(supplierId, supplierName);
    final apAlloc = await db.financeDao.getAllocatedCreditByTarget('purchase_order');
    double owed = 0.0;
    for (final po in rows) {
      if ((po['isCancelled'] as int? ?? 0) == 1) continue;
      if ((po['isReceived'] as int? ?? 1) != 1) continue;
      final poId = po['id'] as int?;
      final dn = poId != null ? (apAlloc[poId] ?? 0.0) : 0.0;
      final bal = poBalance(po) - dn;
      if (bal > 0.01) owed += bal;
    }
    return owed;
  }

  static Future<List<RentalGroup>> getCustomerRentalHistory(int customerId, String customerName) async {
    final db = await getDatabase();
    final rows = await db.partiesDao.getCustomerRentalRows(customerId, customerName, descending: true);
    return groupRentalsByInvoice(rows);
  }

  static Future<Map<String, dynamic>> getCustomerLifetimeStats(int customerId, String customerName) async {
    final db = await getDatabase();
    final rows = await db.partiesDao.getCustomerRentalRows(customerId, customerName, descending: false);
    final arAlloc = await db.financeDao.getAllocatedCreditByTarget('order');
    final groups = groupRentalsByInvoice(rows);
    double totalSpent = 0.0;
    double owedBalance = 0.0;
    double refundBalance = 0.0;
    double badDebtTotal = 0.0;
    int activeRentals = 0;

    for (final g in groups) {
      if (g.isCancelled) {
        if (!g.isSettled && g.balance < -0.01) {
          refundBalance += g.balance.abs();
        }
        continue;
      }
      if (!g.isSale || g.isFullyReturned) totalSpent += g.calculateTotalCost();
      badDebtTotal += g.badDebt;
      if (!g.isFullyReturned) {
        activeRentals += g.items.where((r) => r['returned'] == 0 && (r['isCancelled'] as int? ?? 0) == 0).length;
      }
      if (g.isFullyReturned && !g.isSettled) {
        final cn = g.orderId != null ? (arAlloc[g.orderId!] ?? 0.0) : 0.0;
        final nb = g.balance - cn;
        if (nb > 0.01) owedBalance += nb;
        if (nb < -0.01) refundBalance += nb.abs();
      }
    }

    return {
      'totalSpent': totalSpent,
      'totalInvoices': groups.length,
      'activeRentals': activeRentals,
      'owedBalance': owedBalance,
      'refundBalance': refundBalance,
      'badDebt': badDebtTotal,
    };
  }

  static Future<Map<String, dynamic>> getSupplierLifetimeStats(int supplierId, String supplierName) async {
    final db = await getDatabase();
    final pos = await db.partiesDao.getSupplierPurchaseOrderRows(supplierId, supplierName);
    final apAlloc = await db.financeDao.getAllocatedCreditByTarget('purchase_order');

    double totalProcured = 0.0;
    double payableBal = 0.0;
    double overpaidBal = 0.0;
    int activePOs = 0;

    for (final po in pos) {
      final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
      final ap = (po['amountPaid'] as num?)?.toDouble() ?? 0.0;
      if (isCancelled) {
        if (ap > 0.01) overpaidBal += ap;
        continue;
      }

      final poId = po['id'] as int?;
      final dn = poId != null ? (apAlloc[poId] ?? 0.0) : 0.0;
      final gt = effectivePOFinancials(po).grandTotal;
      final bal = poBalance(po) - dn;
      final isReceived = (po['isReceived'] as int? ?? 1) == 1;

      totalProcured += gt;
      if (!isReceived) {
        activePOs++;
      } else {
        if (bal > 0.01) {
          payableBal += bal;
        } else if (bal < -0.01) {
          overpaidBal += bal.abs();
        }
      }
    }

    return {
      'totalSpent': totalProcured,
      'totalInvoices': pos.length,
      'activeRentals': activePOs,
      'owedBalance': payableBal,
      'refundBalance': overpaidBal,
      'badDebt': 0.0,
      'pos': pos,
    };
  }

  static Future<int> createOrder(
    int? customerId,
    String customerName,
    String createdDate, {
    String? taxModeOverride,
    String customerRefNo = '',
    String orderType = 'rental',
    bool isReverseCharge = false,
  }) async {
    final db = await getDatabase();
    return db.ordersDao.createOrder(
      customerId,
      customerName,
      createdDate,
      taxModeOverride: taxModeOverride,
      customerRefNo: customerRefNo,
      orderType: orderType,
      isReverseCharge: isReverseCharge,
    );
  }

  static Future<void> createOrderRentals(
    int orderId,
    List<Map<String, dynamic>> items, {
    String? orderType,
  }) async {
    final db = await getDatabase();
    await db.ordersDao.createOrderRentals(orderId, items, orderType: orderType);
  }

  static Future<Map<String, List<Map<String, dynamic>>>> getPaymentLogsForGroups(List<RentalGroup> groups) async {
    final orderIds = <int>{};
    final fallbackIds = <int>{};
    for (final g in groups) {
      if (g.orderId != null) {
        orderIds.add(g.orderId!);
      } else if (g.fallbackId != null) {
        fallbackIds.add(g.fallbackId!);
      } else {
        final id = g.items.firstOrNull?['id'] as int?;
        if (id != null) fallbackIds.add(id);
      }
    }
    if (orderIds.isEmpty && fallbackIds.isEmpty) return {};

    final db = await getDatabase();
    return db.financeDao.getPaymentLogsForGroups(orderIds: orderIds, fallbackIds: fallbackIds);
  }

  static Future<List<Map<String, dynamic>>> getPaymentHistory({
    String search = '',
    String type = 'All',
    int? orderId,
    int? fallbackRentalId,
  }) async {
    final db = await getDatabase();
    return db.financeDao.getPaymentHistory(
      search: search,
      type: type,
      orderId: orderId,
      fallbackRentalId: fallbackRentalId,
    );
  }

  static Future<List<Map<String, dynamic>>> getOrders() async {
    final db = await getDatabase();
    return db.ordersDao.getOrders();
  }

  static Future<List<Map<String, dynamic>>> getRentalsByOrder(int orderId) async {
    final db = await getDatabase();
    return db.ordersDao.getRentalsByOrder(orderId);
  }

  static Map<String, dynamic>? _cachedBizInfo;

  static String _inferCountryFromLegacyBiz(Map<String, dynamic> row, String fallbackCurr) {
    final tp = (row['taxProfile'] as String? ?? '').trim();
    if (tp == 'USA (Sales Tax)') return 'US';
    if (tp == 'UK (VAT)') return 'GB';
    if (tp == 'Germany (VAT)') return 'EU';
    if (tp == 'Japan (Consumption Tax)') return 'JP';
    if (tp == 'China (VAT)') return 'CN';
    if (tp == 'UAE (VAT)') return 'AE';
    if (tp == 'Australia (GST)') return 'AU';
    if (tp == 'Canada (GST)') return 'CA';
    if (tp == 'India (GST)' || (row['upiId'] as String? ?? '').trim().isNotEmpty) return 'IN';
    switch (fallbackCurr) {
      case '\$': return 'US';
      case '\u20AC': return 'EU';
      case '\u00A3': return 'GB';
      case '\u00A5': return 'JP';
      case 'AED': return 'AE';
      case 'A\$': return 'AU';
      case 'C\$': return 'CA';
      default: return 'IN';
    }
  }

  static int get cachedFyStartMonth =>
      ((_cachedBizInfo?['fyStartMonth'] as num?)?.toInt() ?? 4).clamp(1, 12);

  static Future<Map<String, dynamic>> getBusinessInfo() async {
    final db = await getDatabase();
    final row = await db.partiesDao.getBusinessInfoRow();
    if (row == null) {
      _cachedBizInfo = {
        'name': '', 'phone': '', 'phone2': '', 'email': '', 'address': '', 'upiId': '', 'upiName': '',
        'taxProfile': 'No Tax', 'taxType': 'none', 'taxRate': 0.0, 'taxMode': 'exclusive', 'taxRegNo': '', 'stateCode': '', 'fyStartMonth': 4, 'logoPath': '',
        'countryCode': 'IN', 'currencySymbol': '\u20B9', 'bankName': '', 'bankAccountName': '', 'bankAccountNo': '', 'bankCode': '', 'bankExtra': '', 'paymentLink': '',
        'openingCashBalance': 0.0, 'openingBankBalance': 0.0, 'openingBalanceDate': '',
      };
    } else {
      final rawCurr = (row['currencySymbol'] as String? ?? '').trim();
      if (rawCurr.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        final migratedCurr = (prefs.getString('currencySymbol') ?? '\u20B9').trim();
        final effectiveCurr = migratedCurr.isEmpty ? '\u20B9' : migratedCurr;
        final inferredCountry = _inferCountryFromLegacyBiz(row, effectiveCurr);
        row['currencySymbol'] = effectiveCurr;
        row['countryCode'] = inferredCountry;
        await db.partiesDao.updateBusinessInfoRow(
          BusinessInfosCompanion(
            currencySymbol: Value(effectiveCurr),
            countryCode: Value(inferredCountry),
          ),
        );
      }
      _cachedBizInfo = row;
    }
    final effCurr = (_cachedBizInfo!['currencySymbol'] as String? ?? '\u20B9').trim();
    final effCountry = (_cachedBizInfo!['countryCode'] as String? ?? 'IN').trim();
    await appSettingsNotifier.syncBusinessContext(
      currencySymbol: effCurr.isEmpty ? '\u20B9' : effCurr,
      countryCode: effCountry.isEmpty ? 'IN' : effCountry,
    );
    return _cachedBizInfo!;
  }

  static Future<void> saveBusinessInfo(
    String name,
    String phone,
    String phone2,
    String email,
    String address,
    String upiId,
    String upiName, {
    String taxProfile = 'No Tax',
    String taxType = 'none',
    double taxRate = 0.0,
    String taxMode = 'exclusive',
    String taxRegNo = '',
    String? stateCode,
    int fyStartMonth = 4,
    String? logoPath,
    String countryCode = 'IN',
    String currencySymbol = '\u20B9',
    String bankName = '',
    String bankAccountName = '',
    String bankAccountNo = '',
    String bankCode = '',
    String bankExtra = '',
    String paymentLink = '',
    double? openingCashBalance,
    double? openingBankBalance,
    String? openingBalanceDate,
    int? enableRcm,
    double? b2clThreshold,
  }) async {
    final db = await getDatabase();
    final current = await getBusinessInfo();
    final effectiveLogoPath = logoPath ?? (current['logoPath'] as String? ?? '');
    final effectiveStateCode = (stateCode ?? (current['stateCode'] as String? ?? '')).trim().toUpperCase();
    final effectiveCurr = currencySymbol.trim().isEmpty ? '\u20B9' : currencySymbol.trim();
    final effectiveCountry = kRegions.containsKey(countryCode) ? countryCode : 'IN';
    final effectiveOpenCash = openingCashBalance ?? ((current['openingCashBalance'] as num?)?.toDouble() ?? 0.0);
    final effectiveOpenBank = openingBankBalance ?? ((current['openingBankBalance'] as num?)?.toDouble() ?? 0.0);
    final effectiveOpenDate = openingBalanceDate ?? (current['openingBalanceDate'] as String? ?? '');
    final effectiveRcm = enableRcm ?? ((current['enableRcm'] as num?)?.toInt() ?? 0);
    final effectiveB2cl = b2clThreshold ?? ((current['b2clThreshold'] as num?)?.toDouble() ?? 100000.0);

    await db.partiesDao.updateBusinessInfoRow(
      BusinessInfosCompanion(
        name: Value(name),
        phone: Value(phone),
        phone2: Value(phone2),
        email: Value(email),
        address: Value(address),
        upiId: Value(upiId),
        upiName: Value(upiName),
        taxProfile: Value(taxProfile),
        taxType: Value(taxType),
        taxRate: Value(taxRate),
        taxMode: Value(taxMode),
        taxRegNo: Value(taxRegNo),
        stateCode: Value(effectiveStateCode),
        fyStartMonth: Value(fyStartMonth),
        logoPath: Value(effectiveLogoPath),
        countryCode: Value(effectiveCountry),
        currencySymbol: Value(effectiveCurr),
        bankName: Value(bankName),
        bankAccountName: Value(bankAccountName),
        bankAccountNo: Value(bankAccountNo),
        bankCode: Value(bankCode),
        bankExtra: Value(bankExtra),
        paymentLink: Value(paymentLink),
        openingCashBalance: Value(effectiveOpenCash),
        openingBankBalance: Value(effectiveOpenBank),
        openingBalanceDate: Value(effectiveOpenDate),
        enableRcm: Value(effectiveRcm),
        b2clThreshold: Value(effectiveB2cl),
      ),
    );
    _cachedBizInfo = {
      ...current,
      'name': name,
      'phone': phone,
      'phone2': phone2,
      'email': email,
      'address': address,
      'upiId': upiId,
      'upiName': upiName,
      'taxProfile': taxProfile,
      'taxType': taxType,
      'taxRate': taxRate,
      'taxMode': taxMode,
      'taxRegNo': taxRegNo,
      'stateCode': effectiveStateCode,
      'fyStartMonth': fyStartMonth,
      'logoPath': effectiveLogoPath,
      'countryCode': effectiveCountry,
      'currencySymbol': effectiveCurr,
      'bankName': bankName,
      'bankAccountName': bankAccountName,
      'bankAccountNo': bankAccountNo,
      'bankCode': bankCode,
      'bankExtra': bankExtra,
      'paymentLink': paymentLink,
      'openingCashBalance': effectiveOpenCash,
      'openingBankBalance': effectiveOpenBank,
      'openingBalanceDate': effectiveOpenDate,
      'enableRcm': effectiveRcm,
      'b2clThreshold': effectiveB2cl,
    };
    await appSettingsNotifier.syncBusinessContext(currencySymbol: effectiveCurr, countryCode: effectiveCountry);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String currentDb = prefs.getString('active_db_file') ?? 'rental_manager_v1.db';
    await prefs.setString('display_name_$currentDb', name);
  }

  // ------------------------------------------
  // FOOLPROOF MEDIA, LOGO & ATTACHMENT ENGINE
  // ------------------------------------------
  static String _dbMediaKey(String dbFileName) {
    final stem = dbFileName.replaceAll(RegExp(r'\.db$', caseSensitive: false), '');
    return stem.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
  }

  static Future<Directory> getBusinessMediaDir([String? dbFileName]) async {
    final prefs = await SharedPreferences.getInstance();
    final activeDb = dbFileName ?? prefs.getString('active_db_file') ?? _activeDbFile;
    final docs = await getApplicationDocumentsDirectory();
    final mediaDir = Directory('${docs.path}/media/${_dbMediaKey(activeDb)}');
    if (!await mediaDir.exists()) await mediaDir.create(recursive: true);
    return mediaDir;
  }

  static Future<File?> resolveAttachmentFile(String storedRelPath, [String? dbFileName]) async {
    final rel = storedRelPath.trim();
    if (rel.isEmpty) return null;
    final cleanRel = rel.replaceAll('\\', '/').split('/').last;
    if (cleanRel.isEmpty || cleanRel == '.' || cleanRel == '..') return null;
    final mediaDir = await getBusinessMediaDir(dbFileName);
    return File('${mediaDir.path}/$cleanRel');
  }

  static String _generateSecureUuid() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  static String _safeExtFromName(String fileName, {String fallback = '.bin'}) {
    final idx = fileName.lastIndexOf('.');
    if (idx < 0 || idx == fileName.length - 1) return fallback;
    final ext = fileName.substring(idx).toLowerCase().replaceAll(RegExp(r'[^a-z0-9.]'), '');
    return (ext.length >= 2 && ext.length <= 8) ? ext : fallback;
  }

  static String _guessMimeType(String fileName) {
    final ext = _safeExtFromName(fileName, fallback: '');
    switch (ext) {
      case '.pdf': return 'application/pdf';
      case '.png': return 'image/png';
      case '.jpg':
      case '.jpeg': return 'image/jpeg';
      case '.webp': return 'image/webp';
      default: return 'application/octet-stream';
    }
  }

  static Future<Map<String, dynamic>> saveVerifiedAttachment({
    required String entityType,
    required int entityId,
    required String originalName,
    required Uint8List bytes,
    String? mimeType,
    String notes = '',
  }) async {
    final db = await getDatabase();
    final mediaDir = await getBusinessMediaDir();
    final uuid = _generateSecureUuid();
    final ext = _safeExtFromName(originalName, fallback: '.dat');
    final relPath = '${entityType}_${entityId}_$uuid$ext';
    final targetPath = '${mediaDir.path}/$relPath';
    final tmpPath = '$targetPath.tmp';
    final digest = sha256.convert(bytes).toString();
    final byteSize = bytes.length;

    final tmpFile = File(tmpPath);
    await tmpFile.writeAsBytes(bytes, flush: true);
    final writtenBytes = await tmpFile.readAsBytes();
    if (writtenBytes.length != byteSize || sha256.convert(writtenBytes).toString() != digest) {
      try { if (await tmpFile.exists()) await tmpFile.delete(); } catch (_) {}
      throw Exception('Attachment integrity check failed while writing file.');
    }
    final finalFile = await tmpFile.rename(targetPath);

    final effName = originalName.trim().isEmpty ? relPath : originalName.trim();
    final effMime = mimeType ?? _guessMimeType(originalName);
    final createdAt = DateTime.now().toIso8601String();
    final id = await db.financeDao.insertAttachment(
      AttachmentsCompanion.insert(
        entityType: entityType,
        entityId: entityId,
        attachmentUuid: uuid,
        storedRelPath: relPath,
        originalName: effName,
        mimeType: Value(effMime),
        byteSize: Value(byteSize),
        sha256: Value(digest),
        notes: Value(notes.trim()),
        createdAt: createdAt,
      ),
    );
    return {
      'id': id,
      'entityType': entityType,
      'entityId': entityId,
      'attachmentUuid': uuid,
      'storedRelPath': relPath,
      'originalName': effName,
      'mimeType': effMime,
      'byteSize': byteSize,
      'sha256': digest,
      'notes': notes.trim(),
      'createdAt': createdAt,
      'status': 'verified',
      'valid': true,
      'filePath': finalFile.path,
    };
  }

  static Future<Map<String, dynamic>> verifyAttachmentRow(Map<String, dynamic> row, {bool checkHash = true}) async {
    final entityType = row['entityType'] as String? ?? '';
    final entityId = row['entityId'] as int? ?? 0;
    final relPath = row['storedRelPath'] as String? ?? '';
    final expectedSize = (row['byteSize'] as num?)?.toInt() ?? 0;
    final expectedHash = row['sha256'] as String? ?? '';

    final expectedPrefix = '${entityType}_${entityId}_';
    if (!relPath.startsWith(expectedPrefix)) {
      return {...row, 'valid': false, 'status': 'link_mismatch', 'filePath': ''};
    }
    final file = await resolveAttachmentFile(relPath);
    if (file == null || !await file.exists()) {
      return {...row, 'valid': false, 'status': 'missing', 'filePath': ''};
    }
    final actualSize = await file.length();
    if (expectedSize > 0 && actualSize != expectedSize) {
      return {...row, 'valid': false, 'status': 'size_mismatch', 'filePath': file.path};
    }
    if (checkHash && expectedHash.isNotEmpty) {
      final bytes = await file.readAsBytes();
      final actualHash = sha256.convert(bytes).toString();
      if (actualHash != expectedHash) {
        return {...row, 'valid': false, 'status': 'hash_mismatch', 'filePath': file.path};
      }
    }
    return {...row, 'valid': true, 'status': 'verified', 'filePath': file.path};
  }

  static Future<List<Map<String, dynamic>>> getAttachmentsForEntity(String entityType, int entityId) async {
    final db = await getDatabase();
    final rows = await db.financeDao.getAttachmentsForEntityRows(entityType, entityId);
    final verified = <Map<String, dynamic>>[];
    for (final r in rows) {
      verified.add(await verifyAttachmentRow(r, checkHash: true));
    }
    return verified;
  }

  static Future<Map<int, int>> getAttachmentCountsByEntity(String entityType) async {
    final db = await getDatabase();
    return db.financeDao.getAttachmentCountsByEntity(entityType);
  }

  static Future<void> deleteAttachment(int attachmentId) async {
    final db = await getDatabase();
    final relPath = await db.financeDao.deleteAttachmentById(attachmentId);
    if (relPath == null || relPath.isEmpty) return;
    final file = await resolveAttachmentFile(relPath);
    if (file != null && await file.exists()) {
      try { await file.delete(); } catch (_) {}
    }
  }

  static Future<void> saveBusinessLogo(Uint8List rawBytes, String originalName) async {
    final decoded = img.decodeImage(rawBytes);
    if (decoded == null) {
      throw Exception('Invalid or unsupported image format.');
    }
    img.Image resized = decoded;
    if (decoded.width > 512 || decoded.height > 512) {
      resized = decoded.width >= decoded.height
          ? img.copyResize(decoded, width: 512)
          : img.copyResize(decoded, height: 512);
    }
    final pngBytes = Uint8List.fromList(img.encodePng(resized));

    final db = await getDatabase();
    final oldLogos = await db.financeDao.getBusinessLogoAttachments();
    for (final old in oldLogos) {
      await deleteAttachment(old['id'] as int);
    }

    final saved = await saveVerifiedAttachment(
      entityType: 'business_logo',
      entityId: 1,
      originalName: 'business_logo.png',
      bytes: pngBytes,
      mimeType: 'image/png',
      notes: 'Business Profile Logo',
    );
    await db.partiesDao.updateBusinessInfoRow(
      BusinessInfosCompanion(logoPath: Value(saved['storedRelPath'] as String)),
    );
    _cachedBizInfo = null;
  }

  static Future<void> removeBusinessLogo() async {
    final db = await getDatabase();
    final oldLogos = await db.financeDao.getBusinessLogoAttachments();
    for (final old in oldLogos) {
      await deleteAttachment(old['id'] as int);
    }
    await db.partiesDao.updateBusinessInfoRow(
      const BusinessInfosCompanion(logoPath: Value('')),
    );
    _cachedBizInfo = null;
  }

  static Future<Uint8List?> getVerifiedBusinessLogoBytes() async {
    try {
      final db = await getDatabase();
      final rows = await db.financeDao.getBusinessLogoAttachments();
      if (rows.isNotEmpty) {
        final verified = await verifyAttachmentRow(rows.first, checkHash: true);
        if (verified['valid'] == true) {
          return await File(verified['filePath'] as String).readAsBytes();
        }
      }
      final biz = await getBusinessInfo();
      final fallbackRel = biz['logoPath'] as String? ?? '';
      if (fallbackRel.isNotEmpty) {
        final f = await resolveAttachmentFile(fallbackRel);
        if (f != null && await f.exists()) return await f.readAsBytes();
      }
    } catch (e) {
      debugPrint('Logo load warning: $e');
    }
    return null;
  }

  static Future<Map<String, dynamic>> diagnoseAndRepairAttachments() async {
    final db = await getDatabase();
    final mediaDir = await getBusinessMediaDir();
    final rows = await db.financeDao.getAllAttachments();

    int verifiedCount = 0;
    int corruptedCount = 0;
    int missingCount = 0;
    int recoveredOrphans = 0;
    final referencedFiles = <String>{};

    for (final r in rows) {
      final res = await verifyAttachmentRow(r, checkHash: true);
      final rel = r['storedRelPath'] as String? ?? '';
      if (rel.isNotEmpty) referencedFiles.add(rel);
      if (res['valid'] == true) {
        verifiedCount++;
      } else if (res['status'] == 'missing') {
        missingCount++;
      } else {
        corruptedCount++;
      }
    }

    if (await mediaDir.exists()) {
      final pattern = RegExp(
        r'^(purchase_order|order|expense|business_logo|party|business_account|vendor_payment_log|payment_log|credit_debit_note)_(\d+)_([0-9a-fA-F\-]+)(\.[a-z0-9]+)?$',
      );
      await for (final entity in mediaDir.list()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.isEmpty ? '' : entity.uri.pathSegments.last;
        if (name.endsWith('.tmp') || referencedFiles.contains(name)) continue;
        final m = pattern.firstMatch(name);
        if (m == null) continue;
        final eType = m.group(1)!;
        final eId = int.tryParse(m.group(2)!) ?? 0;
        final uuid = m.group(3)!;
        if (eId <= 0) continue;

        final parentExists = await db.financeDao.attachmentParentExists(eType, eId);
        if (parentExists) {
          final bytes = await entity.readAsBytes();
          await db.financeDao.insertAttachment(
            AttachmentsCompanion.insert(
              entityType: eType,
              entityId: eId,
              attachmentUuid: uuid,
              storedRelPath: name,
              originalName: name,
              mimeType: Value(_guessMimeType(name)),
              byteSize: Value(bytes.length),
              sha256: Value(sha256.convert(bytes).toString()),
              notes: const Value('Recovered automatically from media vault'),
              createdAt: DateTime.now().toIso8601String(),
            ),
          );
          recoveredOrphans++;
        }
      }
    }

    return {
      'total': rows.length,
      'verified': verifiedCount,
      'corrupted': corruptedCount,
      'missing': missingCount,
      'recovered': recoveredOrphans,
    };
  }

  // ------------------------------------------
  // Tax Configuration & Calculation
  // ------------------------------------------
  static Map<String, dynamic> buildTaxSettings(
    String typeRaw,
    String modeRaw,
    double rateRaw,
    String regNo, {
    String countryCode = 'IN',
  }) {
    final type = {'none', 'gst', 'vat', 'sales', 'consumption'}
            .contains(typeRaw.trim().toLowerCase())
        ? typeRaw.trim().toLowerCase()
        : 'none';
    final mode = modeRaw.trim().toLowerCase() == 'inclusive' ? 'inclusive' : 'exclusive';
    final rate = rateRaw.clamp(0.0, 100.0);
    final enabled = type != 'none' && rate > 0;
    return {
      'type': type,
      'mode': mode,
      'rate': rate,
      'enabled': enabled,
      'regNo': regNo.trim(),
      'label': _taxLabel(type),
      'regLabel': taxRegLabel(type, countryCode: countryCode),
    };
  }

  static String _taxLabel(String type) {
    switch (type) {
      case 'gst': return 'GST';
      case 'vat': return 'VAT';
      case 'sales': return 'Sales Tax';
      case 'consumption': return 'Consumption Tax';
      default: return 'Tax';
    }
  }

  static String taxRegLabel(String type, {String countryCode = 'IN'}) {
    switch (type) {
      case 'gst':
        if (countryCode == 'AU') return 'ABN';
        if (countryCode == 'CA') return 'GST/HST No.';
        return 'GSTIN';
      case 'vat':
        return countryCode == 'AE' ? 'TRN' : 'VAT No.';
      case 'sales': return countryCode == 'US' ? 'Sales Tax ID / EIN' : 'Sales Tax ID';
      case 'consumption': return countryCode == 'JP' ? 'Invoice Reg. No.' : 'Tax Reg. No.';
      default: return 'Tax Reg. No.';
    }
  }

  static Map<String, double> taxBreakdown(double subtotal, Map<String, dynamic> tax) {
    final enabled = tax['enabled'] == true;
    final mode = (tax['mode'] as String?) ?? 'exclusive';
    final rate = (tax['rate'] as num?)?.toDouble() ?? 0.0;
    if (!enabled || rate <= 0) {
      return {'taxableBase': subtotal, 'taxAmount': 0.0, 'grandTotal': subtotal};
    }
    if (mode == 'inclusive') {
      final taxableBase = subtotal / (1 + (rate / 100.0));
      final taxAmount = subtotal - taxableBase;
      return {'taxableBase': taxableBase, 'taxAmount': taxAmount, 'grandTotal': subtotal};
    }
    final taxAmount = subtotal * (rate / 100.0);
    return {'taxableBase': subtotal, 'taxAmount': taxAmount, 'grandTotal': subtotal + taxAmount};
  }

  static String taxLabel(String type) => _taxLabel(type);

  static DateTime? safeParseDate(dynamic s) => dbSafeParseDate(s);

  static String getCurrencyCode(String symbol, {String countryCode = 'IN'}) =>
      _getCurrencyCode(symbol, countryCode: countryCode);

  static String _getCurrencyCode(String symbol, {String countryCode = 'IN'}) {
    switch (symbol.trim()) {
      case '\u20B9': return 'INR';
      case '\$':
        if (countryCode == 'AU') return 'AUD';
        if (countryCode == 'CA') return 'CAD';
        return 'USD';
      case 'A\$': return 'AUD';
      case 'C\$': return 'CAD';
      case '\u20AC': return 'EUR';
      case '\u00A3': return 'GBP';
      case '\u00A5': return countryCode == 'CN' ? 'CNY' : 'JPY';
      case '\u0E3F': return 'THB';
      case 'AED': return 'AED';
      case 'CHF': return 'CHF';
      case 'SGD': return 'SGD';
      case 'MYR': return 'MYR';
      case 'SAR': return 'SAR';
      case 'ZAR': return 'ZAR';
      default:
        return (regionMeta(countryCode)['currencyCode'] as String?) ?? 'INR';
    }
  }

  // ------------------------------------------
  // PROFORMA & INVOICE NUMBER SETTING AS PER FY
  // ------------------------------------------

  static String getFiscalYear(DateTime date, int fyStartMonth) =>
      dbGetFiscalYear(date, fyStartMonth);

  static Future<String> generateBatchId({required bool isVendor, bool isRefund = false, String? fyPrefix}) async {
    final db = await getDatabase();
    final biz = await getBusinessInfo();
    final fyStartMonth = (biz['fyStartMonth'] as int?) ?? 4;
    final prefix = fyPrefix ?? dbGetFiscalYear(DateTime.now(), fyStartMonth);
    final docType = isVendor
        ? (isRefund ? 'SREF' : 'SPAY')
        : (isRefund ? 'CREF' : 'CPAY');
    return db.ordersDao.generateNextSequence(docType, prefix);
  }

  static Future<String> generateNextSequence(AppDatabase txn, String docType, String fyPrefix) =>
      txn.ordersDao.generateNextSequence(docType, fyPrefix);

  static Future<String> peekNextSequence(String docType, DateTime date) async {
    final db = await getDatabase();
    return db.ordersDao.peekNextSequence(docType, date);
  }

  // ------------------------------------------
  // PDF Generation & Backup Service Delegation
  // ------------------------------------------

  static Future<Uint8List> generatePdfProformaForOrder(int orderId, {String pageSize = 'A4'}) =>
      PdfService.generatePdfProformaForOrder(orderId, pageSize: pageSize);

  static Future<Uint8List> generatePdfFinalInvoiceForOrder(int orderId, {String pageSize = 'A4'}) =>
      PdfService.generatePdfFinalInvoiceForOrder(orderId, pageSize: pageSize);

  static Future<Uint8List> generatePdfPurchaseOrder(int poId, {String pageSize = 'A4', bool? isVendorBill}) =>
      PdfService.generatePdfPurchaseOrder(poId, pageSize: pageSize, isVendorBill: isVendorBill);

  static Future<Uint8List> generatePdfPaymentVoucher({
    required List<Map<String, dynamic>> rows,
    required bool isVendor,
    String pageSize = 'A4',
  }) =>
      PdfService.generatePdfPaymentVoucher(rows: rows, isVendor: isVendor, pageSize: pageSize);

  static Future<Uint8List> generatePdfDispatchOrReceiptNote({
    required int docId,
    required bool isVendor,
    String pageSize = 'A4',
  }) =>
      PdfService.generatePdfDispatchOrReceiptNote(docId: docId, isVendor: isVendor, pageSize: pageSize);

  static Future<String> exportBackup() => BackupService.exportBackup();

  static Future<String> importBackup() => BackupService.importBackup();

  // ------------------------------------------
  // ADVANCED ACCOUNTING: MAINTENANCE & REPAIRS (OPEX)
  // ------------------------------------------

  static Future<void> logMaintenance(
    int itemId,
    String itemName,
    String description,
    double cost,
    String date, {
    int outOfServiceQty = 0,
  }) async {
    final db = await getDatabase();
    await db.itemsDao.logMaintenance(
      itemId,
      itemName,
      description,
      cost,
      date,
      outOfServiceQty: outOfServiceQty,
    );
  }

  static Future<int> resolveUnderRepair(int itemId, int qty) async {
    final db = await getDatabase();
    return db.itemsDao.resolveUnderRepair(itemId, qty);
  }

  static Future<List<Map<String, dynamic>>> getAssetUnits(int itemId) async {
    final db = await getDatabase();
    return db.itemsDao.getAssetUnits(itemId);
  }

  static Future<int> addAssetUnit({
    required int itemId,
    required String serialNo,
    String status = 'available',
    String purchaseDate = '',
    double purchaseCost = 0.0,
    String notes = '',
  }) async {
    final db = await getDatabase();
    return db.itemsDao.addAssetUnit(
      itemId: itemId,
      serialNo: serialNo,
      status: status,
      purchaseDate: purchaseDate,
      purchaseCost: purchaseCost,
      notes: notes,
    );
  }

  static Future<void> updateAssetUnitStatus(
    int unitId,
    String status, {
    int? currentOrderId,
    String? notes,
  }) async {
    final db = await getDatabase();
    await db.itemsDao.updateAssetUnitStatus(unitId, status, currentOrderId: currentOrderId, notes: notes);
  }

  static Future<void> deleteAssetUnit(int unitId) async {
    final db = await getDatabase();
    await db.itemsDao.deleteAssetUnit(unitId);
  }

  static Future<List<Map<String, dynamic>>> getCashAccounts({bool activeOnly = true}) async {
    final db = await getDatabase();
    return db.financeDao.getCashAccounts(activeOnly: activeOnly);
  }

  static const String _prefLastCashAccountId = 'last_used_cash_account_id';

  static Future<int?> getLastUsedCashAccountId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_prefLastCashAccountId);
    } catch (_) {
      return null;
    }
  }

  static Future<void> setLastUsedCashAccountId(int? id) async {
    if (id == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefLastCashAccountId, id);
    } catch (_) {}
  }

  /// Smart default account picker: prefers [preferredId] (e.g. last-used),
  /// then the active PDF-default Bank account, then first account matching
  /// [methodOrType], falling back to the first active account.
  static int? pickDefaultCashAccountId(
    List<Map<String, dynamic>> accounts,
    String methodOrType, {
    int? preferredId,
  }) {
    if (accounts.isEmpty) return null;
    final target = inferAccountType(methodOrType);
    if (preferredId != null) {
      for (final a in accounts) {
        if (a['id'] == preferredId &&
            (a['baseType'] as String? ?? 'bank').trim().toLowerCase() == target) {
          return preferredId;
        }
      }
    }
    if (target == 'bank') {
      for (final a in accounts) {
        if ((a['accountSubtype'] as String? ?? a['baseType'] as String? ?? 'bank').toLowerCase() == 'bank' &&
            ((a['showOnPdf'] as num?)?.toInt() ?? 0) == 1) {
          return a['id'] as int?;
        }
      }
    }
    for (final a in accounts) {
      final bt = (a['baseType'] as String? ?? 'bank').trim().toLowerCase();
      if (bt == target) return a['id'] as int?;
    }
    return accounts.first['id'] as int?;
  }

  static Future<Map<String, String>> getPdfPaymentDetails() async {
    final db = await getDatabase();
    return db.financeDao.getPdfPaymentDetails();
  }

  static Future<void> setAccountShowOnPdf(int id, bool show) async {
    final db = await getDatabase();
    await db.financeDao.setAccountShowOnPdf(id, show);
  }

  static Future<int> insertCashAccount({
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
    final db = await getDatabase();
    return db.financeDao.insertCashAccount(
      name: name,
      baseType: baseType,
      accountSubtype: accountSubtype,
      openingBalance: openingBalance,
      openingBalanceDate: openingBalanceDate,
      bankName: bankName,
      bankAccountName: bankAccountName,
      bankAccountNo: bankAccountNo,
      bankCode: bankCode,
      bankExtra: bankExtra,
      upiId: upiId,
      upiName: upiName,
      paymentLink: paymentLink,
      showOnPdf: showOnPdf,
      notes: notes,
    );
  }

  static Future<void> updateCashAccount({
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
    final db = await getDatabase();
    await db.financeDao.updateCashAccount(
      id: id,
      name: name,
      baseType: baseType,
      accountSubtype: accountSubtype,
      openingBalance: openingBalance,
      openingBalanceDate: openingBalanceDate,
      bankName: bankName,
      bankAccountName: bankAccountName,
      bankAccountNo: bankAccountNo,
      bankCode: bankCode,
      bankExtra: bankExtra,
      upiId: upiId,
      upiName: upiName,
      paymentLink: paymentLink,
      showOnPdf: showOnPdf,
      isActive: isActive,
      notes: notes,
    );
  }

  static Future<void> deleteCashAccount(int id) async {
    final db = await getDatabase();
    await db.financeDao.deleteCashAccount(id);
  }

  static Future<List<Map<String, dynamic>>> getMaintenanceHistory(int itemId) async {
    final db = await getDatabase();
    return db.itemsDao.getMaintenanceHistory(itemId);
  }

  static ({DateTime? start, DateTime? end}) _periodDateRange(
    String period, {
    int fyStartMonth = 4,
    DateTime? customStart,
    DateTime? customEnd,
  }) {
    final now = DateTime.now();
    switch (period) {
      case 'This Month':
        return (start: DateTime(now.year, now.month, 1), end: DateTime(now.year, now.month + 1, 0));
      case 'Last Month':
        final prev = DateTime(now.year, now.month - 1, 1);
        return (start: prev, end: DateTime(prev.year, prev.month + 1, 0));
      case 'This Financial Year':
        final startYear = now.month >= fyStartMonth ? now.year : now.year - 1;
        return (start: DateTime(startYear, fyStartMonth, 1), end: DateTime(startYear + 1, fyStartMonth, 0));
      case 'This Year':
        return (start: DateTime(now.year, 1, 1), end: DateTime(now.year, 12, 31));
      case 'Custom Range':
        if (customStart != null && customEnd != null) {
          return (
            start: DateTime(customStart.year, customStart.month, customStart.day),
            end: DateTime(customEnd.year, customEnd.month, customEnd.day),
          );
        }
        return (start: null, end: null);
      case 'All Time':
      default:
        return (start: null, end: null);
    }
  }

  static bool _inDateRange(dynamic rawDate, ({DateTime? start, DateTime? end}) range) {
    if (range.start == null || range.end == null) return true;
    final d = dbSafeParseDate(rawDate);
    if (d == null) return false;
    final pure = DateTime(d.year, d.month, d.day);
    return !pure.isBefore(range.start!) && !pure.isAfter(range.end!);
  }

  static String _groupAccrualDate(RentalGroup g) {
    if (g.isFullyReturned) {
      String latest = '';
      for (final r in g.items) {
        final rd = (r['returnDate'] as String? ?? '').trim();
        if (rd.isNotEmpty && rd.compareTo(latest) > 0) latest = rd;
      }
      if (latest.isNotEmpty) return latest;
    }
    return g.checkoutDate;
  }

  // --- Analytical Reporting Endpoints ---
  static Future<Map<String, dynamic>> getProfitAndLoss(
    String period, {
    DateTime? customStart,
    DateTime? customEnd,
  }) async {
    final db = await getDatabase();
    int fyStartMonth = 4;
    if (period == 'This Financial Year') {
      fyStartMonth = await db.reportsDao.getFyStartMonth();
    }
    final range = _periodDateRange(
      period,
      fyStartMonth: fyStartMonth,
      customStart: customStart,
      customEnd: customEnd,
    );
    final lines = await db.reportsDao.getNonCancelledRentalRows(includeItemName: true);
    final groups = groupRentalsByInvoice(lines).where((g) => _inDateRange(_groupAccrualDate(g), range));
    double rentalRev = 0.0, salesRev = 0.0, cogs = 0.0, pen = 0.0, otherRev = 0.0, disc = 0.0, bd = 0.0, roundOffNet = 0.0;
    for (final g in groups) {
      if (g.isSale && !g.isFullyReturned) continue;
      final fin = g.calculateFinancialBreakdown();
      final base = (fin['rentalBase'] as num?)?.toDouble() ?? 0.0;
      if (g.isSale) {
        salesRev += base;
        for (final r in g.items) {
          if ((r['isCancelled'] as int? ?? 0) == 1) continue;
          final unitCost = (r['costBasis'] as num?)?.toDouble() ?? 0.0;
          final q = (r['qty'] as num?)?.toInt() ?? 0;
          if (unitCost > 0 && q > 0) cogs += unitCost * q;
        }
      } else {
        rentalRev += base;
      }
      pen += (fin['penaltyBase'] as num?)?.toDouble() ?? 0.0;
      disc += g.discount;
      bd += g.badDebt;
      roundOffNet += g.roundOff;
    }
    final double rev = rentalRev + salesRev;

    final vendorRentalRows = await db.reportsDao.getVendorRentalAccrualRows();
    final hireInPoIds = vendorRentalRows
        .map((p) => p['id'])
        .whereType<int>()
        .toSet();
    double vendorRentalExp = 0.0;
    for (final po in vendorRentalRows) {
      final recStr = (po['receivedDate'] as String? ?? '').trim();
      final accrualDate = recStr.isNotEmpty ? recStr : po['orderDate'];
      if (!_inDateRange(accrualDate, range)) continue;
      final eff = effectivePOFinancials(po);
      final isRec = (po['isReceived'] as int? ?? 1) == 1;
      // returnVendorRental already folds penaltyBase into po.subtotal when received.
      final penalty = isRec ? 0.0 : ((po['penaltyFee'] as num?)?.toDouble() ?? 0.0);
      final poDisc = (po['discount'] as num?)?.toDouble() ?? 0.0;
      final poRo = (po['roundOff'] as num?)?.toDouble() ?? 0.0;
      vendorRentalExp += ((eff.subtotal + penalty - poDisc) + poRo).clamp(0.0, double.infinity);
    }

    final expRows = await db.reportsDao.getNonPoExpenses();
    double exp = 0.0;
    for (final e in expRows) {
      if (!_inDateRange(e['date'], range)) continue;
      final amt = (e['amount'] as num?)?.toDouble() ?? 0.0;
      final type = (e['type'] as String? ?? 'Expense');
      if (type == 'Transfer') continue; // Pure balance shift between Cash & Bank — excluded from P&L
      if (type == 'Revenue') {
        otherRev += amt;
      } else if ((e['isReimbursement'] as int? ?? 0) == 1) {
        exp -= amt; // Expense refund reduces operating expense rather than inflating revenue
      } else {
        exp += amt;
      }
    }

    // Apply issued Credit Notes (A/R) & Debit Notes (A/P hire-in only — capitalized asset PO DNs
    // adjust asset cost rather than P&L income) using issueDate.
    final issuedNotes = await db.financeDao.getCreditDebitNotes(status: 'issued');
    double cnAdj = 0.0;
    double dnAdj = 0.0;
    for (final n in issuedNotes) {
      if (!_inDateRange(n['issueDate'], range)) continue;
      final affectsTax = (n['affectsTax'] as int? ?? 1) == 1;
      final amt = affectsTax
          ? ((n['subtotal'] as num?)?.toDouble() ?? 0.0)
          : ((n['grandTotal'] as num?)?.toDouble() ?? 0.0);
      if (n['side'] == 'AP') {
        final srcPoId = n['sourceDocId'] as int?;
        // Exclude DNs linked to capitalized asset ('purchase') POs; allow hire-in & unlinked AP DNs.
        if (srcPoId == null || hireInPoIds.contains(srcPoId)) {
          dnAdj += amt;
        }
      } else {
        cnAdj += amt;
      }
    }

    final double grossProfit = (rev + pen + otherRev + roundOffNet + dnAdj) - disc - cnAdj - cogs;
    return {
      'revenue': rev,
      'rentalRevenue': rentalRev,
      'salesRevenue': salesRev,
      'cogs': cogs,
      'grossProfit': grossProfit,
      'penalties': pen,
      'otherRevenue': otherRev,
      'discounts': disc,
      'creditNotes': cnAdj,
      'debitNotes': dnAdj,
      'badDebt': bd,
      'roundOff': roundOffNet,
      'expenses': exp,
      'vendorRentals': vendorRentalExp,
      'net': grossProfit - exp - vendorRentalExp - bd,
    };
  }

  static Future<double> getSecurityDepositsHeld() async {
    final db = await getDatabase();
    return db.financeDao.getSecurityDepositsHeld();
  }

  static Future<double> getSupplierDepositsPaid() async {
    final db = await getDatabase();
    return db.financeDao.getSupplierDepositsPaid();
  }

  static void _addAgingBucket(
    Map<String, Map<String, dynamic>> byParty,
    String partyName,
    double bal,
    int days,
    bool hasDueDate, {
    int? partyId,
  }) {
    final key = partyId != null ? 'id:$partyId' : 'name:${partyName.trim().toLowerCase()}';
    final entry = byParty.putIfAbsent(key, () => {
      'partyId': partyId,
      'name': partyName,
      'current': 0.0,
      '1_30': 0.0,
      '31_60': 0.0,
      '61_90': 0.0,
      '90_plus': 0.0,
      'total': 0.0,
      'oldest_inv': null as int?,
      'hasDueDate': false,
    });

    if (days <= 0) {
      entry['current'] = (entry['current'] as double) + bal;
    } else if (days <= 30) {
      entry['1_30'] = (entry['1_30'] as double) + bal;
    } else if (days <= 60) {
      entry['31_60'] = (entry['31_60'] as double) + bal;
    } else if (days <= 90) {
      entry['61_90'] = (entry['61_90'] as double) + bal;
    } else {
      entry['90_plus'] = (entry['90_plus'] as double) + bal;
    }
    entry['total'] = (entry['total'] as double) + bal;
    final prevOldest = entry['oldest_inv'] as int?;
    if (prevOldest == null || days > prevOldest) {
      entry['oldest_inv'] = days;
    }
    if (hasDueDate) entry['hasDueDate'] = true;
  }

  static Future<List<Map<String, dynamic>>> getARAging() async {
    final db = await getDatabase();
    final lines = await db.reportsDao.getNonCancelledRentalRows(
      includeItemName: true,
      includeDueTerms: true,
    );
    final allocMap = await db.financeDao.getAllocatedCreditByTarget('order');
    final groups = groupRentalsByInvoice(lines).where((g) => g.isFullyReturned).toList();

    final now = DateTime.now();
    final pureNow = DateTime(now.year, now.month, now.day);
    final byCustomer = <String, Map<String, dynamic>>{};

    for (final g in groups) {
      final cnApplied = g.orderId != null ? (allocMap[g.orderId!] ?? 0.0) : 0.0;
      final bal = (g.balance - cnApplied).clamp(0.0, double.infinity);
      if (bal <= 0.01) continue;
      final dueParsed = g.dueDate.isNotEmpty ? dbSafeParseDate(g.dueDate) : null;
      DateTime anchor;
      bool hasDueDate = false;
      if (dueParsed != null) {
        anchor = DateTime(dueParsed.year, dueParsed.month, dueParsed.day);
        hasDueDate = true;
      } else {
        DateTime? latestRet;
        for (final r in g.items) {
          final d = dbSafeParseDate(r['returnDate']);
          if (d != null) {
            final pd = DateTime(d.year, d.month, d.day);
            if (latestRet == null || pd.isAfter(latestRet)) latestRet = pd;
          }
        }
        anchor = latestRet ?? pureNow;
      }
      final days = pureNow.difference(anchor).inDays;
      _addAgingBucket(byCustomer, g.contractor, bal, days, hasDueDate, partyId: g.customerId);
    }

    final result = byCustomer.values.toList();
    result.sort((a, b) => (b['total'] as double).compareTo(a['total'] as double));
    return result;
  }

  static Future<List<Map<String, dynamic>>> getAPAging() async {
    final db = await getDatabase();
    final allocMap = await db.financeDao.getAllocatedCreditByTarget('purchase_order');
    final pos = await getPurchaseOrders(isReceived: true);
    final now = DateTime.now();
    final pureNow = DateTime(now.year, now.month, now.day);
    final bySupplier = <String, Map<String, dynamic>>{};

    for (final po in pos) {
      final isCancelled = (po['isCancelled'] as int? ?? 0) == 1;
      if (isCancelled) continue;

      final poId = po['id'] as int?;
      final dnApplied = poId != null ? (allocMap[poId] ?? 0.0) : 0.0;
      final bal = (poBalance(po) - dnApplied).clamp(0.0, double.infinity);
      if (bal <= 0.01) continue;

      final supplierId = po['supplierId'] as int?;
      final supplierName = po['supplierName'] as String? ?? 'Unknown Supplier';
      final dueStr = (po['dueDate'] as String? ?? '').trim();
      final dueParsed = dueStr.isNotEmpty ? dbSafeParseDate(dueStr) : null;
      DateTime anchor;
      bool hasDueDate = false;
      if (dueParsed != null) {
        anchor = DateTime(dueParsed.year, dueParsed.month, dueParsed.day);
        hasDueDate = true;
      } else {
        final recStr = (po['receivedDate'] as String? ?? '').trim();
        final ordStr = (po['orderDate'] as String? ?? '').trim();
        final dtStr = recStr.isNotEmpty ? recStr : ordStr;
        final d = dbSafeParseDate(dtStr) ?? pureNow;
        anchor = DateTime(d.year, d.month, d.day);
      }
      final days = pureNow.difference(anchor).inDays;
      _addAgingBucket(bySupplier, supplierName, bal, days, hasDueDate, partyId: supplierId);
    }

    final res = bySupplier.values.toList()
      ..sort((a, b) => (b['total'] as double).compareTo(a['total'] as double));
    return res;
  }

  static Future<Map<String, dynamic>> getTaxLiability(
    String period, {
    DateTime? customStart,
    DateTime? customEnd,
  }) async {
    final db = await getDatabase();
    int fyStartMonth = 4;
    if (period == 'This Financial Year') {
      fyStartMonth = await db.reportsDao.getFyStartMonth();
    }
    final range = _periodDateRange(
      period,
      fyStartMonth: fyStartMonth,
      customStart: customStart,
      customEnd: customEnd,
    );

    final lines = await db.reportsDao.getNonCancelledRentalRows(includeItemName: true);
    final patchedLines = lines.map((r) => {
      ...r,
      'taxType': (r['taxType'] as String?)?.isNotEmpty == true ? r['taxType'] : (r['orderTaxType'] ?? 'none'),
      'taxRate': r['taxRate'] ?? (r['orderTaxRate'] ?? 0.0),
      'taxMode': (r['taxMode'] as String?)?.isNotEmpty == true ? r['taxMode'] : (r['orderTaxMode'] ?? 'exclusive'),
    }).toList();

    final groups = groupRentalsByInvoice(patchedLines).where((g) => _inDateRange(_groupAccrualDate(g), range));
    double totalBase = 0.0;
    double totalTax = 0.0;
    double rcmOutputBase = 0.0;
    double rcmOutputTax = 0.0;
    final slabTotals = <String, Map<String, dynamic>>{};

    for (final g in groups) {
      if (g.isSale && !g.isFullyReturned) continue;
      final fin = g.calculateFinancialBreakdown();
      final gBase = (fin['taxableBase'] as num?)?.toDouble() ?? 0.0;
      final gTax = (fin['taxAmount'] as num?)?.toDouble() ?? 0.0;
      final bool isRcmOrder = (g.items.first['orderIsReverseCharge'] as num? ?? 0).toInt() == 1;
      if (isRcmOrder) {
        // Under Reverse Charge (RCM), the customer remits tax directly to the govt;
        // do not inflate our regular output tax liability.
        rcmOutputBase += gBase;
        rcmOutputTax += gTax;
        continue;
      }
      totalBase += gBase;
      totalTax += gTax;
      for (final s in (fin['slabs'] as List<Map<String, dynamic>>)) {
        final key = '${s['type']}|${(s['rate'] as num).toDouble().toStringAsFixed(2)}';
        final cur = slabTotals.putIfAbsent(key, () => {
          'type': s['type'],
          'rate': s['rate'],
          'base': 0.0,
          'tax': 0.0,
        });
        cur['base'] = (cur['base'] as double) + (s['base'] as num).toDouble();
        cur['tax'] = (cur['tax'] as double) + (s['tax'] as num).toDouble();
      }
    }

    final poRows = await db.reportsDao.getReceivedPoTaxRows();
    double inputTax = 0.0;
    double inputBase = 0.0;
    double rcmInputBase = 0.0;
    double rcmInputTax = 0.0;
    final Set<int> includedPoIds = {};
    final Map<int, Map<String, dynamic>> poMetaMap = {};
    for (final po in poRows) {
      final dtStr = (po['receivedDate'] as String? ?? '').trim().isNotEmpty
          ? po['receivedDate']
          : po['orderDate'];
      if (!_inDateRange(dtStr, range)) continue;
      final poId = po['id'] as int;
      final bool isRcmPo = (po['isReverseCharge'] as num? ?? 0).toInt() == 1;
      final poSub = (po['subtotal'] as num?)?.toDouble() ?? 0.0;
      final poTax = (po['taxAmount'] as num?)?.toDouble() ?? 0.0;
      if (isRcmPo) {
        rcmInputBase += poSub;
        rcmInputTax += poTax;
        continue;
      }
      includedPoIds.add(poId);
      poMetaMap[poId] = po;
      inputTax += poTax;
      inputBase += poSub;
    }

    final inputSlabTotals = <String, Map<String, dynamic>>{};
    if (includedPoIds.isNotEmpty) {
      final poItems = await db.reportsDao.getPoItemsByPoIds(includedPoIds.toList());
      for (final poi in poItems) {
        final rate = (poi['taxRate'] as num?)?.toDouble() ?? 0.0;
        final tAmt = (poi['taxAmount'] as num?)?.toDouble() ?? 0.0;
        final poMeta = poMetaMap[poi['poId'] as int];
        final poType = (poMeta?['taxType'] as String? ?? 'tax').toLowerCase();
        final effectiveType = poType == 'none' ? 'tax' : poType;
        final isIncl = (poMeta?['taxMode'] as String? ?? 'exclusive').toLowerCase() == 'inclusive';
        final rawLine = (poi['lineTotal'] as num?)?.toDouble() ?? 0.0;
        final lineBase = isIncl ? (rawLine - tAmt).clamp(0.0, double.infinity) : rawLine;
        if (lineBase <= 0.0001 && tAmt <= 0.0001) continue;
        final key = '$effectiveType|${rate.toStringAsFixed(2)}';
        final cur = inputSlabTotals.putIfAbsent(key, () => {
          'type': effectiveType,
          'rate': rate,
          'base': 0.0,
          'tax': 0.0,
        });
        cur['base'] = (cur['base'] as double) + lineBase;
        cur['tax'] = (cur['tax'] as double) + tAmt;
      }
    }

    // Reverse Output Tax (A/R Credit Notes) & Input Tax Credit (A/P Debit Notes) using issueDate
    // (never mutating past filed invoice/bill periods).
    final biz = await getBusinessInfo();
    final rawBizTaxType = (biz['taxType'] as String? ?? 'tax').toLowerCase();
    final defaultNoteTaxType = rawBizTaxType == 'none' ? 'tax' : rawBizTaxType;
    final orderTaxTypeMap = <int, String>{};
    for (final g in groups) {
      if (g.orderId != null) {
        final ot = (g.taxType.trim().toLowerCase());
        if (ot.isNotEmpty && ot != 'none') orderTaxTypeMap[g.orderId!] = ot;
      }
    }
    final poTaxTypeMap = <int, String>{};
    for (final po in poRows) {
      final pid = po['id'];
      final pt = (po['taxType'] as String? ?? '').trim().toLowerCase();
      if (pid is int && pt.isNotEmpty && pt != 'none') {
        poTaxTypeMap[pid] = pt;
      }
    }

    final issuedNotes = await db.financeDao.getCreditDebitNotes(status: 'issued');
    final issuedNoteIds = issuedNotes
        .where((n) => (n['affectsTax'] as int? ?? 1) == 1 && _inDateRange(n['issueDate'], range))
        .map((n) => n['id'] as int)
        .toSet();
    final noteItemsByNoteId = await db.financeDao.getCreditDebitNoteItemsByNoteIds(issuedNoteIds);
    double outputCnBase = 0.0;
    double outputCnTax = 0.0;
    double inputDnBase = 0.0;
    double inputDnTax = 0.0;

    for (final n in issuedNotes) {
      if ((n['affectsTax'] as int? ?? 1) != 1) continue;
      if (!_inDateRange(n['issueDate'], range)) continue;
      final bool isAP = n['side'] == 'AP';
      final srcId = n['sourceDocId'] as int?;
      final noteTaxType = (isAP
              ? (srcId != null ? poTaxTypeMap[srcId] : null)
              : (srcId != null ? orderTaxTypeMap[srcId] : null)) ??
          defaultNoteTaxType;
      final noteId = n['id'] as int;
      final noteItems = noteItemsByNoteId[noteId] ?? const <Map<String, dynamic>>[];

      if (noteItems.isNotEmpty) {
        for (final it in noteItems) {
          final rate = (it['taxRate'] as num?)?.toDouble() ?? 0.0;
          final tAmt = (it['taxAmount'] as num?)?.toDouble() ?? 0.0;
          final lineGross = (it['lineTotal'] as num?)?.toDouble() ?? 0.0;
          final lineBase = (lineGross - tAmt).clamp(0.0, double.infinity);
          if (isAP) {
            inputBase -= lineBase;
            inputTax -= tAmt;
            inputDnBase += lineBase;
            inputDnTax += tAmt;
          } else {
            totalBase -= lineBase;
            totalTax -= tAmt;
            outputCnBase += lineBase;
            outputCnTax += tAmt;
          }
          if (rate > 0 || tAmt > 0) {
            final targetMap = isAP ? inputSlabTotals : slabTotals;
            final key = '$noteTaxType|${rate.toStringAsFixed(2)}';
            final cur = targetMap.putIfAbsent(key, () => {
              'type': noteTaxType,
              'rate': rate,
              'base': 0.0,
              'tax': 0.0,
            });
            cur['base'] = (cur['base'] as double) - lineBase;
            cur['tax'] = (cur['tax'] as double) - tAmt;
          }
        }
      } else {
        final base = (n['subtotal'] as num?)?.toDouble() ?? 0.0;
        final rate = (n['taxRate'] as num?)?.toDouble() ?? 0.0;
        final tAmt = (n['taxAmount'] as num?)?.toDouble() ?? 0.0;
        if (isAP) {
          inputBase -= base;
          inputTax -= tAmt;
          inputDnBase += base;
          inputDnTax += tAmt;
        } else {
          totalBase -= base;
          totalTax -= tAmt;
          outputCnBase += base;
          outputCnTax += tAmt;
        }
        if (rate > 0 || tAmt > 0) {
          final targetMap = isAP ? inputSlabTotals : slabTotals;
          final key = '$noteTaxType|${rate.toStringAsFixed(2)}';
          final cur = targetMap.putIfAbsent(key, () => {
            'type': noteTaxType,
            'rate': rate,
            'base': 0.0,
            'tax': 0.0,
          });
          cur['base'] = (cur['base'] as double) - base;
          cur['tax'] = (cur['tax'] as double) - tAmt;
        }
      }
    }

    final countryCode = (biz['countryCode'] as String? ?? appSettingsNotifier.activeCountryCode).trim().toUpperCase();
    // Standard US retail sales tax is remitted gross on taxable sales without
    // deducting vendor tax paid (unlike GST/VAT input tax credit regimes).
    final bool creditsInputTax = countryCode != 'US';

    return {
      'base': totalBase,
      'collected': totalTax,
      'inputBase': inputBase,
      'inputTax': inputTax,
      'outputCnBase': outputCnBase,
      'outputCnTax': outputCnTax,
      'inputDnBase': inputDnBase,
      'inputDnTax': inputDnTax,
      'rcmOutputBase': rcmOutputBase,
      'rcmOutputTax': rcmOutputTax,
      'rcmInputBase': rcmInputBase,
      'rcmInputTax': rcmInputTax,
      'netPayable': creditsInputTax ? (totalTax - inputTax) : totalTax,
      'slabs': slabTotals.values.toList(),
      'inputSlabs': inputSlabTotals.values.toList(),
    };
  }

  static Future<List<Map<String, dynamic>>> getInventoryValuationReport({String method = 'SLM'}) async {
    final db = await getDatabase();
    final itemRows = (await db.reportsDao.getAllItemsRows())
        .where((it) => (it['itemType'] as String? ?? 'goods').toLowerCase() != 'service')
        .toList();
    final rentalRows = await db.reportsDao.getNonCancelledRentalRows(includeItemName: false);
    final groups = groupRentalsByInvoice(rentalRows);
    final revenueMap = <int, double>{};
    for (final g in groups) {
      if (g.isSale && !g.isFullyReturned) continue;
      final fin = g.calculateFinancialBreakdown();
      final totalBase = (fin['taxableBase'] as num?)?.toDouble() ?? 0.0;
      final gDisc = g.discount;
      final activeItems = g.items.where((r) => (r['isCancelled'] as int? ?? 0) == 0).toList();
      for (final r in activeItems) {
        final itemId = r['itemId'] as int?;
        if (itemId == null) continue;
        final lineGross = RentalUtils.calculateLineRent(r) + ((r['penaltyFee'] as num?)?.toDouble() ?? 0.0);
        final tType = g.lineTaxType(r);
        final tMode = g.lineTaxMode(r);
        final tRate = g.lineTaxRate(r);
        final taxSettings = buildTaxSettings(tType, tMode, tRate, g.taxRegNo);
        final ded = RentalGroup.lineDeductionBreakdown(r, lineGross, taxSettings);
        final lineBase = ((taxBreakdown(lineGross, taxSettings)['taxableBase'] ?? lineGross) - ded.baseRev).clamp(0.0, double.infinity);
        final share = totalBase > 0.0001 ? (lineBase / totalBase) : (1.0 / activeItems.length);
        final lineNetRev = (lineBase - (gDisc * share)).clamp(0.0, double.infinity);
        revenueMap[itemId] = (revenueMap[itemId] ?? 0.0) + lineNetRev;
      }
    }

    // Deduct issued A/R Credit Notes from per-asset revenue
    final issuedArNotes = await db.financeDao.getCreditDebitNotes(side: 'AR', status: 'issued');
    final arNoteItemsByNoteId = await db.financeDao.getCreditDebitNoteItemsByNoteIds(
      issuedArNotes.map((n) => n['id'] as int).toSet(),
    );
    for (final n in issuedArNotes) {
      final noteItems = arNoteItemsByNoteId[n['id'] as int] ?? const <Map<String, dynamic>>[];
      for (final it in noteItems) {
        final itemId = it['itemId'] as int?;
        if (itemId == null) continue;
        final gross = (it['lineTotal'] as num?)?.toDouble() ?? 0.0;
        final tax = (it['taxAmount'] as num?)?.toDouble() ?? 0.0;
        final base = (gross - tax).clamp(0.0, double.infinity);
        revenueMap[itemId] = ((revenueMap[itemId] ?? 0.0) - base).clamp(0.0, double.infinity);
      }
    }

    final now = DateTime.now();
    final List<Map<String, dynamic>> report = [];

    for (final item in itemRows) {
      final unitPrice = (item['purchasePrice'] as num?)?.toDouble() ?? 0.0;
      final totalUnits = (item['total'] as int?) ?? 0;
      final lostUnits = (item['lostQty'] as int?) ?? 0;
      final serviceableUnits = (totalUnits - lostUnits).clamp(0, totalUnits);
      final totalCost = unitPrice * serviceableUnits;
      if (totalCost <= 0) continue;
      final name = item['name'] as String? ?? 'Unnamed Item';
      final lifeMonths = (item['expectedLifeMonths'] as int?) ?? 0;
      final effectiveLife = lifeMonths > 0 ? lifeMonths : 60;
      final pDateStr = item['purchaseDate'] as String? ?? '';
      final pDate = dbSafeParseDate(pDateStr);
      int months = 0;
      if (pDate != null) {
        months = ((now.year - pDate.year) * 12 + (now.month - pDate.month)).clamp(0, 1200);
      }
      double dep = 0.0;
      if (method == 'WDV') {
        final monthlyRate = 1.0 - pow(0.05, 1.0 / effectiveLife);
        final bookValue = totalCost * pow(1.0 - monthlyRate, months);
        dep = (totalCost - bookValue).clamp(0.0, totalCost);
      } else {
        final monthlyDep = totalCost / effectiveLife;
        dep = (monthlyDep * months).clamp(0.0, totalCost);
      }
      final bookValue = (totalCost - dep).clamp(0.0, totalCost);
      final itemId = item['id'] as int;
      final genRev = revenueMap[itemId] ?? 0.0;
      final roi = totalCost > 0 ? (genRev / totalCost) * 100.0 : 0.0;

      report.add({
        'id': itemId,
        'name': name,
        'units': serviceableUnits,
        'unitCost': unitPrice,
        'initialCost': totalCost,
        'bookValue': bookValue,
        'accumulatedDepreciation': dep,
        'generatedRevenue': genRev,
        'roiPercentage': roi,
      });
    }

    return report;
  }
}
