import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rental_manager/main.dart';

void main() {
  testWidgets('App loads test', (WidgetTester tester) async {
    await tester.pumpWidget(const RentalManagerApp());
    expect(find.text('Rental Manager'), findsOneWidget);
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

      await tester.pumpWidget(
        MaterialApp(
          home: AppProvider(
            notifier: appSettingsNotifier,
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
      expect(find.text('RENT'), findsOneWidget);
      expect(find.text('PENDING DELIVERY'), findsNothing);
      expect(find.text('Deliver'), findsOneWidget);
      // Tap-to-Expand is enabled by default -> starts collapsed
      expect(find.text('Breakdown'), findsNWidgets(2));
      expect(find.text('Order Total:'), findsNothing);
      expect(find.textContaining('Order Total:'), findsOneWidget);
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

      expect(find.text('New Vendor Order'), findsOneWidget);
      expect(find.text('Purchase Order (Buy)'), findsOneWidget);
      expect(find.text('Rent from Vendor (Hire-In)'), findsOneWidget);
    });
  });

  testWidgets('AppUI.buildOrderEditorBody does not overflow when keyboard compresses viewport', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 440);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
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

      await tester.pumpWidget(
        MaterialApp(
          home: AppProvider(
            notifier: appSettingsNotifier,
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

      expect(find.text('PURCHASE'), findsOneWidget);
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

    testWidgets('SettingsScreen displays Tap-to-Expand Card Breakdown enabled by default and allows toggling', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final customSettings = AppSettingsNotifier();
      expect(customSettings.expandOrderCardBreakdown, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          home: AppProvider(
            notifier: customSettings,
            child: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final toggleFinder = find.widgetWithText(SwitchListTile, 'Tap-to-Expand Card Breakdown');
      expect(toggleFinder, findsOneWidget);
      expect(tester.widget<SwitchListTile>(toggleFinder).value, isTrue);

      await tester.runAsync(() async {
        await tester.tap(toggleFinder);
      });
      await tester.pumpAndSettle();

      expect(customSettings.expandOrderCardBreakdown, isFalse);
      expect(tester.widget<SwitchListTile>(toggleFinder).value, isFalse);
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
      expect(find.text('Download APK'), findsOneWidget);
      expect(find.text('View Release'), findsOneWidget);
    });

    testWidgets('SettingsScreen hides Check for Updates on F-Droid builds', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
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
      expect(find.text('Offline-first policy & terms'), findsOneWidget);
    });
  });
}
