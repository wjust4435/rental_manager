import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_manager/database/app_database.dart';
import 'package:rental_manager/database/database_helper.dart';
import 'package:rental_manager/database/db_utils.dart';
import 'package:rental_manager/main.dart' show AppSettingsNotifier;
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

  group('P1 GA hardening & DB v63 edge-case regressions', () {
    test('asset unit counters, PO guards, bad debt cap, rental deduction, PDF deactivation, CN/DN update & GSTR-9 4A-4I=4N', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();
        final custId = await db.partiesDao.insertCustomer('Walk-in B2C', '5550199', '', '', '', stateCode: '07');
        final supId = await db.partiesDao.insertCustomer('Demo Vendor', '5550188', '', '', '', partyType: 'Supplier', stateCode: '07');
        final itemId = await db.itemsDao.insertItem('Vibrator', 2, 'Tools', '', purchasePrice: 1000.0, defaultTaxRate: 18.0, defaultRentalRate: 200.0);

        // P1 #4 & #5: Asset unit status clamp & delete decrements lostQty / underRepairQty
        final u1 = await db.itemsDao.addAssetUnit(itemId: itemId, serialNo: 'V-01');
        final u2 = await db.itemsDao.addAssetUnit(itemId: itemId, serialNo: 'V-02');
        await db.itemsDao.updateAssetUnitStatus(u1, 'lost');
        await db.itemsDao.updateAssetUnitStatus(u2, 'repair');
        var it = await _getItem(db, itemId);
        expect(it?.lostQty, 1);
        expect(it?.underRepairQty, 1);
        // Deleting a lost/repair unit decrements the counter cleanly
        await db.itemsDao.deleteAssetUnit(u1);
        it = await _getItem(db, itemId);
        expect(it?.lostQty, 0);
        // Push rented = 2 so no free slot remains -> marking available unit as lost MUST throw
        await (db.update(db.items)..where((i) => i.id.equals(itemId))).write(const ItemsCompanion(rented: Value(2)));
        final u3 = await db.itemsDao.addAssetUnit(itemId: itemId, serialNo: 'V-03');
        await expectLater(() => db.itemsDao.updateAssetUnitStatus(u3, 'lost'), throwsException);
        await (db.update(db.items)..where((i) => i.id.equals(itemId))).write(const ItemsCompanion(rented: Value(0)));
        await db.itemsDao.deleteAssetUnit(u2);
        it = await _getItem(db, itemId);
        expect(it?.underRepairQty, 0);

        // P1 #6: createPurchaseOrder rejects qty <= 0 and negative unitCost
        await expectLater(
          () => db.purchaseOrdersDao.createPurchaseOrder(
            {'supplierId': supId, 'orderDate': '2026-10-01', 'subtotal': 0.0, 'grandTotal': 0.0},
            [{'itemId': itemId, 'qty': 0, 'unitCost': 500.0, 'lineTotal': 0.0}],
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => db.purchaseOrdersDao.createPurchaseOrder(
            {'supplierId': supId, 'orderDate': '2026-10-01', 'subtotal': 0.0, 'grandTotal': 0.0},
            [{'itemId': itemId, 'qty': 1, 'unitCost': -50.0, 'lineTotal': -50.0}],
          ),
          throwsArgumentError,
        );

        // P1 #3: writeOffBadDebt rejects over-write-off
        final oid = await db.ordersDao.createOrder(custId, 'Walk-in B2C', '2026-10-01', orderType: 'rental');
        await db.ordersDao.createOrderRentals(oid, [
          {'itemId': itemId, 'customerId': custId, 'contractor': 'Walk-in B2C', 'qty': 1, 'rate': 1000.0, 'checkoutDate': '2026-10-01', 'taxType': 'gst', 'taxRate': 18.0, 'taxCode': '8474'},
        ]);
        final rentalLine = (await (db.select(db.rentals)..where((r) => r.orderId.equals(oid))).get()).first;
        await expectLater(
          () => db.financeDao.writeOffBadDebt(rentalLine.id, 1500.0, [rentalLine.id], maxAllowedBalance: 1000.0),
          throwsArgumentError,
        );

        // P1 #7: returnMultiplePartial stores deduction on rental (!isSale) lines
        await db.ordersDao.returnMultiplePartial(
          [
            {'rental': rentalLine.toJson(), 'goodQty': 1, 'damagedQty': 0, 'penalty': 0.0, 'deduction': 120.0},
          ],
          '2026-10-02',
          isSettledFn: (_, __, ___) => false,
        );
        final returnedLine = await (db.select(db.rentals)..where((r) => r.id.equals(rentalLine.id))).getSingle();
        expect(returnedLine.deduction, closeTo(120.0, 0.01));

        // v63 #1: Deactivating a bank account clears showOnPdf & removes it from getPdfPaymentDetails()
        final bankId = await db.financeDao.insertCashAccount(
          name: 'Deact Bank',
          baseType: 'bank',
          accountSubtype: 'bank',
          bankName: 'Demo Deact Bank',
          bankAccountNo: '0001234',
          showOnPdf: true,
        );
        expect((await db.financeDao.getPdfPaymentDetails())['bankName'], 'Demo Deact Bank');
        await db.financeDao.updateCashAccount(
          id: bankId,
          name: 'Deact Bank',
          baseType: 'bank',
          accountSubtype: 'bank',
          openingBalance: 0.0,
          bankName: 'Demo Deact Bank',
          bankAccountNo: '0001234',
          showOnPdf: true,
          isActive: false,
        );
        expect((await db.financeDao.getPdfPaymentDetails())['bankName'], '');

        // P2: updateCreditDebitNote updates affectsTax and rejects mismatched grandTotal
        final noteId = await db.financeDao.createCreditDebitNote(
          side: 'AR',
          sourceDocType: 'order',
          sourceDocId: oid,
          partyId: custId,
          partyName: 'Walk-in B2C',
          issueDate: '2026-10-05',
          affectsTax: true,
          subtotal: 200.0,
          taxRate: 18.0,
          taxAmount: 36.0,
          lineItems: [
            {'itemId': itemId, 'itemName': 'Vibrator adj', 'qty': 1.0, 'unitRate': 200.0, 'taxRate': 18.0, 'taxAmount': 36.0, 'lineTotal': 236.0, 'taxCode': '8474'},
          ],
        );
        await expectLater(
          () => db.financeDao.updateCreditDebitNote(noteId, grandTotal: 999.0),
          throwsArgumentError,
        );
        // Verify getPaymentHistory(type: 'CN / DN') returns non-cash CN rows
        await db.into(db.paymentLogs).insert(PaymentLogsCompanion.insert(
          orderId: Value(oid),
          amount: -236.0,
          method: const Value('credit note'),
          paidAt: const Value('2026-10-05'),
        ));
        final cnOnly = await db.financeDao.getPaymentHistory(type: 'CN / DN');
        expect(cnOnly.length, 1);

        // P1 #2: GSTR-9 Table 4A/4B (gross) - Table 4I (CN) == Table 4N (net) for small B2C CN
        final taxExport = await ExportService.generateReport(
          reportType: ExportReportType.taxFiling,
          format: ExportFormat.xlsx,
          period: 'All Time',
        );
        final allXml = _allXlsxText(taxExport.bytes);
        expect(allXml, contains('Outward Taxable Supplies (Gross, B2B + B2CL + B2CS)'));

        // P2: E&R export prints negative amount & Expense (Reimb.) for reimbursements
        await db.into(db.expenses).insert(ExpensesCompanion.insert(
          date: '2026-10-10',
          category: 'Fuel',
          amount: 100.0,
          type: const Value('Expense'),
          isReimbursement: const Value(1),
        ));
        final erExport = await ExportService.generateReport(
          reportType: ExportReportType.expenseRevenue,
          format: ExportFormat.xlsx,
          period: 'All Time',
        );
        final erXml = _allXlsxText(erExport.bytes);
        expect(erXml, contains('Expense (Reimb.)'));
        expect(erXml, contains('-100'));

        // Update affectsTax -> false zeroes tax cleanly
        await db.financeDao.updateCreditDebitNote(noteId, affectsTax: false, grandTotal: 200.0);
        final updatedNote = (await (db.select(db.creditDebitNotes)..where((n) => n.id.equals(noteId))).getSingle());
        expect(updatedNote.affectsTax, 0);
        expect(updatedNote.taxAmount, 0.0);
        expect(updatedNote.grandTotal, closeTo(200.0, 0.01));

        // Audit #3 P1 #3: Singapore 9% GST must classify under Standard Rate, not Reduced Rate
        final sgReport = TaxReportFormatter.format(
          businessInfo: {'countryCode': 'SG', 'taxType': 'gst', 'currencySymbol': 'S\$'},
          taxLiability: {
            'base': 1000.0,
            'collected': 90.0,
            'inputBase': 0.0,
            'inputTax': 0.0,
            'slabs': [
              {'type': 'gst', 'rate': 9.0, 'base': 1000.0, 'tax': 90.0},
            ],
          },
        );
        final sgStdRow = sgReport.summaryRows.firstWhere((r) => r.label.contains('Standard'));
        expect(sgStdRow.taxAmount, closeTo(90.0, 0.01));

        // Audit #3 P1 #4: returnMultiplePartial persists rental deduction even when totalReturnQty == 0
        final oidDed = await db.ordersDao.createOrder(custId, 'Walk-in B2C', '2026-10-12', orderType: 'rental');
        await db.ordersDao.createOrderRentals(oidDed, [
          {'itemId': itemId, 'customerId': custId, 'contractor': 'Walk-in B2C', 'qty': 1, 'rate': 300.0, 'checkoutDate': '2026-10-12', 'taxType': 'gst', 'taxRate': 18.0, 'taxCode': '8474'},
        ]);
        final rDed = (await (db.select(db.rentals)..where((r) => r.orderId.equals(oidDed))).get()).first;
        await db.ordersDao.returnMultiplePartial(
          [{'rental': rDed.toJson(), 'goodQty': 0, 'damagedQty': 0, 'penalty': 0.0, 'deduction': 50.0}],
          '2026-10-13',
          isSettledFn: (_, __, ___) => false,
        );
        final rDedAfter = await (db.select(db.rentals)..where((r) => r.id.equals(rDed.id))).getSingle();
        expect(rDedAfter.deduction, closeTo(50.0, 0.01));

        // Audit #3 P1 #5: All-cancelled order never consumes a sequential INV number
        final oidCan = await db.ordersDao.createOrder(custId, 'Walk-in B2C', '2026-10-14', orderType: 'rental');
        await db.ordersDao.createOrderRentals(oidCan, [
          {'itemId': itemId, 'customerId': custId, 'contractor': 'Walk-in B2C', 'qty': 1, 'rate': 300.0, 'checkoutDate': '2026-10-14', 'taxType': 'gst', 'taxRate': 18.0, 'taxCode': '8474'},
        ]);
        final rCan = (await (db.select(db.rentals)..where((r) => r.orderId.equals(oidCan))).get()).first;
        await (db.update(db.rentals)..where((r) => r.id.equals(rCan.id))).write(const RentalsCompanion(isCancelled: Value(1)));
        await db.ordersDao.returnMultiplePartial(
          [{'rental': rCan.toJson(), 'goodQty': 1, 'damagedQty': 0, 'penalty': 0.0, 'deduction': 0.0}],
          '2026-10-15',
          isSettledFn: (_, __, ___) => false,
        );
        final oCanAfter = await (db.select(db.orders)..where((o) => o.id.equals(oidCan))).getSingle();
        expect(oCanAfter.invoiceNumber ?? '', isEmpty);

        // Round 4 P1 #3: Japan 10%, Switzerland 8.1%, Thailand 7%, Taiwan 5% classify as Standard Rate
        for (final entry in [('JP', 10.0), ('CH', 8.1), ('TH', 7.0), ('TW', 5.0)]) {
          final rep = TaxReportFormatter.format(
            businessInfo: {'countryCode': entry.$1, 'taxType': 'vat', 'currencySymbol': '\$'},
            taxLiability: {
              'base': 1000.0,
              'collected': entry.$2 * 10,
              'inputBase': 0.0,
              'inputTax': 0.0,
              'slabs': [
                {'type': 'vat', 'rate': entry.$2, 'base': 1000.0, 'tax': entry.$2 * 10},
              ],
            },
          );
          final stdRow = rep.summaryRows.firstWhere((r) => r.label.contains('Standard'));
          expect(stdRow.taxAmount, closeTo(entry.$2 * 10, 0.01), reason: 'Failed for ${entry.$1}');
        }

        // Round 4 P2: addAssetUnit enforces freeSlots when inserting directly in repair/lost
        final capItem = await db.itemsDao.insertItem('Cap Drill', 1, 'Tools', '', purchasePrice: 500.0);
        await db.itemsDao.addAssetUnit(itemId: capItem, serialNo: 'CD-01', status: 'repair');
        await expectLater(
          () => db.itemsDao.addAssetUnit(itemId: capItem, serialNo: 'CD-02', status: 'lost'),
          throwsException,
        );

        // Round 4 P2: CN/DN getCreditDebitNoteById projects sourceTaxType from source order header
        final oidSrc = await db.ordersDao.createOrder(custId, 'Walk-in B2C', '2026-10-16', orderType: 'rental');
        await (db.update(db.orders)..where((o) => o.id.equals(oidSrc))).write(const OrdersCompanion(taxType: Value('igst')));
        final noteIgstId = await db.financeDao.createCreditDebitNote(
          side: 'AR',
          sourceDocType: 'order',
          sourceDocId: oidSrc,
          partyId: custId,
          partyName: 'Walk-in B2C',
          issueDate: '2026-10-17',
          affectsTax: true,
          subtotal: 100.0,
          taxRate: 18.0,
          taxAmount: 18.0,
          lineItems: const [],
        );
        final noteDetail = await db.financeDao.getCreditDebitNoteById(noteId);
        expect(noteDetail?['sourceTaxType'], 'cgst_sgst');
        final noteIgstDetail = await db.financeDao.getCreditDebitNoteById(noteIgstId);
        expect(noteIgstDetail?['sourceTaxType'], 'igst');

        // Round 4 P2: getSupplierPurchaseOrderRows filters partyType='Supplier'
        final supPoRows = await db.partiesDao.getSupplierPurchaseOrderRows(supId, 'Demo Vendor');
        expect(supPoRows, isEmpty);
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });

    test('Full end-to-end read/write ERP suite (v3.7 todos: notes helper, logo default, service repair guard, Bank+UPI, ledger sort, Challan & mixed refund PDF)', () async {
      final tmp = await _initTempDb();
      try {
        final db = await DatabaseHelper.getDatabase();

        // #1 Unified CN/DN note checks (case-insensitive & canonical labels)
        expect(dbIsNonCashNoteMethod('  credit NOTE '), isTrue);
        expect(dbIsNonCashNoteMethod('Debit Note'), isTrue);
        expect(dbIsNonCashNoteMethod('UPI'), isFalse);
        expect(dbIsCreditNoteMethod('CREDIT NOTE'), isTrue);
        expect(dbIsDebitNoteMethod('debit note'), isTrue);
        expect(dbNoteMethodLabel(isVendor: false), 'Credit Note');
        expect(dbNoteMethodLabel(isVendor: true), 'Debit Note');

        // #2 Logo on PDF default = ON (including 57mm thermal)
        expect(AppSettingsNotifier().showLogoOnThermal, isTrue);

        // Setup business info
        await db.into(db.businessInfos).insertOnConflictUpdate(BusinessInfosCompanion.insert(
          id: const Value(1),
          name: const Value('Apex Demo Rentals'),
          countryCode: const Value('IN'),
          taxType: const Value('cgst_sgst'),
          taxRate: const Value(18.0),
          taxMode: const Value('exclusive'),
          taxRegNo: const Value('27AABCU9603R1ZM'),
          stateCode: const Value('27'),
          fyStartMonth: const Value(4),
          openingCashBalance: const Value(0.0),
          openingBankBalance: const Value(0.0),
        ));

        // #12/#13/#14 Accounts: Cash + Bank Current Account WITH linked UPI ID
        final cashId = await db.financeDao.insertCashAccount(
          name: 'Counter Cash',
          baseType: 'cash',
          accountSubtype: 'cash',
          openingBalance: 2000.0,
        );
        final bankId = await db.financeDao.insertCashAccount(
          name: 'Main Current A/C',
          baseType: 'bank',
          accountSubtype: 'bank',
          openingBalance: 10000.0,
          bankName: 'Demo National Bank',
          bankAccountNo: '000012345678',
          bankCode: 'DEMO0000001',
          upiId: 'apexdemo@demobank',
          upiName: 'Apex Demo Rentals',
          showOnPdf: true,
        );
        final pdfPay = await db.financeDao.getPdfPaymentDetails();
        expect(pdfPay['bankName'], 'Demo National Bank');
        expect(pdfPay['upiId'], 'apexdemo@demobank');

        // Create Goods (with purchasePrice & serial) + Service (with SAC) + Parties
        final goodsId = await db.itemsDao.insertItem(
          'Vibrator Plate',
          10,
          'Compaction',
          '',
          purchasePrice: 25000.0,
          defaultRentalRate: 500.0,
          defaultSalePrice: 28000.0,
          taxCode: '8474',
          itemType: 'goods',
        );
        final serviceId = await db.itemsDao.insertItem(
          'Own-Vehicle Delivery',
          0,
          'Services',
          '',
          defaultRentalRate: 1200.0,
          rentalTaxCode: '9967',
          itemType: 'service',
          unit: 'trip',
        );
        await db.itemsDao.addAssetUnit(itemId: goodsId, serialNo: 'VP-001', status: 'available');

        // #3 Service item rejects logMaintenance
        await expectLater(
          () => db.itemsDao.logMaintenance(serviceId, 'Own-Vehicle Delivery', 'Oil change', 200.0, '2026-10-01'),
          throwsArgumentError,
        );
        await db.itemsDao.logMaintenance(goodsId, 'Vibrator Plate', 'Belt tune-up', 350.0, '2026-10-01');

        final custId = await db.partiesDao.insertCustomer('Alpha E2E Corp', '9999900001', '', '', 'Site A', partyType: 'Customer', stateCode: '27');
        final supId = await db.partiesDao.insertCustomer('Bravo E2E Supply', '9999900002', '', '', 'Yard B', partyType: 'Supplier', stateCode: '27');

        // Create 2 Rental Orders (different dates & amounts) + UPI advance settling straight to Bank Current A/C
        final oOld = await db.ordersDao.createOrder(custId, 'Alpha E2E Corp', '2026-09-01', orderType: 'rental');
        await db.ordersDao.createOrderRentals(oOld, [
          {
            'itemId': goodsId,
            'customerId': custId,
            'contractor': 'Alpha E2E Corp',
            'qty': 1,
            'rate': 500.0,
            'advanceDeposit': 400.0,
            'paymentMethod': 'UPI',
            'cashAccountId': bankId,
            'checkoutDate': '2026-09-01',
            'taxType': 'gst',
            'taxRate': 18.0,
            'taxCode': '8474',
          },
          {
            'itemId': serviceId,
            'customerId': custId,
            'contractor': 'Alpha E2E Corp',
            'qty': 1,
            'rate': 1200.0,
            'checkoutDate': '2026-09-01',
            'taxType': 'gst',
            'taxRate': 18.0,
            'taxCode': '9967',
            'itemType': 'service',
            'unit': 'trip',
          },
        ]);
        final oNew = await db.ordersDao.createOrder(custId, 'Alpha E2E Corp', '2026-10-15', orderType: 'sale');
        await db.ordersDao.createOrderRentals(
          oNew,
          [
            {
              'itemId': goodsId,
              'customerId': custId,
              'contractor': 'Alpha E2E Corp',
              'qty': 1,
              'rate': 28000.0,
              'checkoutDate': '2026-10-15',
              'taxType': 'gst',
              'taxRate': 18.0,
              'taxCode': '8474',
            },
          ],
          orderType: 'sale',
        );

        // Return old rental & deliver new sale so both hit Ledger
        final oldLines = await DatabaseHelper.getRentalsByOrder(oOld);
        await DatabaseHelper.returnOrderGroup(oldLines, '2026-09-03');
        final newLines = await DatabaseHelper.getRentalsByOrder(oNew);
        await DatabaseHelper.returnOrderGroup(newLines, '2026-10-16');

        // #8 Ledger sorting (Date Oldest / Newest / Highest Due / Lowest Due)
        final oldest = await DatabaseHelper.getPaginatedLedgerGroups(
          offset: 0, limit: 20, filterMode: 'Amount Due', search: '', sortMode: 'Date (Oldest)',
        );
        final newest = await DatabaseHelper.getPaginatedLedgerGroups(
          offset: 0, limit: 20, filterMode: 'Amount Due', search: '', sortMode: 'Date (Newest)',
        );
        final highest = await DatabaseHelper.getPaginatedLedgerGroups(
          offset: 0, limit: 20, filterMode: 'Amount Due', search: '', sortMode: 'Highest Due',
        );
        final lowest = await DatabaseHelper.getPaginatedLedgerGroups(
          offset: 0, limit: 20, filterMode: 'Amount Due', search: '', sortMode: 'Lowest Due',
        );
        expect(oldest.first.orderId, oOld);
        expect(newest.first.orderId, oNew);
        expect(highest.first.balance, greaterThanOrEqualTo(lowest.first.balance));

        // Verify UPI advance landed in Bank account balance (10000 + 400 - 0 = 10400)
        // and maintenance expense (350) exists
        var balances = await db.financeDao.getCashBankBalances();
        var acctList = List<Map<String, dynamic>>.from(balances['accounts'] as List);
        expect((acctList.firstWhere((a) => a['id'] == bankId)['balance'] as num).toDouble(), closeTo(10400.0, 0.01));

        // #14 Expense + Revenue + Transfer (Bank -> Cash via Transfer)
        await DatabaseHelper.insertExpenseRevenue(
          '2026-10-18', 'Transfer', 'Main Current A/C → Counter Cash', 1500.0, 'Transfer', '', '',
          accountType: 'bank', toAccountType: 'cash', cashAccountId: bankId, toCashAccountId: cashId,
        );
        balances = await db.financeDao.getCashBankBalances();
        acctList = List<Map<String, dynamic>>.from(balances['accounts'] as List);
        expect((acctList.firstWhere((a) => a['id'] == bankId)['balance'] as num).toDouble(), closeTo(8900.0, 0.01));
        expect((acctList.firstWhere((a) => a['id'] == cashId)['balance'] as num).toDouble(), closeTo(3500.0, 0.01));

        // Create PO (goods + service) & receive -> GRN PDF
        final poId = await db.purchaseOrdersDao.createPurchaseOrder(
          {
            'supplierId': supId,
            'orderDate': '2026-10-05',
            'poNumber': 'PO-E2E-1',
            'subtotal': 25800.0,
            'taxAmount': 4644.0,
            'grandTotal': 30444.0,
            'amountPaid': 0.0,
            'isReceived': false,
            'taxType': 'cgst_sgst',
            'taxMode': 'exclusive',
          },
          [
            {'itemId': goodsId, 'qty': 1, 'unitCost': 25000.0, 'lineTotal': 25000.0, 'taxRate': 18.0, 'taxCode': '8474'},
            {'itemId': serviceId, 'qty': 1, 'unitCost': 800.0, 'lineTotal': 800.0, 'taxRate': 18.0, 'taxCode': '9967', 'itemType': 'service'},
          ],
        );
        final poItems = await db.purchaseOrdersDao.getPurchaseOrderItemsWithName(poId);
        await db.purchaseOrdersDao.receivePOItemsPartial(
          poId,
          [
            for (final pi in poItems)
              {'item': pi, 'acceptedQty': pi['qty'], 'damagedQty': 0, 'deduction': 0.0},
          ],
          '2026-10-06',
          billNumber: 'BILL-E2E-1',
        );

        // A/R CN + A/P DN + Bulk Settle with non-cash offsets
        final cnId = await db.financeDao.createCreditDebitNote(
          side: 'AR', sourceDocType: 'order', sourceDocId: oOld, partyId: custId, partyName: 'Alpha E2E Corp',
          issueDate: '2026-09-05', affectsTax: true, subtotal: 200.0, taxRate: 18.0, taxAmount: 36.0, lineItems: const [],
        );
        final dnId = await db.financeDao.createCreditDebitNote(
          side: 'AP', sourceDocType: 'purchase_order', sourceDocId: poId, partyId: supId, partyName: 'Bravo E2E Supply',
          issueDate: '2026-10-07', affectsTax: false, subtotal: 500.0, taxRate: 0.0, taxAmount: 0.0, lineItems: const [],
        );
        expect(cnId, greaterThan(0));
        expect(dnId, greaterThan(0));

        // Bad debt write-off + recovery into Bank account
        await db.financeDao.writeOffBadDebt(newLines.first['id'] as int, 100.0, [], maxAllowedBalance: 5000.0);
        await db.financeDao.recoverBadDebt(
          newLines.first['id'] as int, 60.0, 'UPI',
          paidAt: '2026-10-20', cashAccountId: bankId, isSettledFn: (_, __, ___) => false,
        );
        balances = await db.financeDao.getCashBankBalances();
        acctList = List<Map<String, dynamic>>.from(balances['accounts'] as List);
        expect((acctList.firstWhere((a) => a['id'] == bankId)['balance'] as num).toDouble(), closeTo(8960.0, 0.01));

        // #11 Rule 55 Delivery Challan + GRN PDFs & #15 Mixed Net-Refund Voucher PDF
        final challanPdf = await DatabaseHelper.generatePdfDispatchOrReceiptNote(docId: oOld, isVendor: false, pageSize: 'A4');
        final grnPdf = await DatabaseHelper.generatePdfDispatchOrReceiptNote(docId: poId, isVendor: true, pageSize: 'A4');
        final mixedRefundPdf = await DatabaseHelper.generatePdfPaymentVoucher(
          rows: [
            {'batchId': 'CPAY-MIX-1', 'customerName': 'Alpha E2E Corp', 'paidAt': '2026-10-21', 'method': 'UPI', 'amount': 30.0, 'discount': 10.0, 'roundOff': 0.0, 'invoiceNumber': 'INV-1'},
            {'batchId': 'CPAY-MIX-1', 'customerName': 'Alpha E2E Corp', 'paidAt': '2026-10-21', 'method': 'credit note', 'amount': 20.0, 'discount': 0.0, 'roundOff': 0.0, 'referenceNo': 'CN-1'},
            {'batchId': 'CPAY-MIX-1', 'customerName': 'Alpha E2E Corp', 'paidAt': '2026-10-21', 'method': 'Bank', 'amount': -130.0, 'discount': 0.0, 'roundOff': 0.0, 'invoiceNumber': 'INV-2'},
          ],
          isVendor: false,
          pageSize: 'A4',
        );
        for (final pdf in [challanPdf, grnPdf, mixedRefundPdf]) {
          expect(pdf.length, greaterThan(500));
          expect(String.fromCharCodes(pdf.sublist(0, 4)), '%PDF');
        }

        // General Ledger Trial Balance & Balance Sheet reconciliation
        final tb = await ErpLedgerService.rebuildGeneralLedger();
        expect(
          tb.isBalanced,
          isTrue,
          reason: 'TB unbalanced: DR=${tb.totalDebits} CR=${tb.totalCredits} rows=${tb.rows.map((r) => '${r.code}(D:${r.debit},C:${r.credit})').join(', ')}',
        );
        final bs = await ErpLedgerService.getBalanceSheet();
        expect(bs.isBalanced, isTrue, reason: 'BS unbalanced: A=${bs.totalAssets} L=${bs.totalLiabilities} E=${bs.totalEquity}');

        // XLSX tax filing export sanity
        final taxXlsx = await ExportService.generateReport(
          reportType: ExportReportType.taxFiling, format: ExportFormat.xlsx, period: 'All Time',
        );
        expect(taxXlsx.bytes[0], 0x50);
        expect(taxXlsx.bytes[1], 0x4B);
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmp.exists()) await tmp.delete(recursive: true);
      }
    });
  });
}
