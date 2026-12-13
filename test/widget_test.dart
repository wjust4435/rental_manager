import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

    testWidgets('UniversalCustomerOrderCard shows PENDING DELIVERY and Deliver action for pending sale', (WidgetTester tester) async {
      final pendingSale = RentalGroup(
        orderId: 46,
        items: [
          {
            'id': 5,
            'orderId': 46,
            'itemId': 13,
            'itemName': 'Steel Prop',
            'contractor': 'Acme Builders',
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
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SALE'), findsOneWidget);
      expect(find.text('PENDING DELIVERY'), findsOneWidget);
      expect(find.text('Deliver'), findsOneWidget);
      expect(find.text('Order Total:'), findsOneWidget);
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

    testWidgets('UniversalVendorOrderCard renders AWAITING RECEIPT for PO and HIRE-IN for vendor rental', (WidgetTester tester) async {
      final pendingPo = <String, dynamic>{
        'id': 201,
        'poNumber': 'PO-2026-201',
        'supplierName': 'Atlas Supply Co.',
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

      final activeHireIn = <String, dynamic>{
        'id': 202,
        'poNumber': 'PO-2026-202',
        'supplierName': 'Crest Equipment',
        'orderType': 'rental',
        'isReceived': 0,
        'isCancelled': 0,
        'orderDate': DatabaseHelper.isoDate(DateTime.now()),
        'expectedDeliveryDate': '',
        'subtotal': 0.0,
        'taxAmount': 0.0,
        'grandTotal': 0.0,
        'amountPaid': 500.0,
        'roundOff': 0.0,
        'itemsSummary': 'Tower Crane|1|1500.0|0.0|18.0|0.0||0|2|11|0||day',
      };

      await tester.pumpWidget(
        MaterialApp(
          home: AppProvider(
            notifier: appSettingsNotifier,
            child: Scaffold(
              body: ListView(
                children: [
                  UniversalVendorOrderCard(po: pendingPo),
                  UniversalVendorOrderCard(po: activeHireIn),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('AWAITING RECEIPT'), findsOneWidget);
      expect(find.text('Receive'), findsOneWidget);
      expect(find.text('HIRE-IN'), findsOneWidget);
      expect(find.text('ACTIVE HIRE-IN'), findsOneWidget);
      expect(find.text('Return'), findsOneWidget);
    });
  });
}
