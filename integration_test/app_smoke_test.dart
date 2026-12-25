import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rental_manager/database/database_helper.dart';
import 'package:rental_manager/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

/// Locale-independent, non-destructive integration suite covering every primary
/// tab, drawer screen, A/R ↔ A/P mirror tab, and order-creation form.
/// Safe to run against live user data: never saves, edits, or deletes records.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> checkNoError(WidgetTester tester, String step) async {
    final err = tester.takeException();
    expect(err, isNull, reason: 'Exception/overflow at step: $step -> $err');
  }

  Future<void> openDrawer(WidgetTester tester) async {
    final drawerBtn = find.byTooltip('Open navigation menu');
    if (drawerBtn.evaluate().isNotEmpty) {
      await tester.tap(drawerBtn);
    } else {
      await tester.tap(find.byIcon(Icons.menu).first);
    }
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
  }

  Future<void> openDrawerItemByIcon(
    WidgetTester tester,
    IconData icon,
    String name, {
    bool scrollDown = false,
  }) async {
    await openDrawer(tester);
    if (scrollDown) {
      final drawerList = find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(ListView),
      );
      if (drawerList.evaluate().isNotEmpty) {
        await tester.drag(drawerList.first, const Offset(0, -300));
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
      }
    }
    final target = find.descendant(
      of: find.byType(Drawer),
      matching: find.byIcon(icon),
    );
    expect(target, findsWidgets, reason: 'Drawer icon missing for $name');
    await tester.ensureVisible(target.first);
    await tester.tap(target.first);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await checkNoError(tester, 'Open $name');
  }

  Future<void> goBack(WidgetTester tester, String from) async {
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    if (nav.canPop()) {
      nav.pop();
      await tester.pumpAndSettle(const Duration(milliseconds: 600));
      await checkNoError(tester, 'Pop $from');
    }
  }

  Future<void> switchPillOrTabBar(WidgetTester tester, String screenName) async {
    final tabBar = find.byType(TabBar);
    if (tabBar.evaluate().isNotEmpty) {
      final tabs = find.descendant(
        of: tabBar.first,
        matching: find.byType(Tab),
      );
      final count = tabs.evaluate().length;
      for (int i = 0; i < count; i++) {
        await tester.tap(tabs.at(i));
        await tester.pumpAndSettle(const Duration(milliseconds: 700));
        await checkNoError(tester, '$screenName tab #$i');
      }
    }
  }

  testWidgets('Full non-destructive sweep of every screen & A/R-A/P tab', (tester) async {
    final origErrorWidgetBuilder = ErrorWidget.builder;
    final prefs = await SharedPreferences.getInstance();
    final origDbFile = prefs.getString('active_db_file');
    await DatabaseHelper.loadOrResetDemoBusiness(reset: false);
    addTearDown(() async {
      ErrorWidget.builder = origErrorWidgetBuilder;
      if (origDbFile != null) {
        await prefs.setString('active_db_file', origDbFile);
      } else {
        await prefs.remove('active_db_file');
      }
    });
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));
    await checkNoError(tester, 'Startup Dashboard');

    // 1. Bottom NavigationBar tabs (all 4)
    final destinations = find.byType(NavigationDestination);
    expect(destinations, findsNWidgets(4));

    for (final tab in const [
      (idx: 1, name: 'Inventory'),
      (idx: 2, name: 'Rentals'),
      (idx: 3, name: 'History'),
      (idx: 0, name: 'Dashboard (cached)'),
    ]) {
      await tester.tap(destinations.at(tab.idx));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await checkNoError(tester, 'Tab: ${tab.name}');
    }

    // 2. Settings screen
    final settingsBtn = find.byIcon(Icons.settings_outlined);
    if (settingsBtn.evaluate().isNotEmpty) {
      await tester.tap(settingsBtn.first);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await checkNoError(tester, 'SettingsScreen');
      final settingsList = find.byType(ListView);
      if (settingsList.evaluate().isNotEmpty) {
        await tester.drag(settingsList.first, const Offset(0, -400));
        await tester.pumpAndSettle(const Duration(milliseconds: 400));
        await checkNoError(tester, 'SettingsScreen scroll');
      }
      await goBack(tester, 'SettingsScreen');
    }

    // 3. Every Drawer Screen (locale-independent by IconData)
    final drawerScreens = <({IconData icon, String name, bool scroll, bool switchTabs})>[
      (icon: Icons.store_outlined, name: 'BusinessInfoScreen', scroll: false, switchTabs: false),
      (icon: Icons.group_outlined, name: 'PartiesManagementScreen (A/R & A/P)', scroll: false, switchTabs: true),
      (icon: Icons.shopping_cart_checkout_outlined, name: 'VendorOrdersManagerScreen (A/P)', scroll: false, switchTabs: true),
      (icon: Icons.account_balance_wallet_outlined, name: 'PaymentLedgerScreen (A/R & A/P)', scroll: false, switchTabs: true),
      (icon: Icons.note_alt_outlined, name: 'CreditDebitNotesScreen (A/R & A/P)', scroll: false, switchTabs: true),
      (icon: Icons.receipt_long_outlined, name: 'DocumentCenterScreen (A/R)', scroll: false, switchTabs: true),
      (icon: Icons.bar_chart_rounded, name: 'FinancialReportsScreen', scroll: true, switchTabs: true),
      (icon: Icons.swap_horiz_rounded, name: 'ExpenseRevenueLedgerScreen', scroll: true, switchTabs: false),
      (icon: Icons.money_off_outlined, name: 'LossesAndBadDebtScreen', scroll: true, switchTabs: false),
    ];

    for (final s in drawerScreens) {
      await openDrawerItemByIcon(tester, s.icon, s.name, scrollDown: s.scroll);
      if (s.switchTabs) {
        await switchPillOrTabBar(tester, s.name);
      }
      final list = find.byType(ListView);
      if (list.evaluate().isNotEmpty) {
        await tester.drag(list.first, const Offset(0, -250));
        await tester.pumpAndSettle(const Duration(milliseconds: 350));
        await checkNoError(tester, '${s.name} scroll');
      }
      await goBack(tester, s.name);
    }

    // 4. Push Order Creation Screens directly (A/R & A/P mirrors, read-only)
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    final createForms = <({String name, Widget screen})>[
      (name: 'NewCustomerOrderScreen (rental)', screen: const app.NewCustomerOrderScreen(orderMode: 'rental')),
      (name: 'NewCustomerOrderScreen (sale)', screen: const app.NewCustomerOrderScreen(orderMode: 'sale')),
      (name: 'NewVendorOrderScreen (purchase)', screen: const app.NewVendorOrderScreen(orderMode: 'purchase')),
      (name: 'NewVendorOrderScreen (rental)', screen: const app.NewVendorOrderScreen(orderMode: 'rental')),
    ];

    for (final f in createForms) {
      nav.push(MaterialPageRoute(builder: (_) => f.screen));
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await checkNoError(tester, f.name);
      await goBack(tester, f.name);
    }

    // 5. Final check back on Dashboard
    expect(find.byType(NavigationBar), findsOneWidget);
    await checkNoError(tester, 'Final Dashboard');
    // Restore before Flutter's _verifyErrorWidgetBuilderUnset check runs (prior to addTearDown).
    ErrorWidget.builder = origErrorWidgetBuilder;
  });
}
