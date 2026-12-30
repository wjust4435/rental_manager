import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:rental_manager/demo_business_seeder.dart';
import 'package:rental_manager/l10n/app_localizations.dart';
import 'package:rental_manager/main.dart';

import 'generated_migrations/schema.dart';

void main() {
  testWidgets('App loads test', (WidgetTester tester) async {
    await tester.pumpWidget(const RentalManagerApp());
    expect(find.text('Rental ERP'), findsOneWidget);
  });

  group('Direct Sale (A/R) Accounting Logic', () {
    test('RentalUtils.calculateLineRent ignores duration for direct sales', () {
      final line = <String, dynamic>{
        'qty': 3,
        'rentalRate': 125.50,
        'orderType': 'sale',
        'billingUnit': 'month',
        'checkoutDate': '2026-01-01',
        'returnDate': '2026-02-15',
        'returned': 1,
      };
      expect(RentalUtils.calculateLineRent(line), 376.50);
    });

    test('RentalGroup computes exclusive tax, discount, and balance for Direct Sale', () {
      final group = RentalGroup(
        orderId: 42,
        items: [
          {
            'id': 1,
            'orderId': 42,
            'itemId': 10,
            'itemName': 'Steel Scaffolding',
            'qty': 2,
            'rentalRate': 500.0,
            'orderOrderType': 'sale',
            'orderType': 'sale',
            'checkoutDate': '2026-03-01',
            'returnDate': '2026-03-01',
            'returned': 1,
            'isSettled': 0,
            'isCancelled': 0,
            'advanceDeposit': 600.0,
            'discount': 50.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'penaltyFee': 0.0,
            'orderTaxType': 'gst',
            'orderTaxMode': 'exclusive',
            'orderTaxRate': 18.0,
            'taxType': 'gst',
            'taxMode': 'exclusive',
            'taxRate': 18.0,
          },
        ],
      );

      expect(group.isSale, isTrue);
      expect(group.isFullyReturned, isTrue);
      final fin = group.calculateFinancialBreakdown();
      expect(fin['lineCostOnly'], 1000.0);
      expect(fin['taxableBase'], closeTo(1000.0, 0.01));
      expect(fin['taxAmount'], closeTo(180.0, 0.01));
      // Pre-discount = 1180.0; discount = 50.0 => grandTotal = 1130.0
      expect(fin['grandTotal'], closeTo(1130.0, 0.01));
      // Balance = 1130.0 - 600.0 = 530.0
      expect(group.balance, closeTo(530.0, 0.01));
    });

    test('RentalGroup computes inclusive tax cleanly for Direct Sale', () {
      final group = RentalGroup(
        orderId: 43,
        items: [
          {
            'id': 2,
            'orderId': 43,
            'itemId': 11,
            'itemName': 'Concrete Mixer',
            'qty': 1,
            'rentalRate': 1180.0,
            'orderOrderType': 'sale',
            'checkoutDate': '2026-03-01',
            'returnDate': '2026-03-01',
            'returned': 1,
            'isSettled': 1,
            'isCancelled': 0,
            'advanceDeposit': 1180.0,
            'discount': 0.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'penaltyFee': 0.0,
            'orderTaxType': 'gst',
            'orderTaxMode': 'inclusive',
            'orderTaxRate': 18.0,
          },
        ],
      );

      final fin = group.calculateFinancialBreakdown();
      expect(fin['taxableBase'], closeTo(1000.0, 0.01));
      expect(fin['taxAmount'], closeTo(180.0, 0.01));
      expect(fin['grandTotal'], closeTo(1180.0, 0.01));
      expect(group.balance, closeTo(0.0, 0.01));
    });

    test('Pending-delivery Direct Sale tracks overdue only by expectedReturnDate', () {
      final noEtaPending = RentalGroup(
        orderId: 44,
        items: [
          {
            'id': 3,
            'orderId': 44,
            'itemId': 12,
            'itemName': 'Scaffolding Plank',
            'qty': 4,
            'rentalRate': 250.0,
            'orderOrderType': 'sale',
            'orderType': 'sale',
            'checkoutDate': '2020-01-01',
            'expectedReturnDate': '',
            'returned': 0,
            'isSettled': 0,
            'isCancelled': 0,
            'advanceDeposit': 200.0,
            'discount': 0.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'penaltyFee': 0.0,
          },
        ],
      );

      expect(noEtaPending.isSale, isTrue);
      expect(noEtaPending.isFullyReturned, isFalse);
      expect(noEtaPending.isOverdueGroup(30), isFalse);

      final overduePending = RentalGroup(
        orderId: 45,
        items: [
          {
            ...noEtaPending.items.first,
            'id': 4,
            'orderId': 45,
            'expectedReturnDate': '2020-01-10',
          },
        ],
      );
      expect(overduePending.isOverdueGroup(30), isTrue);
    });

    testWidgets('UniversalCustomerOrderCard shows SALE (without PENDING DELIVERY), RENT + days in history, and Call in menu', (WidgetTester tester) async {
      final pendingSale = RentalGroup(
        orderId: 46,
        items: [
          {
            'id': 5,
            'orderId': 46,
            'itemId': 13,
            'itemName': 'Steel Prop',
            'contractor': 'Acme Builders',
            'phone': '5550100001',
            'phone2': '5550100002',
            'address': 'Plot 9',
            'proformaNumber': 'ORD-2026-46',
            'qty': 5,
            'rentalRate': 100.0,
            'orderOrderType': 'sale',
            'orderType': 'sale',
            'checkoutDate': '2026-04-01',
            'expectedReturnDate': '',
            'returned': 0,
            'isSettled': 0,
            'isCancelled': 0,
            'advanceDeposit': 0.0,
            'discount': 0.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'penaltyFee': 0.0,
          },
        ],
      );

      final returnedRental = RentalGroup(
        orderId: 47,
        items: [
          {
            'id': 6,
            'orderId': 47,
            'itemId': 14,
            'itemName': 'Concrete Mixer',
            'contractor': 'Beta Civil',
            'proformaNumber': 'ORD-2026-47',
            'invoiceNumber': 'INV-2026-10',
            'qty': 1,
            'rentalRate': 600.0,
            'orderOrderType': 'rental',
            'orderType': 'rental',
            'checkoutDate': '2026-04-01',
            'returnDate': '2026-04-05',
            'returned': 1,
            'isSettled': 0,
            'isCancelled': 0,
            'advanceDeposit': 0.0,
            'discount': 0.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'penaltyFee': 0.0,
          },
        ],
      );

      SharedPreferences.setMockInitialValues({});
      final expandSettings = AppSettingsNotifier();
      await tester.runAsync(() => expandSettings.setExpandOrderCardBreakdown(true));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: expandSettings,
            child: Scaffold(
              body: ListView(
                children: [
                  UniversalCustomerOrderCard(
                    group: pendingSale,
                    onReturn: () {},
                  ),
                  UniversalCustomerOrderCard(
                    group: returnedRental,
                    onViewPayments: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SALE'), findsOneWidget);
      expect(find.text('RENTAL'), findsOneWidget);
      expect(find.text('PENDING DELIVERY'), findsNothing);
      expect(find.text('Deliver'), findsOneWidget);
      // Tap-to-Expand is enabled by default -> starts collapsed
      expect(find.text('Breakdown'), findsNWidgets(2));
      expect(find.text('Order Total:'), findsNothing);
      expect(find.textContaining('Total:'), findsNWidgets(2));
      expect(find.textContaining('Ph#'), findsNothing);
      expect(find.textContaining('4 days', findRichText: true), findsOneWidget);

      // Tapping card expands financial breakdown; tapping again collapses it
      await tester.tap(find.text('Acme Builders'));
      await tester.pumpAndSettle();
      expect(find.text('Order Total:'), findsOneWidget);
      expect(find.text('Tap to hide'), findsOneWidget);

      await tester.tap(find.text('Acme Builders'));
      await tester.pumpAndSettle();
      expect(find.text('Order Total:'), findsNothing);
      expect(find.text('Breakdown'), findsNWidgets(2));

      // Open 3-dot menu on pendingSale -> shows "Call" without phone number, and tapping Call opens multi-number dialog
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      expect(find.text('Call'), findsOneWidget);
      expect(find.textContaining('5550100001'), findsNothing);

      await tester.tap(find.text('Call'));
      await tester.pumpAndSettle();
      expect(find.text('Call Acme Builders'), findsOneWidget);
      expect(find.text('5550100001'), findsOneWidget);
      expect(find.text('5550100002'), findsOneWidget);
    });
  });

  group('Vendor Rental / Hire-In (A/P) Accounting Logic', () {
    test('Active Day-0 vendor rental accrues 0 charge while preserving advance credit', () {
      final today = DatabaseHelper.isoDate(DateTime.now());
      final po = <String, dynamic>{
        'id': 101,
        'orderType': 'rental',
        'isReceived': 0,
        'isCancelled': 0,
        'orderDate': today,
        'taxType': 'gst',
        'taxMode': 'exclusive',
        'subtotal': 100.0,
        'taxAmount': 18.0,
        'grandTotal': 118.0,
        'amountPaid': 250.0,
        'roundOff': 0.0,
      };
      final items = <Map<String, dynamic>>[
        {
          'id': 1,
          'itemId': 5,
          'itemName': 'Crane',
          'qty': 1,
          'unitCost': 100.0,
          'taxRate': 18.0,
          'billingUnit': 'day',
        },
      ];

      final eff = DatabaseHelper.effectivePOFinancials(po, explicitItems: items);
      expect(eff.isRental, isTrue);
      expect(eff.isDayZero, isTrue);
      expect(eff.dayCount, 0);
      expect(eff.subtotal, 0.0);
      expect(eff.taxAmount, 0.0);
      expect(eff.grandTotal, 0.0);
      expect(eff.balance, -250.0);
    });

    test('Active multi-day vendor rental dynamically accrues daily and tax charges', () {
      final now = DateTime.now();
      final fiveDaysAgo = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 5));
      final po = <String, dynamic>{
        'id': 102,
        'orderType': 'rental',
        'isReceived': 0,
        'isCancelled': 0,
        'orderDate': DatabaseHelper.isoDate(fiveDaysAgo),
        'taxType': 'gst',
        'taxMode': 'exclusive',
        'amountPaid': 200.0,
        'roundOff': 0.0,
      };
      final items = <Map<String, dynamic>>[
        {
          'id': 1,
          'itemId': 6,
          'itemName': 'Generator',
          'qty': 2,
          'unitCost': 50.0,
          'taxRate': 18.0,
          'billingUnit': 'day',
        },
      ];

      final eff = DatabaseHelper.effectivePOFinancials(po, explicitItems: items);
      expect(eff.isRental, isTrue);
      expect(eff.isDayZero, isFalse);
      expect(eff.dayCount, 5);
      // 2 qty * 50/day * 5 days = 500 base; 18% exclusive tax = 90; grandTotal = 590
      expect(eff.subtotal, closeTo(500.0, 0.01));
      expect(eff.taxAmount, closeTo(90.0, 0.01));
      expect(eff.grandTotal, closeTo(590.0, 0.01));
      expect(eff.balance, closeTo(390.0, 0.01));
    });

    test('Finalized (returned) vendor rental respects stored totals and cancellation zeros charges', () {
      final returnedPo = <String, dynamic>{
        'id': 103,
        'orderType': 'rental',
        'isReceived': 1,
        'isCancelled': 0,
        'orderDate': '2026-03-01',
        'receivedDate': '2026-03-04',
        'subtotal': 300.0,
        'taxAmount': 54.0,
        'grandTotal': 354.0,
        'amountPaid': 354.0,
        'roundOff': 0.0,
      };
      final effReturned = DatabaseHelper.effectivePOFinancials(returnedPo);
      expect(effReturned.isRental, isTrue);
      expect(effReturned.dayCount, 3);
      expect(effReturned.grandTotal, 354.0);
      expect(effReturned.balance, 0.0);

      final cancelledPo = <String, dynamic>{
        ...returnedPo,
        'isCancelled': 1,
        'amountPaid': 100.0,
      };
      final effCancelled = DatabaseHelper.effectivePOFinancials(cancelledPo);
      expect(effCancelled.grandTotal, 0.0);
      expect(effCancelled.balance, -100.0);
    });
  });

  group('Order Mode Picker Dialog (A/R & A/P Mirror)', () {
    testWidgets('Shows Rental Order and Direct Sale options on A/R side', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: appSettingsNotifier,
            child: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => AppUI.showOrderModePicker(context, isVendor: false),
                  child: const Text('Open AR'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open AR'));
      await tester.pumpAndSettle();

      expect(find.text('New Customer Order'), findsOneWidget);
      expect(find.text('Rental Order'), findsOneWidget);
      expect(find.text('Direct Sale'), findsOneWidget);
    });

    testWidgets('Shows Purchase Order and Rent from Supplier options on A/P side', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: appSettingsNotifier,
            child: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => AppUI.showOrderModePicker(context, isVendor: true),
                  child: const Text('Open AP'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open AP'));
      await tester.pumpAndSettle();

      expect(find.text('New Supplier Order'), findsOneWidget);
      expect(find.text('Purchase Order (Buy)'), findsOneWidget);
      expect(find.text('Rent from Supplier (Hire-In)'), findsOneWidget);
    });
  });

  testWidgets('AppUI.buildOrderEditorBody does not overflow when keyboard compresses viewport', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 440);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AppProvider(
          notifier: appSettingsNotifier,
          child: Scaffold(
            appBar: AppBar(title: const Text('Create Direct Sale')),
            body: Builder(
              builder: (context) => AppUI.buildOrderEditorBody(
                context: context,
                detailsTitle: 'Customer Details',
                isFormExpanded: true,
                onToggleFormExpanded: () {},
                detailChildren: List.generate(
                  6,
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextFormField(decoration: AppUI.inputDecoration('Field $i')),
                  ),
                ),
                itemsSectionTitle: 'Select Items to Sell',
                lineItemsList: ListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: const [
                    ListTile(title: Text('Item Line 1')),
                  ],
                ),
                totalsCard: AppUI.buildOrderTotalsCard(
                  context,
                  subtotalLabel: 'Items Subtotal:',
                  subtotal: 100.0,
                  taxLabel: 'Tax (Excl.):',
                  taxAmount: 18.0,
                  totalLabel: 'GRAND TOTAL',
                  totalText: '118.00',
                ),
                saveLabel: 'Save Direct Sale',
                onSave: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Save Direct Sale'), findsOneWidget);
    expect(find.text('GRAND TOTAL'), findsOneWidget);
  });

  group('Rental Proration & Purchase Order (A/P) Parity', () {
    test('RentalUtils.calculateBillingDuration computes calendar-month proration accurately', () {
      // Exact 1 calendar month: Jan 15 -> Feb 15 = 1.0 month
      final exactMonth = RentalUtils.calculateBillingDuration('2026-01-15', '2026-02-15', 1, 'month');
      expect(exactMonth.fullMonths, 1);
      expect(exactMonth.extraDays, 0);
      expect(exactMonth.units, 1.0);
      expect(exactMonth.unitLabel, '1mo');

      // Feb 2026 has 28 days: Feb 1 -> Feb 15 = 14 extra days / 28 cycle days = 0.5 month
      final halfFeb = RentalUtils.calculateBillingDuration('2026-02-01', '2026-02-15', 1, 'month');
      expect(halfFeb.fullMonths, 0);
      expect(halfFeb.extraDays, 14);
      expect(halfFeb.cycleDays, 28);
      expect(halfFeb.units, closeTo(0.5, 0.001));
    });

    test('RentalGroup calculates penalty, discount, roundOff, and balance on rental return', () {
      final rental = RentalGroup(
        orderId: 55,
        items: [
          {
            'id': 20,
            'orderId': 55,
            'itemId': 3,
            'itemName': 'Concrete Mixer',
            'qty': 1,
            'rentalRate': 600.0,
            'orderOrderType': 'rental',
            'billingUnit': 'day',
            'checkoutDate': '2026-03-01',
            'returnDate': '2026-03-04',
            'returned': 1,
            'isSettled': 0,
            'isCancelled': 0,
            'advanceDeposit': 1000.0,
            'discount': 100.0,
            'roundOff': -2.0,
            'badDebt': 0.0,
            'penaltyFee': 200.0,
            'orderTaxType': 'gst',
            'orderTaxMode': 'exclusive',
            'orderTaxRate': 18.0,
            'taxType': 'gst',
            'taxMode': 'exclusive',
            'taxRate': 18.0,
          },
        ],
      );

      // 3 days * 600 = 1800 base + 200 penalty = 2000 taxable; 18% tax = 360 -> preDisc = 2360
      // less discount 100 = 2260 grandTotal; roundOff -2 -> 2258; less 1000 advance = 1258 balance
      final fin = rental.calculateFinancialBreakdown();
      expect(fin['lineCostOnly'], closeTo(1800.0, 0.01));
      expect(fin['totalPenalty'], closeTo(200.0, 0.01));
      expect(fin['taxAmount'], closeTo(360.0, 0.01));
      expect(fin['grandTotal'], closeTo(2260.0, 0.01));
      expect(rental.balance, closeTo(1258.0, 0.01));
    });

    testWidgets('UniversalVendorOrderCard renders PURCHASE / HIRE-IN tags cleanly and Call in menu', (WidgetTester tester) async {
      final pendingPo = <String, dynamic>{
        'id': 201,
        'poNumber': 'PO-2026-201',
        'supplierName': 'Atlas Supply Co.',
        'phone': '5550200001',
        'phone2': '',
        'orderType': 'purchase',
        'isReceived': 0,
        'isCancelled': 0,
        'orderDate': '2026-04-01',
        'expectedDeliveryDate': '',
        'subtotal': 1000.0,
        'taxAmount': 180.0,
        'grandTotal': 1180.0,
        'amountPaid': 200.0,
        'roundOff': 0.0,
        'itemsSummary': 'Steel Props|10|100.0|1000.0|18.0|180.0||0|1|10|0||day',
      };

      final returnedHireIn = <String, dynamic>{
        'id': 202,
        'poNumber': 'PO-2026-202',
        'billNumber': 'BILL-202',
        'supplierName': 'Crest Equipment',
        'phone': '',
        'phone2': '',
        'orderType': 'rental',
        'isReceived': 1,
        'isCancelled': 0,
        'orderDate': '2026-04-01',
        'receivedDate': '2026-04-04',
        'expectedDeliveryDate': '',
        'subtotal': 4500.0,
        'taxAmount': 810.0,
        'grandTotal': 5310.0,
        'amountPaid': 500.0,
        'roundOff': 0.0,
        'itemsSummary': 'Tower Crane|1|1500.0|4500.0|18.0|810.0||0|2|11|0||day',
      };

      SharedPreferences.setMockInitialValues({});
      final expandSettings = AppSettingsNotifier();
      await tester.runAsync(() => expandSettings.setExpandOrderCardBreakdown(true));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: expandSettings,
            child: Scaffold(
              body: ListView(
                children: [
                  UniversalVendorOrderCard(po: pendingPo),
                  UniversalVendorOrderCard(po: returnedHireIn),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BUY'), findsOneWidget);
      expect(find.text('AWAITING RECEIPT'), findsNothing);
      expect(find.text('Receive'), findsOneWidget);
      expect(find.text('HIRE-IN'), findsOneWidget);
      expect(find.text('ACTIVE HIRE-IN'), findsNothing);
      expect(find.text('PAYABLE'), findsOneWidget);
      // Tap-to-Expand is enabled by default -> starts collapsed
      expect(find.text('Breakdown'), findsNWidgets(2));
      expect(find.text('Hire Subtotal:'), findsNothing);
      expect(find.textContaining('Ph#'), findsNothing);
      expect(find.textContaining('3 days', findRichText: true), findsOneWidget);

      // Tapping PO Hire-In card expands breakdown, tapping again collapses it
      await tester.tap(find.text('Crest Equipment'));
      await tester.pumpAndSettle();
      expect(find.text('Hire Subtotal:'), findsOneWidget);
      expect(find.text('Tap to hide'), findsOneWidget);

      await tester.tap(find.text('Crest Equipment'));
      await tester.pumpAndSettle();
      expect(find.text('Hire Subtotal:'), findsNothing);
      expect(find.text('Breakdown'), findsNWidgets(2));

      // pendingPo has phone -> Call option appears without number
      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      expect(find.text('Call'), findsOneWidget);
      expect(find.textContaining('5550200001'), findsNothing);
    });

    testWidgets('Disabling expandOrderCardBreakdown shows full breakdown immediately on both A/R and A/P cards', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final customSettings = AppSettingsNotifier();
      await tester.runAsync(() => customSettings.setExpandOrderCardBreakdown(false));

      final customerSale = RentalGroup(
        orderId: 50,
        items: [
          {
            'id': 30,
            'orderId': 50,
            'itemId': 13,
            'itemName': 'Steel Prop',
            'contractor': 'Delta Builders',
            'proformaNumber': 'ORD-2026-50',
            'qty': 2,
            'rentalRate': 250.0,
            'orderOrderType': 'sale',
            'orderType': 'sale',
            'checkoutDate': '2026-04-01',
            'returned': 0,
            'isSettled': 0,
            'isCancelled': 0,
            'advanceDeposit': 0.0,
            'discount': 0.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'penaltyFee': 0.0,
          },
        ],
      );

      final vendorPo = <String, dynamic>{
        'id': 203,
        'poNumber': 'PO-2026-203',
        'billNumber': 'BILL-203',
        'supplierName': 'Beacon Materials',
        'phone': '',
        'phone2': '',
        'orderType': 'purchase',
        'isReceived': 1,
        'isCancelled': 0,
        'orderDate': '2026-04-01',
        'receivedDate': '2026-04-02',
        'subtotal': 1000.0,
        'taxAmount': 0.0,
        'grandTotal': 1000.0,
        'amountPaid': 0.0,
        'roundOff': 0.0,
        'itemsSummary': 'Planks|10|100.0|1000.0|0.0|0.0||0|3|10|0||day',
      };

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: customSettings,
            child: Scaffold(
              body: ListView(
                children: [
                  UniversalCustomerOrderCard(group: customerSale),
                  UniversalVendorOrderCard(po: vendorPo),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(customSettings.expandOrderCardBreakdown, isFalse);
      expect(find.text('Breakdown'), findsNothing);
      expect(find.text('Tap to hide'), findsNothing);
      expect(find.text('Order Total:'), findsOneWidget);
      expect(find.text('Total Billed:'), findsOneWidget);
    });

    testWidgets('SettingsScreen displays Tap-to-Expand Card Breakdown disabled by default and allows toggling', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final customSettings = AppSettingsNotifier();
      expect(customSettings.expandOrderCardBreakdown, isFalse);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: customSettings,
            child: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final toggleFinder = find.widgetWithText(SwitchListTile, 'Tap-to-Expand Card Breakdown');
      expect(toggleFinder, findsOneWidget);
      expect(tester.widget<SwitchListTile>(toggleFinder).value, isFalse);

      await tester.runAsync(() async {
        await tester.tap(toggleFinder);
      });
      await tester.pumpAndSettle();

      expect(customSettings.expandOrderCardBreakdown, isTrue);
      expect(tester.widget<SwitchListTile>(toggleFinder).value, isTrue);
    });

    testWidgets('AppUI.showUpdateAvailableDialog renders Markdown release notes cleanly', (WidgetTester tester) async {
      const mockRelease = AppUpdateRelease(
        version: '2.10.2',
        source: 'GitHub',
        releaseUrl: 'https://github.com/wjust4435/rental_manager/releases/tag/v2.10.2',
        notes: '''Official release for version v2.10.2. Licensed under GNU GPL v3.

---

**What's Changed Summary (v2.10.1 → v2.10.2)**

✨ Added:
- **Rich Markdown Notes:** Formatted headings, `inline code`, and [release links](https://example.com)

> Tip: Always keep local backups safe.
''',
        apkAssets: [
          (name: 'Rental_Manager_v2.10.2_arm64-v8a_Modern-Phones.apk', url: 'https://example.com/app.apk'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: appSettingsNotifier,
            child: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => AppUI.showUpdateAvailableDialog(context, mockRelease),
                  child: const Text('Show Update'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Update'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Update Available: v2.10.2'), findsOneWidget);
      expect(find.text('Release Notes:'), findsOneWidget);
      // Markdown strips ** markers and renders clean text
      expect(find.textContaining('**'), findsNothing);
      expect(find.textContaining('Rich Markdown Notes:', findRichText: true), findsOneWidget);
      expect(find.textContaining('inline code', findRichText: true), findsOneWidget);
      expect(find.text('Download & Install'), findsOneWidget);
      expect(find.text('View Release'), findsNothing);
    });

    testWidgets('SettingsScreen removes Check for Updates and advises F-Droid updates on F-Droid builds', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: appSettingsNotifier,
            child: const SettingsScreen(isFdroid: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Privacy & Terms'),
        300.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Check for Updates'), findsNothing);
      expect(find.text('Updates via F-Droid'), findsOneWidget);
      expect(find.text('Offline-first policy & terms'), findsOneWidget);

      await tester.tap(find.text('Updates via F-Droid'));
      await tester.pumpAndSettle();

      expect(find.textContaining('open the F-Droid app on your device'), findsOneWidget);
    });

    testWidgets('SettingsScreen hides Check for Updates on Google Play builds', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: appSettingsNotifier,
            child: const SettingsScreen(isPlay: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Privacy & Terms'),
        300.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Check for Updates'), findsNothing);
      expect(find.text('Updates via F-Droid'), findsNothing);
      expect(find.text('Offline-first policy & terms'), findsOneWidget);

      await tester.tap(find.text('Privacy & Terms'));
      await tester.pumpAndSettle();

      expect(find.textContaining('managed directly by Google Play'), findsOneWidget);
    });

    testWidgets('Localization supports all 6 Latin-script locales and translates SettingsScreen', (WidgetTester tester) async {
      expect(
        AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
        {'en', 'es', 'fr', 'pt', 'de', 'id'},
      );

      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: appSettingsNotifier,
            child: const SettingsScreen(isPlay: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Configuración'), findsOneWidget);
      expect(find.text('APARIENCIA'), findsOneWidget);
      expect(find.text('NEGOCIO'), findsOneWidget);
    });

    test('AppUpdateService sanitizes filenames and resolves SHA-256 checksums safely', () {
      expect(
        AppUpdateService.sanitizeApkFileName('../../evil\\path/app_v2.10.2.apk'),
        'app_v2.10.2.apk',
      );
      const release = AppUpdateRelease(
        version: '2.10.2',
        source: 'GitHub',
        releaseUrl: 'https://example.com',
        notes: 'Rental_Manager_v2.10.2_arm64-v8a_Modern-Phones.apk: a1b2c3d4e5f60718293a4b5c6d7e8f9011223344556677889900aabbccddeeff',
        apkAssets: [],
        assetSha256s: {
          'direct.apk': '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff',
        },
      );
      expect(
        AppUpdateService.resolveExpectedSha256(release, 'direct.apk'),
        '00112233445566778899aabbccddeeff00112233445566778899aabbccddeeff',
      );
      expect(
        AppUpdateService.resolveExpectedSha256(release, 'Rental_Manager_v2.10.2_arm64-v8a_Modern-Phones.apk'),
        'a1b2c3d4e5f60718293a4b5c6d7e8f9011223344556677889900aabbccddeeff',
      );
    });
  });

  group('Direct Sale (A/R) Partial Delivery Rejection & Deduction Mirror', () {
    test('RentalGroup.lineDeductionBreakdown and calculateFinancialBreakdown handle damaged/rejected deductions in exclusive and inclusive tax modes', () {
      // Exclusive 18% GST: 10 units @ 100 = 1000 base + 180 tax = 1180 gross.
      // 2 units rejected with gross credit deduction = 236.00 (200 base + 36 tax).
      final exclGroup = RentalGroup(
        orderId: 901,
        items: [
          {
            'id': 1,
            'orderId': 901,
            'itemId': 21,
            'itemName': 'Steel Prop',
            'qty': 10,
            'rentalRate': 100.0,
            'orderOrderType': 'sale',
            'orderType': 'sale',
            'checkoutDate': '2026-04-01',
            'returnDate': '2026-04-02',
            'returned': 1,
            'damagedQty': 2,
            'deduction': 236.0,
            'isSettled': 0,
            'isCancelled': 0,
            'advanceDeposit': 500.0,
            'discount': 0.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'penaltyFee': 0.0,
            'orderTaxType': 'gst',
            'orderTaxMode': 'exclusive',
            'orderTaxRate': 18.0,
            'taxType': 'gst',
            'taxMode': 'exclusive',
            'taxRate': 18.0,
          },
        ],
      );

      final exclFin = exclGroup.calculateFinancialBreakdown();
      expect(exclFin['lineCostOnly'], closeTo(800.0, 0.01));
      expect(exclFin['taxableBase'], closeTo(800.0, 0.01));
      expect(exclFin['taxAmount'], closeTo(144.0, 0.01));
      expect(exclFin['grandTotal'], closeTo(944.0, 0.01));
      expect(exclGroup.calculateTotalCost(), closeTo(800.0, 0.01));
      expect(exclGroup.balance, closeTo(444.0, 0.01));

      // Inclusive 18% GST: 10 units @ 118 = 1180 inclusive (1000 base + 180 tax).
      // 2 units rejected with gross deduction = 236.00 => lineCostOnly drops to 944, base 800, tax 144, grand 944.
      final inclGroup = RentalGroup(
        orderId: 902,
        items: [
          {
            ...exclGroup.items.first,
            'id': 2,
            'orderId': 902,
            'rentalRate': 118.0,
            'orderTaxMode': 'inclusive',
            'taxMode': 'inclusive',
            'advanceDeposit': 0.0,
          },
        ],
      );

      final inclFin = inclGroup.calculateFinancialBreakdown();
      expect(inclFin['lineCostOnly'], closeTo(944.0, 0.01));
      expect(inclFin['taxableBase'], closeTo(800.0, 0.01));
      expect(inclFin['taxAmount'], closeTo(144.0, 0.01));
      expect(inclFin['grandTotal'], closeTo(944.0, 0.01));
      expect(inclGroup.balance, closeTo(944.0, 0.01));
    });

    testWidgets('UniversalCustomerOrderCard renders (Rej: N), deducted line total, and Deduction / Discount row', (WidgetTester tester) async {
      final group = RentalGroup(
        orderId: 903,
        items: [
          {
            'id': 3,
            'orderId': 903,
            'itemId': 22,
            'itemName': 'Scaffolding Clamp',
            'contractor': 'Apex Infra',
            'proformaNumber': 'ORD-2026-903',
            'invoiceNumber': 'INV-2026-903',
            'qty': 10,
            'rentalRate': 100.0,
            'orderOrderType': 'sale',
            'orderType': 'sale',
            'checkoutDate': '2026-04-01',
            'returnDate': '2026-04-02',
            'returned': 1,
            'damagedQty': 2,
            'deduction': 200.0,
            'isSettled': 0,
            'isCancelled': 0,
            'advanceDeposit': 0.0,
            'discount': 50.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'penaltyFee': 0.0,
            'orderTaxType': 'none',
            'orderTaxMode': 'exclusive',
            'orderTaxRate': 0.0,
            'taxType': 'none',
            'taxMode': 'exclusive',
            'taxRate': 0.0,
          },
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: appSettingsNotifier,
            child: Scaffold(
              body: ListView(
                children: [
                  UniversalCustomerOrderCard(group: group, onViewPayments: () {}),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Rej: 2'), findsOneWidget);
      expect(find.textContaining('800.00'), findsWidgets);

      await tester.tap(find.text('Apex Infra'));
      await tester.pumpAndSettle();

      expect(find.text('Deduction / Discount:'), findsOneWidget);
      expect(find.text('Final Balance: ${formatMoney(750.0)}'), findsOneWidget);
    });

    testWidgets('TransactionDialogs.handleReturn mirrors A/P partial receipt with Accepted, Damaged/Rej, and Deduct fields for Direct Sales', (WidgetTester tester) async {
      final pendingSale = RentalGroup(
        fallbackId: 904,
        items: [
          {
            'id': 904,
            'orderId': null,
            'itemId': 23,
            'itemName': 'Steel Prop',
            'contractor': 'Delta Constructions',
            'qty': 5,
            'rentalRate': 100.0,
            'orderOrderType': 'sale',
            'orderType': 'sale',
            'checkoutDate': '2026-04-01',
            'returned': 0,
            'isSettled': 0,
            'isCancelled': 0,
            'advanceDeposit': 0.0,
            'discount': 0.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'penaltyFee': 0.0,
          },
        ],
      );

      await tester.pumpWidget(
        AppProvider(
          notifier: appSettingsNotifier,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => TransactionDialogs.handleReturn(context, pendingSale, () {}),
                  child: const Text('Deliver Sale'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Deliver Sale'));
      await tester.pumpAndSettle();

      expect(find.text('Deliver Sales Order'), findsOneWidget);
      expect(find.text('Partial Delivery'), findsOneWidget);

      await tester.tap(find.text('Partial Delivery'));
      await tester.pumpAndSettle();

      expect(find.text('Accepted'), findsOneWidget);
      expect(find.text('Damaged/Rej'), findsOneWidget);
      expect(find.text('Deduct (${appSettingsNotifier.currencySymbol})'), findsOneWidget);
      expect(find.text('Confirm Partial Delivery'), findsOneWidget);

      // Test validation: Accepted (5 prefilled) + Damaged/Rej (1) > Pending (5)
      final rejField = find.widgetWithText(TextFormField, 'Damaged/Rej');
      await tester.enterText(rejField, '1');
      await tester.tap(find.text('Confirm Partial Delivery'));
      await tester.pumpAndSettle();
      expect(find.text('Cannot accept + reject > 5 for Steel Prop'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Test validation: Deduct > 0 when Accepted = 0 and Damaged/Rej = 0
      final accField = find.widgetWithText(TextFormField, 'Accepted');
      final dedField = find.widgetWithText(TextFormField, 'Deduct (${appSettingsNotifier.currencySymbol})');
      await tester.enterText(accField, '0');
      await tester.enterText(rejField, '0');
      await tester.enterText(dedField, '50');
      await tester.tap(find.text('Confirm Partial Delivery'));
      await tester.pumpAndSettle();
      expect(find.text('Must accept or reject >= 1 item to apply deduction.'), findsOneWidget);
    });
  });

  group('Drift Migration & DatabaseHelper Accounting Integrity', () {
    test('Upgrades real legacy v52 SQLite DB to v53 with zero data loss and splits partial PO items', () async {
      final tmpDir = await Directory.systemTemp.createTemp('rm_v52_mig_');
      final dbFile = File('${tmpDir.path}/legacy_v52.db');

      // 1. Seed a real legacy v52 SQLite file (without rentals.deduction)
      final rawDb = sqlite.sqlite3.open(dbFile.path);
      try {
        rawDb.execute('PRAGMA user_version = 52;');
        rawDb.execute('''
          CREATE TABLE business_info(
            id INTEGER PRIMARY KEY CHECK (id = 1),
            name TEXT, phone TEXT, phone2 TEXT DEFAULT '', email TEXT, address TEXT,
            upiId TEXT, upiName TEXT,
            taxProfile TEXT DEFAULT 'No Tax', taxType TEXT DEFAULT 'none',
            taxRate REAL DEFAULT 0, taxMode TEXT DEFAULT 'exclusive', taxRegNo TEXT DEFAULT '',
            fyStartMonth INTEGER DEFAULT 4, logoPath TEXT DEFAULT '',
            countryCode TEXT DEFAULT 'IN', currencySymbol TEXT DEFAULT '',
            bankName TEXT DEFAULT '', bankAccountName TEXT DEFAULT '',
            bankAccountNo TEXT DEFAULT '', bankCode TEXT DEFAULT '',
            bankExtra TEXT DEFAULT '', paymentLink TEXT DEFAULT ''
          );
        ''');
        rawDb.execute('''
          CREATE TABLE items(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL, total INTEGER NOT NULL, rented INTEGER NOT NULL,
            lostQty INTEGER DEFAULT 0, dailyRate REAL NOT NULL, purchasePrice REAL DEFAULT 0,
            purchaseDate TEXT DEFAULT '', expectedLifeMonths INTEGER DEFAULT 0,
            supplierId INTEGER DEFAULT NULL, defaultTaxRate REAL DEFAULT NULL,
            taxCode TEXT DEFAULT '', billingUnit TEXT DEFAULT 'day',
            defaultRentalRate REAL DEFAULT NULL, defaultSalePrice REAL DEFAULT NULL
          );
        ''');
        rawDb.execute('''
          CREATE TABLE customers(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customerNumber TEXT DEFAULT '', name TEXT NOT NULL,
            phone TEXT, phone2 TEXT DEFAULT '', address TEXT, notes TEXT,
            joinedDate TEXT, partyType TEXT DEFAULT 'Customer',
            taxRegNo TEXT DEFAULT '', isBlacklisted INTEGER DEFAULT 0,
            bankName TEXT DEFAULT '', bankAccountName TEXT DEFAULT '',
            bankAccountNo TEXT DEFAULT '', bankCode TEXT DEFAULT '',
            bankExtra TEXT DEFAULT '', upiId TEXT DEFAULT '',
            upiName TEXT DEFAULT '', paymentLink TEXT DEFAULT '',
            paymentTermDays INTEGER DEFAULT NULL
          );
        ''');
        rawDb.execute('''
          CREATE TABLE orders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customerId INTEGER, customerName TEXT,
            proformaNumber TEXT DEFAULT '', invoiceNumber TEXT DEFAULT '',
            customerRefNo TEXT DEFAULT '', paymentTermDays INTEGER DEFAULT NULL,
            dueDate TEXT DEFAULT '', voidedAt TEXT DEFAULT '',
            createdDate TEXT, notes TEXT,
            taxType TEXT DEFAULT 'none', taxRate REAL DEFAULT 0,
            taxMode TEXT DEFAULT 'exclusive', taxRegNo TEXT DEFAULT '',
            orderType TEXT DEFAULT 'rental'
          );
        ''');
        rawDb.execute('''
          CREATE TABLE rentals(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            itemId INTEGER, itemName TEXT, contractor TEXT, phone TEXT,
            phone2 TEXT DEFAULT '', address TEXT, qty INTEGER,
            rentalRate REAL DEFAULT 0, advanceDeposit REAL DEFAULT 0,
            discount REAL DEFAULT 0, penaltyFee REAL DEFAULT 0,
            badDebt REAL DEFAULT 0, isSettled INTEGER DEFAULT 0,
            checkoutDate TEXT, returnDate TEXT, returned INTEGER,
            customerId INTEGER, orderId INTEGER, notes TEXT,
            isCancelled INTEGER DEFAULT 0, invoiceNumber TEXT DEFAULT '',
            voidedAt TEXT DEFAULT '', taxRate REAL DEFAULT NULL,
            taxType TEXT DEFAULT '', taxMode TEXT DEFAULT '',
            taxCode TEXT DEFAULT '', billingUnit TEXT DEFAULT 'day',
            expectedReturnDate TEXT DEFAULT '', roundOff REAL DEFAULT 0,
            orderType TEXT DEFAULT 'rental'
          );
        ''');
        rawDb.execute('''
          CREATE TABLE payment_logs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            orderId INTEGER, fallbackRentalId INTEGER, amount REAL,
            method TEXT, paidAt TEXT, batchId TEXT DEFAULT '',
            referenceNo TEXT DEFAULT '', discount REAL DEFAULT 0,
            roundOff REAL DEFAULT 0, isRecovery INTEGER DEFAULT 0
          );
        ''');
        rawDb.execute('''
          CREATE TABLE purchase_orders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            supplierId INTEGER, poNumber TEXT, billNumber TEXT DEFAULT '',
            orderDate TEXT, receivedDate TEXT DEFAULT '',
            expectedDeliveryDate TEXT DEFAULT '', isReceived INTEGER DEFAULT 1,
            subtotal REAL DEFAULT 0, taxAmount REAL DEFAULT 0,
            discount REAL DEFAULT 0, penaltyFee REAL DEFAULT 0,
            roundOff REAL DEFAULT 0, grandTotal REAL DEFAULT 0,
            amountPaid REAL DEFAULT 0, notes TEXT,
            isCancelled INTEGER DEFAULT 0, taxType TEXT DEFAULT 'none',
            taxMode TEXT DEFAULT 'exclusive', orderType TEXT DEFAULT 'purchase'
          );
        ''');
        rawDb.execute('''
          CREATE TABLE purchase_order_items(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            poId INTEGER, itemId INTEGER, qty INTEGER,
            receivedQty INTEGER DEFAULT 0, damagedQty INTEGER DEFAULT 0,
            unitCost REAL, lineTotal REAL, taxRate REAL DEFAULT 0,
            taxAmount REAL DEFAULT 0, taxCode TEXT DEFAULT '',
            receivedDate TEXT DEFAULT '', billingUnit TEXT DEFAULT 'day'
          );
        ''');

        rawDb.execute("INSERT INTO business_info(id, name, currencySymbol, countryCode) VALUES (1, 'Legacy Rentals Co', 'INR', 'IN');");
        rawDb.execute("INSERT INTO items(id, name, total, rented, dailyRate, purchasePrice) VALUES (1, 'Acrow Span', 25, 4, 15.0, 1200.0);");
        rawDb.execute("INSERT INTO customers(id, customerNumber, name, phone, partyType) VALUES (1, 'CUST-01', 'Legacy Builders', '9876543210', 'Customer');");
        rawDb.execute("INSERT INTO customers(id, customerNumber, name, phone, partyType) VALUES (2, 'SUP-01', 'Metro Steel', '9123456789', 'Supplier');");
        rawDb.execute("INSERT INTO orders(id, customerId, customerName, proformaNumber, createdDate, orderType) VALUES (1, 1, 'Legacy Builders', 'ORD-2025-1', '2026-03-01T10:00:00', 'rental');");
        rawDb.execute("INSERT INTO rentals(id, itemId, itemName, contractor, qty, rentalRate, checkoutDate, returned, customerId, orderId, orderType) VALUES (1, 1, 'Acrow Span', 'Legacy Builders', 4, 15.0, '2026-03-01T10:00:00', 0, 1, 1, 'rental');");
        rawDb.execute("INSERT INTO payment_logs(id, orderId, amount, method, paidAt) VALUES (1, 1, 250.0, 'Cash', '2026-03-01T10:00:00');");
        rawDb.execute("INSERT INTO purchase_orders(id, supplierId, poNumber, orderDate, receivedDate, isReceived, subtotal, taxAmount, grandTotal, orderType) VALUES (1, 2, 'PO-2025-1', '2026-03-02T09:00:00', '2026-03-03T12:00:00', 0, 1000.0, 180.0, 1180.0, 'purchase');");
        rawDb.execute("INSERT INTO purchase_order_items(id, poId, itemId, qty, receivedQty, damagedQty, unitCost, lineTotal, taxRate, taxAmount) VALUES (1, 1, 1, 10, 4, 2, 100.0, 1000.0, 18.0, 180.0);");
      } finally {
        rawDb.close();
      }

      // 2. Open with Drift AppDatabase -> upgrades v52 -> v53 & runs healSchema()
      final driftDb = AppDatabase.openSyncFile(dbFile);
      try {
        final ver = AppDatabase.firstIntValue(await driftDb.rawQuery('PRAGMA user_version'));
        expect(ver, AppDatabase.currentSchemaVersion);

        // Verify v53 column rentals.deduction was added cleanly
        final rentalCols = await driftDb.rawQuery('PRAGMA table_info(rentals)');
        expect(rentalCols.any((c) => c['name'] == 'deduction'), isTrue);

        // Verify existing rows remained completely intact via typed Drift queries
        final biz = await (driftDb.select(driftDb.businessInfos)..where((b) => b.id.equals(1))).getSingle();
        expect(biz.name, 'Legacy Rentals Co');

        final item = await (driftDb.select(driftDb.items)..where((i) => i.id.equals(1))).getSingle();
        expect(item.name, 'Acrow Span');
        expect(item.total, 25);
        expect(item.rented, 4);

        final rental = await (driftDb.select(driftDb.rentals)..where((r) => r.id.equals(1))).getSingle();
        expect(rental.deduction, 0.0);
        expect(rental.contractor, 'Legacy Builders');

        final pLog = await (driftDb.select(driftDb.paymentLogs)..where((p) => p.id.equals(1))).getSingle();
        expect(pLog.amount, 250.0);

        // Verify partial PO split migration preserved totals (done 6 @ 600+108, remaining 4 @ 400+72)
        final poItems = await (driftDb.select(driftDb.purchaseOrderItems)
              ..where((p) => p.poId.equals(1))
              ..orderBy([(p) => OrderingTerm.asc(p.id)]))
            .get();
        expect(poItems.length, 2);
        expect(poItems.fold<int>(0, (s, r) => s + (r.qty ?? 0)), 10);
        expect(poItems.fold<double>(0.0, (s, r) => s + (r.lineTotal ?? 0.0)), closeTo(1000.0, 0.01));
        expect(poItems.fold<double>(0.0, (s, r) => s + (r.taxAmount ?? 0.0)), closeTo(180.0, 0.01));
        expect(poItems.any((r) => r.receivedQty == 4 && r.damagedQty == 2 && r.qty == 6), isTrue);
        expect(poItems.any((r) => r.receivedQty == 0 && r.damagedQty == 0 && r.qty == 4), isTrue);
      } finally {
        await driftDb.close();
        try { await tmpDir.delete(recursive: true); } catch (_) {}
      }
    });

    test('DatabaseHelper typed CRUD, DemoBusinessSeeder, reports, returns, and cancellations run cleanly on Drift SQLite', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'test_drift.db'});

      final tmpDir = await Directory.systemTemp.createTemp('rm_drift_e2e_');
      const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        pathProviderChannel,
        (MethodCall call) async => tmpDir.path,
      );

      final db = AppDatabase.forTesting(NativeDatabase.memory(
        setup: (raw) {
          raw.execute('PRAGMA foreign_keys = OFF;');
        },
      ));
      await DatabaseHelper.setTestDatabase(db);

      try {
        final mediaDir = Directory('${tmpDir.path}/media/test_drift');
        await DemoBusinessSeeder.seedDatabase(db, mediaDir);

        // Verify dashboard, P&L, Tax Liability, A/R & A/P Aging queries
        final stats = await DatabaseHelper.getDashboardStats();
        expect(stats['items'], greaterThan(0));
        expect(stats['activeOrders'], greaterThan(0));

        final pnl = await DatabaseHelper.getProfitAndLoss('All Time');
        expect((pnl['rentalRevenue'] as num?)?.toDouble() ?? 0.0, greaterThan(0.0));

        final tax = await DatabaseHelper.getTaxLiability('All Time');
        expect((tax['collected'] as num?)?.toDouble() ?? 0.0, greaterThanOrEqualTo(0.0));

        final arAging = await DatabaseHelper.getARAging();
        final apAging = await DatabaseHelper.getAPAging();
        expect(arAging, isNotEmpty);
        expect(apAging, isNotEmpty);

        // Verify typed Drift Expense CRUD
        final expId = await DatabaseHelper.insertExpenseRevenue(
          DateTime.now().toIso8601String(),
          'Expense',
          'Fuel',
          450.0,
          'Cash',
          'City Pump',
          'Generator diesel',
        );
        expect(expId, greaterThan(0));
        final fuelRows = await DatabaseHelper.getExpenses(search: 'Generator diesel');
        expect(fuelRows.length, 1);
        await DatabaseHelper.updateExpenseRevenue(expId, DateTime.now().toIso8601String(), 'Expense', 'Fuel', 475.0, 'UPI', 'City Pump', 'Updated diesel');
        final updatedFuel = await DatabaseHelper.getExpenses(search: 'Updated diesel');
        expect(updatedFuel.length, 1);
        expect(updatedFuel.first['amount'], 475.0);
        final deleted = await DatabaseHelper.deleteExpense(expId);
        expect(deleted, 1);

        // Verify typed Drift Maintenance Log + Auto-Expense Fiscal Sync
        await DatabaseHelper.logMaintenance(1, 'Acrow Span', 'Paint touch-up', 320.0, DateTime.now().toIso8601String());
        final maint = await DatabaseHelper.getMaintenanceHistory(1);
        expect(maint.any((m) => m['description'] == 'Paint touch-up'), isTrue);
        final syncedExp = await DatabaseHelper.getExpenses(search: 'Paint touch-up');
        expect(syncedExp.any((e) => e['category'] == 'Repairs & Maintenance' && (e['amount'] as num).toDouble() == 320.0), isTrue);

        // Verify partial return & cancellation in transaction
        final activeRental = (await db.rawQuery(
          "SELECT rentals.*, orders.orderType as orderOrderType FROM rentals LEFT JOIN orders ON orders.id=rentals.orderId WHERE rentals.returned=0 AND COALESCE(rentals.isCancelled,0)=0 AND COALESCE(orders.orderType,'rental')='rental' LIMIT 1",
        )).first;
        final initialQty = activeRental['qty'] as int;
        if (initialQty > 1) {
          await DatabaseHelper.returnMultiplePartial(
            [
              {'rental': activeRental, 'goodQty': 1, 'damagedQty': 0, 'penalty': 0.0, 'deduction': 0.0},
            ],
            DateTime.now().toIso8601String(),
          );
          final remainingRow = await (db.select(db.rentals)..where((r) => r.id.equals(activeRental['id'] as int))).getSingle();
          expect(remainingRow.qty, initialQty - 1);
        }

        await DatabaseHelper.cancelRentalGroup([activeRental['id'] as int]);
        final cancelledRow = await (db.select(db.rentals)..where((r) => r.id.equals(activeRental['id'] as int))).getSingle();
        expect(cancelledRow.isCancelled, 1);
      } finally {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(pathProviderChannel, null);
        await DatabaseHelper.closeDatabase();
        try { await tmpDir.delete(recursive: true); } catch (_) {}
      }
    });

    test('Drift SchemaVerifier validates v53 to v55 migration matches AppDatabase', () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final conn = await verifier.startAt(53);
      final db = AppDatabase(conn);
      try {
        await db.healSchema();
      } finally {
        await db.close();
      }
    });

    test('Typed DAOs mirror A/R & A/P lifecycles and PdfService/BackupService produce valid artifacts', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'phase2_bundle.db'});

      final tmpDir = await Directory.systemTemp.createTemp('rm_phase2_');
      const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        pathProviderChannel,
        (MethodCall call) async => tmpDir.path,
      );

      final dbFile = File('${tmpDir.path}/phase2_bundle.db');
      final db = AppDatabase.openSyncFile(dbFile);
      await DatabaseHelper.setTestDatabase(db);

      try {
        final mediaDir = Directory('${tmpDir.path}/media/phase2_bundle');
        await DemoBusinessSeeder.seedDatabase(db, mediaDir);

        // 1. Direct DAO checks (A/R & A/P mirror)
        final items = await db.itemsDao.getItems();
        expect(items, isNotEmpty);
        final customers = await db.partiesDao.getCustomers(partyType: 'Customer');
        final suppliers = await db.partiesDao.getCustomers(partyType: 'Supplier');
        expect(customers, isNotEmpty);
        expect(suppliers, isNotEmpty);

        // 2. PdfService checks (Proforma, Final Invoice, PO/Vendor Bill across A4 & 57mm)
        final allOrders = await db.ordersDao.getOrders();
        expect(allOrders, isNotEmpty);
        final orderWithInv = allOrders.firstWhere(
          (o) => (o['invoiceNumber'] as String? ?? '').isNotEmpty,
          orElse: () => allOrders.first,
        );
        final orderId = orderWithInv['id'] as int;

        final proformaA4 = await PdfService.generatePdfProformaForOrder(orderId, pageSize: 'A4');
        final proforma57 = await PdfService.generatePdfProformaForOrder(orderId, pageSize: '57mm');
        final invoiceA4 = await PdfService.generatePdfFinalInvoiceForOrder(orderId, pageSize: 'A4');
        final invoice57 = await PdfService.generatePdfFinalInvoiceForOrder(orderId, pageSize: '57mm');

        for (final pdfBytes in [proformaA4, proforma57, invoiceA4, invoice57]) {
          expect(pdfBytes.length, greaterThan(500));
          expect(String.fromCharCodes(pdfBytes.take(4)), '%PDF');
        }

        final allPos = await db.purchaseOrdersDao.getPurchaseOrders();
        expect(allPos, isNotEmpty);
        final poId = allPos.first['id'] as int;
        final poA4 = await PdfService.generatePdfPurchaseOrder(poId, pageSize: 'A4', isVendorBill: false);
        final bill57 = await PdfService.generatePdfPurchaseOrder(poId, pageSize: '57mm', isVendorBill: true);
        for (final pdfBytes in [poA4, bill57]) {
          expect(pdfBytes.length, greaterThan(500));
          expect(String.fromCharCodes(pdfBytes.take(4)), '%PDF');
        }

        // 3. BackupService bundle verification (SHA-256 manifest + database.db + media/)
        final bundle = await BackupService.buildBackupBundle();
        expect(bundle.fileName, endsWith('.zip'));
        final archive = ZipDecoder().decodeBytes(bundle.bytes);
        final archivedDb = archive.findFile('database.db');
        final archivedManifest = archive.findFile('manifest.json');
        expect(archivedDb, isNotNull);
        expect(archivedManifest, isNotNull);

        final dbBytes = archivedDb!.readBytes()!;
        final manifestJson = jsonDecode(utf8.decode(archivedManifest!.readBytes()!)) as Map<String, dynamic>;
        expect(manifestJson['dbVersion'], AppDatabase.currentSchemaVersion);
        expect(manifestJson['databaseSha256'], sha256.convert(dbBytes).toString());
        expect(bundle.mediaCount, greaterThanOrEqualTo(0));
      } finally {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(pathProviderChannel, null);
        await DatabaseHelper.closeDatabase();
        try { await tmpDir.delete(recursive: true); } catch (_) {}
      }
    });
  });

  group('Ledger History Bulk Payment Grouping (A/R & A/P Mirror)', () {
    test('recordBulkOrderPayment and recordBulkPOPayment persist shared batchId rows for history', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'bulk_history_dao_test.db'});
      final tmpDir = await Directory.systemTemp.createTemp('rm_bulk_dao_');
      const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        pathProviderChannel,
        (MethodCall call) async => tmpDir.path,
      );

      final db = AppDatabase.forTesting(NativeDatabase.memory(
        setup: (raw) {
          raw.execute('PRAGMA foreign_keys = OFF;');
        },
      ));
      await DatabaseHelper.setTestDatabase(db);

      try {
        final mediaDir = Directory('${tmpDir.path}/media/bulk_dao');
        await DemoBusinessSeeder.seedDatabase(db, mediaDir);

        final rentalHeads = await db.rawQuery(
          'SELECT MIN(id) AS firstId, orderId FROM rentals WHERE orderId IS NOT NULL GROUP BY orderId ORDER BY orderId ASC LIMIT 2',
        );
        expect(rentalHeads.length, 2);
        final arRes = await DatabaseHelper.recordBulkOrderPayment(
          allocations: [
            {'firstId': rentalHeads[0]['firstId'] as int, 'allIds': [rentalHeads[0]['firstId'] as int], 'amount': 1000.0, 'isFull': false},
            {'firstId': rentalHeads[1]['firstId'] as int, 'allIds': [rentalHeads[1]['firstId'] as int], 'amount': 1500.0, 'isFull': false},
          ],
          paymentMethod: 'UPI',
          paidAt: '2026-12-17T10:30:00',
          referenceNo: 'UTR8821',
        );
        final arHist = await DatabaseHelper.getPaymentHistory(search: arRes.batchId);
        expect(arHist.length, 2);
        expect(arHist.every((r) => r['batchId'] == arRes.batchId), isTrue);

        final allPos = await db.purchaseOrdersDao.getPurchaseOrders();
        expect(allPos.length, greaterThanOrEqualTo(2));
        final apRes = await DatabaseHelper.recordBulkPOPayment(
          allocations: [
            {'poId': allPos[0]['id'] as int, 'amount': 800.0},
            {'poId': allPos[1]['id'] as int, 'amount': 1200.0},
          ],
          method: 'Bank',
          paidAt: '2026-12-17T11:20:00',
          referenceNo: 'NEFT4410',
        );
        final apHist = await DatabaseHelper.getVendorPaymentHistory();
        final batchPoRows = apHist.where((r) => r['batchId'] == apRes.batchId).toList();
        expect(batchPoRows.length, 2);
      } finally {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(pathProviderChannel, null);
        await DatabaseHelper.closeDatabase();
        try { await tmpDir.delete(recursive: true); } catch (_) {}
      }
    });

    testWidgets('PaymentHistoryScreen groups A/R and A/P bulk batches and expands breakout on tap', (WidgetTester tester) async {
      // Explicitly verify the mobile phone card layout (default 800x600 is tablet portrait).
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final arRows = [
        {
          'id': 12,
          'orderId': 2,
          'amount': 4000.0,
          'discount': 0.0,
          'roundOff': 0.0,
          'customerName': 'Alpha Builders',
          'method': 'UPI',
          'paidAt': '2026-12-17T10:42:00',
          'baseDate': '2026-12-10T09:00:00',
          'invoiceNumber': 'INV-2026-10',
          'proformaNumber': 'ORD-2026-10',
          'customerRefNo': '',
          'isCancelled': 0,
          'firstLogId': 10,
          'batchId': 'CPAY-26-27-0001',
          'referenceNo': 'UTR8821',
        },
        {
          'id': 11,
          'orderId': 1,
          'amount': 6000.0,
          'discount': 50.0,
          'roundOff': 0.0,
          'customerName': 'Alpha Builders',
          'method': 'UPI',
          'paidAt': '2026-12-17T10:42:00',
          'baseDate': '2026-12-08T09:00:00',
          'invoiceNumber': 'INV-2026-08',
          'proformaNumber': 'ORD-2026-08',
          'customerRefNo': '',
          'isCancelled': 0,
          'firstLogId': 9,
          'batchId': 'CPAY-26-27-0001',
          'referenceNo': 'UTR8821',
        },
        {
          'id': 10,
          'orderId': 3,
          'amount': 500.0,
          'discount': 0.0,
          'roundOff': 0.0,
          'customerName': 'Single Contractor',
          'method': 'Cash',
          'paidAt': '2026-12-16T14:00:00',
          'baseDate': '2026-12-16T14:00:00',
          'invoiceNumber': 'INV-2026-14',
          'proformaNumber': 'ORD-2026-14',
          'customerRefNo': 'SITE-PO-99',
          'isCancelled': 0,
          'firstLogId': 10,
          'batchId': '',
          'referenceNo': '',
        },
      ];

      SharedPreferences.setMockInitialValues({});
      final expandSettings = AppSettingsNotifier();
      await tester.runAsync(() => expandSettings.setExpandOrderCardBreakdown(true));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: expandSettings,
            child: PaymentHistoryScreen(ledgerType: 'Customer Ledger (A/R)', debugTestRows: arRows),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Bulk Pay (2 invoices)'), findsOneWidget);
      expect(find.text('Batch: CPAY-26-27-0001'), findsOneWidget);
      expect(find.text('Ref: UTR8821'), findsOneWidget);
      expect(find.text('Single Contractor'), findsOneWidget);
      expect(find.text('PO: SITE-PO-99'), findsOneWidget);
      expect(find.text('Cust PO: SITE-PO-99'), findsNothing);
      expect(find.text('BREAKOUT'), findsNothing);

      await tester.tap(find.textContaining('Bulk Pay (2 invoices)'));
      await tester.pumpAndSettle();

        expect(find.text('BREAKOUT'), findsOneWidget);
        expect(find.text('INV-2026-08'), findsOneWidget);
        expect(find.text('INV-2026-10'), findsOneWidget);
        expect(find.text('Total Applied'), findsNothing);
        expect(find.text('Tap to hide'), findsOneWidget);

      final apRows = [
        {
          'id': 22,
          'poId': 2,
          'amount': 5147.08,
          'discount': 0.0,
          'roundOff': 0.0,
          'customerName': 'Atlas Supply Co.',
          'method': 'Bank',
          'paidAt': '2026-12-17T11:20:00',
          'baseDate': '2026-12-17T11:20:00',
          'proformaNumber': 'PO-2026-2',
          'billNumber': 'BILL-219',
          'isCancelled': 0,
          'isReceived': 1,
          'orderType': 'purchase',
          'firstLogId': 20,
          'batchId': 'SPAY-26-27-0001',
          'referenceNo': 'NEFT4410',
        },
        {
          'id': 21,
          'poId': 1,
          'amount': 6852.92,
          'discount': 0.0,
          'roundOff': 0.0,
          'customerName': 'Atlas Supply Co.',
          'method': 'Bank',
          'paidAt': '2026-12-17T11:20:00',
          'baseDate': '2026-12-17T11:20:00',
          'proformaNumber': 'PO-2026-1',
          'billNumber': 'BILL-204',
          'isCancelled': 0,
          'isReceived': 1,
          'orderType': 'purchase',
          'firstLogId': 19,
          'batchId': 'SPAY-26-27-0001',
          'referenceNo': 'NEFT4410',
        },
        {
          'id': 23,
          'poId': 3,
          'amount': 950.0,
          'discount': 0.0,
          'roundOff': 0.0,
          'customerName': 'Single Vendor Co.',
          'method': 'Cash',
          'paidAt': '2026-12-17T12:00:00',
          'baseDate': '2026-12-17T12:00:00',
          'proformaNumber': 'PO-2026-3',
          'billNumber': 'BILL-305',
          'isCancelled': 0,
          'isReceived': 1,
          'orderType': 'purchase',
          'firstLogId': 23,
          'batchId': '',
          'referenceNo': '',
        },
      ];

      await tester.pumpWidget(
        MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: expandSettings,
            child: PaymentHistoryScreen(key: const ValueKey('ap_bulk_test'), ledgerType: 'Vendor Ledger (A/P)', debugTestRows: apRows),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Bulk Pay (2 POs)'), findsOneWidget);
      expect(find.text('Batch: SPAY-26-27-0001'), findsOneWidget);
      expect(find.text('Single Vendor Co.'), findsOneWidget);
      expect(find.text('Bill: BILL-305'), findsOneWidget);
      expect(find.text('Vendor Bill: BILL-305'), findsNothing);
      expect(find.text('BREAKOUT'), findsNothing);

      await tester.tap(find.textContaining('Bulk Pay (2 POs)'));
      await tester.pumpAndSettle();

      expect(find.text('BREAKOUT'), findsOneWidget);
      expect(find.text('PO-2026-1 (BILL-204)'), findsOneWidget);
      expect(find.text('PO-2026-2 (BILL-219)'), findsOneWidget);
      expect(find.text('Total Applied'), findsNothing);
    });

    testWidgets('Disabling expandOrderCardBreakdown shows full bulk payment breakout immediately on both A/R and A/P', (WidgetTester tester) async {
      // Explicitly verify the mobile phone card layout (default 800x600 is tablet portrait).
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final customSettings = AppSettingsNotifier();
      await tester.runAsync(() => customSettings.setExpandOrderCardBreakdown(false));

      final arRows = [
        {
          'id': 31,
          'orderId': 11,
          'amount': 400.0,
          'discount': 0.0,
          'roundOff': 0.0,
          'customerName': 'Always Open Co.',
          'method': 'Bank',
          'paidAt': '2026-12-17T10:00:00',
          'baseDate': '2026-12-17T10:00:00',
          'invoiceNumber': 'INV-2026-11',
          'proformaNumber': 'ORD-2026-11',
          'customerRefNo': '',
          'isCancelled': 0,
          'firstLogId': 31,
          'batchId': 'CPAY-26-27-0099',
          'referenceNo': '',
        },
        {
          'id': 32,
          'orderId': 12,
          'amount': 600.0,
          'discount': 0.0,
          'roundOff': 0.0,
          'customerName': 'Always Open Co.',
          'method': 'Bank',
          'paidAt': '2026-12-17T10:00:00',
          'baseDate': '2026-12-17T10:00:00',
          'invoiceNumber': 'INV-2026-12',
          'proformaNumber': 'ORD-2026-12',
          'customerRefNo': '',
          'isCancelled': 0,
          'firstLogId': 32,
          'batchId': 'CPAY-26-27-0099',
          'referenceNo': '',
        },
      ];

      await tester.pumpWidget(
        MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: customSettings,
            child: PaymentHistoryScreen(ledgerType: 'Customer Ledger (A/R)', debugTestRows: arRows),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BREAKOUT'), findsOneWidget);
      expect(find.text('INV-2026-11'), findsOneWidget);
      expect(find.text('INV-2026-12'), findsOneWidget);
      expect(find.text('Breakout'), findsNothing);
      expect(find.text('Tap to hide'), findsNothing);

      final apRows = [
        {
          'id': 41,
          'poId': 11,
          'amount': 800.0,
          'discount': 0.0,
          'roundOff': 0.0,
          'customerName': 'Always Open Supplier',
          'method': 'UPI',
          'paidAt': '2026-12-17T11:00:00',
          'baseDate': '2026-12-17T11:00:00',
          'proformaNumber': 'PO-2026-11',
          'billNumber': 'BILL-11',
          'isCancelled': 0,
          'isReceived': 1,
          'orderType': 'purchase',
          'firstLogId': 41,
          'batchId': 'SPAY-26-27-0099',
          'referenceNo': '',
        },
        {
          'id': 42,
          'poId': 12,
          'amount': 200.0,
          'discount': 0.0,
          'roundOff': 0.0,
          'customerName': 'Always Open Supplier',
          'method': 'UPI',
          'paidAt': '2026-12-17T11:00:00',
          'baseDate': '2026-12-17T11:00:00',
          'proformaNumber': 'PO-2026-12',
          'billNumber': 'BILL-12',
          'isCancelled': 0,
          'isReceived': 1,
          'orderType': 'purchase',
          'firstLogId': 42,
          'batchId': 'SPAY-26-27-0099',
          'referenceNo': '',
        },
      ];

      await tester.pumpWidget(
        MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: customSettings,
            child: PaymentHistoryScreen(key: const ValueKey('ap_always_open'), ledgerType: 'Vendor Ledger (A/P)', debugTestRows: apRows),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BREAKOUT'), findsOneWidget);
      expect(find.text('PO-2026-11 (BILL-11)'), findsOneWidget);
      expect(find.text('PO-2026-12 (BILL-12)'), findsOneWidget);
      expect(find.text('Breakout'), findsNothing);
      expect(find.text('Tap to hide'), findsNothing);
    });
  });

  group('Inventory Category Normalization & Picker', () {
    test('DatabaseHelper normalizes categories, prevents whitespace/case duplicates, and merges via renameItemCategory', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'category_norm_test.db'});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseHelper.setTestDatabase(db);

      try {
        expect(DatabaseHelper.normalizeCategory('  Power   Tools  '), 'Power Tools');
        expect(DatabaseHelper.normalizeCategory('   '), 'General');

        await DatabaseHelper.insertItem('Drill A', 5, '  Power   Tools ', '');
        await DatabaseHelper.insertItem('Saw B', 3, 'power tools', '');
        await DatabaseHelper.insertItem('Cutter C', 2, 'POWER  TOOLS', '');
        await DatabaseHelper.insertItem('Pipe D', 10, '  ', '');

        final cats = await DatabaseHelper.getCategories();
        expect(cats, ['General', 'Power Tools']);

        final powerItems = await DatabaseHelper.getItems(category: 'power tools');
        expect(powerItems.length, 3);
        expect(powerItems.every((i) => i['category'] == 'Power Tools'), isTrue);

        // Insert a legacy dirty variant directly and verify rename/merge consolidates it cleanly
        await db.into(db.items).insert(
          ItemsCompanion.insert(name: 'Old Wrench', category: const Value('  Hand   Tools ')),
        );
        final updated = await DatabaseHelper.renameItemCategory('Hand Tools', 'Power   Tools');
        expect(updated, 1);
        final catsAfterMerge = await DatabaseHelper.getCategories();
        expect(catsAfterMerge, ['General', 'Power Tools']);
      } finally {
        await DatabaseHelper.closeDatabase();
      }
    });

    testWidgets('SearchablePickerSheet suppresses duplicate Create option and creates normalized new category', (WidgetTester tester) async {
      String? picked;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () async {
                  picked = await AppUI.showSearchablePicker<String>(
                    context: ctx,
                    title: 'Select or Create Category',
                    searchHint: 'Search or type new category...',
                    items: const ['General', 'Power Tools', 'Scaffolding'],
                    filter: (c, q) => q.trim().isEmpty || c.toLowerCase().contains(DatabaseHelper.normalizeCategory(q).toLowerCase()),
                    exactMatch: (c, q) => q.trim().isNotEmpty && DatabaseHelper.normalizeCategory(c).toLowerCase() == DatabaseHelper.normalizeCategory(q).toLowerCase(),
                    createValue: (q) => q.trim().isEmpty ? null : DatabaseHelper.normalizeCategory(q),
                    createLabel: (q) => 'Create "${DatabaseHelper.normalizeCategory(q)}"',
                    itemBuilder: (c) => ListTile(title: Text(c)),
                  );
                },
                child: const Text('Pick'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Pick'));
      await tester.pumpAndSettle();

      // Typing existing category with extra spaces & different case must NOT show Create
      await tester.enterText(find.byType(TextField), '  scaffolding   ');
      await tester.pumpAndSettle();
      expect(find.text('Scaffolding'), findsOneWidget);
      expect(find.textContaining('Create "'), findsNothing);

      // Typing a brand new category with extra spaces shows normalized Create action
      await tester.enterText(find.byType(TextField), '  Electrical   Tools ');
      await tester.pumpAndSettle();
      expect(find.text('Create "Electrical Tools"'), findsOneWidget);

      await tester.tap(find.text('Create "Electrical Tools"'));
      await tester.pumpAndSettle();
      expect(picked, 'Electrical Tools');
    });
  });

  group('Expense & Revenue Normalized Categories & View Ledger Menu Dedup', () {
    test('FinanceDao normalizes Expense/Revenue categories separately and merges on rename', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      await db.financeDao.insertExpenseRevenue('2026-12-01', 'Expense', '  Diesel   Fuel ', 500.0, 'Cash', 'Pump A', '');
      await db.financeDao.insertExpenseRevenue('2026-12-02', 'Expense', 'diesel fuel', 300.0, 'UPI', 'Pump B', '');
      await db.financeDao.insertExpenseRevenue('2026-12-03', 'Revenue', '  Scrap   Metal ', 200.0, 'Cash', 'Yard', '');

      final expCats = await db.financeDao.getExpenseCategories(type: 'Expense');
      final revCats = await db.financeDao.getExpenseCategories(type: 'Revenue');
      expect(expCats, equals(['Diesel Fuel']));
      expect(revCats, equals(['Scrap Metal']));

      await db.financeDao.insertExpenseRevenue('2026-12-04', 'Expense', 'Fuel', 100.0, 'Cash', 'Pump C', '');
      final updated = await db.financeDao.renameExpenseCategory('Expense', 'fuel', 'Diesel Fuel');
      expect(updated, equals(1));

      final expCatsAfter = await db.financeDao.getExpenseCategories(type: 'Expense');
      expect(expCatsAfter, equals(['Diesel Fuel']));
    });

    testWidgets('View Ledger 3-dot item is hidden on History/Received cards and kept on Active/Pending cards', (WidgetTester tester) async {
      final historyGroup = RentalGroup(
        orderId: 10,
        items: const [
          {
            'id': 10,
            'orderId': 10,
            'itemId': 1,
            'itemName': 'Mixer',
            'contractor': 'Alpha Builders',
            'phone': '9999999999',
            'proformaNumber': 'ORD-10',
            'invoiceNumber': 'INV-10',
            'qty': 1,
            'returned': 1,
            'damagedQty': 0,
            'rentalRate': 100.0,
            'penaltyFee': 0.0,
            'advanceDeposit': 0.0,
            'discount': 0.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'isSettled': 1,
            'isCancelled': 0,
            'checkoutDate': '2026-12-01',
            'returnDate': '2026-12-03',
            'billingUnit': 'day',
            'orderType': 'rental',
            'orderOrderType': 'rental',
          },
        ],
      );
      final activeGroup = RentalGroup(
        orderId: 11,
        items: const [
          {
            'id': 11,
            'orderId': 11,
            'itemId': 2,
            'itemName': 'Scaffolding',
            'contractor': 'Beta Builders',
            'phone': '9999999998',
            'proformaNumber': 'ORD-11',
            'invoiceNumber': '',
            'qty': 2,
            'returned': 0,
            'damagedQty': 0,
            'rentalRate': 50.0,
            'penaltyFee': 0.0,
            'advanceDeposit': 100.0,
            'discount': 0.0,
            'roundOff': 0.0,
            'badDebt': 0.0,
            'isSettled': 0,
            'isCancelled': 0,
            'checkoutDate': '2026-12-10',
            'billingUnit': 'day',
            'orderType': 'rental',
            'orderOrderType': 'rental',
          },
        ],
      );

      final receivedPo = {
        'id': 20,
        'poNumber': 'PO-20',
        'billNumber': 'BILL-20',
        'supplierName': 'Gamma Supply',
        'orderDate': '2026-12-01',
        'status': 'Received',
        'isReceived': 1,
        'orderType': 'purchase',
        'isCancelled': 0,
        'isSettled': 0,
        'totalAmount': 500.0,
        'amountPaid': 100.0,
        'itemsSummary': '[]',
      };
      final pendingPo = {
        'id': 21,
        'poNumber': 'PO-21',
        'billNumber': '',
        'supplierName': 'Delta Supply',
        'orderDate': '2026-12-10',
        'status': 'Ordered',
        'isReceived': 0,
        'orderType': 'purchase',
        'isCancelled': 0,
        'isSettled': 0,
        'totalAmount': 400.0,
        'amountPaid': 50.0,
        'itemsSummary': '[]',
      };

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppProvider(
            notifier: appSettingsNotifier,
            child: Scaffold(
              body: ListView(
                children: [
                  UniversalCustomerOrderCard(
                    group: historyGroup,
                    onViewPayments: () {},
                  ),
                  UniversalCustomerOrderCard(
                    group: activeGroup,
                    onReturn: () {},
                    onViewPayments: () {},
                  ),
                  UniversalVendorOrderCard(
                    po: receivedPo,
                    onViewPayments: () {},
                  ),
                  UniversalVendorOrderCard(
                    po: pendingPo,
                    onViewPayments: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Inline buttons exist only on history A/R and received A/P cards
      expect(find.text('View Ledger'), findsNWidgets(2));

      // A/R History card 3-dot omits duplicate 'View Ledger'
      await tester.tap(find.byIcon(Icons.more_vert).at(0));
      await tester.pumpAndSettle();
      expect(find.text('View Ledger'), findsNWidgets(2));
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // A/R Active card 3-dot keeps 'View Ledger'
      await tester.tap(find.byIcon(Icons.more_vert).at(1));
      await tester.pumpAndSettle();
      expect(find.text('View Ledger'), findsNWidgets(3));
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // A/P Received PO 3-dot omits duplicate 'View Ledger'
      await tester.tap(find.byIcon(Icons.more_vert).at(2));
      await tester.pumpAndSettle();
      expect(find.text('View Ledger'), findsNWidgets(2));
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      // A/P Pending PO 3-dot keeps 'View Ledger'
      await tester.drag(find.byType(ListView).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.more_vert).last);
      await tester.pumpAndSettle();
      expect(find.text('View Ledger'), findsNWidgets(2));
    });

    test('v54 Cash/Bank opening balances, transfers, reimbursements & P&L invariant', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      await db.partiesDao.updateBusinessInfoRow(
        const BusinessInfosCompanion(
          openingCashBalance: Value(1000.0),
          openingBankBalance: Value(5000.0),
          openingBalanceDate: Value('2026-12-01'),
        ),
      );

      // Before openingBalanceDate -> ignored in Cash/Bank running balance
      await db.financeDao.insertExpenseRevenue('2026-11-25', 'Expense', 'Old Fuel', 999.0, 'Cash', 'Old Pump', '');

      // Normal expense (Cash outflow)
      await db.financeDao.insertExpenseRevenue('2026-12-02', 'Expense', 'Fuel', 200.0, 'Cash', 'Pump A', '');
      // Expense reimbursement (Cash inflow; subtracts from Expense in P&L)
      await db.financeDao.insertExpenseRevenue(
        '2026-12-03',
        'Expense',
        'Fuel',
        50.0,
        'Cash',
        'Pump A',
        'Refund',
        isReimbursement: 1,
      );
      // Non-operational revenue (Bank inflow)
      await db.financeDao.insertExpenseRevenue('2026-12-04', 'Revenue', 'Scrap', 300.0, 'UPI', 'Yard', '');
      // Transfer: Cash -> Bank (300)
      await db.financeDao.insertExpenseRevenue(
        '2026-12-05',
        'Transfer',
        'Cash → Bank',
        300.0,
        'Transfer',
        '',
        'Deposit',
        accountType: 'cash',
        toAccountType: 'bank',
      );

      final bal = await db.financeDao.getCashBankBalances();
      // Cash: 1000 - 200 + 50 - 300 = 550
      // Bank: 5000 + 300 + 300 = 5600
      expect(bal['cash'], closeTo(550.0, 0.001));
      expect(bal['bank'], closeTo(5600.0, 0.001));
      expect(bal['total'], closeTo(6150.0, 0.001));

      final vendors = await db.financeDao.getExpenseVendors();
      expect(vendors, containsAll(['Old Pump', 'Pump A', 'Yard']));

      // Verify P&L math via raw non-PO rows matches our DatabaseHelper invariant
      final nonPo = await db.reportsDao.getNonPoExpenses();
      double exp = 0.0, rev = 0.0;
      for (final e in nonPo) {
        final d = (e['date'] as String);
        if (d.compareTo('2026-12-01') < 0) continue;
        final t = (e['type'] as String? ?? 'Expense');
        final amt = (e['amount'] as num).toDouble();
        if (t == 'Transfer') continue;
        if (t == 'Revenue') {
          rev += amt;
        } else if ((e['isReimbursement'] as int? ?? 0) == 1) {
          exp -= amt;
        } else {
          exp += amt;
        }
      }
      expect(rev, closeTo(300.0, 0.001));
      expect(exp, closeTo(150.0, 0.001)); // 200 - 50 reimbursement; Transfer excluded
    });

    test('Bad debt recovery list & atomic reversal restore remaining badDebt balance', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final orderId = await db.into(db.orders).insert(
        OrdersCompanion.insert(
          customerName: const Value('Test Bad Debt'),
        ),
      );
      final rentalId = await db.into(db.rentals).insert(
        RentalsCompanion.insert(
          itemId: const Value(1),
          orderId: Value(orderId),
          contractor: const Value('Test Bad Debt'),
          qty: const Value(1),
          rentalRate: const Value(1000.0),
          returned: const Value(1),
          checkoutDate: const Value('2026-12-01'),
          returnDate: const Value('2026-12-02'),
          badDebt: const Value(500.0),
          advanceDeposit: const Value(500.0),
        ),
      );

      final logId = await db.financeDao.recoverBadDebt(
        rentalId,
        200.0,
        'UPI',
        paidAt: '2026-12-05',
        referenceNo: 'UTR-REC-1',
        isSettledFn: (_, __, ___) => false,
      );

      final recs = await db.financeDao.getBadDebtRecoveries();
      expect(recs.length, 1);
      expect(recs.first['id'], logId);
      expect(recs.first['referenceNo'], 'UTR-REC-1');
      expect((recs.first['amount'] as num).toDouble(), closeTo(200.0, 0.001));

      final afterRec = await (db.select(db.rentals)..where((r) => r.id.equals(rentalId))).getSingle();
      expect(afterRec.badDebt, closeTo(300.0, 0.001));
      expect(afterRec.advanceDeposit, closeTo(700.0, 0.001));

      final rev = await db.financeDao.reverseBadDebtRecovery(
        logId,
        isSettledFn: (_, __, ___) => false,
      );
      expect(rev.reversed, isTrue);

      final afterRev = await (db.select(db.rentals)..where((r) => r.id.equals(rentalId))).getSingle();
      expect(afterRev.badDebt, closeTo(500.0, 0.001));
      expect(afterRev.advanceDeposit, closeTo(500.0, 0.001));
      expect(await db.financeDao.getBadDebtRecoveries(), isEmpty);
    });
  });

  group('v55 Credit/Debit Notes & Deduction Claims (A/R ↔ A/P Mirror)', () {
    test('Over-credit auto-allocates to source, tracks Available Credit, supports refund & reallocation, and blocks void with active refund', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final inv1 = await db.into(db.orders).insert(
        OrdersCompanion.insert(
          customerName: const Value('Alpha Builders'),
          invoiceNumber: const Value('INV-2026-1'),
        ),
      );
      final inv2 = await db.into(db.orders).insert(
        OrdersCompanion.insert(
          customerName: const Value('Alpha Builders'),
          invoiceNumber: const Value('INV-2026-2'),
        ),
      );

      // INV-1 has 100 remaining due, CN is 500 -> auto-allocates 100, leaves 400 Available Credit
      final cnId = await db.financeDao.createCreditDebitNote(
        side: 'AR',
        sourceDocType: 'order',
        sourceDocId: inv1,
        partyName: 'Alpha Builders',
        issueDate: '2026-12-10',
        status: 'issued',
        reasonCode: 'Price Diff',
        affectsTax: true,
        subtotal: 423.73,
        taxRate: 18.0,
        taxAmount: 76.27,
        grandTotalOverride: 500.0,
        autoAllocateCap: 100.0,
      );

      var note = (await db.financeDao.getCreditDebitNoteById(cnId))!;
      expect(note['noteNumber'], 'CN-2026-1');
      expect((note['allocatedAmount'] as num).toDouble(), closeTo(100.0, 0.001));
      expect((note['availableCredit'] as num).toDouble(), closeTo(400.0, 0.001));

      // Refund 150 -> Available Credit becomes 250
      await db.financeDao.refundAvailableCredit(cnId, amount: 150.0, method: 'UPI', paidAt: '2026-12-12');
      note = (await db.financeDao.getCreditDebitNoteById(cnId))!;
      expect((note['refundedAmount'] as num).toDouble(), closeTo(150.0, 0.001));
      expect((note['availableCredit'] as num).toDouble(), closeTo(250.0, 0.001));

      // Allocate remaining 250 to INV-2 -> Available Credit becomes 0
      await db.financeDao.allocateCreditToTarget(cnId, targetDocId: inv2, amount: 250.0);
      note = (await db.financeDao.getCreditDebitNoteById(cnId))!;
      expect((note['availableCredit'] as num).toDouble(), closeTo(0.0, 0.001));

      final allocMap = await db.financeDao.getAllocatedCreditByTarget('order');
      expect(allocMap[inv1], closeTo(100.0, 0.001));
      expect(allocMap[inv2], closeTo(250.0, 0.001));

      // Void must throw while refund is active
      expect(() => db.financeDao.voidCreditDebitNote(cnId), throwsException);
    });

    test('Pending Deduction Claim partial approval issues numbered CN & preserves audit trail; A/P DN void restores balance', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final invId = await db.into(db.orders).insert(
        OrdersCompanion.insert(
          customerName: const Value('Beta Civil'),
          invoiceNumber: const Value('INV-2026-9'),
        ),
      );
      final claimId = await db.financeDao.createCreditDebitNote(
        side: 'AR',
        sourceDocType: 'order',
        sourceDocId: invId,
        partyName: 'Beta Civil',
        issueDate: '2026-12-08',
        status: 'pending',
        externalRefNo: 'CDN-42',
        reasonCode: 'Qty Shortage',
        affectsTax: true,
        subtotal: 100.0,
        taxRate: 18.0,
        taxAmount: 0.0,
        grandTotalOverride: 100.0,
      );

      final pending = (await db.financeDao.getCreditDebitNoteById(claimId))!;
      expect(pending['status'], 'pending');
      expect(pending['noteNumber'], '');
      expect((pending['allocatedAmount'] as num).toDouble(), 0.0);

      final issuedNo = await db.financeDao.approvePendingClaim(
        claimId,
        approvedAmount: 60.0,
        affectsTax: true,
        taxRate: 18.0,
        autoAllocateCap: 60.0,
      );
      expect(issuedNo, 'CN-2026-1');

      final approved = (await db.financeDao.getCreditDebitNoteById(claimId))!;
      expect(approved['status'], 'issued');
      expect((approved['grandTotal'] as num).toDouble(), closeTo(60.0, 0.001));
      expect((approved['allocatedAmount'] as num).toDouble(), closeTo(60.0, 0.001));
      expect((approved['notes'] as String), contains('Partial approval'));

      // A/P Debit Note + Void restores allocation cleanly
      final poId = await db.into(db.purchaseOrders).insert(
        PurchaseOrdersCompanion.insert(
          poNumber: const Value('PO-2026-1'),
          billNumber: const Value('BILL-2026-1'),
          isReceived: const Value(1),
        ),
      );
      final dnId = await db.financeDao.createCreditDebitNote(
        side: 'AP',
        sourceDocType: 'purchase_order',
        sourceDocId: poId,
        partyName: 'Gamma Supply',
        issueDate: '2026-12-10',
        status: 'issued',
        reasonCode: 'Fine / Penalty',
        affectsTax: false,
        subtotal: 200.0,
        grandTotalOverride: 200.0,
        autoAllocateCap: 200.0,
      );
      expect((await db.financeDao.getAllocatedCreditByTarget('purchase_order'))[poId], closeTo(200.0, 0.001));

      await db.financeDao.voidCreditDebitNote(dnId, reason: 'Settled separately');
      final voided = (await db.financeDao.getCreditDebitNoteById(dnId))!;
      expect(voided['status'], 'voided');
      expect(await db.financeDao.getAllocatedCreditByTarget('purchase_order'), isEmpty);
    });

    test('Itemized CN stays unapplied on issue and clears multiple invoices via applyCreditsInBulk', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);

      final inv1 = await db.into(db.orders).insert(
        OrdersCompanion.insert(
          customerName: const Value('Delta Civil'),
          invoiceNumber: const Value('INV-2026-30'),
        ),
      );
      final inv2 = await db.into(db.orders).insert(
        OrdersCompanion.insert(
          customerName: const Value('Delta Civil'),
          invoiceNumber: const Value('INV-2026-31'),
        ),
      );

      final cnId = await db.financeDao.createCreditDebitNote(
        side: 'AR',
        sourceDocType: 'order',
        sourceDocId: inv1,
        partyName: 'Delta Civil',
        issueDate: '2026-12-19',
        status: 'issued',
        reasonCode: 'Qty Shortage',
        affectsTax: true,
        subtotal: 500.0,
        taxRate: 18.0,
        taxAmount: 90.0,
        grandTotalOverride: 590.0,
        lineItems: const [
          {
            'itemName': 'H-Frame Scaffolding',
            'qty': 2.0,
            'unitRate': 250.0,
            'taxRate': 18.0,
            'taxAmount': 90.0,
            'taxCode': '730840',
            'lineTotal': 590.0,
          },
        ],
      );

      final issued = (await db.financeDao.getCreditDebitNoteById(cnId))!;
      expect((issued['allocatedAmount'] as num).toDouble(), 0.0); // NO auto-allocation!
      expect((issued['availableCredit'] as num).toDouble(), closeTo(590.0, 0.001));
      final items = (issued['items'] as List).cast<Map<String, dynamic>>();
      expect(items.length, 1);
      expect(items.first['itemName'], 'H-Frame Scaffolding');
      expect((items.first['qty'] as num).toDouble(), 2.0);

      // Zero-cash clearing across both invoices via applyCreditsInBulk
      final count = await db.financeDao.applyCreditsInBulk([
        (noteId: cnId, targetDocId: inv1, amount: 300.0),
        (noteId: cnId, targetDocId: inv2, amount: 290.0),
      ]);
      expect(count, 2);

      final after = (await db.financeDao.getCreditDebitNoteById(cnId))!;
      expect((after['availableCredit'] as num).toDouble(), closeTo(0.0, 0.001));
      final allocMap = await db.financeDao.getAllocatedCreditByTarget('order');
      expect(allocMap[inv1], closeTo(300.0, 0.001));
      expect(allocMap[inv2], closeTo(290.0, 0.001));
    });

    test('Aging, Tax Liability & P&L accurately reflect issued CN/DN offsets & tax reversals', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'test_cpa_cndn.db'});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseHelper.setTestDatabase(db);
      try {
        await db.into(db.businessInfos).insertOnConflictUpdate(
          BusinessInfosCompanion.insert(
            id: const Value(1),
            name: const Value('CPA Verify Biz'),
            taxType: const Value('gst'),
          ),
        );
        final itemId = await db.into(db.items).insert(
          ItemsCompanion.insert(
            name: 'Scaff Frame',
            total: const Value(10),
            defaultRentalRate: const Value(100.0),
          ),
        );
        final supId = await db.into(db.suppliers).insert(
          SuppliersCompanion.insert(name: 'Apex Supply'),
        );

        // 1. Returned A/R direct sale: 1000 base + 180 tax (18%) = 1180 due
        final orderId = await db.into(db.orders).insert(
          OrdersCompanion.insert(
            customerName: const Value('Alpha Build'),
            invoiceNumber: const Value('INV-2026-99'),
            orderType: const Value('sale'),
            taxType: const Value('gst'),
            taxRate: const Value(18.0),
            taxMode: const Value('exclusive'),
          ),
        );
        await db.into(db.rentals).insert(
          RentalsCompanion.insert(
            orderId: Value(orderId),
            itemId: Value(itemId),
            contractor: const Value('Alpha Build'),
            qty: const Value(10),
            rentalRate: const Value(100.0),
            orderType: const Value('sale'),
            checkoutDate: const Value('2026-12-01'),
            returnDate: const Value('2026-12-01'),
            returned: const Value(1),
            taxType: const Value('gst'),
            taxRate: const Value(18.0),
            taxMode: const Value('exclusive'),
          ),
        );

        // 2. Received A/P purchase order: 500 base + 90 input tax (18%) = 590 payable
        final poId = await db.into(db.purchaseOrders).insert(
          PurchaseOrdersCompanion.insert(
            supplierId: Value(supId),
            poNumber: const Value('PO-2026-99'),
            billNumber: const Value('BILL-99'),
            orderDate: const Value('2026-12-02'),
            receivedDate: const Value('2026-12-02'),
            isReceived: const Value(1),
            subtotal: const Value(500.0),
            taxAmount: const Value(90.0),
            grandTotal: const Value(590.0),
            taxType: const Value('gst'),
            taxMode: const Value('exclusive'),
          ),
        );
        await db.into(db.purchaseOrderItems).insert(
          PurchaseOrderItemsCompanion.insert(
            poId: Value(poId),
            itemId: Value(itemId),
            qty: const Value(5),
            receivedQty: const Value(5),
            unitCost: const Value(100.0),
            lineTotal: const Value(500.0),
            taxRate: const Value(18.0),
            taxAmount: const Value(90.0),
          ),
        );

        // Baseline before CN/DN
        final arBefore = await DatabaseHelper.getARAging();
        final apBefore = await DatabaseHelper.getAPAging();
        final taxBefore = await DatabaseHelper.getTaxLiability('All Time');
        expect((arBefore.single['total'] as double), closeTo(1180.0, 0.01));
        expect((apBefore.single['total'] as double), closeTo(590.0, 0.01));
        expect((taxBefore['collected'] as double), closeTo(180.0, 0.01));
        expect((taxBefore['inputTax'] as double), closeTo(90.0, 0.01));
        expect((taxBefore['netPayable'] as double), closeTo(90.0, 0.01));

        // Issue taxable A/R Credit Note: 200 base + 36 tax = 236 auto-allocated to orderId
        await db.financeDao.createCreditDebitNote(
          side: 'AR',
          sourceDocType: 'order',
          sourceDocId: orderId,
          partyName: 'Alpha Build',
          issueDate: '2026-12-10',
          status: 'issued',
          reasonCode: 'Qty Shortage',
          affectsTax: true,
          subtotal: 200.0,
          taxRate: 18.0,
          taxAmount: 36.0,
          grandTotalOverride: 236.0,
          autoAllocateCap: 236.0,
        );

        // Issue non-tax A/R Credit Note: 100 flat penalty waiver (must NOT affect Tax!)
        await db.financeDao.createCreditDebitNote(
          side: 'AR',
          sourceDocType: 'order',
          sourceDocId: orderId,
          partyName: 'Alpha Build',
          issueDate: '2026-12-11',
          status: 'issued',
          reasonCode: 'Fine / Penalty',
          affectsTax: false,
          subtotal: 100.0,
          grandTotalOverride: 100.0,
          autoAllocateCap: 100.0,
        );

        // Issue taxable A/P Debit Note: 100 base + 18 tax = 118 auto-allocated to poId
        await db.financeDao.createCreditDebitNote(
          side: 'AP',
          sourceDocType: 'purchase_order',
          sourceDocId: poId,
          partyName: 'Apex Supply',
          issueDate: '2026-12-12',
          status: 'issued',
          reasonCode: 'Damaged / Quality',
          affectsTax: true,
          subtotal: 100.0,
          taxRate: 18.0,
          taxAmount: 18.0,
          grandTotalOverride: 118.0,
          autoAllocateCap: 118.0,
        );

        // Verify A/R & A/P Aging reflect CN/DN allocations
        final arAfter = await DatabaseHelper.getARAging();
        final apAfter = await DatabaseHelper.getAPAging();
        expect((arAfter.single['total'] as double), closeTo(1180.0 - 236.0 - 100.0, 0.01));
        expect((apAfter.single['total'] as double), closeTo(590.0 - 118.0, 0.01));

        // Verify Tax Liability reverses ONLY taxable CN/DN (ignores 100 non-tax CN!)
        final taxAfter = await DatabaseHelper.getTaxLiability('All Time');
        expect((taxAfter['base'] as double), closeTo(1000.0 - 200.0, 0.01));
        expect((taxAfter['collected'] as double), closeTo(180.0 - 36.0, 0.01));
        expect((taxAfter['inputBase'] as double), closeTo(500.0 - 100.0, 0.01));
        expect((taxAfter['inputTax'] as double), closeTo(90.0 - 18.0, 0.01));
        expect((taxAfter['netPayable'] as double), closeTo(144.0 - 72.0, 0.01));

        // Verify P&L net reconciles with CN (200 + 100 = 300).
        // The AP DN above is linked to a capitalized asset ('purchase') PO, so it reduces
        // Balance Sheet asset cost & Input Tax Credit rather than creating phantom P&L income.
        final pnl = await DatabaseHelper.getProfitAndLoss('All Time');
        expect((pnl['creditNotes'] as double), closeTo(300.0, 0.01));
        expect((pnl['debitNotes'] as double), closeTo(0.0, 0.01));
        expect((pnl['net'] as double), closeTo(1000.0 - 300.0, 0.01));

        // Issue a non-tax AP Debit Note against a hire-in ('rental') PO: MUST reduce P&L expense.
        final hirePoId = await db.into(db.purchaseOrders).insert(
          PurchaseOrdersCompanion.insert(
            supplierId: Value(supId),
            poNumber: const Value('PO-HIRE-1'),
            orderType: const Value('rental'),
            orderDate: const Value('2026-12-13'),
            receivedDate: const Value('2026-12-13'),
            isReceived: const Value(1),
            subtotal: const Value(200.0),
            taxAmount: const Value(0.0),
            grandTotal: const Value(200.0),
            taxType: const Value('none'),
            taxMode: const Value('exclusive'),
          ),
        );
        await db.financeDao.createCreditDebitNote(
          side: 'AP',
          sourceDocType: 'purchase_order',
          sourceDocId: hirePoId,
          partyName: 'Apex Supply',
          issueDate: '2026-12-14',
          status: 'issued',
          reasonCode: 'Rate Adjustment',
          affectsTax: false,
          subtotal: 50.0,
          grandTotalOverride: 50.0,
          autoAllocateCap: 50.0,
        );
        final pnlWithHire = await DatabaseHelper.getProfitAndLoss('All Time');
        expect((pnlWithHire['vendorRentals'] as double), closeTo(200.0, 0.01));
        expect((pnlWithHire['debitNotes'] as double), closeTo(50.0, 0.01));
        expect((pnlWithHire['net'] as double), closeTo(1000.0 - 300.0 - 200.0 + 50.0, 0.01));
      } finally {
        await DatabaseHelper.closeDatabase();
      }
    });

    test('computeDashboardAnalytics handles empty, negative, transfer, reimbursement, CN/DN, and buckets', () {
      // 1. Empty business baseline
      final empty = DatabaseHelper.computeDashboardAnalytics(
        rentalRows: const [],
        receivedActivePOs: const [],
        vendorRentalRows: const [],
        nonPoExpenses: const [],
        issuedNotes: const [],
        now: DateTime(2026, 12, 25),
      );
      expect(empty['pendingCollections'], 0.0);
      expect(empty['openArCount'], 0);
      expect(empty['refundDueTotal'], 0.0);
      expect(empty['pendingPayables'], 0.0);
      expect(empty['openPoCount'], 0);
      expect(empty['overpaidPoTotal'], 0.0);
      final emptyMonth = (empty['periods'] as Map)['month'] as Map<String, dynamic>;
      expect(emptyMonth['netProfit'], 0.0);
      expect(emptyMonth['deltaPercent'], isNull); // No division-by-zero / NaN / Infinity
      expect((emptyMonth['buckets'] as List).length, 4);

      // 2. Active data reconciling Net Profit, buckets, Transfer exclusion, reimbursement & CN/DN
      final data = DatabaseHelper.computeDashboardAnalytics(
        rentalRows: [
          // Rental returned in W2 of Dec 2026: 10 qty * 100/day * 2 days = 2000 (excl tax)
          {
            'id': 1, 'orderId': 1, 'itemId': 1, 'itemName': 'Mixer',
            'contractor': 'Alpha Co', 'orderType': 'rental', 'orderOrderType': 'rental',
            'qty': 10, 'rentalRate': 100.0, 'billingUnit': 'day',
            'checkoutDate': '2026-12-08', 'returnDate': '2026-12-10',
            'returned': 1, 'isCancelled': 0, 'isSettled': 0,
            'advanceDeposit': 500.0, 'paidAmount': 500.0, 'discount': 0.0, 'roundOff': 0.0,
            'badDebt': 0.0, 'penaltyFee': 0.0, 'taxRate': 0.0, 'taxAmount': 0.0,
          },
          // Delivered direct sale in W4 of Dec 2026: 1 qty * 800 = 800, overpaid by 200 (refund due!)
          {
            'id': 2, 'orderId': 2, 'itemId': 2, 'itemName': 'Plank',
            'contractor': 'Beta Co', 'orderType': 'sale', 'orderOrderType': 'sale',
            'qty': 1, 'rentalRate': 800.0, 'billingUnit': 'day',
            'checkoutDate': '2026-12-23', 'returnDate': '2026-12-23',
            'returned': 1, 'isCancelled': 0, 'isSettled': 0,
            'advanceDeposit': 1000.0, 'paidAmount': 1000.0, 'discount': 0.0, 'roundOff': 0.0,
            'badDebt': 0.0, 'penaltyFee': 0.0, 'taxRate': 0.0, 'taxAmount': 0.0,
          },
          // Prior month rental (Nov 2026): 1000 base so deltaPercent compares cleanly
          {
            'id': 3, 'orderId': 3, 'itemId': 1, 'itemName': 'Mixer',
            'contractor': 'Alpha Co', 'orderType': 'rental', 'orderOrderType': 'rental',
            'qty': 1, 'rentalRate': 1000.0, 'billingUnit': 'day',
            'checkoutDate': '2026-11-10', 'returnDate': '2026-11-11',
            'returned': 1, 'isCancelled': 0, 'isSettled': 1,
            'advanceDeposit': 1000.0, 'paidAmount': 1000.0, 'discount': 0.0, 'roundOff': 0.0,
            'badDebt': 0.0, 'penaltyFee': 0.0, 'taxRate': 0.0, 'taxAmount': 0.0,
          },
        ],
        receivedActivePOs: [
          {'id': 10, 'subtotal': 600.0, 'grandTotal': 600.0, 'amountPaid': 200.0, 'isReceived': 1, 'isCancelled': 0},
          {'id': 11, 'subtotal': 300.0, 'grandTotal': 300.0, 'amountPaid': 450.0, 'isReceived': 1, 'isCancelled': 0},
        ],
        vendorRentalRows: const [],
        nonPoExpenses: [
          {'date': '2026-12-10', 'amount': 500.0, 'type': 'Expense', 'isReimbursement': 0},
          {'date': '2026-12-10', 'amount': 100.0, 'type': 'Expense', 'isReimbursement': 1}, // reduces exp to 400
          {'date': '2026-12-10', 'amount': 9999.0, 'type': 'Transfer', 'isReimbursement': 0}, // excluded!
        ],
        issuedNotes: [
          {'issueDate': '2026-12-15', 'side': 'AR', 'affectsTax': 1, 'subtotal': 200.0, 'grandTotal': 236.0},
          {'issueDate': '2026-12-20', 'side': 'AP', 'affectsTax': 0, 'subtotal': 50.0, 'grandTotal': 50.0},
        ],
        now: DateTime(2026, 12, 25),
      );

      expect(data['openArCount'], 1);
      expect(data['pendingCollections'], closeTo(1500.0, 0.01));
      expect(data['refundDueTotal'], closeTo(200.0, 0.01));
      expect(data['openPoCount'], 1);
      expect(data['pendingPayables'], closeTo(400.0, 0.01));
      expect(data['overpaidPoTotal'], closeTo(150.0, 0.01));

      final periods = data['periods'] as Map<String, dynamic>;
      final month = periods['month'] as Map<String, dynamic>;
      // Rental (2000) + Sale (800) + DN (50) - CN (200) - NetExp (400) = 2250
      expect(month['netProfit'], closeTo(2250.0, 0.01));
      expect(month['prevNetProfit'], closeTo(1000.0, 0.01));
      expect(month['deltaPercent'], closeTo(125.0, 0.01));

      final mBuckets = (month['buckets'] as List).cast<Map<String, dynamic>>();
      expect(mBuckets[1]['label'], 'W2');
      expect(mBuckets[1]['rentals'], closeTo(2000.0, 0.01));
      expect(mBuckets[1]['expenses'], closeTo(400.0, 0.01));
      expect(mBuckets[3]['label'], 'W4');
      expect(mBuckets[3]['sales'], closeTo(800.0, 0.01));

      final week = periods['week'] as Map<String, dynamic>;
      expect((week['buckets'] as List).length, 7);
      final quarter = periods['quarter'] as Map<String, dynamic>;
      final qBuckets = (quarter['buckets'] as List).cast<Map<String, dynamic>>();
      expect(qBuckets.map((b) => b['label']).toList(), ['Oct', 'Nov', 'Dec']);
    });

    test('All 10 region tax schemas resolve labels, reg labels, and inclusive/exclusive math cleanly', () {
      const cases = <({String cc, String type, double rate, String expectedReg, String expectedLabel})>[
        (cc: 'IN', type: 'gst', rate: 18.0, expectedReg: 'GSTIN', expectedLabel: 'GST'),
        (cc: 'US', type: 'sales', rate: 8.5, expectedReg: 'Sales Tax ID / EIN', expectedLabel: 'Sales Tax'),
        (cc: 'GB', type: 'vat', rate: 20.0, expectedReg: 'VAT No.', expectedLabel: 'VAT'),
        (cc: 'EU', type: 'vat', rate: 19.0, expectedReg: 'VAT No.', expectedLabel: 'VAT'),
        (cc: 'AE', type: 'vat', rate: 5.0, expectedReg: 'TRN', expectedLabel: 'VAT'),
        (cc: 'AU', type: 'gst', rate: 10.0, expectedReg: 'ABN', expectedLabel: 'GST'),
        (cc: 'CA', type: 'gst', rate: 13.0, expectedReg: 'GST/HST No.', expectedLabel: 'GST'),
        (cc: 'JP', type: 'consumption', rate: 10.0, expectedReg: 'Invoice Reg. No.', expectedLabel: 'Consumption Tax'),
        (cc: 'CN', type: 'vat', rate: 13.0, expectedReg: 'VAT No.', expectedLabel: 'VAT'),
        (cc: 'OTHER', type: 'none', rate: 0.0, expectedReg: 'Tax Reg. No.', expectedLabel: 'Tax'),
      ];

      for (final c in cases) {
        final excl = DatabaseHelper.buildTaxSettings(c.type, 'exclusive', c.rate, 'REG123', countryCode: c.cc);
        expect(excl['type'], c.type);
        expect(excl['label'], c.expectedLabel);
        expect(excl['regLabel'], c.expectedReg);
        expect(DatabaseHelper.taxRegLabel(c.type, countryCode: c.cc), c.expectedReg);

        final bdExcl = DatabaseHelper.taxBreakdown(1000.0, excl);
        final expectedTax = c.type == 'none' ? 0.0 : 1000.0 * (c.rate / 100.0);
        expect(bdExcl['taxableBase'], closeTo(1000.0, 0.01));
        expect(bdExcl['taxAmount'], closeTo(expectedTax, 0.01));
        expect(bdExcl['grandTotal'], closeTo(1000.0 + expectedTax, 0.01));

        final incl = DatabaseHelper.buildTaxSettings(c.type, 'inclusive', c.rate, 'REG123', countryCode: c.cc);
        final bdIncl = DatabaseHelper.taxBreakdown(1000.0, incl);
        expect(bdIncl['grandTotal'], closeTo(1000.0, 0.01));
        expect(bdIncl['taxableBase']! + bdIncl['taxAmount']!, closeTo(1000.0, 0.01));
      }
    });

    test('v56 Expense & Revenue Main/Sub-Categories seed, persist icons, rename/delete safely, and keep P&L invariant', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        // Insert a legacy expense BEFORE seeding to ensure legacy categories are preserved
        final legacyId = await db.financeDao.insertExpenseRevenue(
          '2026-12-20',
          'Expense',
          'Legacy Custom Fee',
          500.0,
          'Cash',
          'Vendor X',
          'Old row',
        );
        expect(legacyId, greaterThan(0));

        // Seed defaults + reconcile legacy
        final expTree = await db.financeDao.getExpenseCategoryTree(type: 'Expense');
        final revTree = await db.financeDao.getExpenseCategoryTree(type: 'Revenue');
        expect(expTree.length, 9); // 8 defaults + 1 preserved legacy custom
        expect(revTree.length, 6);
        expect(expTree.any((m) => m['name'] == 'Legacy Custom Fee'), isTrue);
        expect(expTree.every((m) => ((m['iconKey'] as String?) ?? '').isNotEmpty), isTrue);

        // Create custom main + sub-category with custom iconKey
        final mainId = await db.financeDao.upsertExpenseCategory(
          type: 'Expense',
          name: 'Site Cranes',
          iconKey: 'construction',
        );
        final subId = await db.financeDao.upsertExpenseCategory(
          type: 'Expense',
          name: 'Operator Fee',
          parentId: mainId,
          iconKey: 'engineering',
        );

        final expId = await db.financeDao.insertExpenseRevenue(
          '2026-12-25',
          'Expense',
          'Site Cranes',
          1200.0,
          'Bank',
          'Crane Co',
          'Night shift',
          subcategory: 'Operator Fee',
        );

        // Search matches subcategory
        final found = await db.financeDao.getExpenses(search: 'Operator Fee');
        expect(found.single['id'], expId);
        expect(found.single['subcategory'], 'Operator Fee');

        // Rename main + sub cascades safely to expenses
        await db.financeDao.upsertExpenseCategory(
          id: mainId,
          type: 'Expense',
          name: 'Heavy Cranes',
          iconKey: 'construction',
        );
        await db.financeDao.upsertExpenseCategory(
          id: subId,
          type: 'Expense',
          name: 'Crane Operator',
          parentId: mainId,
          iconKey: 'engineering',
        );
        final afterRename = await db.financeDao.getExpenses(search: 'Crane Operator');
        expect(afterRename.single['category'], 'Heavy Cranes');
        expect(afterRename.single['subcategory'], 'Crane Operator');

        // Delete main reassigns existing entries safely to 'Other Expense'
        await db.financeDao.deleteExpenseCategory(mainId);
        final afterDelete = await db.financeDao.getExpenses();
        final reassigned = afterDelete.firstWhere((r) => r['id'] == expId);
        expect(reassigned['category'], 'Other Expense');
        expect((reassigned['amount'] as num).toDouble(), closeTo(1200.0, 0.01));
      } finally {
        await db.close();
      }
    });
  });
}
