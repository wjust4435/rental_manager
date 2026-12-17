//---------------------------------------------------------------------
// Rental Manager — A/R & A/P Payments, Expenses, Bad Debt & Attachments DAO
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../db_utils.dart';
import '../tables.dart';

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
    Attachments,
    Sequences,
    BusinessInfos,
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
            e.vendor.like(pattern) |
            e.notes.like(pattern),
      );
    }
    q.orderBy([(e) => OrderingTerm.desc(e.date), (e) => OrderingTerm.desc(e.id)]);
    final rows = await q.get();
    return rows.map((e) => e.toJson()).toList();
  }

  Future<int> insertExpenseRevenue(
    String date,
    String type,
    String category,
    double amount,
    String method,
    String vendor,
    String notes,
  ) {
    return into(expenses).insert(
      ExpensesCompanion.insert(
        date: date,
        category: category,
        amount: amount,
        paymentMethod: Value(method),
        vendor: Value(vendor),
        notes: Value(notes),
        receiptPath: const Value(''),
        type: Value(type),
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
    String notes,
  ) {
    return (update(expenses)..where((e) => e.id.equals(id))).write(
      ExpensesCompanion(
        date: Value(date),
        type: Value(type),
        category: Value(category),
        amount: Value(amount),
        paymentMethod: Value(method),
        vendor: Value(vendor),
        notes: Value(notes),
      ),
    );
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
      where.add('(p.amount > 0 OR (p.amount = 0 AND (COALESCE(p.discount, 0) > 0 OR COALESCE(p.roundOff, 0) != 0)))');
    }
    if (type == 'Refund') {
      where.add('p.amount < 0');
    }

    final s = search.trim();
    if (s.isNotEmpty) {
      where.add(
        "(COALESCE(o.customerName, r.contractor, '') LIKE ? "
        "OR COALESCE(o.proformaNumber, '') LIKE ? "
        "OR COALESCE(o.invoiceNumber, '') LIKE ? "
        "OR COALESCE(o.customerRefNo, '') LIKE ? "
        "OR COALESCE(p.method, '') LIKE ? "
        "OR COALESCE(p.batchId, '') LIKE ? "
        "OR COALESCE(p.referenceNo, '') LIKE ? "
        "OR CAST(COALESCE(p.orderId, p.fallbackRentalId) AS TEXT) LIKE ?)",
      );
      vars.addAll(List.filled(8, Variable.withString('%$s%')));
    }

    final whereSql = where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}';
    final rows = await customSelect(
      "SELECT p.id, p.orderId, p.fallbackRentalId, p.amount, COALESCE(p.discount, 0) AS discount, COALESCE(p.roundOff, 0) AS roundOff, p.method, p.paidAt, "
      "COALESCE(p.batchId, '') AS batchId, COALESCE(p.referenceNo, '') AS referenceNo, "
      "COALESCE(o.customerName, r.contractor, '') AS customerName, "
      "COALESCE(o.proformaNumber, '') AS proformaNumber, COALESCE(o.invoiceNumber, '') AS invoiceNumber, COALESCE(o.customerRefNo, '') AS customerRefNo, "
      "COALESCE(o.createdDate, r.checkoutDate, '') AS baseDate, "
      "COALESCE(r.isCancelled, (SELECT MAX(isCancelled) FROM rentals WHERE orderId = p.orderId), 0) AS isCancelled, "
      "(SELECT MIN(id) FROM payment_logs p2 WHERE COALESCE(p2.orderId, -1) = COALESCE(p.orderId, -1) AND COALESCE(p2.fallbackRentalId, -1) = COALESCE(p.fallbackRentalId, -1)) AS firstLogId "
      "FROM payment_logs p "
      "LEFT JOIN orders o ON p.orderId = o.id "
      "LEFT JOIN rentals r ON p.fallbackRentalId = r.id "
      "$whereSql "
      "ORDER BY p.paidAt DESC, p.id DESC",
      variables: vars,
      readsFrom: {paymentLogs, orders, rentals},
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
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      int? insertedLogId;
      final head = await (select(rentals)..where((r) => r.id.equals(firstId)))
          .getSingleOrNull();
      final orderId = head?.orderId;

      if (amount.abs() > 0.0001 || discountAmount > 0.0001 || roundOff.abs() > 0.0001) {
        insertedLogId = await into(paymentLogs).insert(
          PaymentLogsCompanion.insert(
            orderId: Value(orderId),
            fallbackRentalId: Value(orderId == null ? firstId : null),
            amount: amount,
            method: Value(paymentMethod),
            paidAt: Value(paidAt ?? dbIsoNow()),
            batchId: Value(batchId),
            referenceNo: Value(referenceNo),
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
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      final biz = await (select(businessInfos)..where((b) => b.id.equals(1)))
          .getSingleOrNull();
      final fyStartMonth = biz?.fyStartMonth ?? 4;
      final dt = dbSafeParseDate(paidAt) ?? DateTime.now();
      final fyPrefix = dbGetFiscalYear(dt, fyStartMonth);
      final batchId = await attachedDatabase.ordersDao.generateNextSequence('PAY', fyPrefix);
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
      for (final row in logsToDelete) {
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
            ? await (select(paymentLogs)
                  ..where((p) => p.orderId.equals(entry.orderId!))
                  ..orderBy([(p) => OrderingTerm.desc(p.id)])
                  ..limit(1))
                .getSingleOrNull()
            : await (select(paymentLogs)
                  ..where((p) => p.fallbackRentalId.equals(headId!))
                  ..orderBy([(p) => OrderingTerm.desc(p.id)])
                  ..limit(1))
                .getSingleOrNull();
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
      }
      return (deletedCount: ids.length, attachmentPaths: relPathsToDelete);
    });
  }

  Future<void> writeOffBadDebt(int firstId, double amount, List<int> allIds) {
    return attachedDatabase.transaction(() async {
      final head = await (select(rentals)..where((r) => r.id.equals(firstId)))
          .getSingleOrNull();
      if (head != null) {
        await (update(rentals)..where((r) => r.id.equals(firstId))).write(
          RentalsCompanion(badDebt: Value((head.badDebt ?? 0.0) + amount)),
        );
      }
      if (allIds.isNotEmpty) {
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
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      final head = await (select(rentals)..where((r) => r.id.equals(firstId)))
          .getSingleOrNull();
      final orderId = head?.orderId;

      final logId = await into(paymentLogs).insert(
        PaymentLogsCompanion.insert(
          orderId: Value(orderId),
          fallbackRentalId: Value(orderId == null ? firstId : null),
          amount: amount,
          method: Value(method),
          paidAt: Value(paidAt ?? dbIsoNow()),
          referenceNo: Value(referenceNo),
          isRecovery: const Value(1),
        ),
      );

      if (head != null) {
        await (update(rentals)..where((r) => r.id.equals(firstId))).write(
          RentalsCompanion(
            badDebt: Value(((head.badDebt ?? 0.0) - amount).clamp(0.0, double.infinity)),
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
      SELECT v.*, po.poNumber, COALESCE(po.billNumber, '') as billNumber, po.isCancelled,
             COALESCE(po.isReceived, 1) as isReceived, COALESCE(po.orderType, 'purchase') as orderType,
             c.name as supplierName,
             (SELECT MIN(id) FROM vendor_payment_logs v2 WHERE v2.poId = v.poId) AS firstLogId
      FROM vendor_payment_logs v
      JOIN purchase_orders po ON v.poId = po.id
      LEFT JOIN customers c ON po.supplierId = c.id
      $where
      ORDER BY v.paidAt DESC, v.id DESC
      ''',
      variables: vars,
      readsFrom: {vendorPaymentLogs, purchaseOrders, customers},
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
  }) {
    return attachedDatabase.transaction(() async {
      int? insertedLogId;
      final po = await (select(purchaseOrders)..where((p) => p.id.equals(poId)))
          .getSingleOrNull();
      if (amount.abs() > 0.0001 || discountAmount > 0.0001 || roundOff.abs() > 0.0001) {
        await attachedDatabase.ensureVendorPaymentLogsTableExists();
        insertedLogId = await into(vendorPaymentLogs).insert(
          VendorPaymentLogsCompanion.insert(
            poId: poId,
            amount: amount,
            method: method,
            paidAt: date,
            batchId: Value(batchId),
            referenceNo: Value(referenceNo),
            discount: Value(discountAmount > 0.0001 ? discountAmount : 0.0),
            roundOff: Value(roundOff.abs() > 0.0001 ? roundOff : 0.0),
          ),
        );
      }

      if (po != null) {
        await (update(purchaseOrders)..where((p) => p.id.equals(poId))).write(
          PurchaseOrdersCompanion(
            amountPaid: amount.abs() > 0.0001
                ? Value((po.amountPaid ?? 0.0) + amount)
                : const Value.absent(),
            discount: discountAmount > 0.0001
                ? Value((po.discount ?? 0.0) + discountAmount)
                : const Value.absent(),
            grandTotal: discountAmount > 0.0001
                ? Value(((po.grandTotal ?? 0.0) - discountAmount).clamp(0.0, double.infinity))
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
  }) {
    return attachedDatabase.transaction(() async {
      await attachedDatabase.ensureVendorPaymentLogsTableExists();
      final biz = await (select(businessInfos)..where((b) => b.id.equals(1)))
          .getSingleOrNull();
      final fyStartMonth = biz?.fyStartMonth ?? 4;
      final dt = dbSafeParseDate(paidAt) ?? DateTime.now();
      final fyPrefix = dbGetFiscalYear(dt, fyStartMonth);
      final batchId = await attachedDatabase.ordersDao.generateNextSequence('VPAY', fyPrefix);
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
            discount: Value(disc > 0.0001 ? disc : 0.0),
            roundOff: Value(ro.abs() > 0.0001 ? ro : 0.0),
          ),
        );
        logIds.add(id);

        final po = await (select(purchaseOrders)..where((p) => p.id.equals(poId)))
            .getSingleOrNull();
        if (po != null) {
          await (update(purchaseOrders)..where((p) => p.id.equals(poId))).write(
            PurchaseOrdersCompanion(
              amountPaid: amount.abs() > 0.0001
                  ? Value((po.amountPaid ?? 0.0) + amount)
                  : const Value.absent(),
              discount: disc > 0.0001
                  ? Value((po.discount ?? 0.0) + disc)
                  : const Value.absent(),
              grandTotal: disc > 0.0001
                  ? Value(((po.grandTotal ?? 0.0) - disc).clamp(0.0, double.infinity))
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
              discount: Value(((po.discount ?? 0.0) - e.value.disc).clamp(0.0, double.infinity)),
              grandTotal: Value((po.grandTotal ?? 0.0) + e.value.disc),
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
      default:
        return false;
    }
  }
}
