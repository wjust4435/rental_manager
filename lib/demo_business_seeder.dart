import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'database/app_database.dart';
import 'database/daos/finance_dao.dart';
import 'database/db_utils.dart';

/// Isolated, dynamic relative-date seeder for the built-in DEMO BUSINESS sandbox.
/// All dates are computed relative to [DateTime.now()] at seed/reset time so
/// Dashboard alerts, P&L periods, and 5-bucket Aging reports stay accurate
/// regardless of when the demo is loaded.
class DemoBusinessSeeder {
  static const String dbFileName = 'demo_business.db';
  static const String displayName = 'DEMO BUSINESS';

  static double _round2(double v) => double.parse(v.toStringAsFixed(2));

  static DateTime _addCalendarMonths(DateTime base, int monthsToAdd) {
    final totalMonths = (base.month - 1) + monthsToAdd;
    final targetYear = base.year + (totalMonths ~/ 12);
    final targetMonth = (totalMonths % 12) + 1;
    final lastDay = DateTime(targetYear, targetMonth + 1, 0).day;
    final targetDay = base.day > lastDay ? lastDay : base.day;
    return DateTime(targetYear, targetMonth, targetDay);
  }

  static double _calculateLineRent({
    required int qty,
    required double rate,
    required String checkoutStr,
    required String returnStr,
    required int returned,
    required String billingUnit,
    required DateTime anchorNow,
  }) {
    final checkout = DateTime.parse(checkoutStr);
    final end = (returned == 1 && returnStr.isNotEmpty)
        ? DateTime.parse(returnStr)
        : anchorNow;
    final pureCheckout = DateTime(checkout.year, checkout.month, checkout.day);
    final pureEnd = DateTime(end.year, end.month, end.day);
    int totalDays = pureEnd.difference(pureCheckout).inDays;
    if (totalDays < 1) totalDays = 1;
    if (billingUnit != 'month') {
      return qty * rate * totalDays;
    }
    int fullMonths = 0;
    while (!_addCalendarMonths(pureCheckout, fullMonths + 1).isAfter(pureEnd)) {
      fullMonths++;
    }
    final anniv = _addCalendarMonths(pureCheckout, fullMonths);
    final nextAnniv = _addCalendarMonths(pureCheckout, fullMonths + 1);
    final cycleDays = nextAnniv.difference(anniv).inDays.clamp(28, 31);
    int extraDays = pureEnd.difference(anniv).inDays;
    if (fullMonths == 0 && extraDays < 1) extraDays = 1;
    final units = fullMonths + (extraDays / cycleDays);
    return qty * rate * units;
  }

  static double _lineGrand({
    required double gross,
    required double taxRate,
    required String taxMode,
  }) {
    if (taxRate <= 0) return gross;
    if (taxMode == 'inclusive') return gross;
    return gross + (gross * (taxRate / 100.0));
  }

  static Uint8List _buildLogoPng() {
    final im = img.Image(width: 256, height: 256);
    img.fill(im, color: img.ColorRgb8(15, 23, 42));
    img.fillRect(im, x1: 16, y1: 16, x2: 240, y2: 240, color: img.ColorRgb8(20, 184, 166));
    img.fillRect(im, x1: 28, y1: 28, x2: 228, y2: 228, color: img.ColorRgb8(15, 23, 42));
    img.fillRect(im, x1: 58, y1: 54, x2: 74, y2: 202, color: img.ColorRgb8(45, 212, 191));
    img.fillRect(im, x1: 182, y1: 54, x2: 198, y2: 202, color: img.ColorRgb8(45, 212, 191));
    img.fillRect(im, x1: 58, y1: 86, x2: 198, y2: 100, color: img.ColorRgb8(248, 250, 252));
    img.fillRect(im, x1: 58, y1: 146, x2: 198, y2: 160, color: img.ColorRgb8(248, 250, 252));
    img.drawLine(im, x1: 74, y1: 100, x2: 182, y2: 146, color: img.ColorRgb8(251, 191, 36), thickness: 6);
    img.drawLine(im, x1: 182, y1: 100, x2: 74, y2: 146, color: img.ColorRgb8(251, 191, 36), thickness: 6);
    return Uint8List.fromList(img.encodePng(im));
  }

  static Uint8List _buildDocumentScanPng({
    required img.Color accent,
    required int seed,
  }) {
    final im = img.Image(width: 320, height: 420);
    img.fill(im, color: img.ColorRgb8(248, 250, 252));
    img.fillRect(im, x1: 0, y1: 0, x2: 320, y2: 52, color: accent);
    img.fillRect(im, x1: 20, y1: 16, x2: 160, y2: 34, color: img.ColorRgb8(255, 255, 255));
    img.fillRect(im, x1: 24, y1: 72, x2: 210, y2: 84, color: img.ColorRgb8(100, 116, 139));
    img.fillRect(im, x1: 24, y1: 94, x2: 170, y2: 104, color: img.ColorRgb8(148, 163, 184));
    img.drawLine(im, x1: 24, y1: 122, x2: 296, y2: 122, color: img.ColorRgb8(203, 213, 225), thickness: 2);
    for (int row = 0; row < 6; row++) {
      final y = 142 + row * 34;
      img.fillRect(im, x1: 24, y1: y, x2: 195 - ((row * seed * 13) % 45), y2: y + 12, color: img.ColorRgb8(71, 85, 105));
      img.fillRect(im, x1: 240, y1: y, x2: 296, y2: y + 12, color: img.ColorRgb8(51, 65, 85));
    }
    img.drawLine(im, x1: 24, y1: 356, x2: 296, y2: 356, color: img.ColorRgb8(100, 116, 139), thickness: 2);
    img.fillRect(im, x1: 175, y1: 372, x2: 296, y2: 392, color: accent);
    return Uint8List.fromList(img.encodePng(im));
  }

  /// Populates [db] and [mediaDir] with the full Demo Business sandbox dataset.
  static Future<void> seedDatabase(AppDatabase db, Directory mediaDir) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    const int fyStartMonth = 4;
    final int currFyYear = now.month >= fyStartMonth ? now.year : now.year - 1;
    final int prevFyYear = currFyYear - 1;
    final String currFy = currFyYear.toString();
    final String prevFy = prevFyYear.toString();

    String isoAt(int daysOffset, {int hour = 11, int minute = 30}) {
      final d = today.add(Duration(days: daysOffset));
      return DateTime(d.year, d.month, d.day, hour, minute, 0).toIso8601String();
    }

    String dateOnlyAt(int daysOffset) {
      final d = today.add(Duration(days: daysOffset));
      final m = d.month.toString().padLeft(2, '0');
      final day = d.day.toString().padLeft(2, '0');
      return '${d.year}-$m-$day';
    }

    String thisMonthIso(int daysBackFromToday, {int hour = 11, int minute = 30}) {
      final targetDay = (now.day - daysBackFromToday).clamp(1, now.day);
      return DateTime(now.year, now.month, targetDay, hour, minute, 0).toIso8601String();
    }

    String prevMonthIso(int dayOfMonth, {int hour = 11, int minute = 30}) {
      final lastDayPrevMonth = DateTime(now.year, now.month, 0).day;
      final d = dayOfMonth.clamp(1, lastDayPrevMonth);
      return DateTime(now.year, now.month - 1, d, hour, minute, 0).toIso8601String();
    }

    String monthsAgoDateOnly(int months) {
      final d = _addCalendarMonths(today, -months);
      final m = d.month.toString().padLeft(2, '0');
      final day = d.day.toString().padLeft(2, '0');
      return '${d.year}-$m-$day';
    }

    String dueIsoFromBase(String baseIso, int? termDays) {
      if (termDays == null || termDays < 0) return '';
      final dt = DateTime.parse(baseIso);
      return DateTime(dt.year, dt.month, dt.day + termDays).toIso8601String();
    }

    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    } else {
      await for (final entity in mediaDir.list()) {
        if (entity is File) {
          try { await entity.delete(); } catch (_) {}
        }
      }
    }

    final logoBytes = _buildLogoPng();
    final orderScanBytes = _buildDocumentScanPng(accent: img.ColorRgb8(13, 148, 136), seed: 3);
    final poBillScanBytes = _buildDocumentScanPng(accent: img.ColorRgb8(37, 99, 235), seed: 7);
    final expReceiptBytes = _buildDocumentScanPng(accent: img.ColorRgb8(217, 119, 6), seed: 11);
    final cndnScanBytes = _buildDocumentScanPng(accent: img.ColorRgb8(168, 85, 247), seed: 15);

    const logoRel = 'business_logo_1_a1b2c3d4-0001-4000-8000-000000000001.png';
    const orderRel = 'order_9_a1b2c3d4-0002-4000-8000-000000000002.png';
    const poRel = 'purchase_order_6_a1b2c3d4-0003-4000-8000-000000000003.png';
    const expRel = 'expense_3_a1b2c3d4-0004-4000-8000-000000000004.png';
    const cndnRel = 'credit_debit_note_4_a1b2c3d4-0005-4000-8000-000000000005.png';

    await File('${mediaDir.path}/$logoRel').writeAsBytes(logoBytes, flush: true);
    await File('${mediaDir.path}/$orderRel').writeAsBytes(orderScanBytes, flush: true);
    await File('${mediaDir.path}/$poRel').writeAsBytes(poBillScanBytes, flush: true);
    await File('${mediaDir.path}/$expRel').writeAsBytes(expReceiptBytes, flush: true);
    await File('${mediaDir.path}/$cndnRel').writeAsBytes(cndnScanBytes, flush: true);

    String shaHex(Uint8List b) => sha256.convert(b).toString();

    await db.runTxn((txn) async {
      // Clear any pre-existing records cleanly
      for (final tbl in [
        'journal_lines',
        'journal_entries',
        'audit_logs',
        'asset_units',
        'cash_accounts',
        'note_allocations',
        'credit_debit_note_items',
        'credit_debit_notes',
        'expense_categories',
        'attachments',
        'maintenance_logs',
        'expenses',
        'vendor_payment_logs',
        'purchase_order_items',
        'purchase_orders',
        'payment_logs',
        'rentals',
        'orders',
        'items',
        'customers',
        'suppliers',
        'sequences',
        'business_info',
      ]) {
        try { await txn.deleteRows(tbl); } catch (_) {}
      }

      await txn.insertRow('business_info', {
        'id': 1,
        'name': displayName,
        'phone': '+91 55501 00000',
        'phone2': '011-0000-0000',
        'email': 'accounts@demo.example.com',
        'address': 'Unit 1, Sample Industrial Park, Demo City (DL) - 000001',
        'upiId': 'demo@example',
        'upiName': displayName,
        'taxProfile': 'India (GST)',
        'taxType': 'gst',
        'taxRate': 18.0,
        'taxMode': 'exclusive',
        'taxRegNo': '07DEMO0000A1Z0',
        'stateCode': '07',
        'fyStartMonth': fyStartMonth,
        'logoPath': logoRel,
        'countryCode': 'IN',
        'currencySymbol': '\u20B9',
        'bankName': 'Sample Demo Bank',
        'bankAccountName': 'DEMO BUSINESS RENTALS',
        'bankAccountNo': '000000000001',
        'bankCode': 'DEMO0000001',
        'bankExtra': 'Sample Main Branch, Demo City',
        'paymentLink': 'https://example.com/demo-pay',
        'openingCashBalance': 0.0,
        'openingBankBalance': 0.0,
        'openingBalanceDate': '',
        'enableRcm': 1,
        'b2clThreshold': 100000.0,
      });

      final parties = [
        (1, 'C0001', 'Alpha Demo Builders', '5550100001', '011-0000-0101', 'billing@alpha-demo.example.com', 'Block A, Sample North Zone, Demo City - 000011', 'Intra-state GST client (CGST+SGST)', dateOnlyAt(-240), 0, 'Customer', '07DEMO0001A1Z1', 30, 'Sample Commercial Bank', 'ALPHA DEMO BUILDERS PVT LTD', '110022003301', 'SCBL0001101', 'North Zone Branch', 'alpha.builders@example', 'Alpha Demo Builders', 'https://example.com/pay/alpha'),
        (2, 'C0002', 'Beta Sample Civil Co.', '5550100002', '5550100022', 'accounts@beta-demo.example.com', 'Plot 2, Sample East Park, Region UP - 000022', 'Inter-state GST client (IGST)', dateOnlyAt(-210), 0, 'Customer', '09DEMO0002A1Z2', 15, '', '', '', '', '', '', '', ''),
        (3, 'C0003', 'Gamma Demo Infra Ltd', '5550100003', '', 'finance@gamma-demo.example.com', 'Zone 3, Sample Tech Park, Region UP - 000023', 'Multiple open invoices (Bulk Settle test)', dateOnlyAt(-180), 0, 'Customer', '09DEMO0003A1Z3', 30, '', '', '', '', '', '', '', ''),
        (4, 'C0004', 'Delta Sample Contractors', '5550100004', '', 'delta-site@example.com', 'Sector 4, Sample South Yard, Demo City', 'Unregistered B2C contractor', dateOnlyAt(-160), 0, 'Customer', '', null, '', '', '', '', '', '', '', ''),
        (5, 'C0005', 'Epsilon Demo Works', '5550100005', '', 'epsilon-ops@example.com', 'Bay 5, Sample West Hub, Region HR', 'Has damage penalty & refund cases', dateOnlyAt(-130), 0, 'Customer', '', 0, '', '', '', '', '', '', '', ''),
        (6, 'C0006', 'Zeta Sample Sites (Test Risk)', '5550100006', '', '', 'Lot 6, Sample Outer Zone, Demo City', 'Flagged risk account (bad debt test)', dateOnlyAt(-150), 1, 'Customer', '', 7, '', '', '', '', '', '', '', ''),
        (7, 'C0007', 'Eta Demo Projects', '5550100007', '', 'ap@eta-demo.example.com', 'Tower 7, Sample Harbor Park, Region MH', 'Inter-state MH GST client', dateOnlyAt(-95), 0, 'Customer', '27DEMO0007A1Z7', 60, '', '', '', '', '', '', '', ''),
        (8, 'C0008', 'Theta Sample Group', '5550100008', '', 'ops@theta-demo.example.com', 'Unit 8, Sample Metro Park, Demo City', 'New customer (0 orders yet)', dateOnlyAt(-5), 0, 'Customer', '07DEMO0008A1Z8', 15, '', '', '', '', '', '', '', ''),
        (9, 'S0001', 'Atlas Demo Supply Co.', '5550100009', '011-0000-0109', 'sales@atlas-demo.example.com', 'Depot 9, Sample Supply Zone, Demo City', 'Primary intra-state scaffolding vendor', dateOnlyAt(-260), 0, 'Supplier', '07DEMO0009A1Z9', 30, 'Sample Industrial Bank', 'ATLAS DEMO SUPPLY CO', '220033004409', 'SIBL0002209', 'Supply Zone Branch', 'atlas.supply@example', 'Atlas Demo Supply Co.', 'https://example.com/pay/atlas'),
        (10, 'S0002', 'Beacon Sample Materials', '5550100010', '', 'dispatch@beacon-demo.example.com', 'Yard 10, Sample Steel Estate, Region UP', 'Inter-state timber & planks supplier', dateOnlyAt(-220), 0, 'Supplier', '09DEMO0010A1Z0', 15, '', '', '', '', '', '', '', ''),
        (11, 'S0003', 'Crest Sample Equipment', '5550100011', '', 'support@crest-demo.example.com', 'Block 11, Sample Heavy Park, Region MH', 'Concrete mixers & heavy equipment', dateOnlyAt(-190), 0, 'Supplier', '27DEMO0011A1Z1', 45, 'Demo National Bank', 'CREST SAMPLE EQUIPMENT', '330044005511', 'DNBL0003311', 'Heavy Park Branch', 'crest.equip@example', 'Crest Sample Equipment', ''),
        (12, 'S0004', 'Dusk Sample Trading (Test)', '5550100012', '', '', 'Shed 12, Sample Freight Road, Demo City', 'Blacklisted for defective stock delivery', dateOnlyAt(-140), 1, 'Supplier', '', null, '', '', '', '', '', '', '', ''),
        (13, 'S0005', 'Summit Demo Hardware', '5550100013', '', 'orders@summit-demo.example.com', 'Lane 13, Sample Trade Market, Demo City', 'New supplier (0 POs yet)', dateOnlyAt(-7), 0, 'Supplier', '07DEMO0013A1Z3', 30, '', '', '', '', '', '', '', ''),
        (14, 'C0009', 'Demo Care Charitable Trust', '5550100014', '', 'admin@democare.example.com', 'Wing C, Civic Road, Demo City', 'Tax-exempt charitable trust client (fictional)', dateOnlyAt(-200), 0, 'Customer', '', 30, '', '', '', '', '', '', '', ''),
        (15, 'S0006', 'Sample Artisan Demo Co-op', '5550100015', '', 'supply@artisan-demo.example.com', 'Cluster 6, Craft Park, Demo City', 'Tax-exempt cooperative supplier (fictional)', dateOnlyAt(-180), 0, 'Supplier', '', 30, '', '', '', '', '', '', '', ''),
      ];
      for (final p in parties) {
        final demoState = p.$1 == 5 ? '06' : (p.$1 == 4 || p.$1 == 6 || p.$1 == 14 || p.$1 == 15 ? '07' : '');
        final isExempt = p.$1 == 14 || p.$1 == 15;
        final certNo = p.$1 == 14 ? 'EX-IND-$currFy-01' : (p.$1 == 15 ? 'EX-SUP-$currFy-02' : '');
        await txn.insertRow('customers', {
          'id': p.$1,
          'customerNumber': p.$2,
          'name': p.$3,
          'phone': p.$4,
          'phone2': p.$5,
          'email': p.$6,
          'address': p.$7,
          'notes': p.$8,
          'joinedDate': p.$9,
          'isBlacklisted': p.$10,
          'stateCode': demoState,
          'partyType': p.$11,
          'taxRegNo': p.$12,
          'paymentTermDays': p.$13,
          'bankName': p.$14,
          'bankAccountName': p.$15,
          'bankAccountNo': p.$16,
          'bankCode': p.$17,
          'bankExtra': p.$18,
          'upiId': p.$19,
          'upiName': p.$20,
          'paymentLink': p.$21,
          'taxExempt': isExempt ? 1 : 0,
          'exemptionCertNo': certNo,
        });
      }

      // v63 Unified Cash / Bank / UPI Accounts (strictly fictional demo entities,
      // per-account openingBalanceDate, and exclusive max-1 Bank + max-1 UPI PDF toggles).
      final cashAccounts = [
        {
          'id': 1,
          'name': 'Demo Current Bank',
          'baseType': 'bank',
          'accountSubtype': 'bank',
          'openingBalance': 120000.0,
          'openingBalanceDate': '$prevFy-04-01',
          'bankName': 'Sample Demo Bank',
          'bankAccountName': 'DEMO BUSINESS RENTALS',
          'bankAccountNo': '000000000001',
          'bankCode': 'DEMO0000001',
          'bankExtra': 'Sample Main Branch, Demo City',
          'showOnPdf': 1,
          'notes': 'Primary fictional operating bank account (shown on PDFs)',
        },
        {
          'id': 2,
          'name': 'Demo Reserve Bank',
          'baseType': 'bank',
          'accountSubtype': 'bank',
          'openingBalance': 30000.0,
          'openingBalanceDate': '$prevFy-04-01',
          'bankName': 'Demo Reserve Bank',
          'bankAccountName': 'DEMO BUSINESS RESERVE',
          'bankAccountNo': '000000000002',
          'bankCode': 'DRBL0000002',
          'bankExtra': 'Sample Park Branch, Demo City',
          'showOnPdf': 0,
          'notes': 'Secondary fictional bank account (toggle Show on PDFs to swap)',
        },
        {
          'id': 3,
          'name': 'Demo Pay QR',
          'baseType': 'bank',
          'accountSubtype': 'upi',
          'openingBalance': 25000.0,
          'openingBalanceDate': '$prevFy-04-01',
          'upiId': 'demo@example',
          'upiName': displayName,
          'paymentLink': 'https://example.com/demo-pay',
          'showOnPdf': 1,
          'notes': 'Primary fictional UPI / QR account (shown on PDFs)',
        },
        {
          'id': 4,
          'name': 'Demo Secondary Wallet',
          'baseType': 'bank',
          'accountSubtype': 'upi',
          'openingBalance': 5000.0,
          'openingBalanceDate': dateOnlyAt(-15),
          'upiId': 'demo.wallet2@example',
          'upiName': 'DEMO BUSINESS ALT',
          'paymentLink': 'https://example.com/demo-pay-alt',
          'showOnPdf': 0,
          'notes': 'Secondary fictional wallet with its own opening date',
        },
        {
          'id': 5,
          'name': 'Main Cash Box',
          'baseType': 'cash',
          'accountSubtype': 'cash',
          'openingBalance': 40000.0,
          'openingBalanceDate': '$prevFy-04-01',
          'showOnPdf': 0,
          'notes': 'Fictional yard cash drawer for fuel & minor repairs',
        },
      ];
      for (final a in cashAccounts) {
        await txn.insertRow('cash_accounts', {
          'isActive': 1,
          ...a,
        });
      }

      final items = [
        (1, 'Balli (Eucalyptus Props)', 'Scaffolding', 65, 30, 2, 0, 0, '10ft-12ft standard props (2 units lost on site)', 110.0, monthsAgoDateOnly(18), 24, 9, 12.0, '4403', 'day', 10.0, 150.0, 'pcs', 'goods', '9973'),
        (2, 'H-Frame Scaffolding', 'Scaffolding', 40, 20, 0, 0, 0, 'Heavy duty 2m x 1.2m frame with cross brace', 1850.0, monthsAgoDateOnly(8), 36, 9, 18.0, '730840', 'day', 25.0, 2200.0, 'set', 'goods', '9973'),
        (3, 'MS Planks (Fatta)', 'Scaffolding', 100, 20, 0, 0, 0, '8ft galvanized walkway planks', 420.0, monthsAgoDateOnly(10), 36, 10, 5.0, '7308', 'day', 15.0, 550.0, 'pcs', 'goods', '9973'),
        (4, 'Concrete Mixer (10/7 CFT)', 'Machinery', 3, 3, 0, 0, 0, 'All 3 units currently deployed (0 available)', 48000.0, monthsAgoDateOnly(2), 60, 11, 28.0, '8474', 'day', 600.0, 58000.0, 'unit', 'goods', '9973'),
        (5, 'Godown Space - Bay A', 'Storage & Space', 4, 1, 0, 0, 0, 'Covered storage bay billed monthly', 120000.0, monthsAgoDateOnly(12), 120, 10, 18.0, '997212', 'month', 10000.0, null, 'sq.ft', 'goods', '997212'),
        (6, 'Tarpaulin Safety Net', 'Safety Gear', 50, 15, 0, 0, 0, '0% exempt safety netting roll', 250.0, monthsAgoDateOnly(4), 24, 9, 0.0, '6306', 'day', 8.0, 320.0, 'm', 'goods', '9973'),
        (7, 'Plate Compactor (5 HP)', 'Machinery', 6, 2, 0, 1, 1, 'Serialized equipment — 1 unit under clutch repair', 28000.0, monthsAgoDateOnly(7), 48, 11, 18.0, '8429', 'day', 450.0, 34000.0, 'unit', 'goods', '9973'),
        (8, 'DG Set (15 kVA Silent)', 'Machinery', 4, 1, 1, 1, 1, 'Serialized generator — 1 lost, 1 under AVR repair', 185000.0, monthsAgoDateOnly(11), 84, 11, 18.0, '8502', 'day', 2200.0, 215000.0, 'unit', 'goods', '9973'),
        (9, 'Delivery & Freight (Own Vehicle)', 'Services', 0, 0, 0, 0, 0, 'Own-vehicle dispatch / pickup charge (flat per trip)', 0.0, '', 0, null, 18.0, '9965', 'day', 1200.0, 1200.0, 'trip', 'service', '9965'),
        (10, 'Loading & Unloading', 'Services', 0, 0, 0, 0, 0, 'Labour charge for loading/unloading heavy equipment', 0.0, '', 0, null, 18.0, '9967', 'day', 500.0, 500.0, 'job', 'service', '9967'),
      ];
      for (final it in items) {
        await txn.insertRow('items', {
          'id': it.$1,
          'name': it.$2,
          'category': it.$3,
          'total': it.$4,
          'rented': it.$5,
          'lostQty': it.$6,
          'underRepairQty': it.$7,
          'trackSerials': it.$8,
          'notes': it.$9,
          'purchasePrice': it.$10,
          'purchaseDate': it.$11,
          'expectedLifeMonths': it.$12,
          'supplierId': it.$13,
          'defaultTaxRate': it.$14,
          'taxCode': it.$15,
          'billingUnit': it.$16,
          'defaultRentalRate': it.$17,
          'defaultSalePrice': it.$18,
          'unit': it.$19,
          'itemType': it.$20,
          'rentalTaxCode': it.$21,
        });
      }

      // v60 Optional Serialized Asset Units covering all 5 statuses (available/rented/repair/lost/sold)
      final serialUnits = [
        (7, 'PC-$currFy-001', 'rented', monthsAgoDateOnly(7), 28000.0, 27, 'Deployed at Alpha site'),
        (7, 'PC-$currFy-002', 'rented', monthsAgoDateOnly(7), 28000.0, 27, 'Deployed at Alpha site'),
        (7, 'PC-$currFy-003', 'repair', monthsAgoDateOnly(7), 28000.0, null, 'Clutch & belt replacement in workshop'),
        (7, 'PC-$currFy-004', 'available', monthsAgoDateOnly(7), 28000.0, null, 'Inspected & ready'),
        (7, 'PC-$currFy-005', 'available', monthsAgoDateOnly(6), 28000.0, null, 'Inspected & ready'),
        (7, 'PC-$currFy-006', 'available', monthsAgoDateOnly(6), 28000.0, null, 'Inspected & ready'),
        (8, 'DG-$currFy-001', 'rented', monthsAgoDateOnly(11), 185000.0, 28, 'Running backup power (RCM)'),
        (8, 'DG-$currFy-002', 'repair', monthsAgoDateOnly(11), 185000.0, null, 'AVR voltage board calibration'),
        (8, 'DG-$currFy-003', 'lost', monthsAgoDateOnly(11), 185000.0, null, 'Reported missing at legacy site'),
        (8, 'DG-$currFy-004', 'available', monthsAgoDateOnly(10), 185000.0, null, 'Standby unit in yard'),
        (8, 'DG-$prevFy-099', 'sold', monthsAgoDateOnly(18), 160000.0, null, 'Retired & sold last year'),
      ];
      for (final u in serialUnits) {
        await txn.insertRow('asset_units', {
          'itemId': u.$1,
          'serialNo': u.$2,
          'status': u.$3,
          'purchaseDate': u.$4,
          'purchaseCost': u.$5,
          'currentOrderId': u.$6,
          'notes': u.$7,
        });
      }

      int nextRentalId = 1;
      int nextPayLogId = 1;

      Future<void> addOrder({
        required int orderId,
        required int? customerId,
        required String customerName,
        required String createdDate,
        required String proformaNumber,
        String invoiceNumber = '',
        String customerRefNo = '',
        int? paymentTermDays,
        String dueDate = '',
        String voidedAt = '',
        String taxType = 'gst',
        double taxRate = 18.0,
        String taxMode = 'exclusive',
        String taxRegNo = '07DEMO0000A1Z0',
        String orderType = 'rental',
        int isReverseCharge = 0,
      }) async {
        await txn.insertRow('orders', {
          'id': orderId,
          'customerId': customerId,
          'customerName': customerName,
          'createdDate': createdDate,
          'proformaNumber': proformaNumber,
          'invoiceNumber': invoiceNumber,
          'customerRefNo': customerRefNo,
          'paymentTermDays': paymentTermDays,
          'dueDate': dueDate,
          'voidedAt': voidedAt,
          'taxType': taxType,
          'taxRate': taxRate,
          'taxMode': taxMode,
          'taxRegNo': taxRegNo,
          'orderType': orderType,
          'isReverseCharge': isReverseCharge,
        });
      }

      Future<void> addRental({
        required int itemId,
        required int orderId,
        required int? customerId,
        required String contractor,
        required String phone,
        String phone2 = '',
        required String address,
        double advanceDeposit = 0.0,
        double discount = 0.0,
        double roundOff = 0.0,
        double badDebt = 0.0,
        required int qty,
        required String checkoutDate,
        required double rentalRate,
        int returned = 0,
        String? returnDate,
        String notes = '',
        int isSettled = 0,
        String paymentMethod = '',
        double penaltyFee = 0.0,
        int damagedQty = 0,
        int isCancelled = 0,
        String invoiceNumber = '',
        String voidedAt = '',
        required double taxRate,
        required String taxType,
        required String taxMode,
        required String taxCode,
        required String billingUnit,
        String expectedReturnDate = '',
        String orderType = 'rental',
        double costBasis = 0.0,
      }) async {
        await txn.insertRow('rentals', {
          'id': nextRentalId++,
          'itemId': itemId,
          'orderId': orderId,
          'customerId': customerId,
          'contractor': contractor,
          'phone': phone,
          'phone2': phone2,
          'address': address,
          'advanceDeposit': advanceDeposit,
          'discount': discount,
          'roundOff': roundOff,
          'badDebt': badDebt,
          'qty': qty,
          'checkoutDate': checkoutDate,
          'rentalRate': rentalRate,
          'returned': returned,
          'returnDate': returnDate,
          'notes': notes,
          'isSettled': isSettled,
          'paymentMethod': paymentMethod,
          'penaltyFee': penaltyFee,
          'damagedQty': damagedQty,
          'isCancelled': isCancelled,
          'invoiceNumber': invoiceNumber,
          'voidedAt': voidedAt,
          'taxRate': taxRate,
          'taxType': taxType,
          'taxMode': taxMode,
          'taxCode': taxCode,
          'billingUnit': billingUnit,
          'expectedReturnDate': expectedReturnDate,
          'orderType': orderType,
          'costBasis': costBasis,
        });
      }

      // Per-FY voucher counters: reserve 1..5 in currFy for explicit CPAY/SPAY batches & CN-DN offsets.
      final Map<String, int> cpaySeq = {currFy: 5};
      final Map<String, int> crefSeq = {};
      final Map<String, int> spaySeq = {currFy: 5};
      final Map<String, int> srefSeq = {};
      final Map<String, int> expSeq = {};
      final Map<String, int> revSeq = {};
      final Map<String, int> trfSeq = {};
      String nextVoucherId(Map<String, int> counters, String prefix, String paidAt) {
        final dt = DateTime.tryParse(paidAt) ?? today;
        final fy = dbGetFiscalYear(dt, fyStartMonth);
        final next = (counters[fy] ?? 0) + 1;
        counters[fy] = next;
        return '$prefix-$fy-$next';
      }

      final pendingPayLogs = <Map<String, dynamic>>[];
      final pendingSPayLogs = <Map<String, dynamic>>[];

      Future<void> addPayLog({
        required int orderId,
        required double amount,
        required String method,
        required String paidAt,
        String batchId = '',
        String referenceNo = '',
        double discount = 0.0,
        double roundOff = 0.0,
        int isRecovery = 0,
      }) async {
        pendingPayLogs.add({
          'id': nextPayLogId++,
          'orderId': orderId,
          'fallbackRentalId': null,
          'amount': amount,
          'method': method,
          'paidAt': paidAt,
          'isCleared': 0,
          'batchId': batchId.trim(),
          'referenceNo': referenceNo,
          'discount': discount,
          'roundOff': roundOff,
          'isRecovery': isRecovery,
        });
      }

      // 1. Active Future Due (+5d) - Alpha Demo, mixed monthly + daily + Delivery & Freight service line (SAC 9965)
      await addOrder(orderId: 1, customerId: 1, customerName: 'Alpha Demo Builders', createdDate: isoAt(-3), proformaNumber: 'ORD-$currFy-1', customerRefNo: 'PO-ALPHA-77');
      await addRental(itemId: 5, orderId: 1, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', phone2: '011-0000-0101', address: 'Sample Site Block B', advanceDeposit: 5000.0, qty: 1, checkoutDate: isoAt(-3), rentalRate: 10000.0, paymentMethod: 'UPI', taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '997212', billingUnit: 'month', expectedReturnDate: isoAt(5), notes: 'Monthly bay + daily props + delivery');
      await addRental(itemId: 1, orderId: 1, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', phone2: '011-0000-0101', address: 'Sample Site Block B', qty: 15, checkoutDate: isoAt(-3), rentalRate: 10.0, taxRate: 12.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '9973', billingUnit: 'day', expectedReturnDate: isoAt(5));
      await addRental(itemId: 9, orderId: 1, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', phone2: '011-0000-0101', address: 'Sample Site Block B', qty: 1, checkoutDate: isoAt(-3), rentalRate: 1200.0, taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '9965', billingUnit: 'day', expectedReturnDate: isoAt(5));
      await addPayLog(orderId: 1, amount: 5000.0, method: 'UPI', paidAt: isoAt(-3));

      // 2. Active DUE TODAY - Beta Sample (IGST, mixed 18% + 0% exempt)
      await addOrder(orderId: 2, customerId: 2, customerName: 'Beta Sample Civil Co.', createdDate: isoAt(-7), proformaNumber: 'ORD-$currFy-2');
      await addRental(itemId: 2, orderId: 2, customerId: 2, contractor: 'Beta Sample Civil Co.', phone: '5550100002', address: 'Demo East Zone Pillar', advanceDeposit: 1500.0, qty: 12, checkoutDate: isoAt(-7), rentalRate: 25.0, paymentMethod: 'Bank', taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '730840', billingUnit: 'day', expectedReturnDate: isoAt(0), notes: 'Due for pickup today');
      await addRental(itemId: 6, orderId: 2, customerId: 2, contractor: 'Beta Sample Civil Co.', phone: '5550100002', address: 'Demo East Zone Pillar', qty: 10, checkoutDate: isoAt(-7), rentalRate: 8.0, taxRate: 0.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '6306', billingUnit: 'day', expectedReturnDate: isoAt(0));
      await addPayLog(orderId: 2, amount: 1500.0, method: 'Bank', paidAt: isoAt(-7));

      // 3. Active OVERDUE by due date (-4d) - Gamma Demo Infra (2x Concrete Mixer)
      await addOrder(orderId: 3, customerId: 3, customerName: 'Gamma Demo Infra Ltd', createdDate: isoAt(-13), proformaNumber: 'ORD-$currFy-3');
      await addRental(itemId: 4, orderId: 3, customerId: 3, contractor: 'Gamma Demo Infra Ltd', phone: '5550100003', address: 'Sample Tech Zone Commercial', advanceDeposit: 4000.0, qty: 2, checkoutDate: isoAt(-13), rentalRate: 600.0, paymentMethod: 'Cash', taxRate: 28.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '8474', billingUnit: 'day', expectedReturnDate: isoAt(-4), notes: 'Overdue return - follow up');
      await addPayLog(orderId: 3, amount: 4000.0, method: 'Cash', paidAt: isoAt(-13));

      // 4. Active OVERDUE Legacy (-35d, no due date) - Delta Sample Contractors
      await addOrder(orderId: 4, customerId: 4, customerName: 'Delta Sample Contractors', createdDate: isoAt(-35), proformaNumber: 'ORD-$currFy-4');
      await addRental(itemId: 3, orderId: 4, customerId: 4, contractor: 'Delta Sample Contractors', phone: '5550100004', address: 'Sample South Yard C', advanceDeposit: 2000.0, qty: 20, checkoutDate: isoAt(-35), rentalRate: 15.0, paymentMethod: 'Cash', taxRate: 5.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '7308', billingUnit: 'day', expectedReturnDate: '', notes: 'Legacy threshold overdue test');
      await addPayLog(orderId: 4, amount: 2000.0, method: 'Cash', paidAt: isoAt(-35));

      // 5. Active Partial Return (1 line returned, 1 Concrete Mixer active -> 3/3 Out of Stock)
      await addOrder(orderId: 5, customerId: 1, customerName: 'Alpha Demo Builders', createdDate: isoAt(-9), proformaNumber: 'ORD-$currFy-5');
      await addRental(itemId: 1, orderId: 5, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', address: 'Sample North Annex', advanceDeposit: 2000.0, qty: 10, checkoutDate: isoAt(-9), rentalRate: 10.0, returned: 1, returnDate: isoAt(-4), paymentMethod: 'UPI', taxRate: 12.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '4403', billingUnit: 'day', expectedReturnDate: isoAt(3));
      await addRental(itemId: 4, orderId: 5, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', address: 'Sample North Annex', qty: 1, checkoutDate: isoAt(-9), rentalRate: 600.0, returned: 0, taxRate: 28.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '8474', billingUnit: 'day', expectedReturnDate: isoAt(3));
      await addPayLog(orderId: 5, amount: 2000.0, method: 'UPI', paidAt: isoAt(-9));

      // 6. Active Walk-in Customer (customerId = null)
      await addOrder(orderId: 6, customerId: null, customerName: 'Walk-in Contractor (Sample Gate)', createdDate: isoAt(-2), proformaNumber: 'ORD-$currFy-6');
      await addRental(itemId: 1, orderId: 6, customerId: null, contractor: 'Walk-in Contractor (Sample Gate)', phone: '5550100099', address: 'Sample Gate 4 Temporary', advanceDeposit: 500.0, qty: 10, checkoutDate: isoAt(-2), rentalRate: 10.0, paymentMethod: 'Cash', taxRate: 12.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '4403', billingUnit: 'day', expectedReturnDate: isoAt(4), notes: 'Unregistered walk-in rental');
      await addPayLog(orderId: 6, amount: 500.0, method: 'Cash', paidAt: isoAt(-2));

      // 7. Active Tax-Inclusive Order - Eta Demo Projects
      await addOrder(orderId: 7, customerId: 7, customerName: 'Eta Demo Projects', createdDate: isoAt(-4), proformaNumber: 'ORD-$currFy-7', taxMode: 'inclusive');
      await addRental(itemId: 2, orderId: 7, customerId: 7, contractor: 'Eta Demo Projects', phone: '5550100007', address: 'Demo Tower Project', advanceDeposit: 600.0, qty: 8, checkoutDate: isoAt(-4), rentalRate: 25.0, paymentMethod: 'UPI', taxRate: 18.0, taxType: 'gst', taxMode: 'inclusive', taxCode: '730840', billingUnit: 'day', expectedReturnDate: isoAt(7), notes: 'Tax-inclusive billing rate');
      await addPayLog(orderId: 7, amount: 600.0, method: 'UPI', paidAt: isoAt(-4));

      // 8. Previous FY Settled Order (Feb of currFyYear -> always belongs to prevFyYear when fyStartMonth == 4)
      final prevFyOut = DateTime(currFyYear, 2, 10, 10, 0).toIso8601String();
      final prevFyRet = DateTime(currFyYear, 2, 20, 17, 0).toIso8601String();
      final prevFyRent = _calculateLineRent(qty: 10, rate: 25.0, checkoutStr: prevFyOut, returnStr: prevFyRet, returned: 1, billingUnit: 'day', anchorNow: today);
      final prevFyTotal = _round2(_lineGrand(gross: prevFyRent, taxRate: 18.0, taxMode: 'exclusive'));
      await addOrder(orderId: 8, customerId: 1, customerName: 'Alpha Demo Builders', createdDate: prevFyOut, proformaNumber: 'ORD-$prevFy-1', invoiceNumber: 'INV-$prevFy-1', paymentTermDays: 30, dueDate: dueIsoFromBase(prevFyRet, 30));
      await addRental(itemId: 2, orderId: 8, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', address: 'Sample North Phase 1', advanceDeposit: prevFyTotal, qty: 10, checkoutDate: prevFyOut, rentalRate: 25.0, returned: 1, returnDate: prevFyRet, isSettled: 1, paymentMethod: 'Bank', invoiceNumber: 'INV-$prevFy-1', taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '730840', billingUnit: 'day', notes: 'FY $prevFy closed order');
      await addPayLog(orderId: 8, amount: 1000.0, method: 'Cash', paidAt: prevFyOut);
      await addPayLog(orderId: 8, amount: _round2(prevFyTotal - 1000.0), method: 'Bank', paidAt: prevFyRet);

      // 9. Monthly Calendar-Anniversary + Attachment, Settled via Bulk Batch
      final o9Out = isoAt(-51);
      final o9Ret = isoAt(-9);
      final o9L1 = _calculateLineRent(qty: 1, rate: 10000.0, checkoutStr: o9Out, returnStr: o9Ret, returned: 1, billingUnit: 'month', anchorNow: today);
      final o9L2 = _calculateLineRent(qty: 10, rate: 10.0, checkoutStr: o9Out, returnStr: o9Ret, returned: 1, billingUnit: 'day', anchorNow: today);
      final o9Total = _round2(_lineGrand(gross: o9L1, taxRate: 18.0, taxMode: 'exclusive') + _lineGrand(gross: o9L2, taxRate: 12.0, taxMode: 'exclusive'));
      const o9Adv = 8000.0;
      final o9BatchPaid = _round2(o9Total - o9Adv);
      await addOrder(orderId: 9, customerId: 2, customerName: 'Beta Sample Civil Co.', createdDate: o9Out, proformaNumber: 'ORD-$currFy-8', invoiceNumber: 'INV-$currFy-1', paymentTermDays: 15, dueDate: dueIsoFromBase(o9Ret, 15));
      await addRental(itemId: 5, orderId: 9, customerId: 2, contractor: 'Beta Sample Civil Co.', phone: '5550100002', address: 'Sample East Hub', advanceDeposit: o9Total, qty: 1, checkoutDate: o9Out, rentalRate: 10000.0, returned: 1, returnDate: o9Ret, isSettled: 1, paymentMethod: 'Bank', invoiceNumber: 'INV-$currFy-1', taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '997212', billingUnit: 'month', notes: 'Monthly proration + site attachment');
      await addRental(itemId: 1, orderId: 9, customerId: 2, contractor: 'Beta Sample Civil Co.', phone: '5550100002', address: 'Sample East Hub', advanceDeposit: 0.0, qty: 10, checkoutDate: o9Out, rentalRate: 10.0, returned: 1, returnDate: o9Ret, isSettled: 1, invoiceNumber: 'INV-$currFy-1', taxRate: 12.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '4403', billingUnit: 'day');
      await addPayLog(orderId: 9, amount: o9Adv, method: 'UPI', paidAt: o9Out);
      await addPayLog(orderId: 9, amount: o9BatchPaid, method: 'Bank', paidAt: isoAt(-4), batchId: 'CPAY-$currFy-1', referenceNo: 'UTR000001');

      // 10. Tax-Inclusive Settled Invoice via same Bulk Batch
      final o10Out = isoAt(-25);
      final o10Ret = isoAt(-17);
      final o10Rent = _calculateLineRent(qty: 15, rate: 15.0, checkoutStr: o10Out, returnStr: o10Ret, returned: 1, billingUnit: 'day', anchorNow: today);
      final o10Total = _round2(_lineGrand(gross: o10Rent, taxRate: 5.0, taxMode: 'inclusive'));
      const o10Adv = 500.0;
      final o10BatchPaid = _round2(o10Total - o10Adv);
      await addOrder(orderId: 10, customerId: 2, customerName: 'Beta Sample Civil Co.', createdDate: o10Out, proformaNumber: 'ORD-$currFy-9', invoiceNumber: 'INV-$currFy-2', paymentTermDays: 15, dueDate: dueIsoFromBase(o10Ret, 15), taxMode: 'inclusive');
      await addRental(itemId: 3, orderId: 10, customerId: 2, contractor: 'Beta Sample Civil Co.', phone: '5550100002', address: 'Sample East Yard', advanceDeposit: o10Total, qty: 15, checkoutDate: o10Out, rentalRate: 15.0, returned: 1, returnDate: o10Ret, isSettled: 1, paymentMethod: 'Bank', invoiceNumber: 'INV-$currFy-2', taxRate: 5.0, taxType: 'gst', taxMode: 'inclusive', taxCode: '7308', billingUnit: 'day', notes: 'Inclusive tax settled in batch');
      await addPayLog(orderId: 10, amount: o10Adv, method: 'Cash', paidAt: o10Out);
      await addPayLog(orderId: 10, amount: o10BatchPaid, method: 'Bank', paidAt: isoAt(-4), batchId: 'CPAY-$currFy-1', referenceNo: 'UTR000001');

      // 11. This Month Returned & Settled via Tolerance Auto-Clear (always inside current calendar month)
      final o11Out = thisMonthIso(5, hour: 10, minute: 0);
      final o11Ret = thisMonthIso(1, hour: 17, minute: 0);
      final o11L1 = _calculateLineRent(qty: 20, rate: 10.0, checkoutStr: o11Out, returnStr: o11Ret, returned: 1, billingUnit: 'day', anchorNow: today);
      final o11L2 = _calculateLineRent(qty: 15, rate: 8.0, checkoutStr: o11Out, returnStr: o11Ret, returned: 1, billingUnit: 'day', anchorNow: today);
      final o11Total = _round2(_lineGrand(gross: o11L1, taxRate: 12.0, taxMode: 'exclusive') + _lineGrand(gross: o11L2, taxRate: 0.0, taxMode: 'exclusive'));
      const o11RoundOff = -6.0;
      final o11Paid = _round2(o11Total + o11RoundOff);
      const o11Adv = 200.0;
      await addOrder(orderId: 11, customerId: 1, customerName: 'Alpha Demo Builders', createdDate: o11Out, proformaNumber: 'ORD-$currFy-10', invoiceNumber: 'INV-$currFy-3', paymentTermDays: 30, dueDate: dueIsoFromBase(o11Ret, 30));
      await addRental(itemId: 1, orderId: 11, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', address: 'Sample North Block A', advanceDeposit: o11Paid, roundOff: o11RoundOff, qty: 20, checkoutDate: o11Out, rentalRate: 10.0, returned: 1, returnDate: o11Ret, isSettled: 1, paymentMethod: 'UPI', invoiceNumber: 'INV-$currFy-3', taxRate: 12.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '4403', billingUnit: 'day', notes: 'Settled with \u20B96 underpayment tolerance round-off');
      await addRental(itemId: 6, orderId: 11, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', address: 'Sample North Block A', qty: 15, checkoutDate: o11Out, rentalRate: 8.0, returned: 1, returnDate: o11Ret, isSettled: 1, invoiceNumber: 'INV-$currFy-3', taxRate: 0.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '6306', billingUnit: 'day');
      await addPayLog(orderId: 11, amount: o11Adv, method: 'Cash', paidAt: o11Out);
      await addPayLog(orderId: 11, amount: _round2(o11Paid - o11Adv), method: 'UPI', paidAt: o11Ret, roundOff: o11RoundOff);

      // 12, 13, 14. Gamma Demo Infra: 3 Open Invoices across Current (Not Due), 1-30d, and 31-60d past due (Bulk Settle Ready)
      await addOrder(orderId: 12, customerId: 3, customerName: 'Gamma Demo Infra Ltd', createdDate: isoAt(-15), proformaNumber: 'ORD-$currFy-11', invoiceNumber: 'INV-$currFy-4', paymentTermDays: 30, dueDate: dueIsoFromBase(isoAt(-10), 30));
      await addRental(itemId: 2, orderId: 12, customerId: 3, contractor: 'Gamma Demo Infra Ltd', phone: '5550100003', address: 'Sample Tech Lot 1', advanceDeposit: 500.0, qty: 10, checkoutDate: isoAt(-15), rentalRate: 25.0, returned: 1, returnDate: isoAt(-10), isSettled: 0, paymentMethod: 'UPI', invoiceNumber: 'INV-$currFy-4', taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '730840', billingUnit: 'day', notes: 'Current / Not Yet Due (Bulk Settle 1/3)');
      await addPayLog(orderId: 12, amount: 500.0, method: 'UPI', paidAt: isoAt(-15));

      await addOrder(orderId: 13, customerId: 3, customerName: 'Gamma Demo Infra Ltd', createdDate: isoAt(-52), proformaNumber: 'ORD-$currFy-12', invoiceNumber: 'INV-$currFy-5', paymentTermDays: 30, dueDate: dueIsoFromBase(isoAt(-42), 30));
      await addRental(itemId: 3, orderId: 13, customerId: 3, contractor: 'Gamma Demo Infra Ltd', phone: '5550100003', address: 'Sample Tech Lot 2', advanceDeposit: 600.0, qty: 15, checkoutDate: isoAt(-52), rentalRate: 15.0, returned: 1, returnDate: isoAt(-42), isSettled: 0, paymentMethod: 'Bank', invoiceNumber: 'INV-$currFy-5', taxRate: 5.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '7308', billingUnit: 'day', notes: 'Past due 1-30d (Bulk Settle 2/3)');
      await addPayLog(orderId: 13, amount: 600.0, method: 'Bank', paidAt: isoAt(-52));

      await addOrder(orderId: 14, customerId: 3, customerName: 'Gamma Demo Infra Ltd', createdDate: isoAt(-82), proformaNumber: 'ORD-$currFy-13', invoiceNumber: 'INV-$currFy-6', paymentTermDays: 7, dueDate: dueIsoFromBase(isoAt(-74), 7));
      await addRental(itemId: 1, orderId: 14, customerId: 3, contractor: 'Gamma Demo Infra Ltd', phone: '5550100003', address: 'Sample Tech Lot 3', advanceDeposit: 0.0, qty: 25, checkoutDate: isoAt(-82), rentalRate: 10.0, returned: 1, returnDate: isoAt(-74), isSettled: 0, paymentMethod: '', invoiceNumber: 'INV-$currFy-6', taxRate: 12.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '4403', billingUnit: 'day', notes: 'Past due 61-90d (Bulk Settle 3/3)');

      // 15. Delta Sample Contractors (Terms Off -> aged by Return Date): 90+ Days Aging (-105d) + Partial Bad Debt
      await addOrder(orderId: 15, customerId: 4, customerName: 'Delta Sample Contractors', createdDate: isoAt(-122), proformaNumber: 'ORD-$currFy-14', invoiceNumber: 'INV-$currFy-7');
      await addRental(itemId: 2, orderId: 15, customerId: 4, contractor: 'Delta Sample Contractors', phone: '5550100004', address: 'Sample South Old Block', advanceDeposit: 1500.0, badDebt: 500.0, qty: 8, checkoutDate: isoAt(-122), rentalRate: 25.0, returned: 1, returnDate: isoAt(-105), isSettled: 0, paymentMethod: 'Cash', invoiceNumber: 'INV-$currFy-7', taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '730840', billingUnit: 'day', notes: '90+ days overdue + partial bad debt');
      await addPayLog(orderId: 15, amount: 1500.0, method: 'Cash', paidAt: isoAt(-122));

      // 16. Epsilon Demo Works: Damaged Return + Penalty + Overpayment REFUND DUE
      await addOrder(orderId: 16, customerId: 5, customerName: 'Epsilon Demo Works', createdDate: isoAt(-11), proformaNumber: 'ORD-$currFy-15', invoiceNumber: 'INV-$currFy-8', paymentTermDays: 0, dueDate: dueIsoFromBase(isoAt(-8), 0));
      await addRental(itemId: 1, orderId: 16, customerId: 5, contractor: 'Epsilon Demo Works', phone: '5550100005', address: 'Sample West Hub', advanceDeposit: 1500.0, qty: 10, checkoutDate: isoAt(-11), rentalRate: 10.0, returned: 1, returnDate: isoAt(-8), isSettled: 0, paymentMethod: 'UPI', penaltyFee: 300.0, damagedQty: 2, invoiceNumber: 'INV-$currFy-8', taxRate: 12.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '4403', billingUnit: 'day', notes: '2 units damaged + \u20B9300 penalty, excess deposit refund due');
      await addPayLog(orderId: 16, amount: 1500.0, method: 'UPI', paidAt: isoAt(-11));

      // 17. Zeta Sample Sites (Test Risk): Bad Debt Write-off + Partial Recovery (Settled)
      final o17Out = isoAt(-96);
      final o17Ret = isoAt(-85);
      final o17Rent = _calculateLineRent(qty: 12, rate: 10.0, checkoutStr: o17Out, returnStr: o17Ret, returned: 1, billingUnit: 'day', anchorNow: today);
      final o17Total = _round2(_lineGrand(gross: o17Rent, taxRate: 12.0, taxMode: 'exclusive'));
      const o17Paid = 400.0;
      const o17Recovered = 150.0;
      final o17AdvTotal = _round2(o17Paid + o17Recovered);
      final o17BadDebt = _round2(o17Total - o17AdvTotal);
      await addOrder(orderId: 17, customerId: 6, customerName: 'Zeta Sample Sites (Test Risk)', createdDate: o17Out, proformaNumber: 'ORD-$currFy-16', invoiceNumber: 'INV-$currFy-9', paymentTermDays: 7, dueDate: dueIsoFromBase(o17Ret, 7));
      await addRental(itemId: 1, orderId: 17, customerId: 6, contractor: 'Zeta Sample Sites (Test Risk)', phone: '5550100006', address: 'Sample Outer Yard', advanceDeposit: o17AdvTotal, badDebt: o17BadDebt, qty: 12, checkoutDate: o17Out, rentalRate: 10.0, returned: 1, returnDate: o17Ret, isSettled: 1, paymentMethod: 'Cash', invoiceNumber: 'INV-$currFy-9', taxRate: 12.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '4403', billingUnit: 'day', notes: 'Blacklisted account - written off with \u20B9150 recovered');
      await addPayLog(orderId: 17, amount: o17Paid, method: 'Cash', paidAt: o17Out);
      await addPayLog(orderId: 17, amount: o17Recovered, method: 'Cash', paidAt: isoAt(-15), referenceNo: 'REC-ZETA-01', isRecovery: 1);

      // 18. Eta Demo Projects: Voided / Cancelled Invoice with Unrefunded Advance -> Refund Pending
      await addOrder(orderId: 18, customerId: 7, customerName: 'Eta Demo Projects', createdDate: isoAt(-5), proformaNumber: 'ORD-$currFy-17', invoiceNumber: 'INV-$currFy-10', voidedAt: isoAt(-3));
      await addRental(itemId: 2, orderId: 18, customerId: 7, contractor: 'Eta Demo Projects', phone: '5550100007', address: 'Sample Harbor Yard', advanceDeposit: 250.0, qty: 6, checkoutDate: isoAt(-5), rentalRate: 25.0, returned: 1, returnDate: isoAt(-3), isSettled: 0, isCancelled: 1, paymentMethod: 'UPI', invoiceNumber: 'INV-$currFy-10', voidedAt: isoAt(-3), taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '730840', billingUnit: 'day', notes: 'Cancelled post-dispatch, \u20B9250 refund pending');
      await addPayLog(orderId: 18, amount: 250.0, method: 'UPI', paidAt: isoAt(-5));

      // 19. Epsilon Demo Works: Cancelled + Refund Already Issued (+400 / -400)
      await addOrder(orderId: 19, customerId: 5, customerName: 'Epsilon Demo Works', createdDate: isoAt(-20), proformaNumber: 'ORD-$currFy-18', invoiceNumber: 'INV-$currFy-11', voidedAt: isoAt(-18));
      await addRental(itemId: 3, orderId: 19, customerId: 5, contractor: 'Epsilon Demo Works', phone: '5550100005', address: 'Sample West Bay 29', advanceDeposit: 0.0, qty: 10, checkoutDate: isoAt(-20), rentalRate: 15.0, returned: 1, returnDate: isoAt(-18), isSettled: 1, isCancelled: 1, paymentMethod: 'Cash', invoiceNumber: 'INV-$currFy-11', voidedAt: isoAt(-18), taxRate: 5.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '7308', billingUnit: 'day', notes: 'Cancelled and deposit refunded');
      await addPayLog(orderId: 19, amount: 400.0, method: 'Cash', paidAt: isoAt(-20));
      await addPayLog(orderId: 19, amount: -400.0, method: 'Cash', paidAt: isoAt(-18));

      // 20. Alpha Demo (NET 30): This Month Returned & Current Open Receivable with Penalty
      final o20Out = thisMonthIso(3, hour: 10, minute: 30);
      final o20Ret = thisMonthIso(0, hour: 16, minute: 0);
      await addOrder(orderId: 20, customerId: 1, customerName: 'Alpha Demo Builders', createdDate: o20Out, proformaNumber: 'ORD-$currFy-19', invoiceNumber: 'INV-$currFy-12', paymentTermDays: 30, dueDate: dueIsoFromBase(o20Ret, 30));
      await addRental(itemId: 4, orderId: 20, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', address: 'Sample North South Site', advanceDeposit: 1000.0, qty: 1, checkoutDate: o20Out, rentalRate: 600.0, returned: 1, returnDate: o20Ret, isSettled: 0, penaltyFee: 200.0, paymentMethod: 'Bank', invoiceNumber: 'INV-$currFy-12', taxRate: 28.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '8474', billingUnit: 'day', notes: 'This Month return with late wash penalty (NET 30)');
      await addPayLog(orderId: 20, amount: 1000.0, method: 'Bank', paidAt: o20Out);

      // 21. Pending Delivery Direct Sale - Beta Sample Civil Co. (5x Balli reserved)
      await addOrder(orderId: 21, customerId: 2, customerName: 'Beta Sample Civil Co.', createdDate: isoAt(-1), proformaNumber: 'ORD-$currFy-20', customerRefNo: 'PO-BETA-88', orderType: 'sale');
      await addRental(itemId: 1, orderId: 21, customerId: 2, contractor: 'Beta Sample Civil Co.', phone: '5550100002', phone2: '5550100022', address: 'Plot 2, Sample East Park', advanceDeposit: 300.0, qty: 5, checkoutDate: isoAt(-1), rentalRate: 150.0, paymentMethod: 'UPI', taxRate: 12.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '4403', billingUnit: 'day', expectedReturnDate: isoAt(2), orderType: 'sale', notes: 'Direct sale awaiting dispatch');
      await addPayLog(orderId: 21, amount: 300.0, method: 'UPI', paidAt: isoAt(-1));

      // 22. Delivered Direct Sale Settled (This Month) - Alpha Demo Builders
      final o22Dt = thisMonthIso(2, hour: 14, minute: 0);
      await addOrder(orderId: 22, customerId: 1, customerName: 'Alpha Demo Builders', createdDate: o22Dt, proformaNumber: 'ORD-$currFy-21', invoiceNumber: 'INV-$currFy-13', customerRefNo: 'SITE-SALE-09', paymentTermDays: 30, dueDate: dueIsoFromBase(o22Dt, 30), orderType: 'sale');
      await addRental(itemId: 3, orderId: 22, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', phone2: '011-0000-0101', address: 'Sample North Block B', advanceDeposit: 5600.0, discount: 175.0, qty: 10, checkoutDate: o22Dt, rentalRate: 550.0, returned: 1, returnDate: o22Dt, isSettled: 1, paymentMethod: 'Bank', invoiceNumber: 'INV-$currFy-13', taxRate: 5.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '7308', billingUnit: 'day', orderType: 'sale', notes: 'Delivered direct sale settled with trade discount');
      await addPayLog(orderId: 22, amount: 2000.0, method: 'UPI', paidAt: o22Dt);
      await addPayLog(orderId: 22, amount: 3600.0, method: 'Bank', paidAt: thisMonthIso(1, hour: 15, minute: 0), referenceNo: 'UTR-SALE-13');

      // 23. Delivered Direct Sale Open Receivable - Eta Demo Projects (+ Loading & Unloading service line, SAC 9967)
      final o23Dt = isoAt(-8);
      await addOrder(orderId: 23, customerId: 7, customerName: 'Eta Demo Projects', createdDate: o23Dt, proformaNumber: 'ORD-$currFy-22', invoiceNumber: 'INV-$currFy-14', customerRefNo: 'ETA-PO-402', paymentTermDays: 60, dueDate: dueIsoFromBase(o23Dt, 60), orderType: 'sale');
      await addRental(itemId: 2, orderId: 23, customerId: 7, contractor: 'Eta Demo Projects', phone: '5550100007', address: 'Sample Harbor Tower', advanceDeposit: 4000.0, qty: 4, checkoutDate: o23Dt, rentalRate: 2200.0, returned: 1, returnDate: o23Dt, isSettled: 0, paymentMethod: 'Bank', invoiceNumber: 'INV-$currFy-14', taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '730840', billingUnit: 'day', orderType: 'sale', notes: 'Delivered direct sale + loading charge (NET 60)');
      await addRental(itemId: 10, orderId: 23, customerId: 7, contractor: 'Eta Demo Projects', phone: '5550100007', address: 'Sample Harbor Tower', qty: 1, checkoutDate: o23Dt, rentalRate: 500.0, returned: 1, returnDate: o23Dt, isSettled: 0, invoiceNumber: 'INV-$currFy-14', taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '9967', billingUnit: 'day', orderType: 'sale');
      await addPayLog(orderId: 23, amount: 4000.0, method: 'Bank', paidAt: o23Dt, referenceNo: 'NEFT-ETA-14');

      // 24. Active Day-0 Rental - Epsilon Demo Works
      await addOrder(orderId: 24, customerId: 5, customerName: 'Epsilon Demo Works', createdDate: isoAt(0), proformaNumber: 'ORD-$currFy-23');
      await addRental(itemId: 6, orderId: 24, customerId: 5, contractor: 'Epsilon Demo Works', phone: '5550100005', address: 'Sample West Hub Bay 2', advanceDeposit: 200.0, qty: 5, checkoutDate: isoAt(0), rentalRate: 8.0, paymentMethod: 'Cash', taxRate: 0.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '6306', billingUnit: 'day', expectedReturnDate: isoAt(6), notes: 'Same-day dispatch (Day-0 zero-charge preview)');
      await addPayLog(orderId: 24, amount: 200.0, method: 'Cash', paidAt: isoAt(0));

      // 25. Returned & Settled via Bulk Settle Split (CN + Cash) - Alpha Demo Builders
      final o25Out = isoAt(-20);
      final o25Ret = isoAt(-15);
      final o25SettleDt = isoAt(-2);
      final o25Rent = _calculateLineRent(qty: 10, rate: 10.0, checkoutStr: o25Out, returnStr: o25Ret, returned: 1, billingUnit: 'day', anchorNow: today);
      final o25Total = _round2(_lineGrand(gross: o25Rent, taxRate: 12.0, taxMode: 'exclusive'));
      const o25Cn = 200.0;
      final o25Cash = _round2(o25Total - o25Cn);
      await addOrder(orderId: 25, customerId: 1, customerName: 'Alpha Demo Builders', createdDate: o25Out, proformaNumber: 'ORD-$currFy-24', invoiceNumber: 'INV-$currFy-15', paymentTermDays: 15, dueDate: dueIsoFromBase(o25Ret, 15));
      await addRental(itemId: 1, orderId: 25, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', address: 'Sample North Block C', advanceDeposit: o25Cash, qty: 10, checkoutDate: o25Out, rentalRate: 10.0, returned: 1, returnDate: o25Ret, isSettled: 1, paymentMethod: 'Cash', invoiceNumber: 'INV-$currFy-15', taxRate: 12.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '4403', billingUnit: 'day', notes: 'Settled via Bulk Settle: CN + Cash split');
      await addPayLog(orderId: 25, amount: o25Cash, method: 'Cash', paidAt: o25SettleDt, batchId: 'CPAY-$currFy-2');

      // 26. Returned & Settled 100% via Credit Note ONLY (Zero Cash) - Gamma Demo Infra Ltd
      final o26Out = isoAt(-18);
      final o26Ret = isoAt(-13);
      final o26SettleDt = isoAt(-1);
      final o26Rent = _calculateLineRent(qty: 5, rate: 8.0, checkoutStr: o26Out, returnStr: o26Ret, returned: 1, billingUnit: 'day', anchorNow: today);
      final o26Total = _round2(_lineGrand(gross: o26Rent, taxRate: 0.0, taxMode: 'exclusive'));
      await addOrder(orderId: 26, customerId: 3, customerName: 'Gamma Demo Infra Ltd', createdDate: o26Out, proformaNumber: 'ORD-$currFy-25', invoiceNumber: 'INV-$currFy-16', paymentTermDays: 15, dueDate: dueIsoFromBase(o26Ret, 15));
      await addRental(itemId: 6, orderId: 26, customerId: 3, contractor: 'Gamma Demo Infra Ltd', phone: '5550100003', address: 'Sample Tech Lot 4', advanceDeposit: 0.0, qty: 5, checkoutDate: o26Out, rentalRate: 8.0, returned: 1, returnDate: o26Ret, isSettled: 1, paymentMethod: '', invoiceNumber: 'INV-$currFy-16', taxRate: 0.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '6306', billingUnit: 'day', notes: 'Cleared 100% by Credit Note (\u20B90 cash paid)');

      // Purchase Orders, Supplier Hire-Ins & Supplier Bills (19 POs)
      int nextPoItemId = 1;
      int nextSPayId = 1;

      Future<void> addPO({
        required int id,
        required int supplierId,
        required String poNumber,
        String billNumber = '',
        required String orderDate,
        String vendorOrderRef = '',
        String receivedDate = '',
        String expectedDeliveryDate = '',
        int? paymentTermDays,
        String dueDate = '',
        required int isReceived,
        required double subtotal,
        required double taxAmount,
        double discount = 0.0,
        double roundOff = 0.0,
        double penaltyFee = 0.0,
        required double grandTotal,
        required double amountPaid,
        String notes = '',
        int isCancelled = 0,
        String taxType = 'gst',
        String taxMode = 'exclusive',
        String orderType = 'purchase',
        int isReverseCharge = 0,
      }) async {
        await txn.insertRow('purchase_orders', {
          'id': id,
          'supplierId': supplierId,
          'poNumber': poNumber,
          'billNumber': billNumber,
          'vendorOrderRef': vendorOrderRef,
          'orderDate': orderDate,
          'receivedDate': receivedDate,
          'expectedDeliveryDate': expectedDeliveryDate,
          'paymentTermDays': paymentTermDays,
          'dueDate': dueDate,
          'isReceived': isReceived,
          'subtotal': subtotal,
          'taxAmount': taxAmount,
          'discount': discount,
          'roundOff': roundOff,
          'penaltyFee': penaltyFee,
          'grandTotal': grandTotal,
          'amountPaid': amountPaid,
          'notes': notes,
          'isCancelled': isCancelled,
          'taxType': taxType,
          'taxMode': taxMode,
          'orderType': orderType,
          'isReverseCharge': isReverseCharge,
        });
      }

      Future<void> addPOItem({
        required int poId,
        required int itemId,
        required int qty,
        required int receivedQty,
        int damagedQty = 0,
        required double unitCost,
        required double lineTotal,
        required double taxRate,
        required double taxAmount,
        required String taxCode,
        String receivedDate = '',
        String billingUnit = 'day',
      }) async {
        await txn.insertRow('purchase_order_items', {
          'id': nextPoItemId++,
          'poId': poId,
          'itemId': itemId,
          'qty': qty,
          'receivedQty': receivedQty,
          'damagedQty': damagedQty,
          'unitCost': unitCost,
          'lineTotal': lineTotal,
          'taxRate': taxRate,
          'taxAmount': taxAmount,
          'taxCode': taxCode,
          'receivedDate': receivedDate,
          'billingUnit': billingUnit,
        });
      }

      Future<void> addSPayLog({
        required int poId,
        required double amount,
        required String method,
        required String paidAt,
        String batchId = '',
        String referenceNo = '',
        String notes = '',
        double discount = 0.0,
        double roundOff = 0.0,
      }) async {
        pendingSPayLogs.add({
          'id': nextSPayId++,
          'poId': poId,
          'amount': amount,
          'method': method,
          'paidAt': paidAt,
          'batchId': batchId.trim(),
          'referenceNo': referenceNo,
          'notes': notes,
          'discount': discount,
          'roundOff': roundOff,
        });
      }

      // PO 1: Pending Future (+4d, includes ₹650 Delivery & Freight service line + 18% GST)
      await addPO(id: 1, supplierId: 9, poNumber: 'PO-$currFy-1', vendorOrderRef: 'SO-ADS-901', orderDate: isoAt(-3), expectedDeliveryDate: isoAt(4), isReceived: 0, subtotal: 11000.0, taxAmount: 1914.0, grandTotal: 12914.0, amountPaid: 2000.0, notes: 'Awaiting delivery - ready for Full or Partial Receive');
      await addPOItem(poId: 1, itemId: 1, qty: 10, receivedQty: 0, unitCost: 110.0, lineTotal: 1100.0, taxRate: 12.0, taxAmount: 132.0, taxCode: '4403');
      await addPOItem(poId: 1, itemId: 2, qty: 5, receivedQty: 0, unitCost: 1850.0, lineTotal: 9250.0, taxRate: 18.0, taxAmount: 1665.0, taxCode: '730840');
      await addPOItem(poId: 1, itemId: 9, qty: 1, receivedQty: 0, unitCost: 650.0, lineTotal: 650.0, taxRate: 18.0, taxAmount: 117.0, taxCode: '9965');
      await addSPayLog(poId: 1, amount: 2000.0, method: 'Bank', paidAt: isoAt(-3), notes: 'Booking advance against SO-ADS-901');

      // PO 2: Pending DUE TODAY
      await addPO(id: 2, supplierId: 10, poNumber: 'PO-$currFy-2', vendorOrderRef: 'SO-BSM-412', orderDate: isoAt(-5), expectedDeliveryDate: isoAt(0), isReceived: 0, subtotal: 8400.0, taxAmount: 420.0, grandTotal: 8820.0, amountPaid: 0.0, notes: 'Due for delivery today');
      await addPOItem(poId: 2, itemId: 3, qty: 20, receivedQty: 0, unitCost: 420.0, lineTotal: 8400.0, taxRate: 5.0, taxAmount: 420.0, taxCode: '7308');

      // PO 3: Pending DELIVERY OVERDUE (-3d) - Dashboard Alert!
      await addPO(id: 3, supplierId: 9, poNumber: 'PO-$currFy-3', vendorOrderRef: 'SO-ADS-905', orderDate: isoAt(-11), expectedDeliveryDate: isoAt(-3), isReceived: 0, subtotal: 3750.0, taxAmount: 0.0, grandTotal: 3750.0, amountPaid: 0.0, notes: 'Delivery overdue by 3 days', taxType: 'none');
      await addPOItem(poId: 3, itemId: 6, qty: 15, receivedQty: 0, unitCost: 250.0, lineTotal: 3750.0, taxRate: 0.0, taxAmount: 0.0, taxCode: '6306');

      // PO 4: Partial PO Receipt (3 pending + 7 received split line: 6 accepted, 1 damaged)
      await addPO(id: 4, supplierId: 11, poNumber: 'PO-$currFy-4', billNumber: 'DEMO-PART-01', vendorOrderRef: 'SO-CSE-204', orderDate: isoAt(-10), expectedDeliveryDate: isoAt(2), isReceived: 0, subtotal: 1100.0, taxAmount: 132.0, discount: 100.0, penaltyFee: 50.0, grandTotal: 1182.0, amountPaid: 800.0, notes: 'Partial receipt: 6 good, 1 damaged (\u20B9100 deducted), 3 pending');
      await addPOItem(poId: 4, itemId: 1, qty: 3, receivedQty: 0, damagedQty: 0, unitCost: 110.0, lineTotal: 330.0, taxRate: 12.0, taxAmount: 39.6, taxCode: '4403');
      await addPOItem(poId: 4, itemId: 1, qty: 7, receivedQty: 6, damagedQty: 1, unitCost: 110.0, lineTotal: 770.0, taxRate: 12.0, taxAmount: 92.4, taxCode: '4403', receivedDate: isoAt(-6));
      await addSPayLog(poId: 4, amount: 800.0, method: 'UPI', paidAt: isoAt(-10));

      // PO 5: Cancelled Pending PO - Blacklisted Supplier
      await addPO(id: 5, supplierId: 12, poNumber: 'PO-$currFy-5', orderDate: isoAt(-7), expectedDeliveryDate: isoAt(-2), isReceived: 0, subtotal: 550.0, taxAmount: 66.0, grandTotal: 616.0, amountPaid: 0.0, notes: 'Cancelled pending PO on blacklisted supplier', isCancelled: 1);
      await addPOItem(poId: 5, itemId: 1, qty: 5, receivedQty: 0, unitCost: 110.0, lineTotal: 550.0, taxRate: 12.0, taxAmount: 66.0, taxCode: '4403');

      // PO 6: Received Supplier Bill (Mixed Slabs + Verified Attachment), Settled via Bulk Batch
      await addPO(id: 6, supplierId: 9, poNumber: 'PO-$currFy-6', billNumber: 'BILL-ADS-101', vendorOrderRef: 'SO-ADS-811', orderDate: isoAt(-49), receivedDate: isoAt(-47), paymentTermDays: 30, dueDate: dueIsoFromBase(isoAt(-47), 30), isReceived: 1, subtotal: 13450.0, taxAmount: 1875.0, grandTotal: 15325.0, amountPaid: 15325.0, notes: 'Mixed tax slabs with attached supplier bill');
      await addPOItem(poId: 6, itemId: 2, qty: 5, receivedQty: 5, unitCost: 1850.0, lineTotal: 9250.0, taxRate: 18.0, taxAmount: 1665.0, taxCode: '730840');
      await addPOItem(poId: 6, itemId: 3, qty: 10, receivedQty: 10, unitCost: 420.0, lineTotal: 4200.0, taxRate: 5.0, taxAmount: 210.0, taxCode: '7308');
      await addSPayLog(poId: 6, amount: 5000.0, method: 'Bank', paidAt: isoAt(-49));
      await addSPayLog(poId: 6, amount: 10325.0, method: 'Bank', paidAt: isoAt(-12), batchId: 'SPAY-$currFy-1', referenceNo: 'NEFT00001', notes: 'Bulk settlement for BILL-ADS-101 & 102');

      // PO 7: Tax-Inclusive Supplier Bill, Settled via same Bulk Batch
      await addPO(id: 7, supplierId: 9, poNumber: 'PO-$currFy-7', billNumber: 'BILL-ADS-102', vendorOrderRef: 'SO-ADS-824', orderDate: isoAt(-33), receivedDate: isoAt(-31), paymentTermDays: 30, dueDate: dueIsoFromBase(isoAt(-31), 30), isReceived: 1, subtotal: 1000.0, taxAmount: 120.0, grandTotal: 1120.0, amountPaid: 1120.0, notes: 'Tax-inclusive supplier bill settled in batch', taxMode: 'inclusive');
      await addPOItem(poId: 7, itemId: 1, qty: 10, receivedQty: 10, unitCost: 112.0, lineTotal: 1120.0, taxRate: 12.0, taxAmount: 120.0, taxCode: '4403');
      await addSPayLog(poId: 7, amount: 1120.0, method: 'Bank', paidAt: isoAt(-12), batchId: 'SPAY-$currFy-1', referenceNo: 'NEFT00001', notes: 'Bulk settlement for BILL-ADS-101 & 102');

      // PO 8 & 9: Open Received Bills (Current/Not Due & 1-30d past due) - Atlas Demo Supply (Bulk Pay Ready)
      await addPO(id: 8, supplierId: 9, poNumber: 'PO-$currFy-8', billNumber: 'BILL-ADS-201', vendorOrderRef: 'SO-ADS-880', orderDate: isoAt(-12), receivedDate: isoAt(-10), paymentTermDays: 30, dueDate: dueIsoFromBase(isoAt(-10), 30), isReceived: 1, subtotal: 3700.0, taxAmount: 666.0, grandTotal: 4366.0, amountPaid: 1000.0, notes: 'A/P Current / Not Due (Bulk Pay 1/2)');
      await addPOItem(poId: 8, itemId: 2, qty: 2, receivedQty: 2, unitCost: 1850.0, lineTotal: 3700.0, taxRate: 18.0, taxAmount: 666.0, taxCode: '730840');
      await addSPayLog(poId: 8, amount: 1000.0, method: 'UPI', paidAt: isoAt(-12));

      await addPO(id: 9, supplierId: 9, poNumber: 'PO-$currFy-9', billNumber: 'BILL-ADS-202', vendorOrderRef: 'SO-ADS-852', orderDate: isoAt(-44), receivedDate: isoAt(-42), paymentTermDays: 30, dueDate: dueIsoFromBase(isoAt(-42), 30), isReceived: 1, subtotal: 2200.0, taxAmount: 264.0, grandTotal: 2464.0, amountPaid: 0.0, notes: 'A/P Past due 1-30d (Bulk Pay 2/2)');
      await addPOItem(poId: 9, itemId: 1, qty: 20, receivedQty: 20, unitCost: 110.0, lineTotal: 2200.0, taxRate: 12.0, taxAmount: 264.0, taxCode: '4403');

      // PO 10 & 11: Open Received Bills (31-60d & 90+d past due) - Beacon Sample Materials
      await addPO(id: 10, supplierId: 10, poNumber: 'PO-$currFy-10', billNumber: 'BILL-BSM-301', vendorOrderRef: 'SO-BSM-318', orderDate: isoAt(-76), receivedDate: isoAt(-74), paymentTermDays: 15, dueDate: dueIsoFromBase(isoAt(-74), 15), isReceived: 1, subtotal: 4200.0, taxAmount: 210.0, grandTotal: 4410.0, amountPaid: 0.0, notes: 'A/P Aging 31-60d (IGST, NET 15)');
      await addPOItem(poId: 10, itemId: 3, qty: 10, receivedQty: 10, unitCost: 420.0, lineTotal: 4200.0, taxRate: 5.0, taxAmount: 210.0, taxCode: '7308');

      await addPO(id: 11, supplierId: 10, poNumber: 'PO-$currFy-11', billNumber: 'BILL-BSM-302', vendorOrderRef: 'SO-BSM-294', orderDate: isoAt(-114), receivedDate: isoAt(-110), paymentTermDays: 15, dueDate: dueIsoFromBase(isoAt(-110), 15), isReceived: 1, subtotal: 6300.0, taxAmount: 315.0, grandTotal: 6615.0, amountPaid: 1500.0, notes: 'A/P Aging 90+ days (NET 15)');
      await addPOItem(poId: 11, itemId: 3, qty: 15, receivedQty: 15, unitCost: 420.0, lineTotal: 6300.0, taxRate: 5.0, taxAmount: 315.0, taxCode: '7308');
      await addSPayLog(poId: 11, amount: 1500.0, method: 'Bank', paidAt: isoAt(-114));

      // PO 12: Supplier Overpaid / REFUND DUE (This Month) - Crest Sample Equipment
      final po12Date = thisMonthIso(2, hour: 12, minute: 0);
      await addPO(id: 12, supplierId: 11, poNumber: 'PO-$currFy-12', billNumber: 'BILL-CSE-401', vendorOrderRef: 'SO-CSE-219', orderDate: po12Date, receivedDate: po12Date, paymentTermDays: 45, dueDate: dueIsoFromBase(po12Date, 45), isReceived: 1, subtotal: 3700.0, taxAmount: 666.0, discount: 500.0, grandTotal: 3866.0, amountPaid: 4200.0, notes: 'Overpaid after debit note - supplier refund due');
      await addPOItem(poId: 12, itemId: 2, qty: 2, receivedQty: 2, unitCost: 1850.0, lineTotal: 3700.0, taxRate: 18.0, taxAmount: 666.0, taxCode: '730840');
      await addSPayLog(poId: 12, amount: 4200.0, method: 'Bank', paidAt: po12Date);

      // PO 13: Cancelled Received Bill + Supplier Refund Already Received (+600 / -600)
      await addPO(id: 13, supplierId: 10, poNumber: 'PO-$currFy-13', billNumber: 'BILL-CAN-501', orderDate: isoAt(-20), receivedDate: isoAt(-20), paymentTermDays: 15, dueDate: dueIsoFromBase(isoAt(-20), 15), isReceived: 1, subtotal: 1000.0, taxAmount: 0.0, grandTotal: 1000.0, amountPaid: 0.0, notes: 'Cancelled supplier bill - advance refunded', isCancelled: 1, taxType: 'none');
      await addPOItem(poId: 13, itemId: 6, qty: 4, receivedQty: 4, unitCost: 250.0, lineTotal: 1000.0, taxRate: 0.0, taxAmount: 0.0, taxCode: '6306');
      await addSPayLog(poId: 13, amount: 600.0, method: 'Bank', paidAt: isoAt(-20));
      await addSPayLog(poId: 13, amount: -600.0, method: 'Bank', paidAt: isoAt(-18));

      // PO 14: Cancelled Pending PO with Unrefunded Advance -> Supplier Refund Pending (A/P mirror of Order 18)
      await addPO(id: 14, supplierId: 11, poNumber: 'PO-$currFy-14', billNumber: 'BILL-CAN-502', orderDate: isoAt(-6), expectedDeliveryDate: isoAt(-1), isReceived: 0, subtotal: 1850.0, taxAmount: 333.0, grandTotal: 2183.0, amountPaid: 350.0, notes: 'Cancelled PO, \u20B9350 advance refund pending from supplier', isCancelled: 1);
      await addPOItem(poId: 14, itemId: 2, qty: 1, receivedQty: 0, unitCost: 1850.0, lineTotal: 1850.0, taxRate: 18.0, taxAmount: 333.0, taxCode: '730840');
      await addSPayLog(poId: 14, amount: 350.0, method: 'UPI', paidAt: isoAt(-6));

      // PO 15: Active Supplier Hire-In OVERDUE (-2d) - Crest Sample Equipment
      await addPO(id: 15, supplierId: 11, poNumber: 'PO-$currFy-15', vendorOrderRef: 'HI-CSE-088', orderDate: isoAt(-6), expectedDeliveryDate: isoAt(-2), isReceived: 0, subtotal: 1200.0, taxAmount: 336.0, grandTotal: 1536.0, amountPaid: 2000.0, notes: 'Hired-in concrete mixer overdue for supplier return', orderType: 'rental');
      await addPOItem(poId: 15, itemId: 4, qty: 1, receivedQty: 0, unitCost: 1200.0, lineTotal: 1200.0, taxRate: 28.0, taxAmount: 336.0, taxCode: '8474', billingUnit: 'day');
      await addSPayLog(poId: 15, amount: 2000.0, method: 'Bank', paidAt: isoAt(-6));

      // PO 16: Active Supplier Hire-In Future (+4d, Advance Credit) - Atlas Demo Supply Co.
      await addPO(id: 16, supplierId: 9, poNumber: 'PO-$currFy-16', vendorOrderRef: 'HI-ADS-041', orderDate: isoAt(-4), expectedDeliveryDate: isoAt(4), isReceived: 0, subtotal: 120.0, taxAmount: 14.4, grandTotal: 134.4, amountPaid: 1000.0, notes: 'Sub-hired Balli props (advance covers accrued hire)', orderType: 'rental');
      await addPOItem(poId: 16, itemId: 1, qty: 20, receivedQty: 0, unitCost: 6.0, lineTotal: 120.0, taxRate: 12.0, taxAmount: 14.4, taxCode: '4403', billingUnit: 'day');
      await addSPayLog(poId: 16, amount: 1000.0, method: 'UPI', paidAt: isoAt(-4));

      // PO 17: Returned Supplier Hire-In Bill (4 days, Penalty + Discount) - Crest Sample Equipment
      await addPO(id: 17, supplierId: 11, poNumber: 'PO-$currFy-17', billNumber: 'RENT-CSE-101', vendorOrderRef: 'HI-CSE-072', orderDate: isoAt(-14), receivedDate: isoAt(-10), paymentTermDays: 45, dueDate: dueIsoFromBase(isoAt(-10), 45), isReceived: 1, subtotal: 3200.0, taxAmount: 576.0, penaltyFee: 200.0, discount: 100.0, grandTotal: 3876.0, amountPaid: 1500.0, notes: 'Returned supplier hire-in bill (4 days + late fee less credit)', orderType: 'rental');
      await addPOItem(poId: 17, itemId: 2, qty: 40, receivedQty: 40, unitCost: 20.0, lineTotal: 3200.0, taxRate: 18.0, taxAmount: 576.0, taxCode: '730840', receivedDate: isoAt(-10), billingUnit: 'day');
      await addSPayLog(poId: 17, amount: 1000.0, method: 'Bank', paidAt: isoAt(-14));
      await addSPayLog(poId: 17, amount: 500.0, method: 'UPI', paidAt: isoAt(-10));

      // PO 18: Received Supplier Bill Settled via Bulk Pay Split (DN + Bank) - Atlas Demo Supply Co.
      final po18SettleDt = isoAt(-2);
      await addPO(id: 18, supplierId: 9, poNumber: 'PO-$currFy-18', billNumber: 'BILL-ADS-203', vendorOrderRef: 'SO-ADS-891', orderDate: isoAt(-19), receivedDate: isoAt(-17), paymentTermDays: 30, dueDate: dueIsoFromBase(isoAt(-17), 30), isReceived: 1, subtotal: 2100.0, taxAmount: 105.0, grandTotal: 2205.0, amountPaid: 1805.0, notes: 'Settled via Bulk Pay: DN + Bank split');
      await addPOItem(poId: 18, itemId: 3, qty: 5, receivedQty: 5, unitCost: 420.0, lineTotal: 2100.0, taxRate: 5.0, taxAmount: 105.0, taxCode: '7308');
      await addSPayLog(poId: 18, amount: 1805.0, method: 'Bank', paidAt: po18SettleDt, batchId: 'SPAY-$currFy-2', referenceNo: 'NEFT00002', notes: 'Paid balance after DN-$currFy-4 deduction');

      // PO 19: Received Supplier Bill Cleared 100% by Debit Note ONLY (Zero Cash) - Beacon Sample Materials
      final po19SettleDt = isoAt(-1);
      await addPO(id: 19, supplierId: 10, poNumber: 'PO-$currFy-19', billNumber: 'BILL-BSM-303', vendorOrderRef: 'SO-BSM-355', orderDate: isoAt(-16), receivedDate: isoAt(-14), paymentTermDays: 15, dueDate: dueIsoFromBase(isoAt(-14), 15), isReceived: 1, subtotal: 500.0, taxAmount: 0.0, grandTotal: 500.0, amountPaid: 0.0, notes: 'Cleared 100% by Debit Note (\u20B90 cash paid)', taxType: 'none');
      await addPOItem(poId: 19, itemId: 6, qty: 2, receivedQty: 2, unitCost: 250.0, lineTotal: 500.0, taxRate: 0.0, taxAmount: 0.0, taxCode: '6306');

      // Maintenance Logs (includes v60 out-of-service repairs tied to underRepairQty)
      await txn.insertRow('maintenance_logs', {'id': 1, 'itemId': 4, 'description': 'Drum bearing replacement & engine oil service', 'cost': 1850.0, 'logDate': isoAt(-17)});
      await txn.insertRow('maintenance_logs', {'id': 2, 'itemId': 2, 'description': 'Cross-brace welding & anti-rust primer', 'cost': 920.0, 'logDate': isoAt(-7)});
      await txn.insertRow('maintenance_logs', {'id': 3, 'itemId': 1, 'description': 'End-cap hooping & termite treatment', 'cost': 480.0, 'logDate': thisMonthIso(2)});
      await txn.insertRow('maintenance_logs', {'id': 4, 'itemId': 7, 'description': 'Clutch & vibrator belt overhaul (1 unit out of service)', 'cost': 1650.0, 'logDate': isoAt(-4)});
      await txn.insertRow('maintenance_logs', {'id': 5, 'itemId': 8, 'description': 'AVR voltage board calibration & oil filter (1 unit out of service)', 'cost': 4200.0, 'logDate': isoAt(-2)});

      // ------------------------------------------------------------------
      // v60 Full-FY Spread & Opt-In ERP Scenarios (Orders 27+, POs 20+)
      // Ensures every month from fyStartMonth (April) through current month
      // has realistic revenue & expense activity for the Year (FY) chart.
      // ------------------------------------------------------------------
      int nextOrderId = 27;
      int nextInvSeq = 17;
      int nextPoId = 20;

      // 27. Active Serialized Rental (2x Plate Compactor)
      await addOrder(orderId: nextOrderId, customerId: 1, customerName: 'Alpha Demo Builders', createdDate: isoAt(-6), proformaNumber: 'ORD-$currFy-26', paymentTermDays: 30, dueDate: dueIsoFromBase(isoAt(-6), 30), taxType: 'gst', taxRate: 18.0);
      await addRental(itemId: 7, orderId: nextOrderId, customerId: 1, contractor: 'Alpha Demo Builders', phone: '5550100001', address: 'Serialized Equipment Zone', qty: 2, checkoutDate: isoAt(-6), rentalRate: 450.0, expectedReturnDate: isoAt(8), notes: 'Tracked serials: PC-$currFy-001, PC-$currFy-002', taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '8429', billingUnit: 'day');
      nextOrderId++;

      // 28. Active Reverse Charge (RCM) Serialized Rental (1x DG Set 15 kVA)
      await addOrder(orderId: nextOrderId, customerId: 7, customerName: 'Eta Demo Projects', createdDate: isoAt(-5), proformaNumber: 'ORD-$currFy-27', paymentTermDays: 60, dueDate: dueIsoFromBase(isoAt(-5), 60), taxType: 'gst', taxRate: 18.0, isReverseCharge: 1);
      await addRental(itemId: 8, orderId: nextOrderId, customerId: 7, contractor: 'Eta Demo Projects', phone: '5550100007', address: 'Harbor Power Substation', qty: 1, checkoutDate: isoAt(-5), rentalRate: 2200.0, expectedReturnDate: isoAt(12), notes: 'RCM applicable • Serial DG-$currFy-001', taxRate: 18.0, taxType: 'gst', taxMode: 'exclusive', taxCode: '8502', billingUnit: 'day');
      nextOrderId++;

      // 29. Delivered Tax-Exempt Direct Sale (Demo Care Charitable Trust, Cert EX-IND-currFy-01)
      await addOrder(orderId: nextOrderId, customerId: 14, customerName: 'Demo Care Charitable Trust', createdDate: isoAt(-9), proformaNumber: 'ORD-$currFy-28', invoiceNumber: 'INV-$currFy-$nextInvSeq', paymentTermDays: 30, dueDate: dueIsoFromBase(isoAt(-9), 30), taxType: 'none', taxRate: 0.0, orderType: 'sale');
      await addRental(itemId: 6, orderId: nextOrderId, customerId: 14, contractor: 'Demo Care Charitable Trust', phone: '5550100014', address: 'Wing C, Civic Road, Demo City', advanceDeposit: 3200.0, qty: 10, checkoutDate: isoAt(-9), rentalRate: 320.0, returned: 1, returnDate: isoAt(-9), isSettled: 1, paymentMethod: 'Bank', notes: 'Tax-exempt sale • Cert EX-IND-$currFy-01', invoiceNumber: 'INV-$currFy-$nextInvSeq', taxRate: 0.0, taxType: 'none', taxMode: 'exclusive', taxCode: '6306', billingUnit: 'day', orderType: 'sale', costBasis: 250.0);
      await addPayLog(orderId: nextOrderId, amount: 3200.0, method: 'Bank', paidAt: isoAt(-8), referenceNo: 'EXEMPT-NEFT-01');
      nextInvSeq++;
      nextOrderId++;

      // Spread varied Rental, Direct Sale, PO & Expense activity across EVERY month of current FY (Apr -> now)
      // so the Dashboard Year (FY) chart displays all 3 series with realistic seasonal curves.
      const fyRentalBases = [14500.0, 19800.0, 16200.0, 22400.0, 18900.0, 26500.0, 21200.0, 28400.0, 24000.0, 20500.0, 23100.0, 25800.0];
      const fySaleBases   = [ 4800.0,  7200.0,  3900.0,  9500.0,  6400.0, 11200.0,  8100.0, 12600.0,  9800.0,  7400.0,  8900.0, 10500.0];
      const fyExpBases    = [ 8200.0, 10400.0,  9100.0, 11800.0,  9600.0, 12900.0, 10700.0, 13400.0, 11200.0,  9900.0, 10800.0, 11500.0];
      final pendingFyExpenses = <(int, String, String, String, double, String, String, String, String, String, String, int)>[];
      int nextFyExpId = 17;
      int fyMonthsCount = 0;
      DateTime mCursor = DateTime(currFyYear, fyStartMonth, 12);
      final currentMonthAnchor = DateTime(today.year, today.month, 1);
      while (!mCursor.isAfter(currentMonthAnchor) && fyMonthsCount < 12) {
        final isCurrMonth = (mCursor.year == today.year && mCursor.month == today.month);
        if (!isCurrMonth) {
          final mIdx = fyMonthsCount % 12;
          // 1. Settled Monthly Rental Invoice
          final co = DateTime(mCursor.year, mCursor.month, 4, 10, 0);
          final ret = DateTime(mCursor.year, mCursor.month, 14, 17, 0);
          final payDt = DateTime(mCursor.year, mCursor.month, 16, 12, 0);
          final ordNo = 'ORD-$currFy-${nextOrderId - 1}';
          final invNo = 'INV-$currFy-$nextInvSeq';
          final baseRent = fyRentalBases[mIdx];
          final dailyRate = _round2(baseRent / 10.0);
          final taxAmt = _round2(baseRent * 0.18);
          final grand = _round2(baseRent + taxAmt);
          await addOrder(
            orderId: nextOrderId,
            customerId: (fyMonthsCount % 2 == 0) ? 1 : 2,
            customerName: (fyMonthsCount % 2 == 0) ? 'Alpha Demo Builders' : 'Beta Sample Civil Co.',
            createdDate: co.toIso8601String(),
            proformaNumber: ordNo,
            invoiceNumber: invNo,
            customerRefNo: 'PO-FY-${mCursor.month.toString().padLeft(2, '0')}R',
            paymentTermDays: 15,
            dueDate: dueIsoFromBase(ret.toIso8601String(), 15),
          );
          await addRental(
            itemId: (fyMonthsCount % 2 == 0) ? 2 : 4,
            orderId: nextOrderId,
            customerId: (fyMonthsCount % 2 == 0) ? 1 : 2,
            contractor: (fyMonthsCount % 2 == 0) ? 'Alpha Demo Builders' : 'Beta Sample Civil Co.',
            phone: (fyMonthsCount % 2 == 0) ? '5550100001' : '5550100002',
            address: 'FY Rental Site — ${mCursor.month}/${mCursor.year}',
            advanceDeposit: grand,
            qty: 1,
            checkoutDate: co.toIso8601String(),
            rentalRate: dailyRate,
            returned: 1,
            returnDate: ret.toIso8601String(),
            isSettled: 1,
            paymentMethod: (fyMonthsCount % 3 == 0) ? 'UPI' : 'Bank',
            notes: 'FY monthly rental cycle (${mCursor.month}/${mCursor.year})',
            invoiceNumber: invNo,
            taxRate: 18.0,
            taxType: 'gst',
            taxMode: 'exclusive',
            taxCode: '730840',
            billingUnit: 'day',
          );
          await addPayLog(
            orderId: nextOrderId,
            amount: grand,
            method: (fyMonthsCount % 3 == 0) ? 'UPI' : 'Bank',
            paidAt: payDt.toIso8601String(),
            referenceNo: 'FYR-${mCursor.year}${mCursor.month.toString().padLeft(2, '0')}',
          );
          nextInvSeq++;
          nextOrderId++;

          // 2. Settled Monthly Direct Sale Invoice (populates Sales curve on FY chart)
          final sDt = DateTime(mCursor.year, mCursor.month, 19, 11, 0);
          final sPayDt = DateTime(mCursor.year, mCursor.month, 20, 15, 0);
          final sOrdNo = 'ORD-$currFy-${nextOrderId - 1}';
          final sInvNo = 'INV-$currFy-$nextInvSeq';
          final saleBase = fySaleBases[mIdx];
          final saleTax = _round2(saleBase * 0.05);
          final saleGrand = _round2(saleBase + saleTax);
          const sQty = 10;
          final sUnitRate = _round2(saleBase / sQty);
          await addOrder(
            orderId: nextOrderId,
            customerId: (fyMonthsCount % 2 == 0) ? 3 : 7,
            customerName: (fyMonthsCount % 2 == 0) ? 'Gamma Demo Infra Ltd' : 'Eta Demo Projects',
            createdDate: sDt.toIso8601String(),
            proformaNumber: sOrdNo,
            invoiceNumber: sInvNo,
            customerRefNo: 'PO-FY-${mCursor.month.toString().padLeft(2, '0')}S',
            paymentTermDays: 15,
            dueDate: dueIsoFromBase(sDt.toIso8601String(), 15),
            taxType: 'gst',
            taxRate: 5.0,
            orderType: 'sale',
          );
          await addRental(
            itemId: 3,
            orderId: nextOrderId,
            customerId: (fyMonthsCount % 2 == 0) ? 3 : 7,
            contractor: (fyMonthsCount % 2 == 0) ? 'Gamma Demo Infra Ltd' : 'Eta Demo Projects',
            phone: (fyMonthsCount % 2 == 0) ? '5550100003' : '5550100007',
            address: 'FY Material Sale — ${mCursor.month}/${mCursor.year}',
            advanceDeposit: saleGrand,
            qty: sQty,
            checkoutDate: sDt.toIso8601String(),
            rentalRate: sUnitRate,
            returned: 1,
            returnDate: sDt.toIso8601String(),
            isSettled: 1,
            paymentMethod: (fyMonthsCount % 2 == 0) ? 'Bank' : 'Cash',
            notes: 'FY monthly direct sale (${mCursor.month}/${mCursor.year})',
            invoiceNumber: sInvNo,
            taxRate: 5.0,
            taxType: 'gst',
            taxMode: 'exclusive',
            taxCode: '7308',
            billingUnit: 'day',
            orderType: 'sale',
            costBasis: _round2(sUnitRate * 0.62),
          );
          await addPayLog(
            orderId: nextOrderId,
            amount: saleGrand,
            method: (fyMonthsCount % 2 == 0) ? 'Bank' : 'Cash',
            paidAt: sPayDt.toIso8601String(),
            referenceNo: 'FYS-${mCursor.year}${mCursor.month.toString().padLeft(2, '0')}',
          );
          nextInvSeq++;
          nextOrderId++;

          // 3. Monthly Operating Expense (chronological EXP- voucher)
          final expDt = DateTime(mCursor.year, mCursor.month, 22, 14, 0).toIso8601String();
          final expAmt = fyExpBases[mIdx];
          pendingFyExpenses.add((
            nextFyExpId++,
            expDt,
            fyMonthsCount % 2 == 0 ? 'Warehouse & Rent' : 'Staff & Payroll',
            fyMonthsCount % 2 == 0 ? 'Yard / Godown Rent' : 'Daily Wages',
            expAmt,
            fyMonthsCount % 2 == 0 ? 'Bank' : 'UPI',
            fyMonthsCount % 2 == 0 ? 'Sample Estate Management' : 'Yard Staff (Demo Team)',
            'FY monthly op-ex (${mCursor.month}/${mCursor.year})',
            'Expense',
            'bank',
            '',
            0,
          ));
        }
        fyMonthsCount++;
        mCursor = _addCalendarMonths(mCursor, 1);
      }

      // PO 20: Reverse Charge (RCM) Active Vendor Hire-In (Crest Sample Equipment)
      await addPO(id: nextPoId, supplierId: 11, poNumber: 'PO-$currFy-$nextPoId', billNumber: 'RCM-HI-01', vendorOrderRef: 'HI-CSE-RCM-01', orderDate: isoAt(-8), isReceived: 0, subtotal: 0.0, taxAmount: 0.0, grandTotal: 0.0, amountPaid: 0.0, notes: 'RCM Hire-In generator backup', taxType: 'gst', orderType: 'rental', isReverseCharge: 1);
      await addPOItem(poId: nextPoId, itemId: 8, qty: 1, receivedQty: 0, unitCost: 1500.0, lineTotal: 0.0, taxRate: 18.0, taxAmount: 0.0, taxCode: '8502');
      nextPoId++;

      // PO 21: Tax-Exempt Supplier Purchase (Sample Artisan Demo Co-op, Cert EX-SUP-currFy-02) with immutable settlementDiscount
      await addPO(id: nextPoId, supplierId: 15, poNumber: 'PO-$currFy-$nextPoId', billNumber: 'RAC-EX-101', vendorOrderRef: 'SO-RAC-101', orderDate: isoAt(-13), receivedDate: isoAt(-12), paymentTermDays: 15, dueDate: dueIsoFromBase(isoAt(-12), 15), isReceived: 1, subtotal: 2500.0, taxAmount: 0.0, grandTotal: 2500.0, amountPaid: 2400.0, notes: 'Tax-exempt purchase • Settled w/ ₹100 early-pay discount (po.grandTotal immutable)', taxType: 'none');
      await addPOItem(poId: nextPoId, itemId: 6, qty: 10, receivedQty: 10, unitCost: 250.0, lineTotal: 2500.0, taxRate: 0.0, taxAmount: 0.0, taxCode: '6306');
      await addSPayLog(poId: nextPoId, amount: 2400.0, method: 'Bank', paidAt: isoAt(-11), discount: 100.0, referenceNo: 'RAC-DISC-100', notes: 'Early-pay ₹100 discount applied');
      nextPoId++;

      // Seed default Expense & Revenue Main/Sub-Categories + 2 custom user-created examples with custom icons
      int nextCatId = 1;
      int order = 0;
      for (final group in FinanceDao.defaultExpenseTree) {
        final parentId = nextCatId++;
        await txn.insertRow('expense_categories', {
          'id': parentId, 'type': 'Expense', 'name': group.name, 'parentId': null,
          'iconKey': group.iconKey, 'isSystem': 1, 'sortOrder': order++,
        });
        int subOrder = 0;
        for (final sub in group.subs) {
          await txn.insertRow('expense_categories', {
            'id': nextCatId++, 'type': 'Expense', 'name': sub, 'parentId': parentId,
            'iconKey': group.iconKey, 'isSystem': 1, 'sortOrder': subOrder++,
          });
        }
      }
      final customExpParentId = nextCatId++;
      await txn.insertRow('expense_categories', {
        'id': customExpParentId, 'type': 'Expense', 'name': 'Site Cranes', 'parentId': null,
        'iconKey': 'construction', 'isSystem': 0, 'sortOrder': order++,
      });
      await txn.insertRow('expense_categories', {
        'id': nextCatId++, 'type': 'Expense', 'name': 'Operator Fee', 'parentId': customExpParentId,
        'iconKey': 'engineering', 'isSystem': 0, 'sortOrder': 0,
      });

      order = 0;
      for (final group in FinanceDao.defaultRevenueTree) {
        final parentId = nextCatId++;
        await txn.insertRow('expense_categories', {
          'id': parentId, 'type': 'Revenue', 'name': group.name, 'parentId': null,
          'iconKey': group.iconKey, 'isSystem': 1, 'sortOrder': order++,
        });
        int subOrder = 0;
        for (final sub in group.subs) {
          await txn.insertRow('expense_categories', {
            'id': nextCatId++, 'type': 'Revenue', 'name': sub, 'parentId': parentId,
            'iconKey': group.iconKey, 'isSystem': 1, 'sortOrder': subOrder++,
          });
        }
      }
      final customRevParentId = nextCatId++;
      await txn.insertRow('expense_categories', {
        'id': customRevParentId, 'type': 'Revenue', 'name': 'Equipment Training', 'parentId': null,
        'iconKey': 'groups', 'isSystem': 0, 'sortOrder': order++,
      });
      await txn.insertRow('expense_categories', {
        'id': nextCatId++, 'type': 'Revenue', 'name': 'Safety Workshop', 'parentId': customRevParentId,
        'iconKey': 'safety_check', 'isSystem': 0, 'sortOrder': 0,
      });

      // Expenses, Non-Operational Revenues, Reimbursements & Transfers (This Month, Last Month, Earlier This FY)
      // Covers: default Main+Sub, custom Main+Sub, blank optional Sub, reimbursement (undo), and Cash <-> Bank transfer
      final expenses = [
        (1, thisMonthIso(4), 'Warehouse & Rent', 'Yard / Godown Rent', 12000.0, 'Bank', 'Sample Estate Management', 'Monthly yard & godown lease', 'Expense', 'bank', '', 0),
        (2, thisMonthIso(2), 'Repairs & Maintenance', 'Painting / Coating', 480.0, 'Cash', 'Demo Timber Workshop', 'Maintenance: Balli end-cap treatment', 'Expense', 'cash', '', 0),
        (3, thisMonthIso(1), 'Fuel & Transport', 'Diesel / Petrol', 1250.0, 'UPI', 'Sample Fuel Station', 'Tempo diesel & site delivery slip attached', 'Expense', 'bank', '', 0),
        (4, thisMonthIso(3), 'Retired Asset Sale', 'Old Machinery', 3500.0, 'Bank', 'Sample Machinery Traders', 'Sold old electric vibrator motor', 'Revenue', 'bank', '', 0),
        (5, isoAt(-17), 'Repairs & Maintenance', 'Spare Parts', 1850.0, 'UPI', 'Demo Service Center', 'Concrete Mixer drum bearing overhaul', 'Expense', 'bank', '', 0),
        (6, isoAt(-7), 'Repairs & Maintenance', 'Welding & Fabrication', 920.0, 'Cash', 'Sample Welding Shop', 'H-Frame scaffolding welding', 'Expense', 'cash', '', 0),
        (7, prevMonthIso(12), 'Staff & Payroll', 'Daily Wages', 18000.0, 'Bank', 'Yard Staff (Demo Team)', 'Monthly yard helper wages', 'Expense', 'bank', '', 0),
        (8, prevMonthIso(15), 'Utilities', 'Electricity', 1450.0, 'UPI', 'Sample Utility Provider', 'Yard electricity & water bill', 'Expense', 'bank', '', 0),
        (9, prevMonthIso(18), 'Scrap Material', 'Iron / Steel Scrap', 850.0, 'Cash', 'Demo Scrap Yard', 'Damaged steel pipe scrap sale', 'Revenue', 'cash', '', 0),
        (10, isoAt(-80), 'Office & Admin', 'Stationery', 640.0, 'Cash', 'Sample Office Supplies', '57mm thermal paper rolls & challan pads', 'Expense', 'cash', '', 0),
        (11, isoAt(-78), 'Sub-leasing', 'Yard Space', 4000.0, 'Bank', 'Demo Logistics Partner', 'Temporary forklift parking sub-lease', 'Revenue', 'bank', '', 0),
        // Custom user-created Main + Sub-Category (Expense)
        (12, thisMonthIso(5), 'Site Cranes', 'Operator Fee', 2400.0, 'Bank', 'Sample Crane Services', 'Tower lift night-shift operator charge', 'Expense', 'bank', '', 0),
        // Custom user-created Main + Sub-Category (Revenue)
        (13, thisMonthIso(6), 'Equipment Training', 'Safety Workshop', 1800.0, 'UPI', 'Beta Sample Civil Co.', 'On-site scaffolding safety briefing', 'Revenue', 'bank', '', 0),
        // Optional blank Sub-Category example
        (14, thisMonthIso(2), 'Other Expense', '', 350.0, 'Cash', 'Local Tea & Snacks', 'Crew refreshments (no sub-category)', 'Expense', 'cash', '', 0),
        // Expense Reimbursement (reduces operating expense, never inflates revenue)
        (15, thisMonthIso(0), 'Fuel & Transport', 'Toll & Parking', 320.0, 'UPI', 'Alpha Demo Builders', 'Toll refund from customer site delivery', 'Expense', 'bank', '', 1),
        // Cash -> Bank, Bank -> Bank, and UPI -> UPI Transfers (excluded from P&L)
        (16, thisMonthIso(1), 'Main Cash Box → Demo Current Bank', '', 5000.0, 'Transfer', '', 'Daily cash counter deposit to bank', 'Transfer', 'cash', 'bank', 0),
        (nextFyExpId, thisMonthIso(0), 'Demo Current Bank → Demo Reserve Bank', '', 2500.0, 'Transfer', '', 'Reserve fund transfer between bank accounts', 'Transfer', 'bank', 'bank', 0),
        (nextFyExpId + 1, thisMonthIso(0), 'Demo Pay QR → Demo Secondary Wallet', '', 1000.0, 'Transfer', '', 'Float transfer to secondary demo wallet', 'Transfer', 'bank', 'bank', 0),
        ...pendingFyExpenses,
      ];
      final sortedExpenses = List.of(expenses)
        ..sort((a, b) {
          final cmp = a.$2.compareTo(b.$2);
          return cmp != 0 ? cmp : a.$1.compareTo(b.$1);
        });
      for (final e in sortedExpenses) {
        final eType = e.$9;
        final voucherNo = eType == 'Revenue'
            ? nextVoucherId(revSeq, 'REV', e.$2)
            : (eType == 'Transfer'
                ? nextVoucherId(trfSeq, 'TRF', e.$2)
                : nextVoucherId(expSeq, 'EXP', e.$2));
        final lm = e.$6.toLowerCase();
        int cashAcctId;
        int? toCashAcctId;
        if (eType == 'Transfer') {
          if (e.$1 == 16) {
            cashAcctId = 5;
            toCashAcctId = 1;
          } else if (e.$1 == nextFyExpId) {
            cashAcctId = 1;
            toCashAcctId = 2;
          } else {
            cashAcctId = 3;
            toCashAcctId = 4;
          }
        } else {
          cashAcctId = lm.contains('cash') ? 5 : (lm.contains('upi') ? 3 : 1);
          toCashAcctId = null;
        }
        await txn.insertRow('expenses', {
          'id': e.$1,
          'date': e.$2,
          'category': e.$3,
          'subcategory': e.$4,
          'amount': e.$5,
          'paymentMethod': e.$6,
          'vendor': e.$7,
          'receiptPath': '',
          'notes': e.$8,
          'type': eType,
          'accountType': e.$10,
          'toAccountType': e.$11,
          'isReimbursement': e.$12,
          'voucherNo': voucherNo,
          'cashAccountId': cashAcctId,
          'toCashAccountId': toCashAcctId,
        });
      }

            // Credit Notes (A/R), Debit Notes (A/P) and deduction claims.
      // Each scenario carries an item line so cards and PDFs exercise the current itemized flow.
      final cnDnRows = [
        {
          'id': 1, 'noteNumber': 'CN-$currFy-1', 'side': 'AR', 'sourceDocType': 'order', 'sourceDocId': 12,
          'partyId': 3, 'partyName': 'Gamma Demo Infra Ltd', 'issueDate': dateOnlyAt(-6),
          'status': 'issued', 'externalRefNo': 'CDN-DEMO-11',
          'affectsTax': 1, 'subtotal': 250.0, 'taxRate': 18.0, 'taxAmount': 45.0, 'grandTotal': 295.0,
          'refundedAmount': 0.0, 'notes': 'Rate correction agreed after invoice finalization', 'voidedAt': '',
          'items': [{'itemId': null, 'itemName': 'Scaffolding hire rate adjustment', 'qty': 1.0, 'unitRate': 250.0, 'taxRate': 18.0, 'taxAmount': 45.0, 'taxCode': '730840', 'lineTotal': 295.0}],
        },
        {
          'id': 2, 'noteNumber': 'CN-$currFy-2', 'side': 'AR', 'sourceDocType': 'order', 'sourceDocId': 9,
          'partyId': 2, 'partyName': 'Beta Sample Civil Co.', 'issueDate': dateOnlyAt(-4),
          'status': 'issued', 'externalRefNo': '',
          'affectsTax': 1, 'subtotal': 500.0, 'taxRate': 18.0, 'taxAmount': 90.0, 'grandTotal': 590.0,
          'refundedAmount': 100.0, 'notes': 'Over-credit: 200 applied, 100 refunded, 290 open on account', 'voidedAt': '',
          'items': [{'itemId': 2, 'itemName': 'Damaged H-Frame scaffolding adjustment', 'qty': 1.0, 'unitRate': 500.0, 'taxRate': 18.0, 'taxAmount': 90.0, 'taxCode': '730840', 'lineTotal': 590.0}],
        },
        {
          'id': 3, 'noteNumber': '', 'side': 'AR', 'sourceDocType': 'order', 'sourceDocId': 13,
          'partyId': 3, 'partyName': 'Gamma Demo Infra Ltd', 'issueDate': dateOnlyAt(-2),
          'status': 'pending', 'externalRefNo': 'CDN-DEMO-42',
          'affectsTax': 1, 'subtotal': 300.0, 'taxRate': 18.0, 'taxAmount': 54.0, 'grandTotal': 354.0,
          'refundedAmount': 0.0, 'notes': 'Customer short-paid citing 2 units missing on site', 'voidedAt': '',
          'items': [{'itemId': 1, 'itemName': 'Balli (Eucalyptus Props) — shortage', 'qty': 2.0, 'unitRate': 150.0, 'taxRate': 18.0, 'taxAmount': 54.0, 'taxCode': '4403', 'lineTotal': 354.0}],
        },
        {
          'id': 4, 'noteNumber': '', 'side': 'AR', 'sourceDocType': 'order', 'sourceDocId': 22,
          'partyId': 1, 'partyName': 'Alpha Demo Builders', 'issueDate': dateOnlyAt(-1),
          'status': 'pending', 'externalRefNo': 'CDN-DEMO-49',
          'affectsTax': 1, 'subtotal': 150.0, 'taxRate': 5.0, 'taxAmount': 7.5, 'grandTotal': 157.5,
          'refundedAmount': 0.0, 'notes': 'Late delivery deduction claim submitted for review', 'voidedAt': '',
          'items': [{'itemId': null, 'itemName': 'Late delivery deduction claim', 'qty': 1.0, 'unitRate': 150.0, 'taxRate': 5.0, 'taxAmount': 7.5, 'taxCode': '7308', 'lineTotal': 157.5}],
        },
        {
          'id': 5, 'noteNumber': 'CN-$currFy-3', 'side': 'AR', 'sourceDocType': 'order', 'sourceDocId': 10,
          'partyId': 2, 'partyName': 'Beta Sample Civil Co.', 'issueDate': dateOnlyAt(-8),
          'status': 'voided', 'externalRefNo': '',
          'affectsTax': 1, 'subtotal': 200.0, 'taxRate': 18.0, 'taxAmount': 36.0, 'grandTotal': 236.0,
          'refundedAmount': 0.0, 'notes': 'Voided: Duplicate request settled on next order', 'voidedAt': isoAt(-7),
          'items': [{'itemId': null, 'itemName': 'Trade discount adjustment', 'qty': 1.0, 'unitRate': 200.0, 'taxRate': 18.0, 'taxAmount': 36.0, 'taxCode': '730840', 'lineTotal': 236.0}],
        },
        {
          'id': 6, 'noteNumber': 'DN-$currFy-1', 'side': 'AP', 'sourceDocType': 'purchase_order', 'sourceDocId': 8,
          'partyId': 9, 'partyName': 'Atlas Demo Supply Co.', 'issueDate': dateOnlyAt(-5),
          'status': 'issued', 'externalRefNo': '',
          'affectsTax': 1, 'subtotal': 400.0, 'taxRate': 18.0, 'taxAmount': 72.0, 'grandTotal': 472.0,
          'refundedAmount': 0.0, 'notes': 'Short receipt on BILL-ADS-201', 'voidedAt': '',
          'items': [{'itemId': 3, 'itemName': 'Timber planks short receipt', 'qty': 4.0, 'unitRate': 100.0, 'taxRate': 18.0, 'taxAmount': 72.0, 'taxCode': '4403', 'lineTotal': 472.0}],
        },
        {
          'id': 7, 'noteNumber': 'DN-$currFy-2', 'side': 'AP', 'sourceDocType': 'purchase_order', 'sourceDocId': 12,
          'partyId': 11, 'partyName': 'Crest Sample Equipment', 'issueDate': dateOnlyAt(-3),
          'status': 'issued', 'externalRefNo': 'VCN-DEMO-09',
          'affectsTax': 1, 'subtotal': 500.0, 'taxRate': 18.0, 'taxAmount': 90.0, 'grandTotal': 590.0,
          'refundedAmount': 0.0, 'notes': 'Overbilling adjustment: 250 applied, 340 open credit', 'voidedAt': '',
          'items': [{'itemId': 4, 'itemName': 'Equipment overbilling adjustment', 'qty': 1.0, 'unitRate': 500.0, 'taxRate': 18.0, 'taxAmount': 90.0, 'taxCode': '8474', 'lineTotal': 590.0}],
        },
        {
          'id': 8, 'noteNumber': '', 'side': 'AP', 'sourceDocType': 'purchase_order', 'sourceDocId': 10,
          'partyId': 10, 'partyName': 'Beacon Sample Materials', 'issueDate': dateOnlyAt(-2),
          'status': 'pending', 'externalRefNo': 'VCN-DEMO-18',
          'affectsTax': 1, 'subtotal': 300.0, 'taxRate': 18.0, 'taxAmount': 54.0, 'grandTotal': 354.0,
          'refundedAmount': 0.0, 'notes': 'Pending supplier delay deduction claim against BILL-BSM-301', 'voidedAt': '',
          'items': [{'itemId': null, 'itemName': 'Supplier delay deduction claim', 'qty': 2.0, 'unitRate': 150.0, 'taxRate': 18.0, 'taxAmount': 54.0, 'taxCode': '730840', 'lineTotal': 354.0}],
        },
        {
          'id': 9, 'noteNumber': '', 'side': 'AP', 'sourceDocType': 'purchase_order', 'sourceDocId': 9,
          'partyId': 9, 'partyName': 'Atlas Demo Supply Co.', 'issueDate': dateOnlyAt(-9),
          'status': 'rejected', 'externalRefNo': 'VCN-DEMO-02',
          'affectsTax': 1, 'subtotal': 180.0, 'taxRate': 18.0, 'taxAmount': 32.4, 'grandTotal': 212.4,
          'refundedAmount': 0.0, 'notes': 'Rejected: Freight charge agreed per PO terms', 'voidedAt': isoAt(-8),
          'items': [{'itemId': null, 'itemName': 'Freight charge claim', 'qty': 1.0, 'unitRate': 180.0, 'taxRate': 18.0, 'taxAmount': 32.4, 'taxCode': '996511', 'lineTotal': 212.4}],
        },
        {
          'id': 10, 'noteNumber': 'CN-$currFy-4', 'side': 'AR', 'sourceDocType': 'order', 'sourceDocId': 20,
          'partyId': 1, 'partyName': 'Alpha Demo Builders', 'issueDate': dateOnlyAt(-3),
          'status': 'issued', 'externalRefNo': 'CDN-DEMO-55',
          'affectsTax': 0, 'subtotal': 200.0, 'taxRate': 0.0, 'taxAmount': 0.0, 'grandTotal': 200.0,
          'refundedAmount': 0.0, 'notes': 'Non-tax goodwill credit note for site delivery delay', 'voidedAt': '',
          'items': [{'itemId': null, 'itemName': 'Goodwill courtesy credit', 'qty': 1.0, 'unitRate': 200.0, 'taxRate': 0.0, 'taxAmount': 0.0, 'taxCode': '', 'lineTotal': 200.0}],
        },
        {
          'id': 11, 'noteNumber': 'DN-$currFy-3', 'side': 'AP', 'sourceDocType': 'purchase_order', 'sourceDocId': 6,
          'partyId': 9, 'partyName': 'Atlas Demo Supply Co.', 'issueDate': dateOnlyAt(-2),
          'status': 'issued', 'externalRefNo': 'VCN-ADS-88',
          'affectsTax': 1, 'subtotal': 750.0, 'taxRate': 18.0, 'taxAmount': 135.0, 'grandTotal': 885.0,
          'refundedAmount': 0.0, 'notes': 'Multi-item debit note for damaged MS planks & freight overcharge', 'voidedAt': '',
          'items': [
            {'itemId': 3, 'itemName': 'MS Planks (Fatta) — damaged return', 'qty': 1.0, 'unitRate': 450.0, 'taxRate': 18.0, 'taxAmount': 81.0, 'taxCode': '7308', 'lineTotal': 531.0},
            {'itemId': null, 'itemName': 'Transport overcharge adjustment', 'qty': 1.0, 'unitRate': 300.0, 'taxRate': 18.0, 'taxAmount': 54.0, 'taxCode': '996511', 'lineTotal': 354.0},
          ],
        },
        {
          'id': 12, 'noteNumber': 'CN-$currFy-5', 'side': 'AR', 'sourceDocType': 'order', 'sourceDocId': 25,
          'partyId': 1, 'partyName': 'Alpha Demo Builders', 'issueDate': dateOnlyAt(-2),
          'status': 'issued', 'externalRefNo': '',
          'affectsTax': 0, 'subtotal': 200.0, 'taxRate': 0.0, 'taxAmount': 0.0, 'grandTotal': 200.0,
          'refundedAmount': 0.0, 'notes': 'Applied with cash in Bulk Settle (CPAY-$currFy-2)', 'voidedAt': '',
          'items': [{'itemId': null, 'itemName': 'Site delay courtesy credit', 'qty': 1.0, 'unitRate': 200.0, 'taxRate': 0.0, 'taxAmount': 0.0, 'taxCode': '', 'lineTotal': 200.0}],
        },
        {
          'id': 13, 'noteNumber': 'CN-$currFy-6', 'side': 'AR', 'sourceDocType': 'order', 'sourceDocId': 26,
          'partyId': 3, 'partyName': 'Gamma Demo Infra Ltd', 'issueDate': dateOnlyAt(-1),
          'status': 'issued', 'externalRefNo': '',
          'affectsTax': 0, 'subtotal': o26Total, 'taxRate': 0.0, 'taxAmount': 0.0, 'grandTotal': o26Total,
          'refundedAmount': 0.0, 'notes': 'Cleared INV-$currFy-16 100% with zero cash (CPAY-$currFy-3)', 'voidedAt': '',
          'items': [{'itemId': null, 'itemName': 'Full settlement waiver credit', 'qty': 1.0, 'unitRate': o26Total, 'taxRate': 0.0, 'taxAmount': 0.0, 'taxCode': '', 'lineTotal': o26Total}],
        },
        {
          'id': 14, 'noteNumber': 'DN-$currFy-4', 'side': 'AP', 'sourceDocType': 'purchase_order', 'sourceDocId': 18,
          'partyId': 9, 'partyName': 'Atlas Demo Supply Co.', 'issueDate': dateOnlyAt(-2),
          'status': 'issued', 'externalRefNo': '',
          'affectsTax': 0, 'subtotal': 400.0, 'taxRate': 0.0, 'taxAmount': 0.0, 'grandTotal': 400.0,
          'refundedAmount': 0.0, 'notes': 'Applied with bank transfer in Bulk Pay (SPAY-$currFy-2)', 'voidedAt': '',
          'items': [{'itemId': null, 'itemName': 'Unloading damage deduction', 'qty': 1.0, 'unitRate': 400.0, 'taxRate': 0.0, 'taxAmount': 0.0, 'taxCode': '', 'lineTotal': 400.0}],
        },
        {
          'id': 15, 'noteNumber': 'DN-$currFy-5', 'side': 'AP', 'sourceDocType': 'purchase_order', 'sourceDocId': 19,
          'partyId': 10, 'partyName': 'Beacon Sample Materials', 'issueDate': dateOnlyAt(-1),
          'status': 'issued', 'externalRefNo': '',
          'affectsTax': 0, 'subtotal': 500.0, 'taxRate': 0.0, 'taxAmount': 0.0, 'grandTotal': 500.0,
          'refundedAmount': 0.0, 'notes': 'Cleared BILL-BSM-303 100% with zero cash (SPAY-$currFy-3)', 'voidedAt': '',
          'items': [{'itemId': null, 'itemName': 'Full credit against return bill', 'qty': 1.0, 'unitRate': 500.0, 'taxRate': 0.0, 'taxAmount': 0.0, 'taxCode': '', 'lineTotal': 500.0}],
        },
      ];
      for (final n in cnDnRows) {
        final row = Map<String, dynamic>.from(n);
        final noteItems = row.remove('items') as List;
        await txn.insertRow('credit_debit_notes', row);
        for (final rawItem in noteItems) {
          final item = Map<String, dynamic>.from(rawItem as Map);
          await txn.insertRow('credit_debit_note_items', {
            ...item,
            'noteId': n['id'],
          });
        }
      }

      // Cash refund log matching CN-$currFy-2's refundedAmount (₹100.00) so cash book reconciles.
      await addPayLog(orderId: 9, amount: -100.0, method: 'UPI', paidAt: isoAt(-3), referenceNo: 'CN-$currFy-2');

      // Note Allocations link issued CN/DN amounts to source invoices/bills with negative non-cash audit logs.
      // Every allocation carries a unique sequential batch/voucher ID for audit traceability.
      final noteAllocs = [
        {'id': 1, 'noteId': 1, 'targetDocType': 'order', 'targetDocId': 12, 'amount': 295.0, 'allocatedAt': isoAt(-6), 'noteNo': 'CN-$currFy-1', 'batchId': 'CPAY-$currFy-4'},
        {'id': 2, 'noteId': 2, 'targetDocType': 'order', 'targetDocId': 9, 'amount': 200.0, 'allocatedAt': isoAt(-4), 'noteNo': 'CN-$currFy-2', 'batchId': 'CPAY-$currFy-5'},
        {'id': 3, 'noteId': 6, 'targetDocType': 'purchase_order', 'targetDocId': 8, 'amount': 472.0, 'allocatedAt': isoAt(-5), 'noteNo': 'DN-$currFy-1', 'batchId': 'SPAY-$currFy-4'},
        {'id': 4, 'noteId': 7, 'targetDocType': 'purchase_order', 'targetDocId': 12, 'amount': 250.0, 'allocatedAt': isoAt(-3), 'noteNo': 'DN-$currFy-2', 'batchId': 'SPAY-$currFy-5'},
        // Bulk Settle Split (CN + Cash): INV-$currFy-15 settled with ₹200 CN + cash in CPAY-$currFy-2
        {'id': 5, 'noteId': 12, 'targetDocType': 'order', 'targetDocId': 25, 'amount': o25Cn, 'allocatedAt': o25SettleDt, 'noteNo': 'CN-$currFy-5', 'batchId': 'CPAY-$currFy-2'},
        // 100% Credit Note Settlement (₹0 cash): INV-$currFy-16 cleared in full in CPAY-$currFy-3
        {'id': 6, 'noteId': 13, 'targetDocType': 'order', 'targetDocId': 26, 'amount': o26Total, 'allocatedAt': o26SettleDt, 'noteNo': 'CN-$currFy-6', 'batchId': 'CPAY-$currFy-3'},
        // A/P Mirror — Bulk Pay Split (DN + Bank): BILL-ADS-203 settled with ₹400 DN + ₹1,805 Bank in SPAY-$currFy-2
        {'id': 7, 'noteId': 14, 'targetDocType': 'purchase_order', 'targetDocId': 18, 'amount': 400.0, 'allocatedAt': po18SettleDt, 'noteNo': 'DN-$currFy-4', 'batchId': 'SPAY-$currFy-2'},
        // A/P Mirror — 100% Debit Note Settlement (₹0 cash): BILL-BSM-303 cleared in full in SPAY-$currFy-3
        {'id': 8, 'noteId': 15, 'targetDocType': 'purchase_order', 'targetDocId': 19, 'amount': 500.0, 'allocatedAt': po19SettleDt, 'noteNo': 'DN-$currFy-5', 'batchId': 'SPAY-$currFy-3'},
      ];
      for (final a in noteAllocs) {
        final noteNo = a.remove('noteNo') as String;
        final batchId = a.remove('batchId') as String;
        final amt = (a['amount'] as num).toDouble();
        await txn.insertRow('note_allocations', a);
        if (a['targetDocType'] == 'order') {
          await txn.insertRow('payment_logs', {
            'orderId': a['targetDocId'],
            'amount': -amt,
            'method': 'Credit Note',
            'paidAt': a['allocatedAt'],
            'batchId': batchId,
            'referenceNo': noteNo,
          });
        } else {
          await txn.insertRow('vendor_payment_logs', {
            'poId': a['targetDocId'],
            'amount': -amt,
            'method': 'Debit Note',
            'paidAt': a['allocatedAt'],
            'batchId': batchId,
            'referenceNo': noteNo,
          });
        }
      }

      // Attachments (5 verified SHA-256 PNGs)
      final atts = [
        (1, 'business_logo', 1, 'a1b2c3d4-0001-4000-8000-000000000001', logoRel, 'business_logo.png', 'image/png', logoBytes.length, shaHex(logoBytes), 'Business Profile Logo', isoAt(-10)),
        (2, 'order', 9, 'a1b2c3d4-0002-4000-8000-000000000002', orderRel, 'site_challan_INV_${currFy}_1.png', 'image/png', orderScanBytes.length, shaHex(orderScanBytes), 'Signed site delivery challan', isoAt(-9)),
        (3, 'purchase_order', 6, 'a1b2c3d4-0003-4000-8000-000000000003', poRel, 'vendor_bill_DEMO_101.png', 'image/png', poBillScanBytes.length, shaHex(poBillScanBytes), 'Tax invoice scan from Atlas Demo Supply', isoAt(-47)),
        (4, 'expense', 3, 'a1b2c3d4-0004-4000-8000-000000000004', expRel, 'fuel_receipt_01.png', 'image/png', expReceiptBytes.length, shaHex(expReceiptBytes), 'Fuel pump receipt', thisMonthIso(1)),
        (5, 'credit_debit_note', 4, 'a1b2c3d4-0005-4000-8000-000000000005', cndnRel, 'claim_inspection_proof.png', 'image/png', cndnScanBytes.length, shaHex(cndnScanBytes), 'Site inspection report for deduction claim', isoAt(-1)),
      ];
      for (final a in atts) {
        await txn.insertRow('attachments', {
          'id': a.$1,
          'entityType': a.$2,
          'entityId': a.$3,
          'attachmentUuid': a.$4,
          'storedRelPath': a.$5,
          'originalName': a.$6,
          'mimeType': a.$7,
          'byteSize': a.$8,
          'sha256': a.$9,
          'notes': a.$10,
          'createdAt': a.$11,
        });
      }

      // Flush buffered payment/refund logs in chronological order so voucher IDs increase with date.
      // v63: assign fictional cashAccountId (1=Demo Current Bank, 3=Demo Pay QR, 5=Main Cash Box).
      int accountForMethod(String m) {
        final lm = m.toLowerCase();
        if (lm.contains('cash')) return 5;
        if (lm.contains('upi')) return 3;
        return 1;
      }

      pendingPayLogs.sort((a, b) {
        final cmp = (a['paidAt'] as String).compareTo(b['paidAt'] as String);
        return cmp != 0 ? cmp : (a['id'] as int).compareTo(b['id'] as int);
      });
      for (final row in pendingPayLogs) {
        final rawBatch = (row['batchId'] as String).trim();
        final amt = (row['amount'] as num).toDouble();
        final paidAt = row['paidAt'] as String;
        final method = (row['method'] as String? ?? '').trim();
        row['batchId'] = rawBatch.isNotEmpty
            ? rawBatch
            : (amt < -0.0001
                ? nextVoucherId(crefSeq, 'CREF', paidAt)
                : nextVoucherId(cpaySeq, 'CPAY', paidAt));
        row['cashAccountId'] = accountForMethod(method);
        row.remove('id'); // Let SQLite assign id after noteAllocs inserts
        await txn.insertRow('payment_logs', row);
      }

      pendingSPayLogs.sort((a, b) {
        final cmp = (a['paidAt'] as String).compareTo(b['paidAt'] as String);
        return cmp != 0 ? cmp : (a['id'] as int).compareTo(b['id'] as int);
      });
      for (final row in pendingSPayLogs) {
        final rawBatch = (row['batchId'] as String).trim();
        final amt = (row['amount'] as num).toDouble();
        final paidAt = row['paidAt'] as String;
        final method = (row['method'] as String? ?? '').trim();
        row['batchId'] = rawBatch.isNotEmpty
            ? rawBatch
            : (amt < -0.0001
                ? nextVoucherId(srefSeq, 'SREF', paidAt)
                : nextVoucherId(spaySeq, 'SPAY', paidAt));
        row['cashAccountId'] = accountForMethod(method);
        row.remove('id'); // Let SQLite assign id after noteAllocs inserts
        await txn.insertRow('vendor_payment_logs', row);
      }

      // v63 Silent Audit Trail sample entries (strictly fictional demo entities)
      final auditEntries = [
        ('account', 1, 'create', 'Created bank account "Demo Current Bank" (PDF default)', isoAt(-20)),
        ('account', 2, 'create', 'Created bank account "Demo Reserve Bank"', isoAt(-20)),
        ('account', 3, 'create', 'Created upi account "Demo Pay QR" (PDF default)', isoAt(-20)),
        ('account', 4, 'create', 'Created upi account "Demo Secondary Wallet"', isoAt(-15)),
        ('account', 5, 'create', 'Created cash account "Main Cash Box"', isoAt(-20)),
        ('item', 7, 'update', 'Enabled serial tracking & marked 1 unit under repair', isoAt(-4)),
        ('item', 8, 'update', 'Enabled serial tracking & logged AVR repair (1 unit out of service)', isoAt(-2)),
        ('order', 28, 'create', 'Created Reverse Charge (RCM) rental for Eta Demo Projects', isoAt(-5)),
        ('purchase_order', 21, 'receive', 'Received tax-exempt PO from Sample Artisan Demo Co-op', isoAt(-12)),
      ];
      for (final ae in auditEntries) {
        await txn.insertRow('audit_logs', {
          'entityType': ae.$1,
          'entityId': ae.$2,
          'action': ae.$3,
          'summary': ae.$4,
          'beforeJson': '',
          'afterJson': '',
          'createdAt': ae.$5,
        });
      }

      // Sequences aligned with seeded document numbers (dynamic max for FY-spread records)
      final seqs = [
        ('ORD-$prevFy', 1),
        ('INV-$prevFy', 1),
        ('ORD-$currFy', nextOrderId - 2),
        ('INV-$currFy', nextInvSeq - 1),
        ('PO-$currFy', nextPoId - 1),
        for (final e in cpaySeq.entries) ('CPAY-${e.key}', e.value),
        for (final e in crefSeq.entries) ('CREF-${e.key}', e.value),
        for (final e in spaySeq.entries) ('SPAY-${e.key}', e.value),
        for (final e in srefSeq.entries) ('SREF-${e.key}', e.value),
        for (final e in expSeq.entries) ('EXP-${e.key}', e.value),
        for (final e in revSeq.entries) ('REV-${e.key}', e.value),
        for (final e in trfSeq.entries) ('TRF-${e.key}', e.value),
        ('CN_$currFy', 6),
        ('DN_$currFy', 5),
      ];
      for (final s in seqs) {
        await txn.insertRow('sequences', {'seqKey': s.$1, 'seqValue': s.$2});
      }
    });
  }
}
