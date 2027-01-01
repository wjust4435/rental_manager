//---------------------------------------------------------------------
// Rental ERP — Full Sandbox End-to-End Integration Suite
// Runs identically on Android Phone, Android Tablet, and Windows Desktop.
// Uses an isolated throwaway DB (`e2e_sandbox_test.db`) and restores the
// original active DB preference on teardown — safe against live user data.
//
// Run on any connected target:
//   flutter test integration_test/full_erp_e2e_test.dart -d <phone>
//   flutter test integration_test/full_erp_e2e_test.dart -d emulator-5554
//   flutter test integration_test/full_erp_e2e_test.dart -d windows
//---------------------------------------------------------------------

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rental_manager/database/database_helper.dart';
import 'package:rental_manager/main.dart' as app;
import 'package:rental_manager/services/backup_service.dart';
import 'package:rental_manager/services/erp_ledger_service.dart';
import 'package:rental_manager/services/export_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _sandboxDbFile = 'e2e_sandbox_test.db';

Future<void> _deleteDbFile(String dbFileName) async {
  final docs = await getApplicationDocumentsDirectory();
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final f = File('${docs.path}/$dbFileName$suffix');
    if (await f.exists()) {
      try {
        await f.delete();
      } catch (_) {}
    }
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> checkNoError(WidgetTester tester, String step) async {
    final err = tester.takeException();
    expect(err, isNull, reason: 'Exception/overflow at step: $step -> $err');
  }

  Future<void> switchToSandboxDb(SharedPreferences prefs) async {
    await DatabaseHelper.closeDatabase();
    await _deleteDbFile(_sandboxDbFile);
    await prefs.setString('active_db_file', _sandboxDbFile);
    await prefs.setString('display_name_$_sandboxDbFile', 'E2E Sandbox');
    // Force DatabaseHelper to open the fresh sandbox DB immediately.
    await DatabaseHelper.getDatabase();
  }

  Future<void> restoreOriginalDb(
    SharedPreferences prefs,
    String? origDbFile,
  ) async {
    await DatabaseHelper.closeDatabase();
    await _deleteDbFile(_sandboxDbFile);
    if (origDbFile != null && origDbFile.isNotEmpty) {
      await prefs.setString('active_db_file', origDbFile);
    } else {
      await prefs.remove('active_db_file');
    }
    await prefs.remove('display_name_$_sandboxDbFile');
  }

  Future<void> navigateToScreen(
    WidgetTester tester, {
    required IconData icon,
    required String label,
    required String name,
    bool scrollDrawer = false,
  }) async {
    // 1. Desktop persistent sidebar (>= 1200 dp) or Tablet icon rail (680-1199 dp)
    final drawerScaffold = find.byType(Drawer);
    final hasBottomNav = find.byType(NavigationBar).evaluate().isNotEmpty;

    if (!hasBottomNav) {
      // Adaptive Tablet Rail / Desktop Sidebar mode.
      final byTooltip = find.byTooltip(label);
      final byText = find.text(label);
      if (byText.evaluate().isNotEmpty) {
        await tester.ensureVisible(byText.first);
        await tester.tap(byText.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await checkNoError(tester, 'Sidebar -> $name');
        return;
      }
      if (byTooltip.evaluate().isNotEmpty) {
        await tester.ensureVisible(byTooltip.first);
        await tester.tap(byTooltip.first);
        await tester.pumpAndSettle(const Duration(seconds: 1));
        await checkNoError(tester, 'Rail -> $name');
        return;
      }
      // Fallback: open full drawer from top bar on tablet portrait/landscape.
      final openMenuBtn = find.byTooltip('Open full menu');
      if (openMenuBtn.evaluate().isNotEmpty) {
        await tester.tap(openMenuBtn.first);
        await tester.pumpAndSettle(const Duration(milliseconds: 500));
      }
    } else {
      // Phone mode: open navigation drawer.
      final drawerBtn = find.byTooltip('Open navigation menu');
      if (drawerBtn.evaluate().isNotEmpty) {
        await tester.tap(drawerBtn.first);
      } else {
        await tester.tap(find.byIcon(Icons.menu).first);
      }
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
    }

    if (drawerScaffold.evaluate().isNotEmpty) {
      if (scrollDrawer) {
        final drawerList = find.descendant(
          of: drawerScaffold.first,
          matching: find.byType(ListView),
        );
        if (drawerList.evaluate().isNotEmpty) {
          await tester.drag(drawerList.first, const Offset(0, -320));
          await tester.pumpAndSettle(const Duration(milliseconds: 400));
        }
      }
      final target = find.descendant(
        of: drawerScaffold.first,
        matching: find.byIcon(icon),
      );
      expect(target, findsWidgets, reason: 'Drawer icon missing for $name');
      await tester.ensureVisible(target.first);
      await tester.tap(target.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await checkNoError(tester, 'Drawer -> $name');
    } else {
      fail('Could not locate navigation entry for $name ($label)');
    }
  }

  Future<void> switchAllTabs(WidgetTester tester, String screenName) async {
    final tabBar = find.byType(TabBar);
    if (tabBar.evaluate().isNotEmpty) {
      final tabs = find.descendant(
        of: tabBar.first,
        matching: find.byType(Tab),
      );
      final count = tabs.evaluate().length;
      for (int i = 0; i < count; i++) {
        await tester.tap(tabs.at(i));
        await tester.pumpAndSettle(const Duration(milliseconds: 600));
        await checkNoError(tester, '$screenName tab #$i');
      }
    }
  }

  Future<void> popIfPhone(WidgetTester tester, String from) async {
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    if (nav.canPop()) {
      nav.pop();
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      await checkNoError(tester, 'Pop $from');
    }
  }

  testWidgets('Full Rental ERP E2E lifecycle (CRUD + CPA + PDF + Backup + UI)',
      (tester) async {
    final origErrorWidgetBuilder = ErrorWidget.builder;
    final prefs = await SharedPreferences.getInstance();
    final origDbFile = prefs.getString('active_db_file');
    final origFontSize = prefs.getDouble('font_size_scale');

    await switchToSandboxDb(prefs);
    addTearDown(() async {
      ErrorWidget.builder = origErrorWidgetBuilder;
      if (origFontSize != null) {
        await prefs.setDouble('font_size_scale', origFontSize);
      }
      await restoreOriginalDb(prefs, origDbFile);
    });

    // =========================================================================
    // PHASE 1: BUSINESS SETUP, PARTIES, INVENTORY (CORE MASTER DATA)
    // =========================================================================
    await DatabaseHelper.saveBusinessInfo(
      'E2E Test Rentals Pvt Ltd',
      '+91 90000 00001',
      '',
      'e2e@testrentals.local',
      '100 Test Park, New Delhi',
      'e2etest@upi',
      'E2E Test Rentals',
      taxProfile: 'GST 18%',
      taxType: 'gst',
      taxRate: 18.0,
      taxMode: 'exclusive',
      taxRegNo: '07AAATE1234E1Z5',
      stateCode: '07',
      countryCode: 'IN',
      openingCashBalance: 10000.0,
      openingBankBalance: 25000.0,
      openingBalanceDate: '2026-01-01',
      enableRcm: 1,
      b2clThreshold: 5000.0,
    );
    final biz = await DatabaseHelper.getBusinessInfo();
    expect(biz['name'], equals('E2E Test Rentals Pvt Ltd'));
    expect(biz['stateCode'], equals('07'));
    expect(biz['enableRcm'], equals(1));
    expect((biz['b2clThreshold'] as num).toDouble(), closeTo(5000.0, 0.01));

    final custAId = await DatabaseHelper.insertCustomer(
      'E2E Alpha Builders',
      '9811100001',
      '',
      'alpha@e2e.local',
      'Plot 1, Delhi',
      partyType: 'Customer',
      taxRegNo: '07ABCDE1234F1Z5',
      stateCode: '07',
    );
    final custBId = await DatabaseHelper.insertCustomer(
      'E2E Beta Projects',
      '9811100002',
      '',
      'beta@e2e.local',
      'Sector 5, Gurugram',
      partyType: 'Customer',
      stateCode: '06',
    );
    final supId = await DatabaseHelper.insertCustomer(
      'E2E Prime Suppliers',
      '9822200001',
      '',
      'prime@e2e.local',
      'Okhla Yard, Delhi',
      partyType: 'Supplier',
      taxRegNo: '07SUPPL1234F1Z5',
      stateCode: '07',
    );
    expect(custAId, greaterThan(0));
    expect(custBId, greaterThan(0));
    expect(supId, greaterThan(0));

    final customers = await DatabaseHelper.getCustomers(partyType: 'Customer');
    final suppliers = await DatabaseHelper.getCustomers(partyType: 'Supplier');
    expect(customers.length, equals(2));
    expect(suppliers.length, equals(1));

    await DatabaseHelper.insertItem(
      'E2E Scaffolding Frame',
      20,
      'Scaffolding',
      'E2E test rental & sale frame',
      purchasePrice: 400.0,
      defaultTaxRate: 18.0,
      taxCode: '9973',
      billingUnit: 'day',
      unit: 'set',
      defaultRentalRate: 100.0,
      defaultSalePrice: 1000.0,
    );
    await DatabaseHelper.insertItem(
      'E2E Concrete Mixer',
      5,
      'Machinery',
      'E2E test heavy mixer',
      purchasePrice: 15000.0,
      defaultTaxRate: 18.0,
      taxCode: '8474',
      billingUnit: 'day',
      unit: 'unit',
      defaultRentalRate: 600.0,
    );
    final items = await DatabaseHelper.getItems();
    expect(items.length, equals(2));
    final frameItem = items.firstWhere((i) => i['name'] == 'E2E Scaffolding Frame');
    final frameId = frameItem['id'] as int;
    final mixerItem = items.firstWhere((i) => i['name'] == 'E2E Concrete Mixer');
    final mixerId = mixerItem['id'] as int;

    // =========================================================================
    // PHASE 2: A/R RENTAL ORDER -> PARTIAL RETURN -> FINAL RETURN -> CPAY
    // =========================================================================
    final db = await DatabaseHelper.getDatabase();
    final rentalOrderId = await DatabaseHelper.createOrder(
      custAId,
      'E2E Alpha Builders',
      '2026-12-01T10:00:00',
      taxModeOverride: 'exclusive',
      orderType: 'rental',
    );
    await DatabaseHelper.createOrderRentals(
      rentalOrderId,
      [
        {
          'itemId': frameId,
          'qty': 4,
          'rate': 100.0,
          'advanceDeposit': 200.0,
          'paymentMethod': 'Cash',
          'checkoutDate': '2026-12-01T10:00:00',
          'contractor': 'E2E Alpha Builders',
          'customerId': custAId,
          'taxType': 'gst',
          'taxRate': 18.0,
          'taxMode': 'exclusive',
        }
      ],
      orderType: 'rental',
    );
    // Rental advance must be tagged as security deposit liability.
    expect(await DatabaseHelper.getSecurityDepositsHeld(), closeTo(200.0, 0.01));

    // Partial return of 2 units on day 4 (Dec 5).
    final initialRentalRows = await DatabaseHelper.getRentalsByOrder(rentalOrderId);
    expect(initialRentalRows.length, equals(1));
    await DatabaseHelper.returnMultiplePartial(
      [
        {'rental': initialRentalRows.first, 'goodQty': 2, 'damagedQty': 0}
      ],
      '2026-12-05T10:00:00',
    );
    final splitRows = await DatabaseHelper.getRentalsByOrder(rentalOrderId);
    expect(splitRows.length, equals(2));

    // Final return of remaining 2 units on day 6 (Dec 7).
    final openRows = splitRows.where((r) => (r['returned'] as int? ?? 0) == 0).toList();
    expect(openRows.length, equals(1));
    await DatabaseHelper.returnOrderGroup(openRows, '2026-12-07T10:00:00');

    final rentalHist = await DatabaseHelper.getCustomerRentalHistory(custAId, 'E2E Alpha Builders');
    expect(rentalHist.length, equals(1));
    final rentalGrp = rentalHist.first;
    expect(rentalGrp.isFullyReturned, isTrue);
    final rentalBal = rentalGrp.balance;
    expect(rentalBal, greaterThan(0.0));

    // Settle remaining balance via single CPAY payment.
    final rentalFirstId = rentalGrp.fallbackId ?? (rentalGrp.items.first['id'] as int);
    final payLogId = await DatabaseHelper.addPaymentToRentalGroup(
      rentalFirstId,
      rentalBal,
      true,
      rentalGrp.items.map((r) => r['id'] as int).toList(),
      paymentMethod: 'Bank',
      paidAt: '2026-12-08T10:00:00',
    );
    expect(payLogId, isNotNull);
    final cpayLogs = await DatabaseHelper.getPaymentHistory(search: 'E2E Alpha Builders');
    expect(cpayLogs.any((l) => (l['batchId'] as String? ?? '').startsWith('CPAY-')), isTrue);
    expect(await DatabaseHelper.getCustomerOwedBalance(custAId, 'E2E Alpha Builders'), closeTo(0.0, 0.01));

    // =========================================================================
    // PHASE 3: A/R DIRECT SALE ORDER + COGS + UNPAID CREDIT NOTE (CN-) OFFSET
    // =========================================================================
    final saleOrderId = await DatabaseHelper.createOrder(
      custBId,
      'E2E Beta Projects',
      '2026-12-10T10:00:00',
      taxModeOverride: 'exclusive',
      orderType: 'sale',
    );
    await DatabaseHelper.createOrderRentals(
      saleOrderId,
      [
        {
          'itemId': frameId,
          'qty': 2,
          'rate': 1000.0,
          'advanceDeposit': 500.0,
          'paymentMethod': 'Bank',
          'checkoutDate': '2026-12-10T10:00:00',
          'contractor': 'E2E Beta Projects',
          'customerId': custBId,
          'taxType': 'gst',
          'taxRate': 18.0,
          'taxMode': 'exclusive',
        }
      ],
      orderType: 'sale',
    );
    // Direct sale advance is 'payment' (not 'deposit'), so deposits stay 200.
    expect(await DatabaseHelper.getSecurityDepositsHeld(), closeTo(200.0, 0.01));

    final saleRows = await DatabaseHelper.getRentalsByOrder(saleOrderId);
    await DatabaseHelper.returnOrderGroup(saleRows, '2026-12-10T12:00:00');
    final deliveredSale = (await DatabaseHelper.getRentalsByOrder(saleOrderId)).first;
    expect((deliveredSale['costBasis'] as num).toDouble(), closeTo(400.0, 0.01));

    // Issue Credit Note (₹200 + 18% GST = ₹236) against Beta's sale invoice.
    final cnId = await DatabaseHelper.createCreditDebitNote(
      side: 'AR',
      sourceDocType: 'order',
      sourceDocId: saleOrderId,
      partyId: custBId,
      partyName: 'E2E Beta Projects',
      issueDate: '2026-12-11',
      status: 'issued',
      reasonCode: 'Price Adjustment',
      affectsTax: true,
      subtotal: 200.0,
      taxRate: 18.0,
      taxAmount: 36.0,
      autoAllocateCap: 236.0,
      notes: 'E2E CN offset test',
    );
    expect(cnId, greaterThan(0));
    // Sale grand total = 2000 + 360 = 2360; paid 500; CN 236 -> owed 1624.
    expect(await DatabaseHelper.getCustomerOwedBalance(custBId, 'E2E Beta Projects'), closeTo(1624.0, 0.01));

    // =========================================================================
    // PHASE 4: A/P PURCHASE ORDER -> PARTIAL RECEIVE -> SPAY -> DEBIT NOTE
    // =========================================================================
    final poId = await DatabaseHelper.createPurchaseOrder(
      {
        'supplierId': supId,
        'orderDate': '2026-12-09T10:00:00',
        'orderType': 'purchase',
        'isReceived': false,
        'subtotal': 1500.0,
        'taxAmount': 270.0,
        'grandTotal': 1770.0,
        'amountPaid': 400.0,
        'paymentMethod': 'Bank',
        'taxType': 'gst',
        'taxMode': 'exclusive',
      },
      [
        {
          'itemId': frameId,
          'qty': 5,
          'unitCost': 300.0,
          'taxRate': 18.0,
          'taxType': 'gst',
          'taxMode': 'exclusive',
        }
      ],
    );
    expect(poId, greaterThan(0));

    final poItems = await db.purchaseOrdersDao.getPurchaseOrderItemsWithName(poId);
    expect(poItems.length, equals(1));
    final poItem = poItems.first;

    // Partial receive (2 of 5), then remaining (3 of 5).
    await DatabaseHelper.receivePOItemsPartial(
      poId,
      [
        {'item': poItem, 'acceptedQty': 2, 'damagedQty': 0}
      ],
      '2026-12-10T10:00:00',
      billNumber: 'V-E2E-1',
    );
    await DatabaseHelper.receivePOItemsPartial(
      poId,
      [
        {'item': poItem, 'acceptedQty': 3, 'damagedQty': 0}
      ],
      '2026-12-11T10:00:00',
      billNumber: 'V-E2E-1',
    );

    // Issue Debit Note (₹100 + 18% GST = ₹118) against the PO.
    final dnId = await DatabaseHelper.createCreditDebitNote(
      side: 'AP',
      sourceDocType: 'purchase_order',
      sourceDocId: poId,
      partyId: supId,
      partyName: 'E2E Prime Suppliers',
      issueDate: '2026-12-12',
      status: 'issued',
      reasonCode: 'Damaged Goods',
      affectsTax: true,
      subtotal: 100.0,
      taxRate: 18.0,
      taxAmount: 18.0,
      autoAllocateCap: 118.0,
      notes: 'E2E DN offset test',
    );
    expect(dnId, greaterThan(0));

    // PO grandTotal 1770 - paid 400 - DN 118 = 1252 remaining.
    // Settle with cash 1200 + immutable settlementDiscount 52.0 = 1252.0.
    expect(await DatabaseHelper.getSupplierOwedBalance(supId, 'E2E Prime Suppliers'), closeTo(1252.0, 0.01));
    await DatabaseHelper.recordPOPayment(
      poId,
      1200.0,
      'Bank',
      '2026-12-13T10:00:00',
      'PO-E2E',
      'E2E Prime Suppliers',
      discountAmount: 52.0,
    );
    expect(await DatabaseHelper.getSupplierOwedBalance(supId, 'E2E Prime Suppliers'), closeTo(0.0, 0.01));
    final spayLogs = await DatabaseHelper.getVendorPaymentHistory(poId: poId);
    expect(spayLogs.any((l) => (l['batchId'] as String? ?? '').startsWith('SPAY-')), isTrue);
    final discRow = spayLogs.firstWhere(
      (l) => ((l['discount'] as num?)?.toDouble() ?? 0.0) > 0,
      orElse: () => <String, dynamic>{},
    );
    expect(discRow, isNotEmpty, reason: 'Immutable A/P settlement discount must persist');
    expect((discRow['discount'] as num).toDouble(), closeTo(52.0, 0.01));

    // =========================================================================
    // PHASE 5: EXPENSE, REVENUE, INTERNAL TRANSFER (EXP- / REV- / TRF-)
    // =========================================================================
    final expId = await DatabaseHelper.insertExpenseRevenue(
      '2026-12-12',
      'Expense',
      'Fuel & Transport',
      500.0,
      'Cash',
      'E2E Fuel Station',
      'Diesel for delivery',
    );
    final revId = await DatabaseHelper.insertExpenseRevenue(
      '2026-12-13',
      'Revenue',
      'Scrap Material',
      300.0,
      'Bank',
      'E2E Scrap Buyer',
      'Old metal scrap',
    );
    final trfId = await DatabaseHelper.insertExpenseRevenue(
      '2026-12-14',
      'Transfer',
      'Cash -> Bank',
      1000.0,
      'Cash -> Bank',
      '',
      'Bank deposit',
      accountType: 'Cash',
      toAccountType: 'Bank',
    );
    expect(expId, greaterThan(0));
    expect(revId, greaterThan(0));
    expect(trfId, greaterThan(0));

    final expRows = await DatabaseHelper.getExpenses();
    expect(expRows.any((e) => (e['voucherNo'] as String? ?? '').startsWith('EXP-')), isTrue);
    expect(expRows.any((e) => (e['voucherNo'] as String? ?? '').startsWith('REV-')), isTrue);
    expect(expRows.any((e) => (e['voucherNo'] as String? ?? '').startsWith('TRF-')), isTrue);

    // =========================================================================
    // PHASE 6: AGING CHECK -> BAD DEBT WRITE-OFF & RECOVERY
    // =========================================================================
    final openArAging = await DatabaseHelper.getARAging();
    expect(openArAging.isNotEmpty, isTrue);

    final betaHist = await DatabaseHelper.getCustomerRentalHistory(custBId, 'E2E Beta Projects');
    final betaGrp = betaHist.first;
    final betaIds = betaGrp.items.map((r) => r['id'] as int).toList();
    final betaFirstId = betaGrp.fallbackId ?? betaIds.first;
    await DatabaseHelper.writeOffBadDebt(betaFirstId, 1624.0, betaIds);
    // Writing off closes the receivable balance out of active A/R.
    expect(await DatabaseHelper.getCustomerOwedBalance(custBId, 'E2E Beta Projects'), closeTo(0.0, 0.01));

    final recId = await DatabaseHelper.recoverBadDebt(betaFirstId, 150.0, 'Cash', paidAt: '2026-12-15T10:00:00');
    expect(recId, greaterThan(0));
    final recoveries = await DatabaseHelper.getBadDebtRecoveries();
    expect(recoveries.length, equals(1));

    // =========================================================================
    // PHASE 7: FINANCIAL REPORTS, PDF GENERATION & BACKUP ZIP BUNDLE
    // =========================================================================
    final pl = await DatabaseHelper.getProfitAndLoss('All Time');
    expect((pl['salesRevenue'] as num).toDouble(), closeTo(2000.0, 0.01));
    expect((pl['cogs'] as num).toDouble(), closeTo(800.0, 0.01));
    expect((pl['expenses'] as num).toDouble(), closeTo(500.0, 0.01));
    expect((pl['otherRevenue'] as num).toDouble(), closeTo(300.0, 0.01));
    expect((pl['creditNotes'] as num).toDouble(), closeTo(200.0, 0.01));
    // Purchase PO Debit Notes adjust capitalized asset cost rather than P&L income.
    expect((pl['debitNotes'] as num).toDouble(), closeTo(0.0, 0.01));

    final tax = await DatabaseHelper.getTaxLiability('All Time');
    expect((tax['collected'] as num).toDouble(), greaterThan(0.0));
    expect((tax['inputTax'] as num).toDouble(), greaterThan(0.0));

    final arAging = await DatabaseHelper.getARAging();
    final apAging = await DatabaseHelper.getAPAging();
    expect(arAging, isEmpty); // Closed via bad-debt write-off!
    expect(apAging, isEmpty); // PO fully paid!

    // Cash/Bank balances check (no exceptions, finite values).
    final balances = await db.financeDao.getCashBankBalances();
    expect((balances['cash'] as num).toDouble().isFinite, isTrue);
    expect((balances['bank'] as num).toDouble().isFinite, isTrue);

    // PDF artifacts (A/R Proforma, A/R Final Invoice, A/P PO, CN).
    final proformaPdf = await DatabaseHelper.generatePdfProformaForOrder(rentalOrderId);
    final invoicePdf = await DatabaseHelper.generatePdfFinalInvoiceForOrder(saleOrderId);
    final poPdf = await DatabaseHelper.generatePdfPurchaseOrder(poId, isVendorBill: true);
    final cnPdf = await DatabaseHelper.generatePdfCreditDebitNote(cnId);
    for (final pdf in [proformaPdf, invoicePdf, poPdf, cnPdf]) {
      expect(pdf.length, greaterThan(500));
      expect(String.fromCharCodes(pdf.sublist(0, 4)), equals('%PDF'));
    }

    // Backup ZIP bundle integrity check.
    final bundle = await BackupService.buildBackupBundle();
    expect(bundle.bytes.length, greaterThan(200));

    // =========================================================================
    // PHASE 7B: v60 / PHASE 1–3 FEATURES (READ + WRITE VERIFICATION)
    // =========================================================================

    // 1. Year (FY) Dashboard Analytics (12 monthly buckets anchored to fyStartMonth)
    final dash = await DatabaseHelper.getDashboardAnalytics(now: DateTime(2026, 12, 20));
    final periods = Map<String, dynamic>.from(dash['periods'] as Map);
    expect(periods.containsKey('year'), isTrue);
    final yearData = Map<String, dynamic>.from(periods['year'] as Map);
    final yearBuckets = List<dynamic>.from(yearData['buckets'] as List);
    expect(yearBuckets.length, equals(12));
    // With fyStartMonth=4 (April), December is index 8.
    final decBucket = Map<String, dynamic>.from(yearBuckets[8] as Map);
    expect((decBucket['sales'] as num).toDouble(), greaterThan(0.0));
    expect((decBucket['expenses'] as num).toDouble(), greaterThan(0.0));

    // 2. Tax-Exempt Party & Exemption Certificate persistence (A/R & A/P mirror)
    await DatabaseHelper.updateCustomer(
      custAId,
      'E2E Alpha Builders',
      '9811100001',
      '',
      'alpha@e2e.local',
      'Plot 1, Delhi',
      taxExempt: 1,
      exemptionCertNo: 'EX-AR-001',
    );
    await DatabaseHelper.updateCustomer(
      supId,
      'E2E Prime Suppliers',
      '9822200001',
      '',
      'prime@e2e.local',
      'Okhla Yard, Delhi',
      partyType: 'Supplier',
      taxExempt: 1,
      exemptionCertNo: 'EX-AP-001',
    );
    final custAReloaded = (await DatabaseHelper.getCustomers(partyType: 'Customer'))
        .firstWhere((c) => c['id'] == custAId);
    final supReloaded = (await DatabaseHelper.getCustomers(partyType: 'Supplier'))
        .firstWhere((c) => c['id'] == supId);
    expect(custAReloaded['taxExempt'], equals(1));
    expect(custAReloaded['exemptionCertNo'], equals('EX-AR-001'));
    expect(supReloaded['taxExempt'], equals(1));
    expect(supReloaded['exemptionCertNo'], equals('EX-AP-001'));

    // 3. Reverse Charge (isReverseCharge) persistence (A/R & A/P mirror)
    final rcmOrderId = await DatabaseHelper.createOrder(
      custAId,
      'E2E Alpha Builders',
      '2026-12-16T10:00:00',
      orderType: 'rental',
      isReverseCharge: true,
    );
    final rcmOrderRow = await db.rawQuery(
      'SELECT isReverseCharge FROM orders WHERE id = ?',
      [rcmOrderId],
    );
    expect(rcmOrderRow.first['isReverseCharge'], equals(1));

    final rcmPoId = await DatabaseHelper.createPurchaseOrder(
      {
        'supplierId': supId,
        'orderDate': '2026-12-16T10:00:00',
        'orderType': 'purchase',
        'isReceived': false,
        'subtotal': 100.0,
        'taxAmount': 0.0,
        'grandTotal': 100.0,
        'amountPaid': 0.0,
        'paymentMethod': 'Bank',
        'taxType': 'gst',
        'taxMode': 'exclusive',
        'isReverseCharge': 1,
      },
      [
        {
          'itemId': frameId,
          'qty': 1,
          'unitCost': 100.0,
          'taxRate': 18.0,
          'taxType': 'gst',
          'taxMode': 'exclusive',
        }
      ],
    );
    final rcmPoRow = await db.rawQuery(
      'SELECT isReverseCharge FROM purchase_orders WHERE id = ?',
      [rcmPoId],
    );
    expect(rcmPoRow.first['isReverseCharge'], equals(1));

    // 4. underRepairQty: log maintenance outOfServiceQty + block over-rent + resolveUnderRepair
    await DatabaseHelper.logMaintenance(
      mixerId,
      'E2E Concrete Mixer',
      'Engine overhaul',
      250.0,
      '2026-12-16',
      outOfServiceQty: 3,
    );
    var mixerNow = (await DatabaseHelper.getItems()).firstWhere((i) => i['id'] == mixerId);
    expect(mixerNow['underRepairQty'], equals(3));

    // Available = 5 total - 0 rented - 0 lost - 3 underRepair = 2. Renting 3 must throw.
    await expectLater(
      () => DatabaseHelper.createOrderRentals(
        rcmOrderId,
        [
          {
            'itemId': mixerId,
            'qty': 3,
            'rate': 600.0,
            'advanceDeposit': 0.0,
            'paymentMethod': 'Cash',
            'checkoutDate': '2026-12-16T10:00:00',
            'contractor': 'E2E Alpha Builders',
            'customerId': custAId,
            'taxType': 'gst',
            'taxRate': 18.0,
            'taxMode': 'exclusive',
          }
        ],
        orderType: 'rental',
      ),
      throwsA(predicate((e) => e.toString().contains('Not enough available stock'))),
    );

    final resolved1 = await DatabaseHelper.resolveUnderRepair(mixerId, 2);
    expect(resolved1, equals(2));
    mixerNow = (await DatabaseHelper.getItems()).firstWhere((i) => i['id'] == mixerId);
    expect(mixerNow['underRepairQty'], equals(1));
    final resolved2 = await DatabaseHelper.resolveUnderRepair(mixerId, 5);
    expect(resolved2, equals(1));
    mixerNow = (await DatabaseHelper.getItems()).firstWhere((i) => i['id'] == mixerId);
    expect(mixerNow['underRepairQty'], equals(0));

    // 5. Serialized Asset Units (asset_units) CRUD
    final unitId = await DatabaseHelper.addAssetUnit(
      itemId: mixerId,
      serialNo: 'MX-E2E-001',
      status: 'available',
      purchaseDate: '2026-01-10',
      purchaseCost: 15000.0,
      notes: 'Primary mixer',
    );
    var units = await DatabaseHelper.getAssetUnits(mixerId);
    expect(units.length, equals(1));
    expect(units.first['serialNo'], equals('MX-E2E-001'));
    expect(units.first['status'], equals('available'));

    await DatabaseHelper.updateAssetUnitStatus(
      unitId,
      'rented',
      currentOrderId: rentalOrderId,
      notes: 'Dispatched to site',
    );
    units = await DatabaseHelper.getAssetUnits(mixerId);
    expect(units.first['status'], equals('rented'));
    expect(units.first['currentOrderId'], equals(rentalOrderId));
    expect(units.first['notes'], equals('Dispatched to site'));

    // Verify rented-unit delete guard blocks deletion while rented out
    await expectLater(() => DatabaseHelper.deleteAssetUnit(unitId), throwsException);
    await DatabaseHelper.updateAssetUnitStatus(
      unitId,
      'available',
      notes: 'Returned from site',
    );
    await DatabaseHelper.deleteAssetUnit(unitId);
    expect(await DatabaseHelper.getAssetUnits(mixerId), isEmpty);

    // 6. Multi-Account Cash/Bank (cash_accounts) CRUD + Balance Tracking
    final acctId = await DatabaseHelper.insertCashAccount(
      name: 'E2E HDFC Current',
      baseType: 'bank',
      openingBalance: 5000.0,
      notes: 'Operating account',
    );
    var accts = await DatabaseHelper.getCashAccounts();
    expect(accts.any((a) => a['id'] == acctId && a['name'] == 'E2E HDFC Current'), isTrue);
    var balWithAcct = await db.financeDao.getCashBankBalances();
    final acctBalList = List<Map<String, dynamic>>.from(balWithAcct['accounts'] as List);
    final hdfcBal = acctBalList.firstWhere((a) => a['id'] == acctId);
    expect((hdfcBal['balance'] as num).toDouble(), closeTo(5000.0, 0.01));

    await DatabaseHelper.updateCashAccount(
      id: acctId,
      name: 'E2E HDFC Main',
      baseType: 'bank',
      openingBalance: 7500.0,
      notes: 'Updated',
    );
    accts = await DatabaseHelper.getCashAccounts();
    expect(accts.firstWhere((a) => a['id'] == acctId)['name'], equals('E2E HDFC Main'));
    balWithAcct = await db.financeDao.getCashBankBalances();
    final updatedAcctBal = List<Map<String, dynamic>>.from(balWithAcct['accounts'] as List)
        .firstWhere((a) => a['id'] == acctId);
    expect((updatedAcctBal['balance'] as num).toDouble(), closeTo(7500.0, 0.01));

    await DatabaseHelper.deleteCashAccount(acctId);
    expect((await DatabaseHelper.getCashAccounts()).any((a) => a['id'] == acctId), isFalse);

    // 7. Append-Only Audit Logs (audit_logs)
    final auditRows = await ErpLedgerService.getAuditLogs(limit: 50);
    expect(auditRows.isNotEmpty, isTrue);
    expect(auditRows.any((r) => r['entityType'] == 'account' && r['action'] == 'create'), isTrue);

    // 9. ErpLedgerService: Trial Balance (DR == CR) & Balance Sheet (A == L + E)
    final tb = await ErpLedgerService.rebuildGeneralLedger();
    expect(tb.rows.isNotEmpty, isTrue);
    expect(
      tb.isBalanced,
      isTrue,
      reason: 'Trial Balance unbalanced: DR=${tb.totalDebits} CR=${tb.totalCredits} rows=${tb.rows.map((r) => '${r.code}(D:${r.debit},C:${r.credit})').join(', ')}',
    );
    final bs = await ErpLedgerService.getBalanceSheet();
    expect(bs.assets.isNotEmpty, isTrue);
    expect(
      bs.isBalanced,
      isTrue,
      reason: 'Balance Sheet unbalanced: A=${bs.totalAssets} L=${bs.totalLiabilities} E=${bs.totalEquity}',
    );

    // 10. New PDF Formats: Payment Voucher / Remittance Advice (A4 & 57mm + Zero-Cash CN Offset),
    //     Delivery Challan & GRN (A4 & 57mm)
    final cpayPdfRows = cpayLogs
        .where((l) => (l['batchId'] as String? ?? '').startsWith('CPAY-'))
        .toList();
    final spayPdfRows = spayLogs
        .where((l) => (l['batchId'] as String? ?? '').startsWith('SPAY-'))
        .toList();
    final zeroCashCnRows = [
      {
        'batchId': 'CPAY-E2E-CN0',
        'customerName': 'E2E Beta Projects',
        'paidAt': '2026-12-11T10:00:00',
        'method': 'Credit Note',
        'amount': 236.0,
        'discount': 0.0,
        'roundOff': 0.0,
        'invoiceNo': 'INV-E2E-CN',
        'noteNo': 'CN-E2E-1',
      }
    ];
    final newPdfs = [
      await DatabaseHelper.generatePdfPaymentVoucher(rows: cpayPdfRows, isVendor: false, pageSize: 'A4'),
      await DatabaseHelper.generatePdfPaymentVoucher(rows: cpayPdfRows, isVendor: false, pageSize: '57mm'),
      await DatabaseHelper.generatePdfPaymentVoucher(rows: spayPdfRows, isVendor: true, pageSize: 'A4'),
      await DatabaseHelper.generatePdfPaymentVoucher(rows: spayPdfRows, isVendor: true, pageSize: '57mm'),
      await DatabaseHelper.generatePdfPaymentVoucher(rows: zeroCashCnRows, isVendor: false, pageSize: 'A4'),
      await DatabaseHelper.generatePdfDispatchOrReceiptNote(docId: rentalOrderId, isVendor: false, pageSize: 'A4'),
      await DatabaseHelper.generatePdfDispatchOrReceiptNote(docId: rentalOrderId, isVendor: false, pageSize: '57mm'),
      await DatabaseHelper.generatePdfDispatchOrReceiptNote(docId: poId, isVendor: true, pageSize: 'A4'),
      await DatabaseHelper.generatePdfDispatchOrReceiptNote(docId: poId, isVendor: true, pageSize: '57mm'),
    ];
    for (final pdf in newPdfs) {
      expect(pdf.length, greaterThan(500));
      expect(String.fromCharCodes(pdf.sublist(0, 4)), equals('%PDF'));
    }

    // 11. taxFiling XLSX Export with Configurable b2clThreshold
    // Beta Projects is unregistered inter-state (stateCode '06' vs business '07').
    // Sale grandTotal = 6000 + 18% GST = 7080.0 > configured b2clThreshold (5000.0).
    final b2clOrderId = await DatabaseHelper.createOrder(
      custBId,
      'E2E Beta Projects',
      '2026-12-17T10:00:00',
      taxModeOverride: 'exclusive',
      orderType: 'sale',
    );
    await DatabaseHelper.createOrderRentals(
      b2clOrderId,
      [
        {
          'itemId': frameId,
          'qty': 6,
          'rate': 1000.0,
          'advanceDeposit': 0.0,
          'paymentMethod': 'Bank',
          'checkoutDate': '2026-12-17T10:00:00',
          'contractor': 'E2E Beta Projects',
          'customerId': custBId,
          'taxType': 'gst',
          'taxRate': 18.0,
          'taxMode': 'exclusive',
        }
      ],
      orderType: 'sale',
    );
    final b2clRows = await DatabaseHelper.getRentalsByOrder(b2clOrderId);
    await DatabaseHelper.returnOrderGroup(b2clRows, '2026-12-17T12:00:00');

    final taxFilingXlsx = await ExportService.generateReport(
      reportType: ExportReportType.taxFiling,
      format: ExportFormat.xlsx,
      period: 'All Time',
    );
    expect(taxFilingXlsx.bytes.length, greaterThan(500));
    expect(taxFilingXlsx.bytes[0], equals(0x50)); // 'P' (ZIP/XLSX)
    expect(taxFilingXlsx.bytes[1], equals(0x4B)); // 'K'

    // =========================================================================
    // PHASE 8: LIVE UI SWEEP ON POPULATED SANDBOX (PHONE / TABLET / WINDOWS)
    // =========================================================================
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));
    await checkNoError(tester, 'Startup Dashboard (populated sandbox)');

    // Core workspace tabs
    final isPhone = find.byType(NavigationBar).evaluate().isNotEmpty;
    if (isPhone) {
      final destinations = find.byType(NavigationDestination);
      expect(destinations, findsNWidgets(4));
      for (final idx in [1, 2, 3, 0]) {
        await tester.tap(destinations.at(idx));
        await tester.pumpAndSettle(const Duration(milliseconds: 900));
        await checkNoError(tester, 'Phone bottom tab #$idx');
      }
    } else {
      // Adaptive Desktop Sidebar / Tablet Rail: verify quick backup & verify footer actions exist.
      expect(find.text('.zip Backup'), findsOneWidget);
      expect(find.text('Verify'), findsOneWidget);

      for (final entry in const [
        (icon: Icons.inventory_2_outlined, label: 'Inventory', name: 'Inventory'),
        (icon: Icons.handshake_outlined, label: 'Orders', name: 'Orders'),
        (icon: Icons.receipt_long_outlined, label: 'Invoices', name: 'Invoices'),
      ]) {
        await navigateToScreen(
          tester,
          icon: entry.icon,
          label: entry.label,
          name: entry.name,
        );
      }
    }

    // All Management, Transactions & Accounting screens (A/R ↔ A/P mirrors)
    final screens = <({IconData icon, String label, String name, bool scroll, bool tabs})>[
      (icon: Icons.store_outlined, label: 'Business Info', name: 'BusinessInfoScreen', scroll: false, tabs: false),
      (icon: Icons.group_outlined, label: 'Parties', name: 'PartiesManagementScreen', scroll: false, tabs: true),
      (icon: Icons.shopping_cart_checkout_outlined, label: 'POs & Bills', name: 'VendorOrdersManagerScreen', scroll: false, tabs: true),
      (icon: Icons.account_balance_wallet_outlined, label: 'Ledgers (A/R ↔ A/P)', name: 'PaymentLedgerScreen', scroll: false, tabs: true),
      (icon: Icons.note_alt_outlined, label: 'Credit & Debit Notes', name: 'CreditDebitNotesScreen', scroll: false, tabs: true),
      (icon: Icons.receipt_long_outlined, label: 'Document Center', name: 'DocumentCenterScreen', scroll: false, tabs: true),
      (icon: Icons.bar_chart_rounded, label: 'Financial Reports', name: 'FinancialReportsScreen', scroll: true, tabs: true),
      (icon: Icons.swap_horiz_rounded, label: 'Expense & Revenue', name: 'ExpenseRevenueLedgerScreen', scroll: true, tabs: false),
      (icon: Icons.money_off_outlined, label: 'Losses & Bad Debt', name: 'LossesAndBadDebtScreen', scroll: true, tabs: true),
    ];

    for (final s in screens) {
      await navigateToScreen(
        tester,
        icon: s.icon,
        label: s.label,
        name: s.name,
        scrollDrawer: s.scroll,
      );
      if (s.tabs) {
        await switchAllTabs(tester, s.name);
      }
      if (isPhone) {
        await popIfPhone(tester, s.name);
      }
    }

    // Settings check: verify 'NOTIFICATIONS' & scroll to 'ADVANCED ERP (OPTIONAL)'.
    final settingsBtn = find.byIcon(Icons.settings_outlined);
    if (settingsBtn.evaluate().isNotEmpty) {
      await tester.tap(settingsBtn.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await checkNoError(tester, 'SettingsScreen');
      final advancedHeader = find.text('ADVANCED ERP (OPTIONAL)');
      for (int i = 0; i < 8 && advancedHeader.evaluate().isEmpty; i++) {
        final lists = find.byType(ListView);
        if (lists.evaluate().isEmpty) break;
        await tester.drag(lists.last, const Offset(0, -500));
        await tester.pumpAndSettle(const Duration(milliseconds: 300));
      }
      expect(advancedHeader, findsOneWidget);
      if (isPhone) {
        await popIfPhone(tester, 'SettingsScreen');
      }
    }

    ErrorWidget.builder = origErrorWidgetBuilder;
  });
}
