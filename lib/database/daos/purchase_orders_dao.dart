//---------------------------------------------------------------------
// Rental Manager — Procurement, Purchase Orders & Hire-In Typed DAO
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../db_utils.dart';
import '../tables.dart';

part 'purchase_orders_dao.g.dart';

@DriftAccessor(
  tables: [
    PurchaseOrders,
    PurchaseOrderItems,
    Items,
    Customers,
    Suppliers,
    VendorPaymentLogs,
    BusinessInfos,
    Sequences,
  ],
)
class PurchaseOrdersDao extends DatabaseAccessor<AppDatabase>
    with _$PurchaseOrdersDaoMixin {
  PurchaseOrdersDao(super.attachedDatabase);

  /// Shared 15-field PO items summary SQL expression (single source of truth across
  /// PurchaseOrdersDao, PartiesDao, and ReportsDao). Sanitizes `|` and `^` inside
  /// item names so delimiter collisions cannot shift parsed financial columns.
  static const String poItemsSummarySql = '''
               (SELECT GROUP_CONCAT(REPLACE(REPLACE(COALESCE(i.name, 'Item #' || poi.itemId), '|', '/'), '^', '/') || '|' || poi.qty || '|' || poi.unitCost || '|' || poi.lineTotal || '|' || COALESCE(poi.taxRate, 0) || '|' || COALESCE(poi.taxAmount, 0) || '|' || COALESCE(poi.taxCode, '') || '|' || COALESCE(poi.receivedQty, 0) || '|' || poi.id || '|' || poi.itemId || '|' || COALESCE(poi.damagedQty, 0) || '|' || COALESCE(poi.receivedDate, '') || '|' || COALESCE(poi.billingUnit, 'day') || '|' || COALESCE(i.unit, '') || '|' || COALESCE(i.itemType, 'goods'), '^') 
                FROM purchase_order_items poi 
                LEFT JOIN items i ON poi.itemId = i.id 
                WHERE poi.poId = po.id) as itemsSummary''';

  static const String _poItemsSummarySql = poItemsSummarySql;

  Future<Map<String, dynamic>?> getPurchaseOrderById(int poId) async {
    final row = await (select(purchaseOrders)..where((p) => p.id.equals(poId)))
        .getSingleOrNull();
    return row?.toJson();
  }

  Future<List<Map<String, dynamic>>> getPurchaseOrderItemsWithName(int poId) async {
    final rows = await customSelect(
      '''
      SELECT poi.*, COALESCE(i.name, 'Item #' || poi.itemId) as itemName, COALESCE(i.unit, '') as unit,
             COALESCE(i.itemType, 'goods') as itemType
      FROM purchase_order_items poi
      LEFT JOIN items i ON poi.itemId = i.id
      WHERE poi.poId = ?
      ORDER BY poi.id ASC
      ''',
      variables: [Variable.withInt(poId)],
      readsFrom: {purchaseOrderItems, items},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getPurchaseOrders({bool? isReceived}) async {
    await attachedDatabase.ensureVendorPaymentLogsTableExists();
    String whereClause = '';
    if (isReceived != null) {
      whereClause = isReceived
          ? 'WHERE po.isReceived = 1'
          : 'WHERE COALESCE(po.isReceived, 0) = 0';
    }
    final rows = await customSelect(
      '''
        SELECT po.*, 
               COALESCE(c.name, (SELECT s.name FROM suppliers s WHERE s.id = po.supplierId), 'Unknown Supplier') as supplierName, 
               COALESCE(c.phone, (SELECT s.phone FROM suppliers s WHERE s.id = po.supplierId), '') as phone, 
               COALESCE(c.phone2, (SELECT s.phone FROM suppliers s WHERE s.id = po.supplierId), '') as phone2,
               COALESCE((SELECT SUM(vpl.discount) FROM vendor_payment_logs vpl WHERE vpl.poId = po.id), 0) as settlementDiscount,
$_poItemsSummarySql
        FROM purchase_orders po 
        LEFT JOIN customers c ON po.supplierId = c.id 
        $whereClause
        ORDER BY po.id DESC
      ''',
      readsFrom: {purchaseOrders, purchaseOrderItems, items, customers, suppliers},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getOverduePurchaseOrders() async {
    final rows = await customSelect(
      '''
      SELECT po.*,
             COALESCE(c.name, (SELECT s.name FROM suppliers s WHERE s.id = po.supplierId), 'Unknown Supplier') as supplierName
      FROM purchase_orders po
      LEFT JOIN customers c ON po.supplierId = c.id
      WHERE COALESCE(po.isReceived, 0) = 0
        AND COALESCE(po.isCancelled, 0) = 0
        AND COALESCE(po.expectedDeliveryDate, '') != ''
        AND date(po.expectedDeliveryDate) < date('now', 'localtime')
      ORDER BY po.expectedDeliveryDate ASC
      ''',
      readsFrom: {purchaseOrders, customers, suppliers},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<int> getOverduePoCount() async {
    final rows = await customSelect(
      "SELECT COUNT(*) as c FROM purchase_orders WHERE COALESCE(isReceived, 0) = 0 AND COALESCE(isCancelled, 0) = 0 AND COALESCE(expectedDeliveryDate, '') != '' AND date(expectedDeliveryDate) < date('now', 'localtime')",
      readsFrom: {purchaseOrders},
    ).get();
    return rows.first.read<int>('c');
  }

  Future<int> getPendingPoCount() async {
    final rows = await customSelect(
      "SELECT COUNT(*) as c FROM purchase_orders WHERE COALESCE(isReceived, 0) = 0 AND COALESCE(isCancelled, 0) = 0",
      readsFrom: {purchaseOrders},
    ).get();
    return rows.first.read<int>('c');
  }

  Future<int> createPurchaseOrder(
    Map<String, dynamic> poData,
    List<Map<String, dynamic>> poItemsList,
  ) {
    return attachedDatabase.transaction(() async {
      final passedPoNum = poData['poNumber'] as String? ?? '';
      final biz = await (select(businessInfos)..where((b) => b.id.equals(1)))
          .getSingleOrNull();
      final fyStartMonth = biz?.fyStartMonth ?? 4;
      final dt = dbSafeParseDate(poData['orderDate'] as String? ?? '') ?? DateTime.now();
      final fyPrefix = dbGetFiscalYear(dt, fyStartMonth);

      String finalPoNumber;
      if (passedPoNum.trim().isEmpty) {
        finalPoNumber = await attachedDatabase.ordersDao.generateNextSequence('PO', fyPrefix);
      } else {
        finalPoNumber = passedPoNum;
        final seqKey = 'PO-$fyPrefix';
        final existingSeq = await (select(sequences)..where((s) => s.seqKey.equals(seqKey)))
            .getSingleOrNull();
        final int nextVal = existingSeq == null ? 1 : (existingSeq.seqValue ?? 0) + 1;
        final String expectedNext = 'PO-$fyPrefix-$nextVal';
        if (passedPoNum.trim() == expectedNext) {
          if (existingSeq == null) {
            await into(sequences).insert(
              SequencesCompanion.insert(seqKey: seqKey, seqValue: const Value(1)),
            );
          } else {
            await (update(sequences)..where((s) => s.seqKey.equals(seqKey))).write(
              SequencesCompanion(seqValue: Value(nextVal)),
            );
          }
        }
      }

      final paymentMethod = (poData['paymentMethod'] as String?) ?? 'Cash';
      final isReceived = (poData['isReceived'] as bool?) ?? true;
      final isVendorRental =
          (poData['orderType'] as String? ?? 'purchase').toLowerCase() == 'rental';
      final orderDateStr = (poData['orderDate'] as String?) ?? '';
      final recDateStr = isReceived
          ? (orderDateStr.isNotEmpty ? orderDateStr : dbIsoDate(DateTime.now()))
          : '';

      int? paymentTermDays = poData['paymentTermDays'] as int?;
      String dueDate = (poData['dueDate'] as String?) ?? '';
      if (isReceived && paymentTermDays == null && dueDate.trim().isEmpty) {
        final supId = poData['supplierId'] as int?;
        if (supId != null) {
          final supRow = await (select(customers)..where((c) => c.id.equals(supId)))
              .getSingleOrNull();
          final termDays = supRow?.paymentTermDays;
          if (termDays != null && termDays >= 0) {
            paymentTermDays = termDays;
            dueDate = dbComputeDueDate(recDateStr, termDays);
          }
        }
      }

      // Validate all PO lines before inserting header/payments/items.
      for (final item in poItemsList) {
        final qty = (item['qty'] as num?)?.toInt() ?? 0;
        final unitCost = (item['unitCost'] as num?)?.toDouble() ?? 0.0;
        if (qty <= 0) {
          throw ArgumentError.value(qty, 'qty', 'Purchase order line quantity must be greater than zero.');
        }
        if (!unitCost.isFinite || unitCost < 0) {
          throw ArgumentError.value(unitCost, 'unitCost', 'Purchase order line unit cost cannot be negative.');
        }
      }

      final poId = await into(purchaseOrders).insert(
        PurchaseOrdersCompanion.insert(
          supplierId: Value(poData['supplierId'] as int?),
          poNumber: Value(finalPoNumber),
          billNumber: Value((poData['billNumber'] as String?) ?? ''),
          vendorOrderRef: Value((poData['vendorOrderRef'] as String?) ?? ''),
          orderDate: Value(orderDateStr),
          receivedDate: Value(recDateStr),
          expectedDeliveryDate: Value((poData['expectedDeliveryDate'] as String?) ?? ''),
          isReceived: Value(isReceived ? 1 : 0),
          subtotal: Value((poData['subtotal'] as num?)?.toDouble() ?? 0.0),
          taxAmount: Value((poData['taxAmount'] as num?)?.toDouble() ?? 0.0),
          discount: Value((poData['discount'] as num?)?.toDouble() ?? 0.0),
          penaltyFee: Value((poData['penaltyFee'] as num?)?.toDouble() ?? 0.0),
          grandTotal: Value((poData['grandTotal'] as num?)?.toDouble() ?? 0.0),
          roundOff: Value((poData['roundOff'] as num?)?.toDouble() ?? 0.0),
          amountPaid: Value((poData['amountPaid'] as num?)?.toDouble() ?? 0.0),
          notes: Value(poData['notes'] as String?),
          isCancelled: Value((poData['isCancelled'] as int?) ?? 0),
          taxType: Value((poData['taxType'] as String?) ?? 'none'),
          taxMode: Value((poData['taxMode'] as String?) ?? 'exclusive'),
          paymentTermDays: Value(paymentTermDays),
          dueDate: Value(dueDate),
          orderType: Value(isVendorRental ? 'rental' : 'purchase'),
          isReverseCharge: Value(((poData['isReverseCharge'] as num?)?.toInt() ?? 0) == 1 ? 1 : 0),
        ),
      );

      final amtPaid = (poData['amountPaid'] as num?)?.toDouble() ?? 0.0;
      if (amtPaid.abs() > 0.0001) {
        await attachedDatabase.ensureVendorPaymentLogsTableExists();
        final voucherId = await attachedDatabase.ordersDao.generatePaymentVoucherId(
          isVendor: true,
          paidAt: orderDateStr,
          isRefund: amtPaid < -0.0001,
        );
        await into(vendorPaymentLogs).insert(
          VendorPaymentLogsCompanion.insert(
            poId: poId,
            amount: amtPaid,
            method: paymentMethod,
            paidAt: orderDateStr,
            batchId: Value(voucherId),
            cashAccountId: Value(poData['cashAccountId'] as int?),
            kind: Value(amtPaid < -0.0001 ? 'refund' : (isVendorRental ? 'deposit' : 'payment')),
          ),
        );
      }

      for (final item in poItemsList) {
        final itemId = item['itemId'] as int;
        final qty = item['qty'] as int;
        final unitCost = (item['unitCost'] as num?)?.toDouble() ?? 0.0;
        final billingUnit =
            ((item['billingUnit'] as String?) ?? 'day') == 'month' ? 'month' : 'day';

        await into(purchaseOrderItems).insert(
          PurchaseOrderItemsCompanion.insert(
            poId: Value(poId),
            itemId: Value(itemId),
            qty: Value(qty),
            receivedQty: Value((isReceived && !isVendorRental) ? qty : 0),
            damagedQty: Value((item['damagedQty'] as int?) ?? 0),
            unitCost: Value(unitCost),
            lineTotal: Value((item['lineTotal'] as num?)?.toDouble() ?? 0.0),
            taxRate: Value((item['taxRate'] as num?)?.toDouble() ?? 0.0),
            taxAmount: Value((item['taxAmount'] as num?)?.toDouble() ?? 0.0),
            taxCode: Value((item['taxCode'] as String?) ?? ''),
            receivedDate: Value(isReceived ? recDateStr : ''),
            billingUnit: Value(billingUnit),
          ),
        );

        if (isReceived && !isVendorRental) {
          final existingItem = await (select(items)..where((i) => i.id.equals(itemId)))
              .getSingleOrNull();
          if (existingItem != null && (existingItem.itemType ?? 'goods').toLowerCase() != 'service') {
            final oldQty = (existingItem.total - (existingItem.lostQty ?? 0)).clamp(0, existingItem.total);
            final oldPrice = existingItem.purchasePrice ?? 0.0;
            final newQtyTotal = oldQty + qty;
            final weightedCost = (oldQty > 0 && oldPrice > 0 && newQtyTotal > 0)
                ? double.parse((((oldQty * oldPrice) + (qty * unitCost)) / newQtyTotal).toStringAsFixed(2))
                : unitCost;
            final keepPurchaseDate = (existingItem.purchaseDate ?? '').trim().isNotEmpty
                ? existingItem.purchaseDate!
                : orderDateStr;
            await (update(items)..where((i) => i.id.equals(itemId))).write(
              ItemsCompanion(
                total: Value(existingItem.total + qty),
                purchasePrice: Value(weightedCost),
                supplierId: Value(poData['supplierId'] as int?),
                purchaseDate: Value(keepPurchaseDate),
              ),
            );
          }
        }
      }

      return poId;
    });
  }

  Future<void> receivePOItemsPartial(
    int poId,
    List<Map<String, dynamic>> receipts,
    String receivedDate, {
    String billNumber = '',
  }) {
    return attachedDatabase.transaction(() async {
      final po = await (select(purchaseOrders)..where((p) => p.id.equals(poId)))
          .getSingleOrNull();
      if (po == null) return;
      if ((po.isCancelled ?? 0) == 1) {
        throw Exception('Cannot receive items on a cancelled purchase order.');
      }
      if ((po.orderType ?? 'purchase').toLowerCase() == 'rental') {
        throw Exception('Use Return Vendor Rental for hire-in orders.');
      }

      final bool isInclusive = (po.taxMode ?? 'exclusive').toLowerCase() == 'inclusive';
      double totalGrossDeduction = 0.0;
      double totalBaseDeduction = 0.0;
      double totalTaxDeduction = 0.0;
      double totalCommercialDiscount = 0.0;

      for (final r in receipts) {
        final item = r['item'] as Map<String, dynamic>;
        final acceptedQty = (r['acceptedQty'] as int?) ?? (r['receivingQty'] as int? ?? 0);
        final damagedQty = (r['damagedQty'] as int?) ?? 0;
        final deduction = (r['deduction'] as num?)?.toDouble() ?? 0.0;
        if (acceptedQty < 0 || damagedQty < 0 || deduction < 0) {
          throw Exception('Accepted qty, damaged qty, and deduction cannot be negative.');
        }

        if (acceptedQty == 0 && damagedQty == 0 && deduction == 0) continue;

        final itemId = item['itemId'] as int;
        final poItemId = item['id'] as int;

        final row = await (select(purchaseOrderItems)
              ..where((p) => p.id.equals(poItemId)))
            .getSingleOrNull();
        if (row == null) continue;

        final rowQty = row.qty ?? 0;
        final oldRec = row.receivedQty ?? 0;
        final oldDmg = row.damagedQty ?? 0;
        final pendingQty = (rowQty - oldRec - oldDmg).clamp(0, rowQty);
        final totalActionQty = acceptedQty + damagedQty;
        if (totalActionQty > pendingQty) {
          throw Exception('Received + damaged quantity ($totalActionQty) exceeds pending quantity ($pendingQty).');
        }

        int targetPoiId = poItemId;
        double targetLineTotal = row.lineTotal ?? 0.0;
        double targetLineTax = row.taxAmount ?? 0.0;

        if (totalActionQty >= pendingQty) {
          await (update(purchaseOrderItems)..where((p) => p.id.equals(poItemId))).write(
            PurchaseOrderItemsCompanion(
              receivedQty: Value(oldRec + acceptedQty),
              damagedQty: Value(oldDmg + damagedQty),
              receivedDate: Value(receivedDate),
            ),
          );
        } else if (totalActionQty > 0) {
          final rowLineTotal = row.lineTotal ?? 0.0;
          final rowTaxAmount = row.taxAmount ?? 0.0;
          final recLineTotal = rowQty > 0
              ? double.parse((rowLineTotal * totalActionQty / rowQty).toStringAsFixed(2))
              : 0.0;
          final remLineTotal = double.parse((rowLineTotal - recLineTotal).toStringAsFixed(2));
          final recTaxAmount = rowQty > 0
              ? double.parse((rowTaxAmount * totalActionQty / rowQty).toStringAsFixed(2))
              : 0.0;
          final remTaxAmount = double.parse((rowTaxAmount - recTaxAmount).toStringAsFixed(2));

          targetPoiId = await into(purchaseOrderItems).insert(
            PurchaseOrderItemsCompanion.insert(
              poId: Value(poId),
              itemId: Value(itemId),
              qty: Value(totalActionQty),
              receivedQty: Value(acceptedQty),
              damagedQty: Value(damagedQty),
              unitCost: Value(row.unitCost),
              lineTotal: Value(recLineTotal),
              taxRate: Value(row.taxRate ?? 0.0),
              taxAmount: Value(recTaxAmount),
              taxCode: Value(row.taxCode ?? ''),
              receivedDate: Value(receivedDate),
              billingUnit: Value(row.billingUnit ?? 'day'),
            ),
          );
          targetLineTotal = recLineTotal;
          targetLineTax = recTaxAmount;

          await (update(purchaseOrderItems)..where((p) => p.id.equals(poItemId))).write(
            PurchaseOrderItemsCompanion(
              qty: Value(rowQty - totalActionQty),
              lineTotal: Value(remLineTotal),
              taxAmount: Value(remTaxAmount),
            ),
          );
        }

        if (deduction > 0) {
          if (damagedQty > 0) {
            final lineGross = isInclusive ? targetLineTotal : (targetLineTotal + targetLineTax);
            final lineBase = isInclusive
                ? (targetLineTotal - targetLineTax).clamp(0.0, double.infinity)
                : targetLineTotal;
            final effDed = deduction.clamp(0.0, lineGross);
            final rate = row.taxRate ?? 0.0;
            final rawTaxRev = rate > 0
                ? double.parse((effDed - (effDed / (1.0 + rate / 100.0))).toStringAsFixed(2))
                : 0.0;
            final taxRev = rawTaxRev.clamp(0.0, targetLineTax);
            final baseRev = double.parse((effDed - taxRev).clamp(0.0, lineBase).toStringAsFixed(2));
            final lineDrop = isInclusive ? effDed : baseRev;
            await (update(purchaseOrderItems)..where((p) => p.id.equals(targetPoiId))).write(
              PurchaseOrderItemsCompanion(
                lineTotal: Value((targetLineTotal - lineDrop).clamp(0.0, double.infinity)),
                taxAmount: Value((targetLineTax - taxRev).clamp(0.0, double.infinity)),
              ),
            );
            totalGrossDeduction += effDed;
            totalBaseDeduction += baseRev;
            totalTaxDeduction += taxRev;
          } else {
            totalCommercialDiscount += deduction;
          }
        }

        if (acceptedQty > 0) {
          final existingItem = await (select(items)..where((i) => i.id.equals(itemId)))
              .getSingleOrNull();
          if (existingItem != null && (existingItem.itemType ?? 'goods').toLowerCase() != 'service') {
            final oldQty = (existingItem.total - (existingItem.lostQty ?? 0)).clamp(0, existingItem.total);
            final oldPrice = existingItem.purchasePrice ?? 0.0;
            final unitCost = row.unitCost ?? (item['unitCost'] as num?)?.toDouble() ?? 0.0;
            final newQtyTotal = oldQty + acceptedQty;
            final weightedCost = (oldQty > 0 && oldPrice > 0 && newQtyTotal > 0)
                ? double.parse((((oldQty * oldPrice) + (acceptedQty * unitCost)) / newQtyTotal).toStringAsFixed(2))
                : unitCost;
            final keepPurchaseDate = (existingItem.purchaseDate ?? '').trim().isNotEmpty
                ? existingItem.purchaseDate!
                : receivedDate;
            await (update(items)..where((i) => i.id.equals(itemId))).write(
              ItemsCompanion(
                total: Value(existingItem.total + acceptedQty),
                purchasePrice: Value(weightedCost),
                supplierId: Value(po.supplierId),
                purchaseDate: Value(keepPurchaseDate),
              ),
            );
          }
        }
      }

      if (totalGrossDeduction > 0 || totalCommercialDiscount > 0) {
        final curPo = await (select(purchaseOrders)..where((p) => p.id.equals(poId)))
            .getSingle();
        await (update(purchaseOrders)..where((p) => p.id.equals(poId))).write(
          PurchaseOrdersCompanion(
            subtotal: Value(((curPo.subtotal ?? 0.0) - totalBaseDeduction).clamp(0.0, double.infinity)),
            taxAmount: Value(((curPo.taxAmount ?? 0.0) - totalTaxDeduction).clamp(0.0, double.infinity)),
            discount: Value((curPo.discount ?? 0.0) + totalCommercialDiscount),
            grandTotal: Value(((curPo.grandTotal ?? 0.0) - (totalGrossDeduction + totalCommercialDiscount)).clamp(0.0, double.infinity)),
          ),
        );
      }

      final allPoi = await (select(purchaseOrderItems)
            ..where((p) => p.poId.equals(poId)))
          .get();
      final isAllReceived = allPoi.every((poi) {
        final qty = poi.qty ?? 0;
        final rec = poi.receivedQty ?? 0;
        final dmg = poi.damagedQty ?? 0;
        return (rec + dmg) >= qty;
      });

      if (isAllReceived) {
        int? termDaysToSet;
        String? dueToSet;
        final existingDue = (po.dueDate ?? '').trim();
        if (existingDue.isEmpty && po.paymentTermDays == null) {
          final supId = po.supplierId;
          if (supId != null) {
            final supRow = await (select(customers)..where((c) => c.id.equals(supId)))
                .getSingleOrNull();
            final termDays = supRow?.paymentTermDays;
            if (termDays != null && termDays >= 0) {
              termDaysToSet = termDays;
              dueToSet = dbComputeDueDate(receivedDate, termDays);
            }
          }
        }
        await (update(purchaseOrders)..where((p) => p.id.equals(poId))).write(
          PurchaseOrdersCompanion(
            isReceived: const Value(1),
            receivedDate: Value(receivedDate),
            billNumber: billNumber.trim().isNotEmpty
                ? Value(billNumber.trim())
                : const Value.absent(),
            paymentTermDays: termDaysToSet != null ? Value(termDaysToSet) : const Value.absent(),
            dueDate: dueToSet != null ? Value(dueToSet) : const Value.absent(),
          ),
        );
      } else if (billNumber.trim().isNotEmpty) {
        await (update(purchaseOrders)..where((p) => p.id.equals(poId))).write(
          PurchaseOrdersCompanion(billNumber: Value(billNumber.trim())),
        );
      }
    });
  }

  Future<void> returnVendorRental(
    int poId,
    String returnDate, {
    String billNumber = '',
    double penaltyFee = 0.0,
    double discount = 0.0,
    required double Function(Map<String, dynamic> lineMap) calcLineRentFn,
  }) {
    return attachedDatabase.transaction(() async {
      final po = await (select(purchaseOrders)..where((p) => p.id.equals(poId)))
          .getSingleOrNull();
      if (po == null) return;
      if ((po.isCancelled ?? 0) == 1) {
        throw Exception('Cannot return a cancelled vendor rental.');
      }
      if ((po.isReceived ?? 0) == 1) {
        return; // Idempotency guard: already returned/finalized
      }

      final bool isInclusive = (po.taxMode ?? 'exclusive').toLowerCase() == 'inclusive';
      final String orderDateStr = po.orderDate ?? returnDate;
      final poItems = await (select(purchaseOrderItems)
            ..where((p) => p.poId.equals(poId)))
          .get();
      final itemIds = poItems.map((p) => p.itemId).whereType<int>().toSet();
      final itemRows = itemIds.isEmpty
          ? const <Item>[]
          : await (select(items)..where((it) => it.id.isIn(itemIds))).get();
      final itemTypeById = {
        for (final it in itemRows) it.id: (it.itemType ?? 'goods').toLowerCase(),
      };

      double sumBase = 0.0;
      double sumTax = 0.0;
      double sumPreDiscGrand = 0.0;

      for (final poi in poItems) {
        final qty = poi.qty ?? 0;
        final rate = poi.unitCost ?? 0.0;
        final unit = (poi.billingUnit ?? 'day') == 'month' ? 'month' : 'day';
        final taxRate = poi.taxRate ?? 0.0;
        final itemType = itemTypeById[poi.itemId] ?? 'goods';
        final lineRaw = calcLineRentFn({
          'qty': qty,
          'rentalRate': rate,
          'billingUnit': unit,
          'itemType': itemType,
          'checkoutDate': orderDateStr,
          'returnDate': returnDate,
          'returned': 1,
        });

        double lineBase = lineRaw;
        double lineTax = 0.0;
        double lineGrand = lineRaw;
        if (taxRate > 0) {
          if (isInclusive) {
            lineBase = lineRaw / (1.0 + taxRate / 100.0);
            lineTax = lineRaw - lineBase;
          } else {
            lineTax = lineRaw * (taxRate / 100.0);
            lineGrand = lineRaw + lineTax;
          }
        }
        sumBase += lineBase;
        sumTax += lineTax;
        sumPreDiscGrand += lineGrand;

        await (update(purchaseOrderItems)..where((p) => p.id.equals(poi.id))).write(
          PurchaseOrderItemsCompanion(
            lineTotal: Value(lineRaw),
            taxAmount: Value(lineTax),
            receivedQty: Value(qty),
            receivedDate: Value(returnDate),
          ),
        );
      }

      final existingPenalty = po.penaltyFee ?? 0.0;
      final existingDiscount = po.discount ?? 0.0;
      final totalPenalty = existingPenalty + penaltyFee;
      final totalDiscount = existingDiscount + discount;

      // Mirror A/R calculateFinancialBreakdown: tax late/damage penaltyFee using the PO's
      // dominant active line tax rate & taxMode when the PO is taxable.
      final poTaxType = (po.taxType ?? 'none').trim().toLowerCase();
      double penTaxRate = 0.0;
      if (poTaxType != 'none' && penaltyFee > 0.0) {
        for (final poi in poItems) {
          final tr = poi.taxRate ?? 0.0;
          if (tr > penTaxRate) penTaxRate = tr;
        }
      }
      double penaltyBase = penaltyFee;
      double penaltyTax = 0.0;
      double penaltyGrand = penaltyFee;
      if (penTaxRate > 0.0 && penaltyFee > 0.0) {
        if (isInclusive) {
          penaltyBase = penaltyFee / (1.0 + penTaxRate / 100.0);
          penaltyTax = penaltyFee - penaltyBase;
        } else {
          penaltyTax = penaltyFee * (penTaxRate / 100.0);
          penaltyGrand = penaltyFee + penaltyTax;
        }
      }
      final finalSub = sumBase + (penaltyFee > 0.0 ? penaltyBase : 0.0);
      final finalTax = sumTax + penaltyTax;
      final grandTotal = (sumPreDiscGrand + existingPenalty + penaltyGrand - totalDiscount).clamp(0.0, double.infinity);

      int? termDaysToSet;
      String? dueToSet;
      final existingDue = (po.dueDate ?? '').trim();
      if (existingDue.isEmpty && po.paymentTermDays == null) {
        final supId = po.supplierId;
        if (supId != null) {
          final supRow = await (select(customers)..where((c) => c.id.equals(supId)))
              .getSingleOrNull();
          final termDays = supRow?.paymentTermDays;
          if (termDays != null && termDays >= 0) {
            termDaysToSet = termDays;
            dueToSet = dbComputeDueDate(returnDate, termDays);
          }
        }
      }

      await (update(purchaseOrders)..where((p) => p.id.equals(poId))).write(
        PurchaseOrdersCompanion(
          isReceived: const Value(1),
          receivedDate: Value(returnDate),
          subtotal: Value(finalSub),
          taxAmount: Value(finalTax),
          penaltyFee: Value(totalPenalty),
          discount: Value(totalDiscount),
          grandTotal: Value(grandTotal),
          billNumber: billNumber.trim().isNotEmpty
              ? Value(billNumber.trim())
              : const Value.absent(),
          paymentTermDays: termDaysToSet != null ? Value(termDaysToSet) : const Value.absent(),
          dueDate: dueToSet != null ? Value(dueToSet) : const Value.absent(),
        ),
      );
    });
  }

  Future<void> updatePurchaseOrder({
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
  }) {
    return attachedDatabase.transaction(() async {
      final freshPo = await (select(purchaseOrders)..where((p) => p.id.equals(poId)))
          .getSingleOrNull();
      if (freshPo != null && (freshPo.isCancelled ?? 0) == 1) {
        throw Exception('Cannot edit a cancelled/voided ${isVendorRental ? 'hire-in' : 'PO'}.');
      }
      if (freshPo != null && (freshPo.isReceived ?? 1) == 1 && !allowFinalInvoiceEditing) {
        throw Exception(
          'Cannot edit: Vendor Bill has already been finalized. Change the lock setting in Settings.',
        );
      }

      await attachedDatabase.ensureVendorPaymentLogsTableExists();
      final allLogs = await (select(vendorPaymentLogs)
            ..where((v) => v.poId.equals(poId))
            ..orderBy([(v) => OrderingTerm.asc(v.id)]))
          .get();
      final issuedDnNos = (await (attachedDatabase.select(attachedDatabase.creditDebitNotes)
            ..where((n) => n.side.equals('AP') & n.sourceDocId.equals(poId)))
          .get())
          .map((n) => (n.noteNumber ?? '').trim())
          .where((s) => s.isNotEmpty)
          .toSet();
      final logs = allLogs.where((l) {
        if (dbIsNonCashNoteMethod(l.method)) return false;
        final ref = (l.referenceNo ?? '').trim();
        if (l.amount < -0.009 && ref.isNotEmpty && issuedDnNos.contains(ref)) return false;
        return true;
      }).toList();
      final laterSum = logs.length > 1
          ? logs.skip(1).fold<double>(0.0, (s, l) => s + l.amount)
          : 0.0;
      final firstTarget = newAmountPaid - laterSum;
      if (logs.length > 1 && laterSum > 0.0001 && firstTarget < -0.0001) {
        throw Exception(
          'Advance/Paid cannot be less than subsequent recorded payments (${formatMoneyFn(laterSum)}). Delete later payment logs first.',
        );
      }

      final recDateStr = (freshPo?.receivedDate ?? fallbackReceivedDate).trim();
      final baseIso = recDateStr.isNotEmpty ? recDateStr : orderDateIso;

      await (update(purchaseOrders)..where((p) => p.id.equals(poId))).write(
        PurchaseOrdersCompanion(
          billNumber: Value(billNumber.trim()),
          vendorOrderRef: vendorOrderRef != null ? Value(vendorOrderRef.trim()) : const Value.absent(),
          orderDate: Value(orderDateIso),
          expectedDeliveryDate: Value(expectedDeliveryIso),
          notes: Value(notes.trim()),
          amountPaid: Value(newAmountPaid),
          paymentTermDays: isReceivedBill
              ? Value((newTermDays != null && newTermDays >= 0) ? newTermDays : null)
              : const Value.absent(),
          dueDate: isReceivedBill
              ? Value(dbComputeDueDate(baseIso, newTermDays))
              : const Value.absent(),
        ),
      );

      if (logs.isNotEmpty) {
        final firstLog = logs.first;
        final firstDisc = firstLog.discount ?? 0.0;
        if (firstTarget.abs() < 0.0001 && firstDisc <= 0.0001) {
          await (delete(vendorPaymentLogs)..where((v) => v.id.equals(firstLog.id))).go();
        } else {
          await (update(vendorPaymentLogs)..where((v) => v.id.equals(firstLog.id))).write(
            VendorPaymentLogsCompanion(
              amount: Value(firstTarget),
              method: Value(paymentMethod),
              paidAt: Value(orderDateIso),
              kind: Value(firstTarget < -0.0001 ? 'refund' : 'payment'),
            ),
          );
        }
      } else if (newAmountPaid.abs() > 0.0001) {
        final voucherId = await attachedDatabase.ordersDao.generatePaymentVoucherId(
          isVendor: true,
          paidAt: orderDateIso,
          isRefund: newAmountPaid < -0.0001,
        );
        await into(vendorPaymentLogs).insert(
          VendorPaymentLogsCompanion.insert(
            poId: poId,
            amount: newAmountPaid,
            method: paymentMethod,
            paidAt: orderDateIso,
            batchId: Value(voucherId),
            kind: Value(newAmountPaid < -0.0001 ? 'refund' : 'payment'),
          ),
        );
      }
    });
  }

  Future<void> cancelPurchaseOrder(int poId) {
    return attachedDatabase.transaction(() async {
      final po = await (select(purchaseOrders)..where((p) => p.id.equals(poId)))
          .getSingleOrNull();
      if (po != null && (po.isCancelled ?? 0) == 0) {
        final isVendorRental = (po.orderType ?? 'purchase').toLowerCase() == 'rental';
        final isReceived = (po.isReceived ?? 1) == 1;
        if (!isVendorRental) {
          final poiList = await (select(purchaseOrderItems)
                ..where((p) => p.poId.equals(poId)))
              .get();
          for (final item in poiList) {
            final itemId = item.itemId;
            if (itemId == null) continue;
            final qty = item.qty ?? 0;
            final rec = item.receivedQty ?? 0;
            final dmg = item.damagedQty ?? 0;
            final effectiveReceived = (isReceived && rec == 0 && dmg == 0) ? qty : rec;
            if (effectiveReceived > 0) {
              final itemRow = await (select(items)..where((i) => i.id.equals(itemId)))
                  .getSingleOrNull();
              if (itemRow != null && (itemRow.itemType ?? 'goods').toLowerCase() != 'service') {
                final total = itemRow.total;
                final rented = itemRow.rented ?? 0;
                final lostQty = itemRow.lostQty ?? 0;
                final repairQty = itemRow.underRepairQty ?? 0;
                if (total - effectiveReceived < rented + lostQty + repairQty) {
                  throw Exception(
                    'Cannot cancel PO: reversing $effectiveReceived unit(s) of "${itemRow.name}" would drop serviceable stock below $rented currently rented unit(s).',
                  );
                }
                await (update(items)..where((i) => i.id.equals(itemId))).write(
                  ItemsCompanion(
                    total: Value((total - effectiveReceived).clamp(0, total)),
                  ),
                );
              }
            }
          }
        }
        final activeIssuedNotes = await (attachedDatabase.select(attachedDatabase.creditDebitNotes)
              ..where((n) =>
                  n.side.equals('AP') &
                  n.sourceDocId.equals(poId) &
                  n.status.equals('issued')))
            .get();
        if (activeIssuedNotes.isNotEmpty) {
          throw Exception(
            'Cannot cancel PO: void issued Debit Note(s) (${activeIssuedNotes.map((n) => n.noteNumber).join(', ')}) first to avoid double-reversing tax and profit.',
          );
        }
        await (attachedDatabase.delete(attachedDatabase.noteAllocations)..where((a) => a.targetDocType.equals('purchase_order') & a.targetDocId.equals(poId))).go();
        await attachedDatabase.ensureVendorPaymentLogsTableExists();
        final dnRows = (await (attachedDatabase.select(vendorPaymentLogs)
              ..where((v) => v.poId.equals(poId)))
            .get())
            .where((v) => dbIsDebitNoteMethod(v.method))
            .map((v) => v.id)
            .toList();
        if (dnRows.isNotEmpty) {
          await (attachedDatabase.delete(vendorPaymentLogs)
                ..where((v) => v.id.isIn(dnRows)))
              .go();
        }
        await (update(purchaseOrders)..where((p) => p.id.equals(poId))).write(
          const PurchaseOrdersCompanion(isCancelled: Value(1)),
        );
      }
    });
  }
}
