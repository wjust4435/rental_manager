import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_manager/database/app_database.dart';
import 'package:rental_manager/database/database_helper.dart';
import 'package:rental_manager/database/db_utils.dart';
import 'package:rental_manager/services/erp_ledger_service.dart';
import 'package:rental_manager/services/export_service.dart';
import 'package:rental_manager/services/tax_report_formatter.dart';
import 'package:rental_manager/services/xlsx_writer.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Directory> _initTempDb() async {
  SharedPreferences.setMockInitialValues({});
  final tmpDir = await Directory.systemTemp.createTemp('rm_audit_test_');
  final dbFile = File('${tmpDir.path}/audit_test.db');
  final db = AppDatabase.forTesting(NativeDatabase(dbFile));
  DatabaseHelper.setTestDatabase(db);
  await db.into(db.businessInfos).insertOnConflictUpdate(
        BusinessInfosCompanion.insert(
          id: const Value(1),
          name: const Value('Audit Test Rentals'),
          countryCode: const Value('IN'),
          taxType: const Value('cgst_sgst'),
          taxRate: const Value(18.0),
          taxMode: const Value('exclusive'),
          taxRegNo: const Value('07ABCDE1234F1Z5'),
          stateCode: const Value('07'),
          fyStartMonth: const Value(4),
          openingCashBalance: const Value(10000.0),
          openingBankBalance: const Value(50000.0),
        ),
      );
  return tmpDir;
}

Future<Item?> _getItem(AppDatabase db, int id) =>
    (db.select(db.items)..where((i) => i.id.equals(id))).getSingleOrNull();

String _readXlsxXml(List<int> bytes, String entryName) {
  final archive = ZipDecoder().decodeBytes(bytes);
  for (final f in archive.files) {
    if (f.name == entryName) return utf8.decode(f.content as List<int>);
  }
  return '';
}

String _allXlsxText(List<int> bytes) {
  final archive = ZipDecoder().decodeBytes(bytes);
  final buf = StringBuffer();
  for (final f in archive.files) {
    if (f.name.endsWith('.xml')) {
      buf.writeln(utf8.decode(f.content as List<int>));
    }
  }
  return buf.toString();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Decimal-safe money rounding & state codes', () {
    test('dbRoundMoney rounds .xx5 half-away-from-zero without -0.00', () {
      expect(dbRoundMoney(1.005), 1.01);
      expect(dbRoundMoney(-1.005), -1.01);
      expect(dbRoundMoney(0.145), 0.15);
      expect(dbRoundMoney(1.004), 1.00);
      expect(dbRoundMoney(-0.0001).isNegative, isFalse);
      expect(dbRoundMoney(-0.0001), 0.0);
    });

    test('dbIsNonCashNoteMethod is case-insensitive', () {
      expect(dbIsNonCashNoteMethod('credit note'), isTrue);
      expect(dbIsNonCashNoteMethod('Debit Note'), isTrue);
      expect(dbIsNonCashNoteMethod('  CREDIT NOTE  '), isTrue);
      expect(dbIsNonCashNoteMethod('UPI'), isFalse);
    });

    test('resolveStateCode rejects obsolete India GST state codes 25 & 28', () {
      expect(
        TaxReportFormatter.resolveStateCode(
          explicitStateCode: '',
          taxRegNo: '25ABCDE1234F1Z5',
          countryCode: 'IN',
        ),
        '',
      );
      expect(
        TaxReportFormatter.resolveStateCode(
          explicitStateCode: '',
          taxRegNo: '28ABCDE1234F1Z5',
          countryCode: 'IN',
        ),
        '',
      );
      expect(
        TaxReportFormatter.resolveStateCode(
          explicitStateCode: '',
          taxRegNo: '07ABCDE1234F1Z5',
          countryCode: 'IN',
        ),
        '07',
      );
    });

    test('US Sales Tax does not credit vendor input tax', () {
      final r = TaxReportFormatter.format(
        businessInfo: {'countryCode': 'US', 'taxType': 'sales_tax', 'taxRegNo': 'EIN-123'},
        taxLiability: {
          'base': 1000.0,
          'collected': 80.0,
          'outputCnBase': 0.0,
          'outputCnTax': 0.0,
          'inputBase': 500.0,
          'inputTax': 40.0,
          'inputDnBase': 0.0,
          'inputDnTax': 0.0,
          'slabs': [],
          'inputSlabs': [],
        },
      );
      expect(r.netPayable, 80.0);
    });
  });

  group('DB integrity, FK enforcement, stock & serial lifecycle', () {
    test('PRAGMA foreign_keys is ON and blocks orphan child rows', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();
        final fk = await db.rawQuery('PRAGMA foreign_keys');
        expect(fk.first.values.first, 1);

        await expectLater(
          db.into(db.assetUnits).insert(
                AssetUnitsCompanion.insert(itemId: 99999, serialNo: 'ORPHAN-1'),
              ),
          throwsA(anything),
        );
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });

    test('healSchema preserves Hire-In PO receivedQty = 0', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();
        final supId = await db.partiesDao.insertCustomer('Hire Vendor', '9999', '', '', '', partyType: 'Supplier');
        final itemId = await db.itemsDao.insertItem('Boom Lift', 5, 'Machines', '', purchasePrice: 50000.0, defaultTaxRate: 18.0, defaultRentalRate: 1000.0);
        final poId = await db.purchaseOrdersDao.createPurchaseOrder(
          {
            'supplierId': supId,
            'orderDate': '2026-10-01',
            'isReceived': true,
            'orderType': 'rental',
            'subtotal': 5000.0,
            'taxAmount': 0.0,
            'grandTotal': 5000.0,
            'amountPaid': 0.0,
          },
          [
            {'itemId': itemId, 'qty': 2, 'unitCost': 1000.0, 'lineTotal': 2000.0, 'receivedQty': 0},
          ],
        );
        await db.healSchema();
        final items = await db.purchaseOrdersDao.getPurchaseOrderItemsWithName(poId);
        expect(items.first['receivedQty'], 0);
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });

    test('updateItem rejects lowering total below committed stock and converting rented item to service', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();
        final itemId = await db.itemsDao.insertItem('Generator', 5, 'Power', '', purchasePrice: 20000.0, defaultTaxRate: 18.0, defaultRentalRate: 500.0);
        final custId = await db.partiesDao.insertCustomer('Alice', '8888', '', '', '');
        final oid = await db.ordersDao.createOrder(custId, 'Alice', '2026-11-01');
        await db.ordersDao.createOrderRentals(oid, [
          {'itemId': itemId, 'customerId': custId, 'contractor': 'Alice', 'qty': 3, 'rate': 500.0, 'checkoutDate': '2026-11-01'},
        ]);
        await expectLater(
          db.itemsDao.updateItem(itemId, 'Generator', 2, 'Power', '', purchasePrice: 20000.0, defaultTaxRate: 18.0, defaultRentalRate: 500.0),
          throwsA(isA<Exception>()),
        );
        await expectLater(
          db.itemsDao.updateItem(itemId, 'Generator', 0, 'Power', '', purchasePrice: 0.0, defaultTaxRate: 18.0, defaultRentalRate: 500.0, itemType: 'service'),
          throwsA(isA<Exception>()),
        );
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });

    test('asset_units enforces non-service, unique serial, clearOrderId & rented delete guard', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();
        final svcId = await db.itemsDao.insertItem('Freight', 0, 'Services', '', defaultTaxRate: 18.0, defaultRentalRate: 500.0, defaultSalePrice: 500.0, itemType: 'service');
        await expectLater(db.itemsDao.addAssetUnit(itemId: svcId, serialNo: 'S1'), throwsA(isA<Exception>()));

        final itemId = await db.itemsDao.insertItem('Drill', 3, 'Tools', '', purchasePrice: 5000.0, defaultTaxRate: 18.0, defaultRentalRate: 200.0);
        final uId = await db.itemsDao.addAssetUnit(itemId: itemId, serialNo: 'DR-01', status: 'available');
        await expectLater(db.itemsDao.addAssetUnit(itemId: itemId, serialNo: 'DR-01'), throwsA(isA<Exception>()));

        await db.itemsDao.updateAssetUnitStatus(uId, 'rented', currentOrderId: 42);
        await expectLater(db.itemsDao.deleteAssetUnit(uId), throwsA(isA<Exception>()));

        await db.itemsDao.updateAssetUnitStatus(uId, 'repair', clearOrderId: true);
        final rows = await db.itemsDao.getAssetUnits(itemId);
        expect(rows.first['currentOrderId'], isNull);
        final itemRow = await _getItem(db, itemId);
        expect(itemRow?.underRepairQty, 1);
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });

    test('PartiesDao emits 15-field PO itemsSummary preserving service itemType', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();
        final supId = await db.partiesDao.insertCustomer('Sup Co', '7777', '', '', '', partyType: 'Supplier');
        final svcId = await db.itemsDao.insertItem('Transport', 0, 'Services', '', defaultTaxRate: 18.0, defaultRentalRate: 300.0, defaultSalePrice: 300.0, itemType: 'service');
        await db.purchaseOrdersDao.createPurchaseOrder(
          {'supplierId': supId, 'orderDate': '2026-10-05', 'isReceived': true, 'orderType': 'rental', 'subtotal': 300.0, 'grandTotal': 300.0},
          [
            {'itemId': svcId, 'qty': 1, 'unitCost': 300.0, 'lineTotal': 300.0, 'receivedQty': 1},
          ],
        );
        final rows = await db.partiesDao.getSupplierPurchaseOrderRows(supId, 'Sup Co');
        final parts = (rows.first['itemsSummary'] as String).split('|');
        expect(parts.length, 15);
        expect(parts[14], 'service');
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });

    test('cancelRentalGroup respects payment_logs refunds and reverses damaged rental lostQty', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();
        final itemId = await db.itemsDao.insertItem('Scaffold', 10, 'Frames', '', purchasePrice: 1000.0, defaultTaxRate: 18.0, defaultRentalRate: 100.0);
        final custId = await db.partiesDao.insertCustomer('Bob', '6666', '', '', '');
        final oid = await db.ordersDao.createOrder(custId, 'Bob', '2026-11-10');
        await db.ordersDao.createOrderRentals(oid, [
          {'itemId': itemId, 'customerId': custId, 'contractor': 'Bob', 'qty': 4, 'rate': 100.0, 'advanceDeposit': 0.0, 'checkoutDate': '2026-11-10'},
        ]);
        await db.into(db.paymentLogs).insert(
              PaymentLogsCompanion.insert(orderId: Value(oid), amount: 2500.0, method: const Value('UPI'), paidAt: const Value('2026-11-11')),
            );
        final rentalRows = await (db.select(db.rentals)..where((r) => r.orderId.equals(oid))).get();
        await db.ordersDao.returnMultiplePartial(
          [
            {'rental': rentalRows.first.toJson(), 'goodQty': 2, 'damagedQty': 2, 'penalty': 0.0, 'deduction': 0.0},
          ],
          '2026-11-12',
          isSettledFn: (_, __, ___) => false,
        );
        expect((await _getItem(db, itemId))?.lostQty, 2);

        await db.ordersDao.cancelRentalGroup([rentalRows.first.id]);
        expect((await _getItem(db, itemId))?.lostQty, 0);
        final afterRows = await (db.select(db.rentals)..where((r) => r.orderId.equals(oid))).get();
        expect(afterRows.first.isSettled, 0);
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });

    test('approvePendingClaim reconciles child items and logs non-cash CN payment offset', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();
        final custId = await db.partiesDao.insertCustomer('Claim Cust', '5555', '', '', '');
        final itemId = await db.itemsDao.insertItem('Plate', 5, 'Steel', '', purchasePrice: 500.0, defaultTaxRate: 18.0, defaultRentalRate: 100.0);
        final oid = await db.ordersDao.createOrder(custId, 'Claim Cust', '2026-10-01');
        final noteId = await db.financeDao.createCreditDebitNote(
          side: 'AR',
          sourceDocType: 'order',
          sourceDocId: oid,
          partyId: custId,
          partyName: 'Claim Cust',
          issueDate: '2026-10-10',
          status: 'pending',
          subtotal: 1000.0,
          taxRate: 18.0,
          taxAmount: 180.0,
          lineItems: [
            {'itemId': itemId, 'itemName': 'Plate', 'qty': 1.0, 'unitRate': 1000.0, 'taxRate': 18.0, 'taxAmount': 180.0, 'lineTotal': 1180.0, 'taxCode': '7308'},
          ],
        );
        await db.financeDao.approvePendingClaim(
          noteId,
          approvedAmount: 590.0,
          affectsTax: true,
          taxRate: 18.0,
          autoAllocateCap: 590.0,
        );
        final childItems = await db.financeDao.getCreditDebitNoteItems(noteId);
        expect((childItems.first['taxAmount'] as num).toDouble(), closeTo(90.0, 0.01));
        expect((childItems.first['lineTotal'] as num).toDouble(), closeTo(590.0, 0.01));

        final logs = await (db.select(db.paymentLogs)
              ..where((p) => p.orderId.equals(oid))
              ..where((p) => p.method.equals('Credit Note')))
            .get();
        expect(logs, isNotEmpty);
        expect(logs.first.amount, closeTo(-590.0, 0.01));
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });
  });

  group('GL, P&L, E&R, GSTR-2/9 & XLSX formatting reconciliation', () {
    test('P&L export includes COGS, E&R subtracts reimbursements, GSTR-2/9 emit, XLSX % uses numFmt 166', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();
        final custId = await db.partiesDao.insertCustomer('B2B Client', '9111', '', '', '', taxRegNo: '07AAAAA0000A1Z5', stateCode: '07');
        final supId = await db.partiesDao.insertCustomer('B2B Vendor', '9222', '', '', '', partyType: 'Supplier', taxRegNo: '27BBBBB0000B1Z5', stateCode: '27');
        final itemId = await db.itemsDao.insertItem('Mixer', 10, 'Equipment', '', purchasePrice: 6000.0, defaultTaxRate: 18.0, defaultRentalRate: 500.0, defaultSalePrice: 10000.0, taxCode: '8474');

        // Completed direct sale (COGS = 6000, Revenue = 10000, Tax = 1800)
        final saleOid = await db.ordersDao.createOrder(custId, 'B2B Client', '2026-10-01', orderType: 'sale');
        await db.ordersDao.createOrderRentals(saleOid, [
          {'itemId': itemId, 'customerId': custId, 'contractor': 'B2B Client', 'qty': 1, 'rate': 10000.0, 'checkoutDate': '2026-10-01', 'taxType': 'gst', 'taxRate': 18.0, 'taxCode': '8474'},
        ]);
        final saleLine = (await (db.select(db.rentals)..where((r) => r.orderId.equals(saleOid))).get()).first;
        await db.ordersDao.returnMultiplePartial(
          [
            {'rental': saleLine.toJson(), 'goodQty': 1, 'damagedQty': 0, 'penalty': 0.0, 'deduction': 0.0},
          ],
          '2026-10-02',
          isSettledFn: (_, __, ___) => false,
        );

        // Received purchase PO (inter-state IGST) + Pending unreceived PO (must be excluded from supplier directory!)
        await db.purchaseOrdersDao.createPurchaseOrder(
          {'supplierId': supId, 'orderDate': '2026-10-05', 'receivedDate': '2026-10-05', 'isReceived': true, 'orderType': 'purchase', 'taxType': 'gst', 'subtotal': 5000.0, 'taxAmount': 900.0, 'grandTotal': 5900.0},
          [
            {'itemId': itemId, 'qty': 1, 'unitCost': 5000.0, 'lineTotal': 5000.0, 'taxRate': 18.0, 'taxAmount': 900.0, 'taxCode': '8474', 'receivedQty': 1},
          ],
        );
        await db.purchaseOrdersDao.createPurchaseOrder(
          {'supplierId': supId, 'orderDate': '2026-10-06', 'isReceived': false, 'orderType': 'purchase', 'subtotal': 40000.0, 'grandTotal': 40000.0},
          [
            {'itemId': itemId, 'qty': 4, 'unitCost': 10000.0, 'lineTotal': 40000.0, 'receivedQty': 0},
          ],
        );

        // Expense + Reimbursement
        await db.into(db.expenses).insert(ExpensesCompanion.insert(date: '2026-10-10', category: 'Fuel & Transport', amount: 1000.0, type: const Value('Expense')));
        await db.into(db.expenses).insert(ExpensesCompanion.insert(date: '2026-10-11', category: 'Fuel & Transport', amount: 250.0, type: const Value('Expense'), isReimbursement: const Value(1)));

        // P&L export includes COGS
        final plExport = await ExportService.generateReport(reportType: ExportReportType.profitAndLoss, format: ExportFormat.xlsx, period: 'All Time');
        expect(_allXlsxText(plExport.bytes), contains('Cost of Goods Sold (COGS)'));

        // E&R export subtracts reimbursement (1000 - 250 = 750)
        final erExport = await ExportService.generateReport(reportType: ExportReportType.expenseRevenue, format: ExportFormat.xlsx, period: 'All Time');
        expect(_allXlsxText(erExport.bytes), contains('750.00'));

        // Supplier directory excludes pending unreceived PO (balance should be 5900, not 45900)
        final supExport = await ExportService.generateReport(reportType: ExportReportType.partiesSuppliers, format: ExportFormat.xlsx, period: 'All Time');
        expect(_allXlsxText(supExport.bytes), isNot(contains('45900')));

        // Tax Filing includes GSTR-2 & GSTR-9 Annual Summary + percent numFmtId 166
        final taxExport = await ExportService.generateReport(reportType: ExportReportType.taxFiling, format: ExportFormat.xlsx, period: 'All Time');
        final taxText = _allXlsxText(taxExport.bytes);
        expect(taxText, contains('GSTR-2 GSTR-2B Inward Supplies'));
        expect(taxText, contains('GSTR-9 Annual Summary'));
        final sheet1Xml = _readXlsxXml(taxExport.bytes, 'xl/worksheets/sheet1.xml');
        expect(sheet1Xml, contains('900.0')); // Exact CGST & SGST intra-state split
        final sheet2Xml = _readXlsxXml(taxExport.bytes, 'xl/worksheets/sheet2.xml');
        expect(sheet2Xml, contains('INV-2026-1'));
        final stylesXml = _readXlsxXml(taxExport.bytes, 'xl/styles.xml');
        expect(stylesXml, contains('numFmtId="166"'));

        // GL rebuild excludes Asset Procurement (PO) and includes independent Equity (no blind plug!)
        await db.into(db.expenses).insert(ExpensesCompanion.insert(date: '2026-10-12', category: 'Asset Procurement (PO)', amount: 50000.0, type: const Value('Expense')));
        final tb = await ErpLedgerService.rebuildGeneralLedger();
        final opexRow = tb.rows.firstWhere((r) => r.code == '6100');
        expect(opexRow.debit, closeTo(750.0, 0.01));

        // Direct XLSX percent cell check
        final wb = XlsxWriter.encode([
          const XlsxSheet(name: 'Test', rows: [[XlsxCell.percent(18.0)]]),
        ]);
        expect(_readXlsxXml(wb, 'xl/styles.xml'), contains('formatCode="0.00&quot;%&quot;"'));
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });
  });

  group('v63 unified accounts, per-account opening dates & exclusive PDF flags', () {
    test('legacy migration runs once with zero double-count and respects per-account opening dates', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();
        await (db.update(db.businessInfos)..where((b) => b.id.equals(1))).write(
          const BusinessInfosCompanion(
            openingCashBalance: Value(10000.0),
            openingBankBalance: Value(50000.0),
            openingBalanceDate: Value('2026-04-01'),
            bankName: Value('HDFC Bank'),
            bankAccountName: Value('Audit Rentals'),
            bankAccountNo: Value('123456789012'),
            bankCode: Value('HDFC0001234'),
            upiId: Value('audit@upi'),
            upiName: Value('Audit UPI'),
          ),
        );

        await db.healSchema();
        // Second call must be idempotent (no duplicate rows, no double-count).
        await db.healSchema();

        final bizAfter = await (db.select(db.businessInfos)..where((b) => b.id.equals(1))).getSingle();
        expect(bizAfter.openingCashBalance, 0.0);
        expect(bizAfter.openingBankBalance, 0.0);
        expect(bizAfter.openingBalanceDate, '');

        final bal1 = await db.financeDao.getCashBankBalances();
        expect((bal1['cash'] as num).toDouble(), closeTo(10000.0, 0.01));
        expect((bal1['bank'] as num).toDouble(), closeTo(50000.0, 0.01));
        expect((bal1['upi'] as num).toDouble(), closeTo(0.0, 0.01));
        expect((bal1['bankAndUpi'] as num).toDouble(), closeTo(50000.0, 0.01));
        expect((bal1['total'] as num).toDouble(), closeTo(60000.0, 0.01));

        final accts = await db.financeDao.getCashAccounts();
        expect(accts.length, 3);
        final cashAcct = accts.firstWhere((a) => a['accountSubtype'] == 'cash');
        final hdfcAcct = accts.firstWhere((a) => a['accountSubtype'] == 'bank');
        final upi1Acct = accts.firstWhere((a) => a['accountSubtype'] == 'upi');
        expect(cashAcct['showOnPdf'], 0);
        expect(hdfcAcct['showOnPdf'], 1);
        expect(upi1Acct['showOnPdf'], 1);

        // Cash accounts can never enable showOnPdf.
        await db.financeDao.setAccountShowOnPdf(cashAcct['id'] as int, true);
        final acctsAfterCashToggle = await db.financeDao.getCashAccounts();
        expect(acctsAfterCashToggle.firstWhere((a) => a['id'] == cashAcct['id'])['showOnPdf'], 0);

        // Adding a 2nd Bank & 2nd UPI with showOnPdf=true exclusively replaces prior default per subtype.
        final iciciId = await db.financeDao.insertCashAccount(
          name: 'ICICI Current',
          baseType: 'bank',
          accountSubtype: 'bank',
          openingBalance: 20000.0,
          openingBalanceDate: '2026-06-01',
          bankName: 'ICICI Bank',
          bankAccountNo: '999988887777',
          bankCode: 'ICIC0000001',
          showOnPdf: true,
        );
        final gpayId = await db.financeDao.insertCashAccount(
          name: 'GPay Business',
          baseType: 'bank',
          accountSubtype: 'upi',
          openingBalance: 5000.0,
          openingBalanceDate: '2026-05-01',
          upiId: 'gpay@okaxis',
          upiName: 'Audit GPay',
          showOnPdf: true,
        );

        final pdfDetails = await db.financeDao.getPdfPaymentDetails();
        expect(pdfDetails['bankName'], 'ICICI Bank');
        expect(pdfDetails['upiId'], 'gpay@okaxis');

        // Verify exclusive flags in table.
        final refreshed = await db.financeDao.getCashAccounts();
        expect(refreshed.where((a) => a['accountSubtype'] == 'bank' && a['showOnPdf'] == 1).length, 1);
        expect(refreshed.where((a) => a['accountSubtype'] == 'upi' && a['showOnPdf'] == 1).length, 1);
        expect(refreshed.firstWhere((a) => a['id'] == hdfcAcct['id'])['showOnPdf'], 0);
        expect(refreshed.firstWhere((a) => a['id'] == iciciId)['showOnPdf'], 1);
        expect(refreshed.firstWhere((a) => a['id'] == gpayId)['showOnPdf'], 1);

        // Per-account openingBalanceDate filtering:
        // - ICICI opens 2026-06-01 (20000): expense on 2026-05-15 MUST be ignored; revenue on 2026-06-10 MUST count.
        // - GPay opens 2026-05-01 (5000): revenue on 2026-05-15 MUST count.
        await db.into(db.expenses).insert(ExpensesCompanion.insert(
          date: '2026-05-15',
          category: 'Fuel',
          amount: 4000.0,
          type: const Value('Expense'),
          accountType: const Value('bank'),
          cashAccountId: Value(iciciId),
        ));
        await db.into(db.expenses).insert(ExpensesCompanion.insert(
          date: '2026-06-10',
          category: 'Scrap',
          amount: 3000.0,
          type: const Value('Revenue'),
          accountType: const Value('bank'),
          cashAccountId: Value(iciciId),
        ));
        await db.into(db.expenses).insert(ExpensesCompanion.insert(
          date: '2026-05-15',
          category: 'Consulting',
          amount: 1500.0,
          type: const Value('Revenue'),
          accountType: const Value('bank'),
          cashAccountId: Value(gpayId),
        ));

        final bal2 = await db.financeDao.getCashBankBalances();
        expect((bal2['cash'] as num).toDouble(), closeTo(10000.0, 0.01));
        expect((bal2['bank'] as num).toDouble(), closeTo(50000.0 + 20000.0 + 3000.0, 0.01));
        expect((bal2['upi'] as num).toDouble(), closeTo(5000.0 + 1500.0, 0.01));
        expect((bal2['bankAndUpi'] as num).toDouble(), closeTo(79500.0, 0.01));
        expect((bal2['total'] as num).toDouble(), closeTo(89500.0, 0.01));

        // Bank->UPI transfer keeps bankAndUpi unchanged while shifting subtype totals.
        await db.into(db.expenses).insert(ExpensesCompanion.insert(
          date: '2026-06-15',
          category: 'ICICI Current -> GPay Business',
          amount: 2000.0,
          type: const Value('Transfer'),
          accountType: const Value('bank'),
          toAccountType: const Value('bank'),
          cashAccountId: Value(iciciId),
          toCashAccountId: Value(gpayId),
        ));
        final bal3 = await db.financeDao.getCashBankBalances();
        expect((bal3['bank'] as num).toDouble(), closeTo(71000.0, 0.01));
        expect((bal3['upi'] as num).toDouble(), closeTo(8500.0, 0.01));
        expect((bal3['bankAndUpi'] as num).toDouble(), closeTo(79500.0, 0.01));

        // Smart default priority: preferredId (matching baseType) > PDF-default bank > matching baseType > first.
        expect(
          DatabaseHelper.pickDefaultCashAccountId(refreshed, 'Bank', preferredId: gpayId),
          gpayId,
        );
        expect(
          DatabaseHelper.pickDefaultCashAccountId(refreshed, 'Bank', preferredId: cashAcct['id'] as int),
          iciciId, // cash preferredId ignored for Bank method -> picks PDF-default bank (ICICI)
        );
        expect(
          DatabaseHelper.pickDefaultCashAccountId(refreshed, 'Cash'),
          cashAcct['id'],
        );

        // Historical GL rebuild surfaces explicit 9999 variance (4000.00) when an expense predates
        // its bank account's openingBalanceDate — never silently plugged into 3000 Owner's Equity!
        final tbWithPreOpen = await ErpLedgerService.rebuildGeneralLedger(asOfDate: DateTime(2026, 5, 31));
        expect(tbWithPreOpen.isBalanced, isFalse);
        final suspense = tbWithPreOpen.rows.firstWhere((r) => r.code == '9999');
        expect(suspense.credit, closeTo(4000.0, 0.01));

        // Once only in-window entries remain, both historical and current GL snapshots balance to 0.00.
        await (db.delete(db.expenses)
              ..where((e) => e.date.equals('2026-05-15'))
              ..where((e) => e.cashAccountId.equals(iciciId)))
            .go();
        final tbHist = await ErpLedgerService.rebuildGeneralLedger(asOfDate: DateTime(2026, 5, 31));
        expect(tbHist.isBalanced, isTrue);
        final tbNow = await ErpLedgerService.rebuildGeneralLedger();
        expect(tbNow.isBalanced, isTrue);
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });
  });
}
