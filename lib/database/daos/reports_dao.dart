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
               (SELECT GROUP_CONCAT(COALESCE(i.name, 'Item #' || poi.itemId) || '|' || poi.qty || '|' || poi.unitCost || '|' || poi.lineTotal || '|' || COALESCE(poi.taxRate, 0) || '|' || COALESCE(poi.taxAmount, 0) || '|' || COALESCE(poi.taxCode, '') || '|' || COALESCE(poi.receivedQty, 0) || '|' || poi.id || '|' || poi.itemId || '|' || COALESCE(poi.damagedQty, 0) || '|' || COALESCE(poi.receivedDate, '') || '|' || COALESCE(poi.billingUnit, 'day') || '|' || COALESCE(i.unit, ''), '^') 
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
      "$dueCols"
      "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
      "FROM rentals $itemJoin"
      "LEFT JOIN orders ON orders.id=rentals.orderId "
      "WHERE COALESCE(rentals.isCancelled, 0) = 0",
      readsFrom: includeItemName ? {rentals, items, orders} : {rentals, orders},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getReceivedActivePurchaseOrders() async {
    final rows = await (select(purchaseOrders)
          ..where((p) => p.isCancelled.equals(0) | p.isCancelled.isNull())
          ..where((p) => p.isReceived.equals(1) | p.isReceived.isNull()))
        .get();
    return rows.map((r) => r.toJson()).toList();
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
}
