//---------------------------------------------------------------------
// Rental Manager — Financial Reports & Dashboard Analytics Typed DAO
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'reports_dao.g.dart';

@DriftAccessor(
  tables: [Items, Rentals, Orders, PurchaseOrders, PurchaseOrderItems, Expenses, BusinessInfos],
)
class ReportsDao extends DatabaseAccessor<AppDatabase> with _$ReportsDaoMixin {
  ReportsDao(super.attachedDatabase);

  static const String _poItemsSummarySql = '''
               (SELECT GROUP_CONCAT(COALESCE(i.name, 'Item #' || poi.itemId) || '|' || poi.qty || '|' || poi.unitCost || '|' || poi.lineTotal || '|' || COALESCE(poi.taxRate, 0) || '|' || COALESCE(poi.taxAmount, 0) || '|' || COALESCE(poi.taxCode, '') || '|' || COALESCE(poi.receivedQty, 0) || '|' || poi.id || '|' || poi.itemId || '|' || COALESCE(poi.damagedQty, 0) || '|' || COALESCE(poi.receivedDate, '') || '|' || COALESCE(poi.billingUnit, 'day') || '|' || COALESCE(i.unit, '') || '|' || COALESCE(i.itemType, 'goods'), '^') 
                FROM purchase_order_items poi 
                LEFT JOIN items i ON poi.itemId = i.id 
                WHERE poi.poId = po.id) as itemsSummary''';

  Future<int> getFyStartMonth() async {
    final biz = await (select(businessInfos)..where((b) => b.id.equals(1))).getSingleOrNull();
    return (biz?.fyStartMonth ?? 4).clamp(1, 12);
  }

  Future<List<Map<String, dynamic>>> getNonCancelledRentalRows({
    bool includeItemName = true,
    bool includeDueTerms = false,
  }) async {
    final itemCol = includeItemName ? 'items.name as itemName, ' : '';
    final itemJoin = includeItemName ? 'JOIN items ON rentals.itemId=items.id ' : '';
    final dueCols = includeDueTerms
        ? "orders.paymentTermDays as orderPaymentTermDays, COALESCE(orders.dueDate, '') as orderDueDate, "
        : '';
    final rows = await customSelect(
      "SELECT rentals.*, $itemCol"
      "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
      "orders.customerId as orderCustomerId, "
      "COALESCE(orders.proformaNumber, '') as orderProformaNumber, "
      "COALESCE(orders.customerRefNo, '') as customerRefNo, "
      "$dueCols"
      "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo, "
      "COALESCE(orders.isReverseCharge, 0) as orderIsReverseCharge, "
      "COALESCE((SELECT itemType FROM items WHERE items.id = rentals.itemId), 'goods') as itemType "
      "FROM rentals $itemJoin"
      "LEFT JOIN orders ON orders.id=rentals.orderId "
      "WHERE COALESCE(rentals.isCancelled, 0) = 0",
      readsFrom: includeItemName ? {rentals, items, orders} : {rentals, orders},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getReceivedActivePurchaseOrders() async {
    final rows = await customSelect(
      '''
      SELECT po.*,
             COALESCE((SELECT SUM(vpl.discount) FROM vendor_payment_logs vpl WHERE vpl.poId = po.id), 0) as settlementDiscount
      FROM purchase_orders po
      WHERE COALESCE(po.isCancelled, 0) = 0
        AND COALESCE(po.isReceived, 1) = 1
      ''',
      readsFrom: {purchaseOrders},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getVendorRentalAccrualRows() async {
    final rows = await customSelect(
      '''
      SELECT po.*, $_poItemsSummarySql
      FROM purchase_orders po
      WHERE COALESCE(po.isCancelled, 0) = 0
        AND LOWER(COALESCE(po.orderType, 'purchase')) = 'rental'
      ''',
      readsFrom: {purchaseOrders, purchaseOrderItems, items},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getNonPoExpenses() async {
    final rows = await (select(expenses)
          ..where((e) => e.category.equals('Asset Procurement (PO)').not()))
        .get();
    return rows.map((r) => r.toJson()).toList();
  }

  Future<List<Map<String, dynamic>>> getReceivedPoTaxRows() async {
    final rows = await (select(purchaseOrders)
          ..where((p) => p.isCancelled.equals(0) | p.isCancelled.isNull())
          ..where((p) => p.isReceived.equals(1)))
        .get();
    return rows.map((r) => r.toJson()).toList();
  }

  Future<List<Map<String, dynamic>>> getPoItemsByPoIds(List<int> poIds) async {
    if (poIds.isEmpty) return [];
    final rows = await (select(purchaseOrderItems)..where((p) => p.poId.isIn(poIds))).get();
    return rows.map((r) => r.toJson()).toList();
  }

  Future<List<Map<String, dynamic>>> getAllItemsRows() async {
    final rows = await select(items).get();
    return rows.map((r) => r.toJson()).toList();
  }

  /// Read-only A/R or A/P settlement voucher rows for Export Center reports.
  Future<List<Map<String, dynamic>>> getExportPaymentRows({required bool isAP}) async {
    final sql = isAP
        ? '''
          SELECT vpl.id, vpl.poId as docId, vpl.amount, vpl.method, vpl.paidAt,
                 COALESCE(vpl.batchId, '') as batchId,
                 COALESCE(vpl.referenceNo, '') as referenceNo,
                 COALESCE(vpl.notes, '') as notes,
                 COALESCE(vpl.discount, 0) as discount,
                 COALESCE(vpl.roundOff, 0) as roundOff,
                 COALESCE(ca.name, '') as cashAccountName,
                 0 as isRecovery,
                 COALESCE(po.billNumber, '') as billNumber,
                 COALESCE(po.poNumber, '') as poNumber,
                 COALESCE(po.vendorOrderRef, '') as extRef,
                 COALESCE(c.customerNumber, '') as partyNumber,
                 COALESCE(c.name, 'Supplier') as partyName
          FROM vendor_payment_logs vpl
          LEFT JOIN purchase_orders po ON po.id = vpl.poId
          LEFT JOIN customers c ON c.id = po.supplierId
          LEFT JOIN cash_accounts ca ON ca.id = vpl.cashAccountId
          ORDER BY vpl.paidAt DESC, vpl.id DESC
          '''
        : '''
          SELECT pl.id, pl.orderId as docId, pl.fallbackRentalId, pl.amount,
                 COALESCE(pl.method, '') as method,
                 COALESCE(pl.paidAt, '') as paidAt,
                 COALESCE(pl.batchId, '') as batchId,
                 COALESCE(pl.referenceNo, '') as referenceNo,
                 COALESCE(pl.notes, '') as notes,
                 COALESCE(pl.discount, 0) as discount,
                 COALESCE(pl.roundOff, 0) as roundOff,
                 COALESCE(ca.name, '') as cashAccountName,
                 COALESCE(pl.isRecovery, 0) as isRecovery,
                 COALESCE(o.invoiceNumber, '') as invoiceNumber,
                 COALESCE(o.proformaNumber, '') as proformaNumber,
                 COALESCE(o.customerRefNo, '') as extRef,
                 COALESCE(c.customerNumber, '') as partyNumber,
                 COALESCE(o.customerName, '') as partyName
          FROM payment_logs pl
          LEFT JOIN orders o ON o.id = pl.orderId
          LEFT JOIN customers c ON c.id = o.customerId
          LEFT JOIN cash_accounts ca ON ca.id = pl.cashAccountId
          ORDER BY pl.paidAt DESC, pl.id DESC
          ''';
    final rows = await customSelect(sql).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  /// Read-only Purchase Orders & Vendor Bills with supplier metadata.
  Future<List<Map<String, dynamic>>> getExportPurchaseOrders() async {
    final rows = await customSelect(
      '''
      SELECT po.*, COALESCE(c.name, '') as supplierName,
             COALESCE(c.customerNumber, '') as supplierNumber,
             COALESCE(c.taxRegNo, '') as supplierTaxRegNo,
             COALESCE((SELECT SUM(vpl.discount) FROM vendor_payment_logs vpl WHERE vpl.poId = po.id), 0) as settlementDiscount,
             $_poItemsSummarySql
      FROM purchase_orders po
      LEFT JOIN customers c ON c.id = po.supplierId
      ORDER BY COALESCE(po.orderDate, '') DESC, po.id DESC
      ''',
      readsFrom: {purchaseOrders, purchaseOrderItems, items},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  /// Read-only Credit Notes (A/R) & Debit Notes (A/P) register rows.
  Future<List<Map<String, dynamic>>> getExportCreditDebitNotes() async {
    final rows = await customSelect(
      '''
      SELECT id, COALESCE(noteNumber, '') as noteNumber, side, sourceDocType,
             sourceDocId, partyId, COALESCE(partyName, '') as partyName,
             issueDate, status, COALESCE(externalRefNo, '') as externalRefNo,
             COALESCE(reasonCode, '') as reasonCode,
             COALESCE(affectsTax, 1) as affectsTax,
             subtotal, COALESCE(taxRate, 0) as taxRate,
             COALESCE(taxAmount, 0) as taxAmount,
             grandTotal, COALESCE(refundedAmount, 0) as refundedAmount,
             COALESCE(notes, '') as notes, COALESCE(voidedAt, '') as voidedAt
      FROM credit_debit_notes
      ORDER BY issueDate DESC, id DESC
      ''',
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  /// Read-only Expense & Revenue ledger rows.
  Future<List<Map<String, dynamic>>> getExportExpenses() async {
    final rows = await (select(expenses)
          ..orderBy([(e) => OrderingTerm.desc(e.date), (e) => OrderingTerm.desc(e.id)]))
        .get();
    return rows.map((r) => r.toJson()).toList();
  }

  /// Read-only customer/supplier tax registration numbers keyed by party id.
  Future<Map<int, String>> getPartyTaxRegMap() async {
    final rows = await customSelect(
      "SELECT id, COALESCE(taxRegNo, '') as taxRegNo FROM customers",
    ).get();
    return {
      for (final r in rows) (r.data['id'] as int): (r.data['taxRegNo'] as String? ?? '').trim(),
    };
  }

  /// Maps party ID to account number (`C0001`/`S0001`), Tax ID, and State/Province code.
  Future<Map<int, ({String accountNo, String taxRegNo, String stateCode})>> getPartyMetaMap() async {
    final rows = await customSelect(
      "SELECT id, COALESCE(customerNumber, '') as accountNo, COALESCE(taxRegNo, '') as taxRegNo, COALESCE(stateCode, '') as stateCode FROM customers",
    ).get();
    return {
      for (final r in rows)
        (r.data['id'] as int): (
          accountNo: (r.data['accountNo'] as String? ?? '').trim(),
          taxRegNo: (r.data['taxRegNo'] as String? ?? '').trim(),
          stateCode: (r.data['stateCode'] as String? ?? '').trim().toUpperCase(),
        ),
    };
  }

  /// Read-only document counts & serial ranges (incl. cancelled/voided) for
  /// statutory Tax Filing Document Summaries (e.g., India GSTR-1 Table 13).
  Future<Map<String, List<Map<String, dynamic>>>> getExportDocumentSummaryRows() async {
    final orderRows = await customSelect(
      '''
      SELECT o.id,
             COALESCE(o.proformaNumber, '') as proformaNumber,
             COALESCE(o.invoiceNumber, '') as invoiceNumber,
             COALESCE(o.createdDate, '') as createdDate,
             COALESCE(o.voidedAt, '') as voidedAt,
             CASE WHEN (COALESCE(o.voidedAt, '') != '')
                  OR (EXISTS (SELECT 1 FROM rentals r WHERE r.orderId = o.id)
                      AND NOT EXISTS (SELECT 1 FROM rentals r WHERE r.orderId = o.id AND COALESCE(r.isCancelled, 0) = 0))
                  THEN 1 ELSE 0 END as isCancelled
      FROM orders o
      ORDER BY o.id ASC
      ''',
      readsFrom: {orders, rentals},
    ).get();
    final poRows = await customSelect(
      '''
      SELECT id,
             COALESCE(poNumber, '') as poNumber,
             COALESCE(billNumber, '') as billNumber,
             COALESCE(orderDate, '') as orderDate,
             COALESCE(isCancelled, 0) as isCancelled
      FROM purchase_orders
      ORDER BY id ASC
      ''',
      readsFrom: {purchaseOrders},
    ).get();
    final noteRows = await customSelect(
      '''
      SELECT id,
             side,
             COALESCE(noteNumber, '') as noteNumber,
             COALESCE(issueDate, '') as issueDate,
             COALESCE(status, '') as status
      FROM credit_debit_notes
      ORDER BY id ASC
      ''',
    ).get();
    return {
      'orders': orderRows.map((r) => Map<String, dynamic>.from(r.data)).toList(),
      'purchaseOrders': poRows.map((r) => Map<String, dynamic>.from(r.data)).toList(),
      'notes': noteRows.map((r) => Map<String, dynamic>.from(r.data)).toList(),
    };
  }

  /// Summary record counts stored inside backup `manifest.json` (`formatVersion: 2`).
  Future<Map<String, int>> getBackupRecordCounts() async {
    Future<int> countTable(String table) async {
      final row = await customSelect('SELECT COUNT(*) as c FROM $table').getSingle();
      return (row.data['c'] as num?)?.toInt() ?? 0;
    }

    final arPayments = await countTable('payment_logs');
    final apPayments = await countTable('vendor_payment_logs');
    return {
      'orders': await countTable('orders'),
      'purchaseOrders': await countTable('purchase_orders'),
      'payments': arPayments + apPayments,
      'items': await countTable('items'),
      'parties': await countTable('customers'),
    };
  }
}
