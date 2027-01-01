//---------------------------------------------------------------------
// Rental Manager — Customer Orders, Rentals & Returns Typed Drift DAO
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../db_utils.dart';
import '../tables.dart';

part 'orders_dao.g.dart';

@DriftAccessor(
  tables: [Orders, Rentals, Items, Customers, PaymentLogs, BusinessInfos, Sequences],
)
class OrdersDao extends DatabaseAccessor<AppDatabase> with _$OrdersDaoMixin {
  OrdersDao(super.attachedDatabase);

  Future<String> generateNextSequence(String docType, String fyPrefix) async {
    final seqKey = '$docType-$fyPrefix';
    final existing = await (select(sequences)..where((s) => s.seqKey.equals(seqKey)))
        .getSingleOrNull();
    int nextVal = 1;

    if (existing == null) {
      await into(sequences).insert(
        SequencesCompanion.insert(seqKey: seqKey, seqValue: const Value(1)),
      );
    } else {
      nextVal = (existing.seqValue ?? 0) + 1;
      await (update(sequences)..where((s) => s.seqKey.equals(seqKey))).write(
        SequencesCompanion(seqValue: Value(nextVal)),
      );
    }
    return '$docType-$fyPrefix-$nextVal';
  }

  /// Generates the next sequential voucher ID for [docType] using [dateIso]'s fiscal year.
  Future<String> generateVoucherId(String docType, String dateIso) async {
    final biz = await (select(businessInfos)..where((b) => b.id.equals(1)))
        .getSingleOrNull();
    final fyStartMonth = biz?.fyStartMonth ?? 4;
    final dt = dbSafeParseDate(dateIso) ?? DateTime.now();
    final fyPrefix = dbGetFiscalYear(dt, fyStartMonth);
    return generateNextSequence(docType, fyPrefix);
  }

  /// Generates the next sequential payment/refund voucher ID:
  /// - A/R (Customer): `CPAY` (payment received) / `CREF` (refund given)
  /// - A/P (Supplier): `SPAY` (payment given) / `SREF` (refund received)
  /// Reuses [customBatchId] if given.
  Future<String> generatePaymentVoucherId({
    required bool isVendor,
    required String paidAt,
    bool isRefund = false,
    String customBatchId = '',
  }) async {
    final trimmed = customBatchId.trim();
    if (trimmed.isNotEmpty) return trimmed;
    final prefix = isVendor
        ? (isRefund ? 'SREF' : 'SPAY')
        : (isRefund ? 'CREF' : 'CPAY');
    return generateVoucherId(prefix, paidAt);
  }

  Future<String> peekNextSequence(String docType, DateTime date) async {
    final biz = await (select(businessInfos)..where((b) => b.id.equals(1)))
        .getSingleOrNull();
    final fyStartMonth = biz?.fyStartMonth ?? 4;
    final fyPrefix = dbGetFiscalYear(date, fyStartMonth);
    final seqKey = '$docType-$fyPrefix';

    final seq = await (select(sequences)..where((s) => s.seqKey.equals(seqKey)))
        .getSingleOrNull();
    final nextVal = seq == null ? 1 : (seq.seqValue ?? 0) + 1;
    return '$docType-$fyPrefix-$nextVal';
  }

  Future<Map<String, dynamic>?> getOrderById(int orderId) async {
    final row = await (select(orders)..where((o) => o.id.equals(orderId)))
        .getSingleOrNull();
    return row?.toJson();
  }

  Future<List<Map<String, dynamic>>> getOrders() async {
    final rows = await (select(orders)
          ..orderBy([(o) => OrderingTerm.desc(o.createdDate)]))
        .get();
    return rows.map((o) => o.toJson()).toList();
  }

  Future<List<Map<String, dynamic>>> getAllRentals({
    String? search,
    int? limit,
    int? offset,
  }) async {
    final vars = <Variable<Object>>[];
    String where = '';

    if (search != null && search.isNotEmpty) {
      where =
          "WHERE rentals.contractor LIKE ? OR items.name LIKE ? OR COALESCE(orders.proformaNumber, '') LIKE ? OR COALESCE(orders.invoiceNumber, '') LIKE ? OR COALESCE(orders.customerRefNo, '') LIKE ? "
          "OR EXISTS (SELECT 1 FROM note_allocations na JOIN credit_debit_notes n ON n.id = na.noteId WHERE n.status = 'issued' AND na.targetDocType = 'order' AND na.targetDocId = rentals.orderId AND COALESCE(n.noteNumber, '') LIKE ?)";
      final pattern = '%$search%';
      vars.addAll(List.filled(6, Variable.withString(pattern)));
    }

    String limitClause = '';
    if (limit != null) {
      limitClause = ' LIMIT $limit';
      if (offset != null) {
        limitClause += ' OFFSET $offset';
      }
    }

    final rows = await customSelect(
      "SELECT rentals.*, items.name as itemName, COALESCE(items.unit, '') as unit, COALESCE(items.itemType, 'goods') as itemType, "
      "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
      "COALESCE(orders.proformaNumber, '') as proformaNumber, COALESCE(orders.invoiceNumber, '') as invoiceNumber, COALESCE(orders.customerRefNo, '') as customerRefNo, "
      "orders.paymentTermDays as orderPaymentTermDays, COALESCE(orders.dueDate, '') as orderDueDate, "
      "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo, "
      "CASE WHEN (rentals.phone2 IS NULL OR rentals.phone2 = '') THEN COALESCE(customers.phone2, '') ELSE rentals.phone2 END as phone2 "
      "FROM rentals JOIN items ON rentals.itemId=items.id "
      "LEFT JOIN customers ON (rentals.customerId IS NOT NULL AND customers.id = rentals.customerId) OR (rentals.customerId IS NULL AND customers.name = rentals.contractor AND customers.partyType = 'Customer') "
      "LEFT JOIN orders ON orders.id=rentals.orderId "
      "$where ORDER BY rentals.checkoutDate ASC, rentals.id ASC$limitClause",
      variables: vars,
      readsFrom: {rentals, items, customers, orders},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getRentalsByOrder(int orderId) async {
    final rows = await customSelect(
      "SELECT rentals.*, items.name as itemName, COALESCE(items.unit, '') as unit, COALESCE(items.itemType, 'goods') as itemType, "
      "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
      "COALESCE(orders.proformaNumber, '') as proformaNumber, COALESCE(orders.invoiceNumber, '') as invoiceNumber, COALESCE(orders.customerRefNo, '') as customerRefNo, "
      "orders.paymentTermDays as orderPaymentTermDays, COALESCE(orders.dueDate, '') as orderDueDate, "
      "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
      "FROM rentals JOIN items ON rentals.itemId=items.id "
      "LEFT JOIN orders ON orders.id=rentals.orderId "
      "WHERE rentals.orderId=?",
      variables: [Variable.withInt(orderId)],
      readsFrom: {rentals, items, orders},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getFilteredLedgerRawLines() async {
    final rows = await customSelect(
      "SELECT rentals.*, items.name as itemName, COALESCE(items.unit, '') as unit, COALESCE(items.itemType, 'goods') as itemType, COALESCE(orders.customerName, '') as orderCustomerName, "
      "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
      "COALESCE(orders.proformaNumber, '') as proformaNumber, COALESCE(orders.invoiceNumber, '') as invoiceNumber, COALESCE(orders.customerRefNo, '') as customerRefNo, "
      "orders.paymentTermDays as orderPaymentTermDays, COALESCE(orders.dueDate, '') as orderDueDate, "
      "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo, "
      "CASE WHEN (rentals.phone IS NULL OR rentals.phone = '') THEN COALESCE(customers.phone, '') ELSE rentals.phone END as phone, "
      "CASE WHEN (rentals.phone2 IS NULL OR rentals.phone2 = '') THEN COALESCE(customers.phone2, '') ELSE rentals.phone2 END as phone2 "
      "FROM rentals JOIN items ON rentals.itemId=items.id "
      "LEFT JOIN customers ON (rentals.customerId IS NOT NULL AND customers.id = rentals.customerId) OR (rentals.customerId IS NULL AND customers.name = rentals.contractor AND customers.partyType = 'Customer') "
      "LEFT JOIN orders ON orders.id=rentals.orderId "
      "ORDER BY rentals.checkoutDate ASC, rentals.id ASC",
      readsFrom: {rentals, items, customers, orders},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getOverdueRentals(int overdueDays) async {
    final cutoff = dbIsoDate(DateTime.now().subtract(Duration(days: overdueDays)));
    final rows = await customSelect(
      '''
      SELECT rentals.orderId,
             MIN(rentals.id) as fallbackRentalId,
             MAX(COALESCE(o.proformaNumber, '')) as proformaNumber,
             MAX(COALESCE(NULLIF(o.orderType, ''), rentals.orderType, 'rental')) as orderType,
             rentals.contractor, rentals.checkoutDate,
             MAX(COALESCE(rentals.expectedReturnDate, '')) as expectedReturnDate,
             COUNT(rentals.id) as itemCount 
      FROM rentals 
      LEFT JOIN orders o ON rentals.orderId = o.id
      WHERE (returned=0 OR returned IS NULL) AND COALESCE(isCancelled, 0) = 0
        AND (
          (COALESCE(expectedReturnDate, '') != '' AND date(expectedReturnDate) < date('now', 'localtime'))
          OR (LOWER(COALESCE(NULLIF(o.orderType, ''), rentals.orderType, 'rental')) != 'sale' AND COALESCE(expectedReturnDate, '') = '' AND checkoutDate <= ?)
        )
      GROUP BY rentals.orderId, rentals.contractor, rentals.checkoutDate
      ORDER BY rentals.checkoutDate ASC
      ''',
      variables: [Variable.withString(cutoff)],
      readsFrom: {rentals, orders},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<int> getOverdueRentalCount(int days) async {
    final cutoff = dbIsoDate(DateTime.now().subtract(Duration(days: days)));
    final rows = await customSelect(
      "SELECT COUNT(*) as c FROM rentals r LEFT JOIN orders o ON r.orderId = o.id WHERE (r.returned=0 OR r.returned IS NULL) AND COALESCE(r.isCancelled, 0) = 0 AND ((COALESCE(r.expectedReturnDate, '') != '' AND date(r.expectedReturnDate) < date('now', 'localtime')) OR (LOWER(COALESCE(NULLIF(o.orderType, ''), r.orderType, 'rental')) != 'sale' AND COALESCE(r.expectedReturnDate, '') = '' AND r.checkoutDate <= ?))",
      variables: [Variable.withString(cutoff)],
      readsFrom: {rentals, orders},
    ).get();
    return rows.first.read<int>('c');
  }

  Future<Map<String, int>> getDashboardStats({
    int overdueDays = 30,
    required int overduePoCount,
    required int pendingPoCount,
  }) async {
    int countFromSql(List<QueryRow> r) => r.first.read<int>('c');
    final cutoff = dbIsoDate(DateTime.now().subtract(Duration(days: overdueDays)));

    final itemsCount = await items.count().getSingle();
    final activeRentalsCount = countFromSql(await customSelect(
      'SELECT COUNT(*) as c FROM rentals WHERE (returned=0 OR returned IS NULL) AND COALESCE(isCancelled, 0) = 0',
      readsFrom: {rentals},
    ).get());
    final activeOrdersCount = countFromSql(await customSelect(
      "SELECT COUNT(DISTINCT COALESCE('o:' || orderId, 'r:' || id)) as c FROM rentals WHERE (returned=0 OR returned IS NULL) AND COALESCE(isCancelled, 0) = 0",
      readsFrom: {rentals},
    ).get());
    final returnedCount = countFromSql(await customSelect(
      'SELECT COUNT(*) as c FROM rentals WHERE returned=1 AND COALESCE(isCancelled, 0) = 0',
      readsFrom: {rentals},
    ).get());
    final returnedOrdersCount = countFromSql(await customSelect(
      "SELECT COUNT(DISTINCT COALESCE('o:' || orderId, 'r:' || id)) as c FROM rentals WHERE returned=1 AND COALESCE(isCancelled, 0) = 0",
      readsFrom: {rentals},
    ).get());
    final customersCount = await (customers.count(
      where: (c) => c.partyType.equals('Customer'),
    )).getSingle();
    final overdueCount = countFromSql(await customSelect(
      "SELECT COUNT(*) as c FROM rentals r LEFT JOIN orders o ON o.id = r.orderId WHERE (r.returned=0 OR r.returned IS NULL) AND COALESCE(r.isCancelled, 0) = 0 AND ((COALESCE(r.expectedReturnDate, '') != '' AND date(r.expectedReturnDate) < date('now', 'localtime')) OR (LOWER(COALESCE(NULLIF(o.orderType, ''), r.orderType, 'rental')) != 'sale' AND COALESCE(r.expectedReturnDate, '') = '' AND r.checkoutDate <= ?))",
      variables: [Variable.withString(cutoff)],
      readsFrom: {rentals, orders},
    ).get());

    return {
      'items': itemsCount,
      'activeRentals': activeRentalsCount,
      'activeOrders': activeOrdersCount,
      'returned': returnedCount,
      'returnedOrders': returnedOrdersCount,
      'customers': customersCount,
      'overdue': overdueCount,
      'overduePOs': overduePoCount,
      'pendingPOs': pendingPoCount,
    };
  }

  Future<void> syncGroupSettlement({
    int? orderId,
    int? rentalId,
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) async {
    assert(orderId != null || rentalId != null);
    final rows = await customSelect(
      "SELECT rentals.*, items.name as itemName, COALESCE(items.unit, '') as unit, COALESCE(items.itemType, 'goods') as itemType, "
      "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
      "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
      "FROM rentals JOIN items ON rentals.itemId=items.id "
      "LEFT JOIN orders ON orders.id=rentals.orderId "
      "WHERE ${orderId != null ? 'rentals.orderId = ?' : 'rentals.id = ?'}",
      variables: [Variable.withInt(orderId ?? rentalId!)],
      readsFrom: {rentals, items, orders},
    ).get();
    if (rows.isEmpty) return;

    final lines = rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
    final int settledVal = isSettledFn(lines, orderId, rentalId) ? 1 : 0;

    if (orderId != null) {
      await (update(rentals)..where((r) => r.orderId.equals(orderId))).write(
        RentalsCompanion(isSettled: Value(settledVal)),
      );
    } else {
      await (update(rentals)..where((r) => r.id.equals(rentalId!))).write(
        RentalsCompanion(isSettled: Value(settledVal)),
      );
    }
  }

  Future<int> createOrder(
    int? customerId,
    String customerName,
    String createdDate, {
    String? taxModeOverride,
    String customerRefNo = '',
    String vendorOrderRef = '',
    String orderType = 'rental',
    bool isReverseCharge = false,
  }) {
    final normalizedType = orderType.toLowerCase() == 'sale' ? 'sale' : 'rental';
    return attachedDatabase.transaction(() async {
      final biz = await (select(businessInfos)..where((b) => b.id.equals(1)))
          .getSingleOrNull();
      final fyStartMonth = biz?.fyStartMonth ?? 4;
      final dt = dbSafeParseDate(createdDate) ?? DateTime.now();
      final fyPrefix = dbGetFiscalYear(dt, fyStartMonth);
      final proformaNum = await generateNextSequence('ORD', fyPrefix);

      return into(orders).insert(
        OrdersCompanion.insert(
          customerId: Value(customerId),
          customerName: Value(customerName),
          createdDate: Value(createdDate),
          proformaNumber: Value(proformaNum),
          customerRefNo: Value(customerRefNo.trim()),
          vendorOrderRef: Value(vendorOrderRef.trim()),
          taxType: Value(biz?.taxType ?? 'none'),
          taxRate: Value(biz?.taxRate ?? 0.0),
          taxMode: Value(taxModeOverride ?? (biz?.taxMode ?? 'exclusive')),
          taxRegNo: Value(biz?.taxRegNo ?? ''),
          orderType: Value(normalizedType),
          isReverseCharge: Value(isReverseCharge ? 1 : 0),
        ),
      );
    });
  }

  Future<void> createOrderRentals(
    int orderId,
    List<Map<String, dynamic>> itemsData, {
    String? orderType,
  }) {
    return attachedDatabase.transaction(() async {
      String resolvedType = (orderType ?? '').toLowerCase();
      if (resolvedType.isEmpty) {
        final ordRow = await (select(orders)..where((o) => o.id.equals(orderId)))
            .getSingleOrNull();
        resolvedType = (ordRow?.orderType ?? 'rental').toLowerCase();
      }
      final bool isSale = resolvedType == 'sale';

      double initialAdvance = 0.0;
      String initialMethod = '';
      String initialPaidAt = dbIsoNow();
      int? initialCashAccountId;

      for (final it in itemsData) {
        final itemId = it['itemId'] as int;
        final qty = it['qty'] as int;
        if (qty <= 0) {
          throw Exception('Line quantity must be greater than zero.');
        }
        final rate = (it['rate'] as num?)?.toDouble() ?? 0.0;
        final advance = (it['advanceDeposit'] as num?)?.toDouble() ?? 0.0;
        final lineDate = (it['checkoutDate'] as String? ?? '').trim().isNotEmpty
            ? (it['checkoutDate'] as String)
            : dbIsoNow();

        if (advance.abs() > 0.0001) {
          if (initialMethod.isEmpty) {
            initialMethod = (it['paymentMethod'] as String? ?? '').trim();
            initialPaidAt = lineDate;
            initialCashAccountId = it['cashAccountId'] as int?;
          }
          initialAdvance += advance;
        }

        final itemRow = await (select(items)..where((i) => i.id.equals(itemId)))
            .getSingleOrNull();
        if (itemRow == null) throw Exception('Item not found');

        final isService = (itemRow.itemType ?? 'goods').toLowerCase() == 'service';
        final total = itemRow.total;
        final rented = itemRow.rented ?? 0;
        final lost = itemRow.lostQty ?? 0;
        final repair = itemRow.underRepairQty ?? 0;
        if (!isService) {
          final avail = (total - rented - lost - repair).clamp(0, total);
          if (qty > avail) {
            throw Exception('Not enough available stock for item $itemId (Available: $avail)');
          }
        }

        await into(rentals).insert(
          RentalsCompanion.insert(
            itemId: Value(itemId),
            customerId: Value(it['customerId'] as int?),
            contractor: Value((it['contractor'] as String?) ?? ''),
            phone: Value((it['phone'] as String?) ?? ''),
            phone2: Value((it['phone2'] as String?) ?? ''),
            address: Value((it['address'] as String?) ?? ''),
            advanceDeposit: Value((it['advanceDeposit'] as num?)?.toDouble() ?? 0.0),
            discount: Value((it['discount'] as num?)?.toDouble() ?? 0.0),
            rentalRate: Value(rate),
            qty: Value(qty),
            checkoutDate: Value(lineDate),
            orderId: Value(orderId),
            returned: const Value(0),
            returnDate: const Value(null),
            notes: Value((it['notes'] as String?) ?? ''),
            isSettled: const Value(0),
            paymentMethod: Value((it['paymentMethod'] as String?) ?? ''),
            taxRate: Value((it['taxRate'] as num?)?.toDouble()),
            taxType: Value((it['taxType'] as String?) ?? ''),
            taxMode: Value((it['taxMode'] as String?) ?? ''),
            taxCode: Value((it['taxCode'] as String?) ?? ''),
            billingUnit: Value(
              isSale
                  ? 'day'
                  : (((it['billingUnit'] as String? ?? 'day') == 'month') ? 'month' : 'day'),
            ),
            expectedReturnDate: Value(((it['expectedReturnDate'] as String?) ?? '').trim()),
            orderType: Value(isSale ? 'sale' : 'rental'),
            costBasis: Value(isSale ? (itemRow.purchasePrice ?? 0.0) : 0.0),
          ),
        );

        if (!isService) {
          await (update(items)..where((i) => i.id.equals(itemId))).write(
            ItemsCompanion(rented: Value(rented + qty)),
          );
        }
      }

      if (initialAdvance.abs() > 0.0001) {
        final voucherId = await generatePaymentVoucherId(
          isVendor: false,
          paidAt: initialPaidAt,
          isRefund: initialAdvance < -0.0001,
        );
        await into(paymentLogs).insert(
          PaymentLogsCompanion.insert(
            orderId: Value(orderId),
            fallbackRentalId: const Value(null),
            amount: initialAdvance,
            method: Value(initialMethod),
            paidAt: Value(initialPaidAt),
            batchId: Value(voucherId),
            cashAccountId: Value(initialCashAccountId),
            kind: Value(initialAdvance < -0.0001 ? 'refund' : (isSale ? 'payment' : 'deposit')),
          ),
        );
      }
    });
  }

  Future<void> updateRentalGroup({
    required int? orderId,
    required int? fallbackId,
    required List<Map<String, dynamic>> groupItems,
    required bool isCancelled,
    required String groupCheckoutDate,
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
    required bool allowFinalInvoiceEditing,
    required String Function(double amount) formatMoneyFn,
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      if (isCancelled) {
        throw Exception('Cannot edit a cancelled/voided order.');
      }
      if (orderId != null) {
        final orderData = await (select(orders)..where((o) => o.id.equals(orderId)))
            .getSingleOrNull();
        final hasInvoice = orderData != null && (orderData.invoiceNumber ?? '').isNotEmpty;
        final isVoided = orderData != null && (orderData.voidedAt ?? '').isNotEmpty;

        if (isVoided) {
          throw Exception('Cannot edit a cancelled/voided order.');
        }
        if (hasInvoice && !allowFinalInvoiceEditing) {
          throw Exception(
            'Cannot edit: A final invoice has already been issued. Change the lock setting in Settings.',
          );
        }

        DateTime? latestRet;
        if (updatePaymentTerms) {
          for (final r in groupItems) {
            final d = dbSafeParseDate(r['returnDate']);
            if (d != null && (latestRet == null || d.isAfter(latestRet))) latestRet = d;
          }
        }
        final baseIso = latestRet != null ? dbIsoDate(latestRet) : checkoutDate;

        await (update(orders)..where((o) => o.id.equals(orderId))).write(
          OrdersCompanion(
            customerName: Value(contractor),
            createdDate: Value(checkoutDate),
            customerRefNo: customerRefNo != null
                ? Value(customerRefNo.trim())
                : const Value.absent(),
            paymentTermDays: updatePaymentTerms
                ? Value((paymentTermDays != null && paymentTermDays >= 0) ? paymentTermDays : null)
                : const Value.absent(),
            dueDate: updatePaymentTerms
                ? Value(dbComputeDueDate(baseIso, paymentTermDays))
                : const Value.absent(),
          ),
        );
      }

      bool isFirst = true;
      for (final r in groupItems) {
        final rId = r['id'] as int;
        await (update(rentals)..where((t) => t.id.equals(rId))).write(
          RentalsCompanion(
            contractor: Value(contractor),
            phone: Value(phone),
            phone2: Value(phone2),
            address: Value(address),
            advanceDeposit: Value(isFirst ? advanceDeposit : 0.0),
            checkoutDate: Value(checkoutDate),
            expectedReturnDate: Value(expectedReturnDate),
            notes: Value(notes),
            paymentMethod: Value(isFirst ? paymentMethod : ''),
          ),
        );
        isFirst = false;
      }

      final effectiveFallbackId = fallbackId ?? (groupItems.first['id'] as int);
      final allLogs = orderId != null
          ? await (select(paymentLogs)
                ..where((p) => p.orderId.equals(orderId))
                ..orderBy([(p) => OrderingTerm.asc(p.id)]))
              .get()
          : await (select(paymentLogs)
                ..where((p) => p.fallbackRentalId.equals(effectiveFallbackId))
                ..orderBy([(p) => OrderingTerm.asc(p.id)]))
              .get();

      // Exclude non-cash CN/DN offset rows and CN cash-refund rows so editing an order
      // never inflates cash payments or overwrites/deletes CN/DN audit logs.
      final issuedCnNos = orderId != null
          ? (await (attachedDatabase.select(attachedDatabase.creditDebitNotes)
                  ..where((n) => n.side.equals('AR') & n.sourceDocId.equals(orderId)))
                .get())
              .map((n) => (n.noteNumber ?? '').trim())
              .where((s) => s.isNotEmpty)
              .toSet()
          : const <String>{};
      final logs = allLogs.where((l) {
        if (dbIsNonCashNoteMethod(l.method)) return false;
        final ref = (l.referenceNo ?? '').trim();
        if (l.amount < -0.009 && ref.isNotEmpty && issuedCnNos.contains(ref)) return false;
        return true;
      }).toList();

      final laterSum = logs.length > 1
          ? logs.skip(1).fold<double>(0.0, (s, l) => s + l.amount)
          : 0.0;
      final firstTarget = advanceDeposit - laterSum;

      if (logs.length > 1 && laterSum > 0.0001 && firstTarget < -0.0001) {
        throw Exception(
          'Advance/Paid cannot be less than subsequent recorded payments (${formatMoneyFn(laterSum)}). Delete later payment logs first.',
        );
      }

      if (logs.isNotEmpty) {
        final firstLog = logs.first;
        final firstDisc = firstLog.discount ?? 0.0;
        if (firstTarget.abs() < 0.0001 && firstDisc <= 0.0001) {
          await (delete(paymentLogs)..where((p) => p.id.equals(firstLog.id))).go();
        } else {
          final oldPaidDate = (firstLog.paidAt ?? '').split('T').first;
          final oldCheckoutDate = groupCheckoutDate.split('T').first;
          await (update(paymentLogs)..where((p) => p.id.equals(firstLog.id))).write(
            PaymentLogsCompanion(
              amount: Value(firstTarget),
              method: Value(paymentMethod),
              paidAt: oldPaidDate == oldCheckoutDate
                  ? Value(checkoutDate)
                  : const Value.absent(),
            ),
          );
        }
      } else if (advanceDeposit.abs() > 0.0001) {
        final voucherId = await generatePaymentVoucherId(
          isVendor: false,
          paidAt: checkoutDate,
          isRefund: advanceDeposit < -0.0001,
        );
        await into(paymentLogs).insert(
          PaymentLogsCompanion.insert(
            orderId: Value(orderId),
            fallbackRentalId: Value(orderId == null ? effectiveFallbackId : null),
            amount: advanceDeposit,
            method: Value(paymentMethod),
            paidAt: Value(checkoutDate),
            batchId: Value(voucherId),
          ),
        );
      }

      await syncGroupSettlement(
        orderId: orderId,
        rentalId: effectiveFallbackId,
        isSettledFn: isSettledFn,
      );
    });
  }

  Future<void> _finalizeOrderInvoice(int orderId, String returnDate) async {
    final orderRow = await (select(orders)..where((o) => o.id.equals(orderId)))
        .getSingleOrNull();
    if (orderRow == null) return;
    final orderLines = await (select(rentals)..where((r) => r.orderId.equals(orderId))).get();
    if (orderLines.isNotEmpty && orderLines.every((r) => (r.isCancelled ?? 0) == 1)) {
      return; // Never burn a sequential INV number on an all-cancelled order.
    }

    String? newInv;
    if ((orderRow.invoiceNumber ?? '').isEmpty) {
      final biz = await (select(businessInfos)..where((b) => b.id.equals(1)))
          .getSingleOrNull();
      final fyStartMonth = biz?.fyStartMonth ?? 4;
      final dt = dbSafeParseDate(returnDate) ?? DateTime.now();
      final fyPrefix = dbGetFiscalYear(dt, fyStartMonth);
      newInv = await generateNextSequence('INV', fyPrefix);
    }

    int? newTerms;
    String? newDue;
    final existingDue = (orderRow.dueDate ?? '').trim();
    if (existingDue.isEmpty && orderRow.paymentTermDays == null) {
      final custId = orderRow.customerId;
      if (custId != null) {
        final custRow = await (select(customers)..where((c) => c.id.equals(custId)))
            .getSingleOrNull();
        final termDays = custRow?.paymentTermDays;
        if (termDays != null && termDays >= 0) {
          newTerms = termDays;
          newDue = dbComputeDueDate(returnDate, termDays);
        }
      }
    }

    if (newInv != null || newTerms != null || newDue != null) {
      await (update(orders)..where((o) => o.id.equals(orderId))).write(
        OrdersCompanion(
          invoiceNumber: newInv != null ? Value(newInv) : const Value.absent(),
          paymentTermDays: newTerms != null ? Value(newTerms) : const Value.absent(),
          dueDate: newDue != null ? Value(newDue) : const Value.absent(),
        ),
      );
    }
  }

  Future<void> returnOrderGroup(
    List<Map<String, dynamic>> itemsList,
    String returnDate, {
    String? customerRefNo,
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      for (final r in itemsList) {
        final rentalId = r['id'] as int;
        final freshRental = await (select(rentals)..where((t) => t.id.equals(rentalId)))
            .getSingleOrNull();
        if (freshRental == null || (freshRental.returned ?? 0) == 1 || (freshRental.isCancelled ?? 0) == 1) {
          continue; // Idempotency guard: never double-return or double-decrement stock
        }
        final itemId = freshRental.itemId ?? (r['itemId'] as int);
        final qty = freshRental.qty ?? (r['qty'] as int);

        final rInfo = await customSelect(
          "SELECT COALESCE(NULLIF(o.orderType, ''), r.orderType, 'rental') as orderType "
          "FROM rentals r LEFT JOIN orders o ON o.id = r.orderId WHERE r.id = ?",
          variables: [Variable.withInt(rentalId)],
          readsFrom: {rentals, orders},
        ).getSingleOrNull();
        final isSale =
            ((rInfo?.readNullable<String>('orderType') ?? r['orderOrderType'] ?? r['orderType'])
                        as String? ??
                    'rental')
                .toLowerCase() ==
            'sale';

        final itemRow = await (select(items)..where((i) => i.id.equals(itemId)))
            .getSingleOrNull();
        if (itemRow != null && (itemRow.itemType ?? 'goods').toLowerCase() != 'service') {
          final rented = itemRow.rented ?? 0;
          final total = itemRow.total;
          final decrementRented = qty.clamp(0, rented);
          await (update(items)..where((i) => i.id.equals(itemId))).write(
            ItemsCompanion(
              rented: Value(rented - decrementRented),
              total: isSale ? Value((total - qty).clamp(0, total)) : const Value.absent(),
            ),
          );
        }

        await (update(rentals)..where((t) => t.id.equals(rentalId))).write(
          RentalsCompanion(
            returned: const Value(1),
            returnDate: Value(returnDate),
          ),
        );
      }

      if (itemsList.isNotEmpty && itemsList.first['orderId'] != null) {
        final orderId = itemsList.first['orderId'] as int;
        if (customerRefNo != null) {
          await (update(orders)..where((o) => o.id.equals(orderId))).write(
            OrdersCompanion(customerRefNo: Value(customerRefNo.trim())),
          );
        }
        final activeRows = await (select(rentals)
              ..where((r) =>
                  r.orderId.equals(orderId) &
                  (r.returned.equals(0) | r.returned.isNull()) &
                  (r.isCancelled.equals(0) | r.isCancelled.isNull())))
            .get();
        if (activeRows.isEmpty) {
          await _finalizeOrderInvoice(orderId, returnDate);
        }
        await syncGroupSettlement(orderId: orderId, isSettledFn: isSettledFn);
      } else {
        for (final r in itemsList) {
          await syncGroupSettlement(
            rentalId: r['id'] as int,
            isSettledFn: isSettledFn,
          );
        }
      }
    });
  }

  Future<void> returnMultiplePartial(
    List<Map<String, dynamic>> returns,
    String returnDate, {
    String? customerRefNo,
    required bool Function(List<Map<String, dynamic>> lines, int? orderId, int? rentalId) isSettledFn,
  }) {
    return attachedDatabase.transaction(() async {
      final Set<int> touchedOrderIds = {};
      final Set<int> touchedStandaloneIds = {};
      double commercialSaleDiscount = 0.0;
      int? firstTouchedRentalId;

      for (final ret in returns) {
        final rental = ret['rental'] as Map<String, dynamic>;
        int? lineOrderId = rental['orderId'] as int?;
        if (lineOrderId != null) touchedOrderIds.add(lineOrderId);
        final goodQty = ret['goodQty'] as int;
        final damagedQty = ret['damagedQty'] as int;
        final penalty = (ret['penalty'] as num?)?.toDouble() ?? 0.0;
        final deduction = (ret['deduction'] as num?)?.toDouble() ?? 0.0;
        final totalReturnQty = goodQty + damagedQty;

        if (totalReturnQty <= 0 && deduction <= 0) continue;

        final rentalId = rental['id'] as int;
        final freshRental = await (select(rentals)..where((t) => t.id.equals(rentalId)))
            .getSingleOrNull();
        if (freshRental == null || (freshRental.returned ?? 0) == 1 || (freshRental.isCancelled ?? 0) == 1) {
          continue; // Idempotency guard
        }
        final currentQty = freshRental.qty ?? (rental['qty'] as int);
        if (totalReturnQty > currentQty) {
          throw Exception('Return quantity ($totalReturnQty) exceeds active quantity ($currentQty).');
        }
        firstTouchedRentalId ??= rentalId;
        final itemId = freshRental.itemId ?? (rental['itemId'] as int);

        final rInfo = await customSelect(
          "SELECT COALESCE(NULLIF(o.orderType, ''), r.orderType, 'rental') as orderType "
          "FROM rentals r LEFT JOIN orders o ON o.id = r.orderId WHERE r.id = ?",
          variables: [Variable.withInt(rentalId)],
          readsFrom: {rentals, orders},
        ).getSingleOrNull();
        final isSale =
            ((rInfo?.readNullable<String>('orderType') ??
                        rental['orderOrderType'] ??
                        rental['orderType']) as String? ??
                    'rental')
                .toLowerCase() ==
            'sale';

        if (totalReturnQty <= 0) {
          if (deduction > 0) {
            if (isSale) {
              commercialSaleDiscount += deduction;
            } else {
              final existingRental = await (select(rentals)..where((t) => t.id.equals(rentalId)))
                  .getSingleOrNull();
              if (existingRental != null) {
                await (update(rentals)..where((t) => t.id.equals(rentalId))).write(
                  RentalsCompanion(
                    deduction: Value((existingRental.deduction ?? 0.0) + deduction),
                  ),
                );
                if (lineOrderId == null) {
                  touchedStandaloneIds.add(rentalId);
                } else {
                  touchedOrderIds.add(lineOrderId);
                }
              }
            }
          }
          continue;
        }

        final itemRow = await (select(items)..where((i) => i.id.equals(itemId)))
            .getSingleOrNull();
        if (itemRow != null && (itemRow.itemType ?? 'goods').toLowerCase() != 'service') {
          final curRented = itemRow.rented ?? 0;
          final curTotal = itemRow.total;
          final curLost = itemRow.lostQty ?? 0;
          await (update(items)..where((i) => i.id.equals(itemId))).write(
            ItemsCompanion(
              rented: Value((curRented - totalReturnQty).clamp(0, curRented)),
              total: (isSale && goodQty > 0)
                  ? Value((curTotal - goodQty).clamp(0, curTotal))
                  : const Value.absent(),
              lostQty: damagedQty > 0 ? Value(curLost + damagedQty) : const Value.absent(),
            ),
          );
        }

        double lineDedToStore = 0.0;
        if (deduction > 0) {
          if (isSale && damagedQty <= 0) {
            commercialSaleDiscount += deduction;
          } else {
            lineDedToStore = deduction;
          }
        }

        if (totalReturnQty >= currentQty) {
          final existingRental = await (select(rentals)..where((t) => t.id.equals(rentalId)))
              .getSingleOrNull();
          final existingDed = existingRental?.deduction ?? 0.0;
          await (update(rentals)..where((t) => t.id.equals(rentalId))).write(
            RentalsCompanion(
              returned: const Value(1),
              returnDate: Value(returnDate),
              penaltyFee: Value(isSale ? 0.0 : penalty),
              damagedQty: Value(damagedQty),
              deduction: Value(existingDed + lineDedToStore),
            ),
          );
          if (lineOrderId == null) touchedStandaloneIds.add(rentalId);
        } else {
          if (lineOrderId == null) {
            final biz = await (select(businessInfos)..where((b) => b.id.equals(1)))
                .getSingleOrNull();
            final fyStartMonth = biz?.fyStartMonth ?? 4;
            final cDateStr = (rental['checkoutDate'] as String? ?? '').trim();
            final dt = dbSafeParseDate(cDateStr) ?? DateTime.now();
            final fyPrefix = dbGetFiscalYear(dt, fyStartMonth);
            final proformaNum = await generateNextSequence('ORD', fyPrefix);

            final newOrderId = await into(orders).insert(
              OrdersCompanion.insert(
                customerId: Value(rental['customerId'] as int?),
                customerName: Value((rental['contractor'] as String?) ?? ''),
                createdDate: Value(cDateStr.isNotEmpty ? cDateStr : returnDate),
                proformaNumber: Value(proformaNum),
                customerRefNo: Value((customerRefNo ?? '').trim()),
                taxType: Value(
                  (rental['taxType'] as String?)?.isNotEmpty == true
                      ? (rental['taxType'] as String)
                      : 'none',
                ),
                taxRate: Value((rental['taxRate'] as num?)?.toDouble() ?? 0.0),
                taxMode: Value(
                  (rental['taxMode'] as String?)?.isNotEmpty == true
                      ? (rental['taxMode'] as String)
                      : 'exclusive',
                ),
                taxRegNo: Value(biz?.taxRegNo ?? ''),
                orderType: Value(isSale ? 'sale' : 'rental'),
              ),
            );
            await (update(rentals)..where((t) => t.id.equals(rentalId))).write(
              RentalsCompanion(orderId: Value(newOrderId)),
            );
            await (update(paymentLogs)..where((p) => p.fallbackRentalId.equals(rentalId)))
                .write(
              PaymentLogsCompanion(
                orderId: Value(newOrderId),
                fallbackRentalId: const Value(null),
              ),
            );
            lineOrderId = newOrderId;
            touchedOrderIds.add(newOrderId);
          }

          await into(rentals).insert(
            RentalsCompanion.insert(
              itemId: Value(itemId),
              orderId: Value(lineOrderId),
              customerId: Value(rental['customerId'] as int?),
              contractor: Value(rental['contractor'] as String?),
              phone: Value((rental['phone'] as String?) ?? ''),
              phone2: Value((rental['phone2'] as String?) ?? ''),
              address: Value(rental['address'] as String?),
              advanceDeposit: const Value(0.0),
              discount: const Value(0.0),
              qty: Value(totalReturnQty),
              checkoutDate: Value(rental['checkoutDate'] as String?),
              expectedReturnDate: Value((rental['expectedReturnDate'] as String?) ?? ''),
              rentalRate: Value((rental['rentalRate'] as num?)?.toDouble() ?? 0.0),
              returned: const Value(1),
              returnDate: Value(returnDate),
              notes: Value((rental['notes'] as String?) ?? ''),
              isSettled: const Value(0),
              paymentMethod: Value((rental['paymentMethod'] as String?) ?? ''),
              penaltyFee: Value(isSale ? 0.0 : penalty),
              damagedQty: Value(damagedQty),
              deduction: Value(lineDedToStore),
              taxRate: Value((rental['taxRate'] as num?)?.toDouble()),
              costBasis: Value((rental['costBasis'] as num?)?.toDouble() ?? 0.0),
              taxType: Value((rental['taxType'] as String?) ?? ''),
              taxMode: Value((rental['taxMode'] as String?) ?? ''),
              taxCode: Value((rental['taxCode'] as String?) ?? ''),
              billingUnit: Value((rental['billingUnit'] as String?) ?? 'day'),
              orderType: Value(isSale ? 'sale' : 'rental'),
            ),
          );
          await (update(rentals)..where((t) => t.id.equals(rentalId))).write(
            RentalsCompanion(qty: Value(currentQty - totalReturnQty)),
          );
        }
      }

      if (commercialSaleDiscount > 0.0001) {
        int? discHeadId;
        if (touchedOrderIds.isNotEmpty) {
          final firstOid = touchedOrderIds.first;
          final head = await (select(rentals)
                ..where((r) => r.orderId.equals(firstOid))
                ..orderBy([(r) => OrderingTerm.asc(r.id)])
                ..limit(1))
              .getSingleOrNull();
          discHeadId = head?.id;
        } else {
          discHeadId = firstTouchedRentalId;
        }
        if (discHeadId != null) {
          final headRow = await (select(rentals)..where((r) => r.id.equals(discHeadId!)))
              .getSingleOrNull();
          if (headRow != null) {
            await (update(rentals)..where((r) => r.id.equals(discHeadId!))).write(
              RentalsCompanion(
                discount: Value((headRow.discount ?? 0.0) + commercialSaleDiscount),
              ),
            );
          }
        }
      }

      for (final oid in touchedOrderIds) {
        if (customerRefNo != null) {
          await (update(orders)..where((o) => o.id.equals(oid))).write(
            OrdersCompanion(customerRefNo: Value(customerRefNo.trim())),
          );
        }
        final activeRows = await (select(rentals)
              ..where((r) =>
                  r.orderId.equals(oid) &
                  (r.returned.equals(0) | r.returned.isNull()) &
                  (r.isCancelled.equals(0) | r.isCancelled.isNull())))
            .get();
        if (activeRows.isEmpty) {
          await _finalizeOrderInvoice(oid, returnDate);
        }
        await syncGroupSettlement(orderId: oid, isSettledFn: isSettledFn);
      }
      for (final rid in touchedStandaloneIds) {
        await syncGroupSettlement(rentalId: rid, isSettledFn: isSettledFn);
      }
    });
  }

  Future<void> cancelRentalGroup(List<int> rentalIds) {
    return attachedDatabase.transaction(() async {
      final nowIso = dbIsoNow();
      final Set<int> touchedOrders = {};
      final Set<int> touchedStandalone = {};

      for (final id in rentalIds) {
        final rental = await (select(rentals)..where((r) => r.id.equals(id)))
            .getSingleOrNull();
        if (rental == null) continue;

        final int? itemId = rental.itemId;
        final int qty = rental.qty ?? 0;
        final int returned = rental.returned ?? 0;
        final int wasCancelled = rental.isCancelled ?? 0;
        final int? orderId = rental.orderId;

        if (wasCancelled == 0 && itemId != null) {
          final isSale = (rental.orderType ?? 'rental').toLowerCase() == 'sale';
          final itemRow = await (select(items)..where((i) => i.id.equals(itemId)))
              .getSingleOrNull();
          if (itemRow != null && (itemRow.itemType ?? 'goods').toLowerCase() != 'service') {
            if (isSale && returned == 1) {
              final int dmg = (rental.damagedQty ?? 0).clamp(0, qty);
              final int acc = qty - dmg;
              await (update(items)..where((i) => i.id.equals(itemId))).write(
                ItemsCompanion(
                  total: acc > 0 ? Value(itemRow.total + acc) : const Value.absent(),
                  lostQty: dmg > 0
                      ? Value(((itemRow.lostQty ?? 0) - dmg).clamp(0, itemRow.lostQty ?? 0))
                      : const Value.absent(),
                ),
              );
            } else if (!isSale && returned == 1) {
              final int dmg = (rental.damagedQty ?? 0).clamp(0, qty);
              if (dmg > 0) {
                final curLost = itemRow.lostQty ?? 0;
                await (update(items)..where((i) => i.id.equals(itemId))).write(
                  ItemsCompanion(
                    lostQty: Value((curLost - dmg).clamp(0, curLost)),
                  ),
                );
              }
            } else if (returned == 0) {
              final curRented = itemRow.rented ?? 0;
              await (update(items)..where((i) => i.id.equals(itemId))).write(
                ItemsCompanion(rented: Value((curRented - qty).clamp(0, curRented))),
              );
            }
          }
          await (update(rentals)..where((r) => r.id.equals(id))).write(
            RentalsCompanion(isCancelled: const Value(1), voidedAt: Value(nowIso)),
          );
        } else if (wasCancelled == 0) {
          await (update(rentals)..where((r) => r.id.equals(id))).write(
            RentalsCompanion(isCancelled: const Value(1), voidedAt: Value(nowIso)),
          );
        }

        if (orderId != null) {
          touchedOrders.add(orderId);
        } else {
          touchedStandalone.add(id);
        }
      }

      for (final oid in touchedOrders) {
        final activeIssuedNotes = await (attachedDatabase.select(attachedDatabase.creditDebitNotes)
              ..where((n) =>
                  n.side.equals('AR') &
                  n.sourceDocId.equals(oid) &
                  n.status.equals('issued')))
            .get();
        if (activeIssuedNotes.isNotEmpty) {
          throw Exception(
            'Cannot cancel order: void issued Credit Note(s) (${activeIssuedNotes.map((n) => n.noteNumber).join(', ')}) first to avoid double-reversing tax and revenue.',
          );
        }
        await (attachedDatabase.delete(attachedDatabase.noteAllocations)..where((a) => a.targetDocType.equals('order') & a.targetDocId.equals(oid))).go();
        final cnRows = (await (attachedDatabase.select(attachedDatabase.paymentLogs)
              ..where((p) => p.orderId.equals(oid)))
            .get())
            .where((p) => dbIsCreditNoteMethod(p.method))
            .map((p) => p.id)
            .toList();
        if (cnRows.isNotEmpty) {
          await (attachedDatabase.delete(attachedDatabase.paymentLogs)
                ..where((p) => p.id.isIn(cnRows)))
              .go();
        }
        final payLogs = await (attachedDatabase.select(attachedDatabase.paymentLogs)
              ..where((p) => p.orderId.equals(oid)))
            .get();
        final netCashPaid = payLogs
            .where((p) => !dbIsNonCashNoteMethod(p.method))
            .fold<double>(0.0, (s, p) => s + p.amount);
        final rows = await (select(rentals)..where((r) => r.orderId.equals(oid))).get();
        final totalAdv = rows.fold<double>(0.0, (s, r) => s + (r.advanceDeposit ?? 0.0));
        final refundDue = netCashPaid.abs() > 0.01 ? netCashPaid > 0.01 : totalAdv > 0.01;
        await (update(rentals)..where((r) => r.orderId.equals(oid))).write(
          RentalsCompanion(isSettled: Value(refundDue ? 0 : 1)),
        );
        final ord = await (select(orders)..where((o) => o.id.equals(oid))).getSingleOrNull();
        if (ord != null && (ord.voidedAt ?? '').trim().isEmpty) {
          await (update(orders)..where((o) => o.id.equals(oid))).write(
            OrdersCompanion(voidedAt: Value(nowIso)),
          );
        }
      }

      for (final rid in touchedStandalone) {
        final payLogs = await (attachedDatabase.select(attachedDatabase.paymentLogs)
              ..where((p) => p.fallbackRentalId.equals(rid)))
            .get();
        final netCashPaid = payLogs
            .where((p) => !dbIsNonCashNoteMethod(p.method))
            .fold<double>(0.0, (s, p) => s + p.amount);
        final rows = await (select(rentals)..where((r) => r.id.equals(rid))).get();
        final totalAdv = rows.fold<double>(0.0, (s, r) => s + (r.advanceDeposit ?? 0.0));
        final refundDue = netCashPaid.abs() > 0.01 ? netCashPaid > 0.01 : totalAdv > 0.01;
        await (update(rentals)..where((r) => r.id.equals(rid))).write(
          RentalsCompanion(isSettled: Value(refundDue ? 0 : 1)),
        );
      }
    });
  }
}
