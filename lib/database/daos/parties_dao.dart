//---------------------------------------------------------------------
// Rental Manager — Customers, Suppliers & Business Profile Typed DAO
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../db_utils.dart';
import '../tables.dart';

part 'parties_dao.g.dart';

@DriftAccessor(
  tables: [Items, Customers, Orders, Rentals, PurchaseOrders, PurchaseOrderItems, Suppliers, BusinessInfos],
)
class PartiesDao extends DatabaseAccessor<AppDatabase> with _$PartiesDaoMixin {
  PartiesDao(super.attachedDatabase);

  static const String _poItemsSummarySql = '''
               (SELECT GROUP_CONCAT(COALESCE(i.name, 'Item #' || poi.itemId) || '|' || poi.qty || '|' || poi.unitCost || '|' || poi.lineTotal || '|' || COALESCE(poi.taxRate, 0) || '|' || COALESCE(poi.taxAmount, 0) || '|' || COALESCE(poi.taxCode, '') || '|' || COALESCE(poi.receivedQty, 0) || '|' || poi.id || '|' || poi.itemId || '|' || COALESCE(poi.damagedQty, 0) || '|' || COALESCE(poi.receivedDate, '') || '|' || COALESCE(poi.billingUnit, 'day') || '|' || COALESCE(i.unit, ''), '^') 
                FROM purchase_order_items poi 
                LEFT JOIN items i ON poi.itemId = i.id 
                WHERE poi.poId = po.id) as itemsSummary''';

  Future<List<Map<String, dynamic>>> getCustomers({
    String? search,
    String partyType = 'Customer',
  }) async {
    final q = select(customers)..where((c) => c.partyType.equals(partyType));
    if (search != null && search.isNotEmpty) {
      final p = '%$search%';
      q.where(
        (c) =>
            c.name.like(p) |
            c.phone.like(p) |
            c.phone2.like(p) |
            c.customerNumber.like(p) |
            c.taxRegNo.like(p),
      );
    }
    q.orderBy([(c) => OrderingTerm.asc(c.name)]);
    final rows = await q.get();
    return rows.map((c) => c.toJson()).toList();
  }

  Future<Map<String, dynamic>?> getPartyById(int id) async {
    final row = await (select(customers)..where((c) => c.id.equals(id))).getSingleOrNull();
    return row?.toJson();
  }

  Future<Map<String, dynamic>?> getPartyByName(String name) async {
    final row = await (select(customers)
          ..where((c) => c.name.equals(name))
          ..limit(1))
        .getSingleOrNull();
    return row?.toJson();
  }

  Future<int> insertCustomer(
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
  }) {
    return into(customers).insert(
      CustomersCompanion.insert(
        customerNumber: Value(customerNumber),
        name: Value(name),
        phone: Value(phone),
        phone2: Value(phone2),
        email: Value(email),
        address: Value(address),
        notes: Value(notes),
        joinedDate: Value(joinedDate.isNotEmpty ? joinedDate : dbIsoNow()),
        isBlacklisted: const Value(0),
        partyType: Value(partyType),
        taxRegNo: Value(taxRegNo),
        stateCode: Value(stateCode.trim().toUpperCase()),
        bankName: Value(bankName),
        bankAccountName: Value(bankAccountName),
        bankAccountNo: Value(bankAccountNo),
        bankCode: Value(bankCode),
        bankExtra: Value(bankExtra),
        upiId: Value(upiId),
        upiName: Value(upiName),
        paymentLink: Value(paymentLink),
        paymentTermDays: Value((paymentTermDays != null && paymentTermDays >= 0) ? paymentTermDays : null),
        taxExempt: Value(taxExempt == 1 ? 1 : 0),
        exemptionCertNo: Value(exemptionCertNo.trim()),
      ),
    );
  }

  static String _partySeqKey(String partyType) =>
      partyType.trim().toLowerCase() == 'supplier' ? 'SUPP_SEQ' : 'CUST_SEQ';

  /// Returns the next safe sequential party number for the **active business**,
  /// checking both the `sequences` table and the highest existing numeric
  /// suffix in `customers` matching [prefix] (prevents Demo Data & multi-business
  /// collisions).
  Future<int> getNextPartySequence({
    required String partyType,
    required String prefix,
  }) async {
    final normType = partyType.trim().toLowerCase() == 'supplier' ? 'Supplier' : 'Customer';
    final seqKey = _partySeqKey(normType);

    int storedSeq = 1;
    final seqRow = await customSelect(
      'SELECT seqValue FROM sequences WHERE seqKey = ?',
      variables: [Variable.withString(seqKey)],
    ).getSingleOrNull();
    if (seqRow != null) {
      storedSeq = (seqRow.data['seqValue'] as num?)?.toInt() ?? 1;
    }

    final existingRows = await customSelect(
      "SELECT COALESCE(customerNumber, '') as num FROM customers WHERE COALESCE(partyType, 'Customer') = ?",
      variables: [Variable.withString(normType)],
    ).get();

    final pfxLower = prefix.trim().toLowerCase();
    int maxExisting = 0;
    for (final r in existingRows) {
      final raw = (r.data['num'] as String? ?? '').trim();
      if (raw.isEmpty) continue;
      final lower = raw.toLowerCase();
      String digitsPart = '';
      if (pfxLower.isNotEmpty && lower.startsWith(pfxLower)) {
        digitsPart = raw.substring(pfxLower.length);
      } else {
        final m = RegExp(r'(\d+)$').firstMatch(raw);
        if (m != null && pfxLower.isEmpty) digitsPart = m.group(1)!;
      }
      final parsed = int.tryParse(digitsPart);
      if (parsed != null && parsed > maxExisting) {
        maxExisting = parsed;
      }
    }

    final next = maxExisting + 1;
    return storedSeq > next ? storedSeq : (next < 1 ? 1 : next);
  }

  Future<void> setNextPartySequence({
    required String partyType,
    required int nextSeq,
  }) async {
    final seqKey = _partySeqKey(partyType);
    final safeVal = nextSeq < 1 ? 1 : nextSeq;
    await customStatement(
      'INSERT OR REPLACE INTO sequences (seqKey, seqValue) VALUES (?, ?)',
      [seqKey, safeVal],
    );
  }

  Future<String> consumeNextPartyNumber({
    required String partyType,
    required String prefix,
  }) {
    return attachedDatabase.transaction(() async {
      final cleanPrefix = prefix.trim().isEmpty
          ? (partyType.trim().toLowerCase() == 'supplier' ? 'S' : 'C')
          : prefix.trim();
      final nextSeq = await getNextPartySequence(partyType: partyType, prefix: cleanPrefix);
      await setNextPartySequence(partyType: partyType, nextSeq: nextSeq + 1);
      return '$cleanPrefix${nextSeq.toString().padLeft(4, '0')}';
    });
  }

  Future<void> updateCustomer(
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
  }) {
    return attachedDatabase.transaction(() async {
      final existing = await (select(customers)..where((c) => c.id.equals(id))).getSingleOrNull();
      final oldName = existing?.name ?? '';

      await (update(customers)..where((c) => c.id.equals(id))).write(
        CustomersCompanion(
          customerNumber: Value(customerNumber),
          name: Value(name),
          phone: Value(phone),
          phone2: Value(phone2),
          email: Value(email),
          address: Value(address),
          notes: Value(notes),
          joinedDate: Value(joinedDate),
          isBlacklisted: Value(isBlacklisted),
          partyType: partyType != null ? Value(partyType) : const Value.absent(),
          taxRegNo: Value(taxRegNo),
          stateCode: stateCode != null ? Value(stateCode.trim().toUpperCase()) : const Value.absent(),
          bankName: bankName != null ? Value(bankName) : const Value.absent(),
          bankAccountName: bankAccountName != null ? Value(bankAccountName) : const Value.absent(),
          bankAccountNo: bankAccountNo != null ? Value(bankAccountNo) : const Value.absent(),
          bankCode: bankCode != null ? Value(bankCode) : const Value.absent(),
          bankExtra: bankExtra != null ? Value(bankExtra) : const Value.absent(),
          upiId: upiId != null ? Value(upiId) : const Value.absent(),
          upiName: upiName != null ? Value(upiName) : const Value.absent(),
          paymentLink: paymentLink != null ? Value(paymentLink) : const Value.absent(),
          paymentTermDays: updatePaymentTerms
              ? Value((paymentTermDays != null && paymentTermDays >= 0) ? paymentTermDays : null)
              : const Value.absent(),
          taxExempt: taxExempt != null ? Value(taxExempt == 1 ? 1 : 0) : const Value.absent(),
          exemptionCertNo: exemptionCertNo != null ? Value(exemptionCertNo.trim()) : const Value.absent(),
        ),
      );

      if (oldName != name) {
        await (update(orders)..where((o) => o.customerId.equals(id))).write(
          OrdersCompanion(customerName: Value(name)),
        );
        await (update(rentals)..where((r) => r.customerId.equals(id))).write(
          RentalsCompanion(contractor: Value(name)),
        );
      }
    });
  }

  Future<void> toggleBlacklist(int id, bool blacklist) {
    return (update(customers)..where((c) => c.id.equals(id))).write(
      CustomersCompanion(isBlacklisted: Value(blacklist ? 1 : 0)),
    );
  }

  Future<List<Map<String, dynamic>>> getCustomerRentalRows(
    int customerId,
    String customerName, {
    bool descending = false,
  }) async {
    final orderDir = descending ? 'DESC' : 'ASC';
    final rows = await customSelect(
      "SELECT rentals.*, items.name as itemName, "
      "COALESCE(NULLIF(orders.orderType, ''), rentals.orderType, 'rental') as orderOrderType, "
      "COALESCE(orders.proformaNumber, '') as proformaNumber, COALESCE(orders.invoiceNumber, '') as invoiceNumber, COALESCE(orders.customerRefNo, '') as customerRefNo, "
      "orders.paymentTermDays as orderPaymentTermDays, COALESCE(orders.dueDate, '') as orderDueDate, "
      "orders.taxType as orderTaxType, orders.taxRate as orderTaxRate, orders.taxMode as orderTaxMode, orders.taxRegNo "
      "FROM rentals JOIN items ON rentals.itemId=items.id "
      "LEFT JOIN orders ON orders.id=rentals.orderId "
      "WHERE rentals.customerId=? OR (rentals.customerId IS NULL AND rentals.contractor=?) "
      "ORDER BY rentals.checkoutDate $orderDir, rentals.id $orderDir",
      variables: [Variable.withInt(customerId), Variable.withString(customerName)],
      readsFrom: {rentals, items, orders},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getSupplierBalanceRows(
    int supplierId,
    String supplierName,
  ) async {
    final rows = await customSelect(
      '''
      SELECT po.id, po.grandTotal, po.roundOff, po.amountPaid, po.isCancelled, po.isReceived,
             COALESCE((SELECT SUM(vpl.discount) FROM vendor_payment_logs vpl WHERE vpl.poId = po.id), 0) as settlementDiscount
      FROM purchase_orders po
      LEFT JOIN customers c ON po.supplierId = c.id
      WHERE po.supplierId = ? OR c.name = ? OR po.supplierId IN (SELECT s.id FROM suppliers s WHERE s.name = ?)
      ''',
      variables: [
        Variable.withInt(supplierId),
        Variable.withString(supplierName),
        Variable.withString(supplierName),
      ],
      readsFrom: {purchaseOrders, customers, suppliers},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> getSupplierPurchaseOrderRows(
    int supplierId,
    String supplierName,
  ) async {
    final rows = await customSelect(
      '''
        SELECT po.*, 
               COALESCE(c.name, (SELECT s.name FROM suppliers s WHERE s.id = po.supplierId), ?) as supplierName, 
               COALESCE(c.phone, (SELECT s.phone FROM suppliers s WHERE s.id = po.supplierId), '') as phone, 
               COALESCE(c.phone2, (SELECT s.phone FROM suppliers s WHERE s.id = po.supplierId), '') as phone2,
               COALESCE((SELECT SUM(vpl.discount) FROM vendor_payment_logs vpl WHERE vpl.poId = po.id), 0) as settlementDiscount,
$_poItemsSummarySql
        FROM purchase_orders po 
        LEFT JOIN customers c ON po.supplierId = c.id 
        WHERE po.supplierId = ? OR c.name = ? OR po.supplierId IN (SELECT s.id FROM suppliers s WHERE s.name = ?)
        ORDER BY po.id DESC
      ''',
      variables: [
        Variable.withString(supplierName),
        Variable.withInt(supplierId),
        Variable.withString(supplierName),
        Variable.withString(supplierName),
      ],
      readsFrom: {purchaseOrders, purchaseOrderItems, items, customers, suppliers},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<Map<String, dynamic>?> getBusinessInfoRow() async {
    final row = await (select(businessInfos)..where((b) => b.id.equals(1))).getSingleOrNull();
    return row?.toJson();
  }

  Future<void> updateBusinessInfoRow(BusinessInfosCompanion data) {
    return (update(businessInfos)..where((b) => b.id.equals(1))).write(data);
  }

  Future<bool> needsDemoSeeding() async {
    final itemCount = await items.count().getSingle();
    final partyCount = await customers.count().getSingle();
    final biz = await (select(businessInfos)..where((b) => b.id.equals(1))).getSingleOrNull();
    final bizName = (biz?.name ?? '').trim();
    return itemCount == 0 && partyCount == 0 && bizName.isEmpty;
  }
}
