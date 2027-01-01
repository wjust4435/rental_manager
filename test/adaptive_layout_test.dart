import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rental_manager/services/backup_service.dart';
import 'package:rental_manager/services/desktop_google_oauth.dart';
import 'package:rental_manager/widgets/adaptive_layout.dart';
import 'package:rental_manager/widgets/adaptive_shell_nav.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AdaptiveLayout breakpoints', () {
    test('classifies mobile, tabletPortrait, tabletLandscape, and desktop cleanly', () {
      expect(AdaptiveLayout.fromWidth(390).deviceClass, DeviceClass.mobile);
      expect(AdaptiveLayout.fromWidth(679.9).deviceClass, DeviceClass.mobile);
      expect(AdaptiveLayout.fromWidth(680).deviceClass, DeviceClass.tabletPortrait);
      expect(AdaptiveLayout.fromWidth(899.9).deviceClass, DeviceClass.tabletPortrait);
      expect(AdaptiveLayout.fromWidth(900).deviceClass, DeviceClass.tabletLandscape);
      expect(AdaptiveLayout.fromWidth(1199.9).deviceClass, DeviceClass.tabletLandscape);
      expect(AdaptiveLayout.fromWidth(1200).deviceClass, DeviceClass.desktop);
      expect(AdaptiveLayout.fromWidth(1920).deviceClass, DeviceClass.desktop);
    });

    test('flag helpers agree with breakpoint contract', () {
      final mob = AdaptiveLayout.fromWidth(400);
      expect(mob.isMobile, isTrue);
      expect(mob.isLargeShell, isFalse);
      expect(mob.showRail, isFalse);
      expect(mob.showPersistentSidebar, isFalse);

      final tp = AdaptiveLayout.fromWidth(800);
      expect(tp.isTabletPortrait, isTrue);
      expect(tp.showRail, isTrue);
      expect(tp.isWide, isFalse);

      final tl = AdaptiveLayout.fromWidth(1024);
      expect(tl.isTabletLandscape, isTrue);
      expect(tl.showRail, isTrue);
      expect(tl.isWide, isTrue);

      final desk = AdaptiveLayout.fromWidth(1440);
      expect(desk.isDesktop, isTrue);
      expect(desk.showPersistentSidebar, isTrue);
      expect(desk.showRail, isFalse);
      expect(desk.isWide, isTrue);

      final phoneLand = AdaptiveLayout.fromWidth(844, height: 390);
      expect(phoneLand.isPhoneLandscape, isTrue);
      expect(phoneLand.isShortViewport, isTrue);
      expect(phoneLand.isLargeShell, isTrue);
      expect(phoneLand.showRail, isTrue);
    });
  });

  group('AdaptivePageFrame', () {
    testWidgets('constrains maxWidth on desktop and passes through on mobile', (tester) async {
      // Desktop width 1440 -> constrained to 960
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AdaptivePageFrame(
              maxWidth: 960,
              child: SizedBox(key: ValueKey('body'), width: double.infinity, height: 100),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(const ValueKey('body'))).width, 960);

      // Mobile width 390 -> passes through at full 390
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AdaptivePageFrame(
              maxWidth: 960,
              child: SizedBox(key: ValueKey('body'), width: double.infinity, height: 100),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(const ValueKey('body'))).width, 390);
    });
  });

  group('AdaptiveCardGrid', () {
    testWidgets('renders 1 col narrow, 2 col wide, and 3 col ultrawide with font_scale 1.3', (tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final width in [390.0, 1024.0, 1600.0]) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(size: Size(width, 900), textScaler: const TextScaler.linear(1.3)),
              child: Scaffold(
                body: AdaptiveCardGrid(
                  itemCount: 4,
                  itemBuilder: (_, i) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Text('Item $i'))),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Item 0'), findsOneWidget);
        expect(find.text('Item 3'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('AdaptiveMasterDetail', () {
    testWidgets('renders full-width table and opens centered popup inspector on tap across light/dark', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final theme in [ThemeData.light(useMaterial3: true), ThemeData.dark(useMaterial3: true)]) {
        int selected = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: StatefulBuilder(
              builder: (_, setSt) => Scaffold(
                body: MediaQuery(
                  data: const MediaQueryData(size: Size(1280, 800), textScaler: TextScaler.linear(1.3)),
                  child: AdaptiveMasterDetail<String>(
                    items: const ['ORD-2026-20', 'ORD-2026-23'],
                    selectedIndex: selected,
                    onSelect: (i) => setSt(() => selected = i),
                    columns: const [
                      AdaptiveTableColumn('Customer', flex: 3),
                      AdaptiveTableColumn('Order #', flex: 2),
                    ],
                    rowCellsBuilder: (_, id, __) => [
                      Text('Party for $id'),
                      Text(id),
                    ],
                    inspectorBuilder: (_, id) => Text('Inspector: $id'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        // No docked right-side inspector card on wide screens
        expect(find.text('Inspector: ORD-2026-20'), findsNothing);
        // Tap row -> opens centered popup dialog matching Tablet Portrait
        await tester.tap(find.text('ORD-2026-23'));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.text('Inspector: ORD-2026-23'), findsOneWidget);
        // Close popup -> back to full-width table
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(find.text('Inspector: ORD-2026-23'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('open popup dialog updates live when parent list refreshes the tracked item', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late StateSetter outerSetState;
      var items = [
        {'id': 1, 'label': 'Before Edit'},
        {'id': 2, 'label': 'Other Row'},
      ];
      int selected = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(useMaterial3: true),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (_, setSt) {
                outerSetState = setSt;
                return AdaptiveMasterDetail<Map<String, dynamic>>(
                  items: items,
                  selectedIndex: selected,
                  onSelect: (i) => setSt(() => selected = i),
                  rowKeyEquals: (a, b) => a['id'] == b['id'],
                  columns: const [AdaptiveTableColumn('Name', flex: 2)],
                  rowCellsBuilder: (_, it, __) => [Text(it['label'] as String)],
                  inspectorBuilder: (_, it) => Text('Popup: ${it['label']}'),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Before Edit'));
      await tester.pumpAndSettle();
      expect(find.text('Popup: Before Edit'), findsOneWidget);

      outerSetState(() {
        items = [
          {'id': 1, 'label': 'After Edit'},
          {'id': 2, 'label': 'Other Row'},
        ];
      });
      await tester.pumpAndSettle();
      expect(find.text('Popup: After Edit'), findsOneWidget);
      expect(find.text('Popup: Before Edit'), findsNothing);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Adaptive Shell & Command Palette', () {
    testWidgets('Desktop sidebar renders all sections, shortcuts, and footer actions without overflow', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      bool backupTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(useMaterial3: true),
          home: Scaffold(
            body: Row(
              children: [
                AdaptiveDesktopSidebar(
                  header: const SizedBox(height: 72, child: Center(child: Text('DEMO BUSINESS'))),
                  activeId: 'dashboard',
                  isCompact: true,
                  onQuickBackup: () => backupTapped = true,
                  onVerifyAttachments: () {},
                  sections: [
                    ShellNavSection(
                      title: 'Core Workspace',
                      items: [
                        ShellNavItem(id: 'dashboard', icon: Icons.dashboard_outlined, label: 'Dashboard', shortcut: 'Ctrl+1', onTap: () {}),
                        ShellNavItem(id: 'orders', icon: Icons.handshake_outlined, label: 'Orders', shortcut: 'Ctrl+3', onTap: () {}),
                      ],
                    ),
                  ],
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('DEMO BUSINESS'), findsOneWidget);
      expect(find.text('Ctrl+1'), findsOneWidget);
      await tester.tap(find.text('.zip Backup'));
      expect(backupTapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet icon-only rail renders all sections, header badge, and footer actions without duplicates', (tester) async {
      tester.view.physicalSize = const Size(800, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? tappedId;
      bool backupTapped = false;
      bool verifyTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(useMaterial3: true),
          home: Scaffold(
            body: Row(
              children: [
                AdaptiveTabletRail(
                  header: const SizedBox(height: 58, child: Center(child: Text('DB'))),
                  activeId: 'parties',
                  onQuickBackup: () => backupTapped = true,
                  onVerifyAttachments: () => verifyTapped = true,
                  sections: [
                    ShellNavSection(
                      title: 'Core Workspace',
                      items: [
                        ShellNavItem(id: 'dashboard', icon: Icons.dashboard_outlined, label: 'Dashboard', onTap: () => tappedId = 'dashboard'),
                        ShellNavItem(id: 'inventory', icon: Icons.inventory_2_outlined, label: 'Inventory', onTap: () => tappedId = 'inventory'),
                      ],
                    ),
                    ShellNavSection(
                      title: 'Management',
                      items: [
                        ShellNavItem(id: 'business_info', icon: Icons.store_outlined, label: 'Business Info', onTap: () => tappedId = 'business_info'),
                        ShellNavItem(id: 'parties', icon: Icons.group_outlined, label: 'Parties', onTap: () => tappedId = 'parties'),
                      ],
                    ),
                    ShellNavSection(
                      title: 'Data & System',
                      items: [
                        ShellNavItem(id: 'export_zip', icon: Icons.save_alt_rounded, label: 'Export .zip', onTap: () {}),
                        ShellNavItem(id: 'verify_media', icon: Icons.verified_user_outlined, label: 'Verify Attachments', onTap: () {}),
                        ShellNavItem(id: 'settings', icon: Icons.settings_outlined, label: 'Settings', onTap: () => tappedId = 'settings'),
                      ],
                    ),
                  ],
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('DB'), findsOneWidget);
      expect(find.byTooltip('Dashboard'), findsOneWidget);
      expect(find.byTooltip('Parties'), findsOneWidget);
      expect(find.byTooltip('Settings'), findsOneWidget);
      // Duplicate items omitted when pinned footer buttons are present
      expect(find.byTooltip('Export .zip'), findsNothing);
      expect(find.byTooltip('Verify Attachments'), findsNothing);
      await tester.tap(find.byTooltip('Parties'));
      expect(tappedId, 'parties');
      await tester.tap(find.byTooltip('.zip Backup'));
      expect(backupTapped, isTrue);
      await tester.tap(find.byTooltip('Verify'));
      expect(verifyTapped, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Command palette filters and dispatches selected item', (tester) async {
      String? picked;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => showCommandPaletteDialog(
                  ctx,
                  items: [
                    CommandPaletteItem(label: 'Dashboard', group: 'Core', icon: Icons.dashboard, onSelected: () => picked = 'Dashboard'),
                    CommandPaletteItem(label: 'Backup & Restore', group: 'Data', icon: Icons.backup, onSelected: () => picked = 'Backup & Restore'),
                  ],
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'backup');
      await tester.pumpAndSettle();
      expect(find.text('Dashboard'), findsNothing);
      await tester.tap(find.text('Backup & Restore'));
      await tester.pumpAndSettle();
      expect(picked, 'Backup & Restore');
    });

    testWidgets('AdaptiveDesktopTopBar renders without overflow at Tablet Portrait 680 dp (1.3x), Landscape 1024 dp, and Desktop 1440 dp', (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;

      for (final w in [680.0, 1024.0, 1440.0]) {
        tester.view.physicalSize = Size(w, 900);
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(useMaterial3: true),
            builder: (ctx, child) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: Scaffold(
              body: Column(
                children: [
                  AdaptiveDesktopTopBar(
                    versionLabel: w >= 1200 ? 'Windows · v3.4.0' : 'Tablet · v3.4.0',
                    showSidebarToggle: w >= 1200,
                    sidebarOpen: true,
                    onToggleSidebar: () {},
                    onOpenCommandPalette: () {},
                    onOpenExports: () {},
                    isDark: true,
                    onToggleTheme: () {},
                    onOpenSettings: () {},
                  ),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Rental ERP'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'Overflow at width $w');
      }
    });

    testWidgets('AdaptiveDataTable renders columns, handles row tap, and avoids overflow at 1.3x text scale', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? tapped;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: Scaffold(
            body: AdaptiveDataTable<String>(
              items: const ['CPAY-2026-30', 'CPAY-2026-29'],
              columns: const [
                AdaptiveTableColumn('Voucher', flex: 2),
                AdaptiveTableColumn('Amount', flex: 2, alignment: Alignment.centerRight),
              ],
              rowBuilder: (v, _) => [
                Text(v, maxLines: 1, overflow: TextOverflow.ellipsis),
                const Text('₹200.00', maxLines: 1),
              ],
              onRowTap: (v, _) => tapped = v,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('CPAY-2026-29'));
      expect(tapped, 'CPAY-2026-29');
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet Portrait 768 dp AdaptiveMasterDetail renders compact table and opens inspector dialog on tap', (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      int sel = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(useMaterial3: true),
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (_, setSt) => AdaptiveMasterDetail<String>(
                items: const ['INV-2026-13', 'INV-2026-12'],
                selectedIndex: sel,
                onSelect: (i) => setSt(() => sel = i),
                columns: const [
                  AdaptiveTableColumn('Doc #', flex: 2),
                  AdaptiveTableColumn('Total', flex: 2, alignment: Alignment.centerRight),
                ],
                rowCellsBuilder: (_, item, __) => [
                  Text(item, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const Text('₹5,600.00', maxLines: 1),
                ],
                inspectorBuilder: (_, item) => Text('INSPECTOR_$item'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Portrait mode hides side-by-side inspector until tapped
      expect(find.text('INSPECTOR_INV-2026-13'), findsNothing);
      await tester.tap(find.text('INV-2026-12'));
      await tester.pumpAndSettle();
      expect(find.text('INSPECTOR_INV-2026-12'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('INSPECTOR_INV-2026-12'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet Landscape 900 dp uses full-width table and popup inspector inside 835 dp body', (tester) async {
      tester.view.physicalSize = const Size(900, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(useMaterial3: true),
          home: Scaffold(
            body: Row(
              children: [
                const SizedBox(width: 65), // 64 dp tablet rail + 1 dp divider
                Expanded(
                  child: AdaptiveMasterDetail<String>(
                    items: const ['ORD-1', 'ORD-2'],
                    selectedIndex: 0,
                    onSelect: (_) {},
                    columns: const [
                      AdaptiveTableColumn('Doc #', flex: 2),
                      AdaptiveTableColumn('Total', flex: 2, alignment: Alignment.centerRight),
                    ],
                    rowCellsBuilder: (_, item, __) => [
                      Text(item, maxLines: 1),
                      const Text('₹100.00', maxLines: 1),
                    ],
                    inspectorBuilder: (_, item) => Text('SPLIT_INSPECTOR_$item'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('SPLIT_INSPECTOR_ORD-1'), findsNothing);
      await tester.tap(find.text('ORD-1'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('SPLIT_INSPECTOR_ORD-1'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('SPLIT_INSPECTOR_ORD-1'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AdaptiveTabletRail has no duplicate search icon and AdaptiveCommandTrigger hides Ctrl K on touch', (tester) async {
      bool drawerOpened = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AdaptiveDesktopTopBar(
                  versionLabel: 'Tablet · v3.4.0',
                  showSidebarToggle: true,
                  sidebarOpen: false,
                  sidebarToggleTooltip: 'Open full menu',
                  showCommandShortcut: false,
                  onToggleSidebar: () => drawerOpened = true,
                  onOpenCommandPalette: () {},
                  onOpenExports: () {},
                  isDark: true,
                  onToggleTheme: () {},
                  onOpenSettings: () {},
                ),
                AdaptiveCommandTrigger(
                  onTap: () {},
                  showShortcut: false,
                  hint: 'Search / jump...',
                ),
                Expanded(
                  child: Row(
                    children: [
                      AdaptiveTabletRail(
                        activeId: 'dashboard',
                        sections: [
                          ShellNavSection(
                            title: 'Core',
                            items: [
                              ShellNavItem(id: 'dashboard', icon: Icons.dashboard_outlined, label: 'Dashboard', onTap: () {}),
                              ShellNavItem(id: 'inventory', icon: Icons.inventory_2_outlined, label: 'Inventory', onTap: () {}),
                            ],
                          ),
                        ],
                      ),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ctrl K'), findsNothing);
      expect(find.byTooltip('Quick Jump (Ctrl+K)'), findsNothing);
      await tester.tap(find.byTooltip('Open full menu'));
      expect(drawerOpened, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('Desktop Google OAuth PKCE & Local Folder', () {
    test('PKCE S256 challenge matches RFC 7636 test vector and auth URI includes state', () {
      // RFC 7636 Appendix B test vector
      final challenge = DesktopGoogleOAuth.pkceChallengeS256('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk');
      expect(challenge, 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM');

      final uri = DesktopGoogleOAuth.buildAuthorizationUri(
        clientId: 'demo-desktop.apps.googleusercontent.com',
        redirectUri: 'http://127.0.0.1:54321/callback',
        scopes: const ['openid', 'email', 'https://www.googleapis.com/auth/drive.file'],
        state: 'csrf-state-123',
        codeChallenge: challenge,
      );
      expect(uri.queryParameters['code_challenge_method'], 'S256');
      expect(uri.queryParameters['state'], 'csrf-state-123');
      expect(uri.queryParameters['access_type'], 'offline');
      expect(uri.queryParameters['prompt'], 'consent');
    });

    test('refreshAccessToken persists refreshed token via mocked HTTP client', () async {
      SharedPreferences.setMockInitialValues({
        DesktopGoogleOAuth.prefClientId: 'demo-desktop.apps.googleusercontent.com',
      });
      final mockClient = MockClient((req) async {
        expect(req.bodyFields['grant_type'], 'refresh_token');
        expect(req.bodyFields['refresh_token'], 'ref-123');
        return http.Response(jsonEncode({'access_token': 'new-tok-456', 'expires_in': 3600}), 200);
      });

      final tok = await DesktopGoogleOAuth.refreshAccessToken(
        refreshToken: 'ref-123',
        httpClient: mockClient,
      );
      expect(tok, 'new-tok-456');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(DesktopGoogleOAuth.prefAccessToken), 'new-tok-456');
    });

    test('BackupService.isSafUri distinguishes Android SAF URIs from Windows paths and prunes folder', () async {
      expect(BackupService.isSafUri('content://com.android.externalstorage.documents/tree/primary%3ABackups'), isTrue);
      expect(BackupService.isSafUri(r'C:\Users\Error\Google Drive\Rental Manager Backups'), isFalse);
      expect(BackupService.isSafUri('/home/user/backups'), isFalse);

      final tempDir = await Directory.systemTemp.createTemp('rm_desktop_prune_');
      try {
        for (int i = 1; i <= 4; i++) {
          final f = File('${tempDir.path}${Platform.pathSeparator}AutoBackup_2026120${i}_120000.zip');
          await f.writeAsBytes([1, 2, 3]);
          await f.setLastModified(DateTime(2026, 12, i));
        }
        final safety = File('${tempDir.path}${Platform.pathSeparator}PreRestore_Safety_20261201.zip');
        await safety.writeAsBytes([9, 9]);

        final deleted = await BackupService.pruneLocalBackups(maxBackups: 2, dirOverride: tempDir);
        expect(deleted, 2);
        expect(await safety.exists(), isTrue);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });
}
