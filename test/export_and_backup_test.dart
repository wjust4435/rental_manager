import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_manager/database/app_database.dart';
import 'package:rental_manager/database/database_helper.dart';
import 'package:rental_manager/demo_business_seeder.dart';
import 'package:rental_manager/main.dart' show AppProvider, AppSettingsNotifier;
import 'package:rental_manager/services/auto_backup_scheduler.dart';
import 'package:rental_manager/services/backup_service.dart';
import 'package:rental_manager/services/cloud_backup_service.dart';
import 'package:rental_manager/services/export_service.dart';
import 'package:rental_manager/services/tax_report_formatter.dart';
import 'package:rental_manager/services/xlsx_writer.dart';
import 'package:rental_manager/widgets/backup_restore_section.dart';
import 'package:rental_manager/widgets/export_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('TaxReportFormatter', () {
    final baseLiability = <String, dynamic>{
      'base': 900.0, // net after 100 CN base
      'collected': 162.0, // net after 18 CN tax (180 - 18)
      'outputCnBase': 100.0,
      'outputCnTax': 18.0,
      'inputBase': 450.0, // net after 50 DN base
      'inputTax': 81.0, // net after 9 DN tax (90 - 9)
      'inputDnBase': 50.0,
      'inputDnTax': 9.0,
      'slabs': [
        {'type': 'gst', 'rate': 18.0, 'base': 900.0, 'tax': 162.0},
        {'type': 'gst', 'rate': 0.0, 'base': 200.0, 'tax': 0.0},
      ],
      'inputSlabs': [
        {'type': 'gst', 'rate': 18.0, 'base': 450.0, 'tax': 81.0},
      ],
    };

    for (final tc in [
      (cc: 'IN', taxType: 'cgst_sgst', expectedRegime: 'IN_GST', expectedLabel: 'GST'),
      (cc: 'GB', taxType: 'vat', expectedRegime: 'VAT_GST', expectedLabel: 'VAT'),
      (cc: 'DE', taxType: 'vat', expectedRegime: 'VAT_GST', expectedLabel: 'VAT'),
      (cc: 'US', taxType: 'sales_tax', expectedRegime: 'US_CA_SALES_TAX', expectedLabel: 'Sales Tax'),
      (cc: 'CA', taxType: 'hst', expectedRegime: 'US_CA_SALES_TAX', expectedLabel: 'GST/HST'),
      (cc: 'ZZ', taxType: 'tax', expectedRegime: 'GENERIC', expectedLabel: 'TAX'),
    ]) {
      test('satisfies Output − Input ± CN/DN == Net Payable for ${tc.cc}', () {
        final report = TaxReportFormatter.format(
          businessInfo: {
            'countryCode': tc.cc,
            'taxType': tc.taxType,
            'taxRegNo': 'REG-12345',
          },
          taxLiability: baseLiability,
          b2bInvoiceCount: 3,
          b2cInvoiceCount: 2,
          b2bSalesBase: 600.0,
          b2cSalesBase: 300.0,
        );

        expect(report.regimeKey, tc.expectedRegime);
        expect(report.taxTypeLabel, tc.expectedLabel);
        expect(report.grossOutputTax, 180.0);
        expect(report.grossInputTax, 90.0);
        expect(
          report.netPayable,
          TaxReportFormatter.roundMoney(
            (report.grossOutputTax - report.outputCnTax) -
                (report.grossInputTax - report.inputDnTax),
          ),
        );
        expect(report.netPayable, 81.0);
        expect(report.summaryRows, isNotEmpty);
        expect(report.slabRows.length, 3);
      });
    }

    test('suppresses negative zero', () {
      expect(TaxReportFormatter.roundMoney(-0.001), 0.0);
      expect(TaxReportFormatter.roundMoney(-0.001).isNegative, isFalse);
    });

    test('emits statutory boxes/lines for GB, AU, CA, and US', () {
      Map<String, dynamic> biz(String cc, String tt) => {'countryCode': cc, 'taxType': tt, 'taxRegNo': 'TEST-1'};
      final gb = TaxReportFormatter.format(businessInfo: biz('GB', 'vat'), taxLiability: baseLiability);
      expect(gb.summaryRows.any((r) => r.label.startsWith('Box 1:')), isTrue);
      expect(gb.summaryRows.any((r) => r.label.startsWith('Box 5:')), isTrue);
      expect(gb.summaryRows.any((r) => r.label.startsWith('Box 9:')), isTrue);

      final au = TaxReportFormatter.format(businessInfo: biz('AU', 'gst'), taxLiability: baseLiability);
      expect(au.summaryRows.any((r) => r.label.startsWith('G1:')), isTrue);
      expect(au.summaryRows.any((r) => r.label.startsWith('1A:')), isTrue);
      expect(au.summaryRows.any((r) => r.label.startsWith('1B:')), isTrue);

      final ca = TaxReportFormatter.format(businessInfo: biz('CA', 'hst'), taxLiability: baseLiability);
      expect(ca.summaryRows.any((r) => r.label.startsWith('Line 101:')), isTrue);
      expect(ca.summaryRows.any((r) => r.label.startsWith('Line 109:')), isTrue);

      final us = TaxReportFormatter.format(businessInfo: biz('US', 'sales_tax'), taxLiability: baseLiability);
      expect(us.summaryRows.any((r) => r.label.contains('Exempt / Resale Deductions')), isTrue);
    });

    test('resolves stateCode from explicit value or Indian GSTIN prefix and emits exact CGST/SGST/IGST', () {
      expect(
        TaxReportFormatter.resolveStateCode(explicitStateCode: '', taxRegNo: '09DEMO0002A1Z2', countryCode: 'IN'),
        '09',
      );
      expect(
        TaxReportFormatter.resolveStateCode(explicitStateCode: '27', taxRegNo: '09DEMO0002A1Z2', countryCode: 'IN'),
        '27',
      );
      expect(
        TaxReportFormatter.resolveStateCode(explicitStateCode: '6', taxRegNo: '', countryCode: 'IN'),
        '06',
      );
      expect(TaxReportFormatter.formatPlaceOfSupply('07', countryCode: 'IN'), '07 - Delhi');

      final inExact = TaxReportFormatter.format(
        businessInfo: {'countryCode': 'IN', 'taxType': 'gst', 'taxRegNo': '07DEMO0000A1Z0'},
        taxLiability: baseLiability,
        exactCgstOut: 40.0,
        exactSgstOut: 40.0,
        exactIgstOut: 100.0,
      );
      expect(inExact.summaryRows.any((r) => r.label.contains('Intra-State CGST') && r.taxAmount == 40.0), isTrue);
      expect(inExact.summaryRows.any((r) => r.label.contains('Inter-State IGST') && r.taxAmount == 100.0), isTrue);
    });
  });

  group('XlsxWriter', () {
    test('produces valid multi-sheet OOXML zip with numeric cells and neutralized formulas', () {
      final bytes = XlsxWriter.encode([
        const XlsxSheet(
          name: 'Summary: A/R [2026]',
          rows: [
            [XlsxCell.title('Open Invoices')],
            [XlsxCell.header('Customer'), XlsxCell.header('Amount'), XlsxCell.header('Qty')],
            [XlsxCell.text('=cmd|"/C calc"!A0'), XlsxCell.money(1234.50), XlsxCell.integer(7)],
          ],
          columnWidths: [28, 14, 10],
          freezeHeaderRow: true,
        ),
        const XlsxSheet(
          name: 'Summary: A/R [2026]', // duplicate name tests dedup
          rows: [
            [XlsxCell.header('Note')],
            [XlsxCell.text('Second sheet')],
          ],
        ),
      ]);

      expect(bytes, isNotEmpty);
      final archive = ZipDecoder().decodeBytes(bytes);
      expect(archive.findFile('[Content_Types].xml'), isNotNull);
      expect(archive.findFile('_rels/.rels'), isNotNull);
      expect(archive.findFile('xl/workbook.xml'), isNotNull);
      expect(archive.findFile('xl/_rels/workbook.xml.rels'), isNotNull);
      expect(archive.findFile('xl/styles.xml'), isNotNull);
      final s1 = utf8.decode(archive.findFile('xl/worksheets/sheet1.xml')!.readBytes()!);
      final s2 = archive.findFile('xl/worksheets/sheet2.xml');
      expect(s2, isNotNull);
      // Formula injection prefixed with apostrophe (XML-escaped as &apos;)
      expect(s1, contains('&apos;=cmd|'));
      // Numeric values written as numeric <v> elements
      expect(s1, contains('<v>1234.5</v>'));
      expect(s1, contains('<v>7</v>'));

      final wb = utf8.decode(archive.findFile('xl/workbook.xml')!.readBytes()!);
      expect(wb, contains('Summary A R 2026'));
      expect(wb, contains('(2)'));
    });

    test('truncates sheet name to 31 characters', () {
      final name = XlsxWriter.sanitizeSheetName('A very long sheet title that exceeds thirty one characters');
      expect(name.length, lessThanOrEqualTo(31));
    });
  });

  group('ExportService helpers', () {
    test('identifies non-cash CN/DN settlement methods', () {
      expect(ExportService.isNonCashNoteMethod('Credit Note'), isTrue);
      expect(ExportService.isNonCashNoteMethod('debit note'), isTrue);
      expect(ExportService.isNonCashNoteMethod('Cash'), isFalse);
      expect(ExportService.isNonCashNoteMethod('UPI'), isFalse);
      expect(ExportService.isNonCashNoteMethod('Bank Transfer'), isFalse);
    });

    test('sanitizes filenames against traversal and illegal characters', () {
      expect(ExportService.sanitizeFileName('../../evil:name*?.xlsx'), isNot(contains('..')));
      expect(ExportService.sanitizeFileName('../../evil:name*?.xlsx'), isNot(contains('/')));
      expect(ExportService.sanitizeFileName('../../evil:name*?.xlsx'), isNot(contains(':')));
    });
  });

  group('BackupService encryption, manifest v2 & retention', () {
    test('AES-256-GCM round-trip encrypt/decrypt and wrong password rejection', () async {
      final plain = Uint8List.fromList(utf8.encode('Rental ERP backup payload 123456'));
      final encrypted = await BackupService.encryptBackupBytes(
        plain,
        's3cr3tPass!',
        iterations: 1000, // Fast for unit tests
      );
      expect(BackupService.isEncryptedBackupBytes(encrypted), isTrue);
      expect(encrypted, isNot(equals(plain)));

      final decrypted = await BackupService.decryptBackupBytes(
        encrypted,
        's3cr3tPass!',
        iterations: 1000,
      );
      expect(decrypted, equals(plain));

      await expectLater(
        BackupService.decryptBackupBytes(encrypted, 'wrongPass', iterations: 1000),
        throwsA(isA<BackupPasswordException>()),
      );
      await expectLater(
        BackupService.decryptBackupBytes(encrypted, '', iterations: 1000),
        throwsA(isA<BackupPasswordException>().having((e) => e.passwordRequired, 'passwordRequired', isTrue)),
      );
    });

    test('peekManifestFromBytes reads formatVersion 2 device metadata', () {
      final archive = Archive();
      archive.addFile(ArchiveFile.string(
        'manifest.json',
        jsonEncode({
          'formatVersion': 2,
          'dbVersion': 56,
          'deviceId': 'dev-abc',
          'deviceName': 'Shop Phone',
          'recordCounts': {'orders': 12, 'purchaseOrders': 4, 'payments': 20},
        }),
      ));
      final zipBytes = Uint8List.fromList(ZipEncoder().encodeBytes(archive));
      final manifest = BackupService.peekManifestFromBytes(zipBytes);
      expect(manifest, isNotNull);
      expect(manifest!['formatVersion'], 2);
      expect(manifest['deviceId'], 'dev-abc');
      expect(manifest['deviceName'], 'Shop Phone');
      expect(GoogleDriveBackupService.formatCountsSummary(manifest), '12 orders · 4 POs · 20 pays');
    });

    test('pruneLocalBackups keeps newest N AutoBackup files and preserves safety snapshots', () async {
      final tmpDir = await Directory.systemTemp.createTemp('rm_prune_test_');
      try {
        final safety = File('${tmpDir.path}/PreRestore_Safety_20260101.zip');
        await safety.writeAsBytes([1, 2, 3]);

        for (var i = 1; i <= 5; i++) {
          final f = File('${tmpDir.path}/AutoBackup_2026010$i.zip');
          await f.writeAsBytes([i]);
          await f.setLastModified(DateTime(2026, 1, i, 12, 0));
        }

        final deleted = await BackupService.pruneLocalBackups(maxBackups: 3, dirOverride: tmpDir);
        expect(deleted, 2);
        expect(await safety.exists(), isTrue);
        expect(await File('${tmpDir.path}/AutoBackup_20260101.zip').exists(), isFalse);
        expect(await File('${tmpDir.path}/AutoBackup_20260102.zip').exists(), isFalse);
        expect(await File('${tmpDir.path}/AutoBackup_20260103.zip').exists(), isTrue);
        expect(await File('${tmpDir.path}/AutoBackup_20260104.zip').exists(), isTrue);
        expect(await File('${tmpDir.path}/AutoBackup_20260105.zip').exists(), isTrue);
      } finally {
        await tmpDir.delete(recursive: true);
      }
    });

    test('sanitizeFileName preserves .zip and .zip.enc extensions on long names', () {
      final longStem = 'A' * 120;
      final zipName = BackupService.sanitizeFileName('${longStem}_backup.zip');
      final encName = BackupService.sanitizeFileName('${longStem}_backup.zip.enc');
      expect(zipName.endsWith('.zip'), isTrue);
      expect(zipName.length, lessThanOrEqualTo(96));
      expect(encName.endsWith('.zip.enc'), isTrue);
      expect(encName.length, lessThanOrEqualTo(96));
      expect(BackupService.sanitizeFileName('..'), 'RentalERP_Backup');
    });

    test('decryptBackupBytes rejects truncated RMENC1 container', () async {
      final truncated = Uint8List.fromList([0x52, 0x4D, 0x45, 0x4E, 0x43, 0x31, 0x00, 0x01, 0x02, 0x03]);
      await expectLater(
        BackupService.decryptBackupBytes(truncated, 'anyPass', iterations: 1000),
        throwsA(isA<BackupPasswordException>()),
      );
    });

    test('RMENC2 stores iteration count in header and decrypts without caller override', () async {
      final plain = Uint8List.fromList(utf8.encode('RMENC2 payload check'));
      final enc = await BackupService.encryptBackupBytes(plain, 'StrongPass!1', iterations: 1500);
      expect(enc.sublist(0, 8), [0x52, 0x4D, 0x45, 0x4E, 0x43, 0x32, 0x00, 0x02]);
      final storedIter = ByteData.sublistView(enc, 8, 12).getUint32(0, Endian.big);
      expect(storedIter, 1500);

      // Caller passes NO iterations override; decrypt reads 1500 from RMENC2 header
      final dec = await BackupService.decryptBackupBytes(enc, 'StrongPass!1');
      expect(dec, equals(plain));

      // Corrupted/DoS iteration count (0) rejected cleanly
      final bad = Uint8List.fromList(enc);
      ByteData.sublistView(bad, 8, 12).setUint32(0, 0, Endian.big);
      await expectLater(
        BackupService.decryptBackupBytes(bad, 'StrongPass!1'),
        throwsA(isA<BackupPasswordException>()),
      );
    });
  });

  group('Strategic follow-up accounting & integrity regressions', () {
    test('returnVendorRental taxes penaltyFee symmetrically with A/R', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'test_vr_pen_tax.db'});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseHelper.setTestDatabase(db);
      try {
        final supId = await db.into(db.customers).insert(
          CustomersCompanion.insert(name: const Value('Apex Hire'), partyType: const Value('Supplier')),
        );
        final itemId = await db.into(db.items).insert(
          ItemsCompanion.insert(name: 'Boom Lift', total: const Value(2), defaultRentalRate: const Value(1000.0)),
        );
        final poId = await db.into(db.purchaseOrders).insert(
          PurchaseOrdersCompanion.insert(
            supplierId: Value(supId),
            poNumber: const Value('PO-HIRE-TAX-1'),
            orderType: const Value('rental'),
            orderDate: const Value('2026-12-01'),
            isReceived: const Value(0),
            taxType: const Value('gst'),
            taxMode: const Value('exclusive'),
          ),
        );
        await db.into(db.purchaseOrderItems).insert(
          PurchaseOrderItemsCompanion.insert(
            poId: Value(poId),
            itemId: Value(itemId),
            qty: const Value(1),
            receivedQty: const Value(0),
            unitCost: const Value(1000.0),
            lineTotal: const Value(1000.0),
            taxRate: const Value(18.0),
            billingUnit: const Value('day'),
          ),
        );
        await db.purchaseOrdersDao.returnVendorRental(
          poId,
          '2026-12-02', // 1 day * 1000 = 1000 base + 180 tax
          penaltyFee: 100.0, // +100 base + 18 tax (18%)
          calcLineRentFn: (_) => 1000.0,
        );
        final po = (await (db.select(db.purchaseOrders)..where((p) => p.id.equals(poId))).getSingle());
        expect(po.subtotal, closeTo(1100.0, 0.01));
        expect(po.taxAmount, closeTo(198.0, 0.01));
        expect(po.grandTotal, closeTo(1298.0, 0.01));
      } finally {
        await DatabaseHelper.closeDatabase();
      }
    });

    test('updateCreditDebitNote scales credit_debit_note_items proportionally', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'test_cndn_sync.db'});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseHelper.setTestDatabase(db);
      try {
        final orderId = await db.into(db.orders).insert(
          OrdersCompanion.insert(customerName: const Value('Sync Co'), invoiceNumber: const Value('INV-S1')),
        );
        final noteId = await db.financeDao.createCreditDebitNote(
          side: 'AR',
          sourceDocType: 'order',
          sourceDocId: orderId,
          partyName: 'Sync Co',
          issueDate: '2026-12-10',
          status: 'draft',
          reasonCode: 'Qty Shortage',
          affectsTax: true,
          subtotal: 300.0,
          taxRate: 18.0,
          taxAmount: 54.0,
          lineItems: [
            {'itemName': 'Item A', 'qty': 1.0, 'unitRate': 100.0, 'lineTotal': 100.0, 'taxRate': 18.0, 'taxAmount': 18.0, 'taxCode': '7308'},
            {'itemName': 'Item B', 'qty': 2.0, 'unitRate': 100.0, 'lineTotal': 200.0, 'taxRate': 18.0, 'taxAmount': 36.0, 'taxCode': '4403'},
          ],
        );
        await db.financeDao.updateCreditDebitNote(
          noteId,
          subtotal: 150.0,
          taxRate: 18.0,
          taxAmount: 27.0,
          grandTotal: 177.0,
        );
        final items = await db.financeDao.getCreditDebitNoteItems(noteId);
        final sumBase = items.fold<double>(0.0, (s, i) => s + ((i['lineTotal'] as num).toDouble()));
        final sumTax = items.fold<double>(0.0, (s, i) => s + ((i['taxAmount'] as num).toDouble()));
        expect(sumBase, closeTo(150.0, 0.001));
        expect(sumTax, closeTo(27.0, 0.001));
      } finally {
        await DatabaseHelper.closeDatabase();
      }
    });

    test('getARAging groups distinct partyIds separately even with identical display names', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'test_aging_id.db'});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseHelper.setTestDatabase(db);
      try {
        final c1 = await db.into(db.customers).insert(CustomersCompanion.insert(name: const Value('Same Name')));
        final c2 = await db.into(db.customers).insert(CustomersCompanion.insert(name: const Value('Same Name')));
        final itemId = await db.into(db.items).insert(ItemsCompanion.insert(name: 'Unit', total: const Value(10)));
        for (final pair in [(c1, 100.0), (c2, 250.0)]) {
          final oid = await db.into(db.orders).insert(
            OrdersCompanion.insert(customerId: Value(pair.$1), customerName: const Value('Same Name'), orderType: const Value('sale')),
          );
          await db.into(db.rentals).insert(
            RentalsCompanion.insert(
              orderId: Value(oid),
              customerId: Value(pair.$1),
              itemId: Value(itemId),
              contractor: const Value('Same Name'),
              qty: const Value(1),
              rentalRate: Value(pair.$2),
              orderType: const Value('sale'),
              checkoutDate: const Value('2026-12-01'),
              returnDate: const Value('2026-12-01'),
              returned: const Value(1),
            ),
          );
        }
        final aging = await DatabaseHelper.getARAging();
        expect(aging.length, 2);
        expect(aging.map((e) => e['partyId']).toSet(), {c1, c2});
      } finally {
        await DatabaseHelper.closeDatabase();
      }
    });
  });

  group('GoogleDriveBackupService cross-device guard', () {
    test('fromDriveJson prefers Drive server createdTime over skewed client createdAt', () {
      final entry = CloudBackupEntry.fromDriveJson({
        'id': 'drv-1',
        'name': 'AutoBackup_20261226.zip',
        'createdTime': '2026-12-26T18:00:00.000Z',
        'size': '2048',
        'appProperties': {
          'createdAt': '2020-01-01T00:00:00.000Z',
          'deviceId': 'dev-1',
          'deviceName': 'Shop Phone',
        },
      });
      expect(entry.createdAt, DateTime.utc(2026, 12, 26, 18, 0));
      expect(entry.byteSize, 2048);
    });

    test('detects newer backup from a different device only', () {
      final entries = [
        CloudBackupEntry(
          id: '1',
          name: 'AutoBackup_1.zip',
          createdAt: DateTime.utc(2026, 12, 26, 10, 0),
          byteSize: 1000,
          isEncrypted: false,
          deviceId: 'device-A',
          deviceName: 'Phone A',
        ),
        CloudBackupEntry(
          id: '2',
          name: 'AutoBackup_2.zip',
          createdAt: DateTime.utc(2026, 12, 26, 12, 0),
          byteSize: 1200,
          isEncrypted: false,
          deviceId: 'device-B',
          deviceName: 'Tablet B',
        ),
      ];

      final conflict = GoogleDriveBackupService.findNewerBackupFromOtherDevice(
        entries: entries,
        localDeviceId: 'device-A',
        lastLocalBackupAt: DateTime.utc(2026, 12, 26, 10, 0),
      );
      expect(conflict, isNotNull);
      expect(conflict!.id, '2');
      expect(conflict.deviceName, 'Tablet B');

      // No conflict when local device already uploaded more recently
      final none = GoogleDriveBackupService.findNewerBackupFromOtherDevice(
        entries: entries,
        localDeviceId: 'device-A',
        lastLocalBackupAt: DateTime.utc(2026, 12, 26, 13, 0),
      );
      expect(none, isNull);

      // Same device is never flagged as conflict (when only own backups are newer)
      final sameDevice = GoogleDriveBackupService.findNewerBackupFromOtherDevice(
        entries: [entries[1]],
        localDeviceId: 'device-B',
        lastLocalBackupAt: DateTime.utc(2026, 12, 26, 9, 0),
      );
      expect(sameDevice, isNull);
    });
  });

  group('AutoBackupScheduler', () {
    test('computes next midnight delay accurately', () {
      final lateEvening = DateTime(2026, 12, 26, 23, 30);
      expect(
        AutoBackupScheduler.computeInitialDelay(now: lateEvening, hour: 0, minute: 0),
        const Duration(minutes: 30),
      );
      final exactMidnight = DateTime(2026, 12, 26, 0, 0);
      expect(
        AutoBackupScheduler.computeInitialDelay(now: exactMidnight, hour: 0, minute: 0),
        const Duration(hours: 24),
      );
      final earlyMorning = DateTime(2026, 12, 26, 2, 0);
      expect(
        AutoBackupScheduler.computeInitialDelay(now: earlyMorning, hour: 0, minute: 0),
        const Duration(hours: 22),
      );
      final yearEnd = DateTime(2026, 12, 31, 23, 45);
      expect(
        AutoBackupScheduler.computeInitialDelay(now: yearEnd, hour: 0, minute: 0),
        const Duration(minutes: 15),
      );
    });

    test('partyStatement treats non-cash Credit Note offset as reducing balance', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'test_stmt_cn.db'});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseHelper.setTestDatabase(db);
      try {
        await db.into(db.businessInfos).insertOnConflictUpdate(
          BusinessInfosCompanion.insert(
            id: const Value(1),
            name: const Value('Stmt Test Biz'),
            currencySymbol: const Value('₹'),
          ),
        );
        final custId = await db.into(db.customers).insert(
          CustomersCompanion.insert(name: const Value('Beta Build')),
        );
        final itemId = await db.into(db.items).insert(
          ItemsCompanion.insert(name: 'Mixer', total: const Value(5), defaultRentalRate: const Value(500.0)),
        );
        final orderId = await db.into(db.orders).insert(
          OrdersCompanion.insert(
            customerId: Value(custId),
            customerName: const Value('Beta Build'),
            invoiceNumber: const Value('INV-STMT-1'),
            orderType: const Value('sale'),
          ),
        );
        await db.into(db.rentals).insert(
          RentalsCompanion.insert(
            orderId: Value(orderId),
            itemId: Value(itemId),
            contractor: const Value('Beta Build'),
            qty: const Value(2),
            rentalRate: const Value(500.0),
            orderType: const Value('sale'),
            checkoutDate: const Value('2026-12-10'),
            returnDate: const Value('2026-12-10'),
            returned: const Value(1),
          ),
        );
        // Non-cash CN offset row stored negative in payment_logs
        await db.into(db.paymentLogs).insert(
          PaymentLogsCompanion.insert(
            orderId: Value(orderId),
            amount: -200.0,
            method: const Value('Credit Note'),
            paidAt: const Value('2026-12-12'),
            batchId: const Value('CPAY-CN-1'),
          ),
        );
        final res = await ExportService.generateReport(
          reportType: ExportReportType.partyStatement,
          format: ExportFormat.xlsx,
          period: 'All Time',
          partyId: custId,
          partyType: 'Customer',
          partyName: 'Beta Build',
        );
        final archive = ZipDecoder().decodeBytes(res.bytes);
        final xml = utf8.decode(archive.findFile('xl/worksheets/sheet1.xml')!.readBytes()!);
        expect(xml, contains('Credit Note (Offset)'));
        // Closing balance must be 1000 - 200 = 800.0 (NOT 1200.0!)
        expect(xml, contains('<v>800.0</v>'));
        expect(xml, isNot(contains('<v>1200.0</v>')));
      } finally {
        await DatabaseHelper.closeDatabase();
      }
    });

    test('forces drive/both back to local on F-Droid builds', () {
      expect(BackupDestination.fromString('drive', isFdroid: true), BackupDestination.local);
      expect(BackupDestination.fromString('both', isFdroid: true), BackupDestination.local);
      expect(BackupDestination.fromString('drive', isFdroid: false), BackupDestination.drive);
      expect(BackupDestination.fromString('both', isFdroid: false), BackupDestination.both);
    });
  });

  group('BackupRestoreSection & BackupRestoreScreen widget tests', () {
    Widget wrap(Widget child) => AppProvider(
          notifier: AppSettingsNotifier(),
          child: MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child))),
        );

    Widget wrapScreen(Widget screen) => AppProvider(
          notifier: AppSettingsNotifier(),
          child: MaterialApp(home: screen),
        );

    testWidgets('Settings shows compact 1-row tile and opens BackupRestoreScreen', (tester) async {
      SharedPreferences.setMockInitialValues({
        AutoBackupScheduler.prefDestination: 'local',
        AutoBackupScheduler.prefEnabled: true,
      });

      await tester.pumpWidget(wrap(const BackupRestoreSection(isCompact: true, isFdroid: true)));
      await tester.pumpAndSettle();

      expect(find.text('BACKUP & RESTORE'), findsOneWidget);
      expect(find.text('Backup & Restore'), findsOneWidget);
      expect(find.textContaining('Local • Daily'), findsOneWidget);
      expect(find.text('Back Up Now'), findsNothing);
    });

    testWidgets('BackupRestoreScreen hides Google Drive on F-Droid and shows Local Backup Folder', (tester) async {
      SharedPreferences.setMockInitialValues({
        AutoBackupScheduler.prefDestination: 'both',
        AutoBackupScheduler.prefEnabled: true,
        GoogleDriveBackupService.prefConflictWarning: true,
        GoogleDriveBackupService.prefConflictDevice: 'Other Phone',
      });

      await tester.pumpWidget(wrapScreen(const BackupRestoreScreen(isFdroid: true)));
      await tester.pumpAndSettle();

      expect(find.text('Local Backup Folder'), findsOneWidget);
      expect(find.text('Connect Google Drive'), findsNothing);
      expect(find.textContaining('Newer backup from'), findsNothing);
      expect(find.text('Back Up Now'), findsOneWidget);
      expect(find.text('Restore'), findsOneWidget);
      expect(find.textContaining('not live multi-device sync'), findsOneWidget);
    });

    testWidgets('BackupRestoreScreen shows Drive, conflict banner, and password eye toggle with inline validation', (tester) async {
      SharedPreferences.setMockInitialValues({
        AutoBackupScheduler.prefDestination: 'both',
        AutoBackupScheduler.prefEnabled: true,
        GoogleDriveBackupService.prefConflictWarning: true,
        GoogleDriveBackupService.prefConflictDevice: 'Tablet B',
        GoogleDriveBackupService.prefConflictTime: '2026-12-26T12:00:00.000Z',
      });

      await tester.pumpWidget(wrapScreen(const BackupRestoreScreen(isFdroid: false)));
      await tester.pumpAndSettle();

      expect(find.text('Connect Google Drive'), findsOneWidget);
      expect(find.text('Newer backup from Tablet B'), findsOneWidget);
      expect(find.text('Restore Latest'), findsOneWidget);
      expect(find.text('Back Up Anyway'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Backup Password'), 200);
      await tester.tap(find.text('Backup Password'));
      await tester.pumpAndSettle();

      expect(find.text('Set Backup Password'), findsOneWidget);
      expect(find.byIcon(Icons.visibility_outlined), findsNWidgets(2));

      // Toggle first password field visibility
      await tester.tap(find.byIcon(Icons.visibility_outlined).first);
      await tester.pump();
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

      // Inline validation error shown inside dialog
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Password must be at least 6 characters.'), findsOneWidget);
    });
  });

  group('Scoped ExportSheet & smart default periods', () {
    Widget wrap(Widget child) => AppProvider(
          notifier: AppSettingsNotifier(),
          child: MaterialApp(home: Scaffold(body: child)),
        );

    test('report metadata defines CPA-appropriate default periods and snapshot flags', () {
      expect(ExportReportType.arOpenInvoices.defaultPeriod, 'All Time');
      expect(ExportReportType.arOpenInvoices.isSnapshot, isTrue);
      expect(ExportReportType.apOpenBills.defaultPeriod, 'All Time');
      expect(ExportReportType.apOpenBills.isSnapshot, isTrue);
      expect(ExportReportType.apPendingPos.defaultPeriod, 'All Time');
      expect(ExportReportType.apPendingPos.isSnapshot, isTrue);
      expect(ExportReportType.apPendingPos.category, 'A/P');
      expect(ExportReportType.arProformas.defaultPeriod, 'All Time');
      expect(ExportReportType.arProformas.isSnapshot, isTrue);
      expect(ExportReportType.partiesCustomers.defaultPeriod, 'All Time');
      expect(ExportReportType.partiesSuppliers.defaultPeriod, 'All Time');
      expect(ExportReportType.stockList.defaultPeriod, 'All Time');
      expect(ExportReportType.inventoryValuation.defaultPeriod, 'All Time');
      expect(ExportReportType.agingSummary.isSnapshot, isTrue);
      expect(ExportReportType.taxFiling.defaultPeriod, 'This Quarter');
      expect(ExportReportType.taxFiling.isSnapshot, isFalse);
      expect(ExportReportType.cnRegister.defaultPeriod, 'This Month');
      expect(ExportReportType.dnRegister.defaultPeriod, 'This Month');
    });

    testWidgets('single-report ExportSheet still shows selected report chip and snapshot badge', (tester) async {
      await tester.pumpWidget(
        wrap(
          const ExportSheet(
            allowedReports: [ExportReportType.arProformas],
            initialReport: ExportReportType.arProformas,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Export Proformas / Active Rentals'), findsOneWidget);
      expect(find.text('Report'), findsOneWidget);
      expect(find.text('Proformas / Active Rentals'), findsOneWidget);
      expect(find.text('Snapshot as of today'), findsOneWidget);
      expect(find.text('All Time'), findsOneWidget);
    });

    testWidgets('scoped ExportSheet only displays reports for that screen', (tester) async {
      await tester.pumpWidget(
        wrap(
          const ExportSheet(
            sheetTitle: 'Export Parties',
            allowedReports: [ExportReportType.partiesCustomers, ExportReportType.partiesSuppliers],
            initialReport: ExportReportType.partiesCustomers,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Customers Directory & Balances'), findsOneWidget);
      expect(find.text('Suppliers Directory & Balances'), findsOneWidget);
      expect(find.text('Profit & Loss (P&L)'), findsNothing);
      expect(find.text('Region-Aware Tax Filing Report'), findsNothing);
    });

    testWidgets('full Excel & PDF Reports sheet shows category pills', (tester) async {
      await tester.pumpWidget(wrap(const ExportSheet()));
      await tester.pumpAndSettle();

      expect(find.text('Excel & PDF Reports'), findsOneWidget);
      expect(find.text('A/R'), findsOneWidget);
      expect(find.text('A/P'), findsOneWidget);
      expect(find.text('Parties'), findsOneWidget);
      expect(find.text('Cash'), findsOneWidget);
      expect(find.text('Tax'), findsOneWidget);
      expect(find.text('Assets'), findsOneWidget);
    });

    test('formatOrderTypeStatus distinguishes type and payment state across A/R & A/P', () {
      // A/R Sales & Rentals
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Sale', isCompleted: true, paid: 5600, balance: 0, openLabel: 'Pending'),
        'Sale - Paid',
      );
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Sale', isCompleted: true, paid: 4000, balance: 6384, openLabel: 'Pending'),
        'Sale - Partial',
      );
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Sale', isCompleted: true, paid: 0, balance: 1000, openLabel: 'Pending'),
        'Sale - Unpaid',
      );
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Rental', isCompleted: true, paid: 1500, balance: -828, openLabel: 'Active'),
        'Rental - Refund Due',
      );
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Rental', isCompleted: true, paid: 1000, balance: 1560, openLabel: 'Active'),
        'Rental - Partial',
      );
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Rental', isCompleted: true, paid: 0, balance: 2240, openLabel: 'Active'),
        'Rental - Unpaid',
      );
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Rental', isCompleted: false, paid: 0, balance: 500, openLabel: 'Active'),
        'Rental - Active',
      );
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Sale', isCompleted: false, paid: 300, balance: 540, openLabel: 'Pending'),
        'Sale - Pending',
      );
      // A/P Purchases & Hire-Ins
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Purchase', isCompleted: true, paid: 2000, balance: 0, openLabel: 'Pending'),
        'Purchase - Paid',
      );
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Hire-In', isCompleted: true, paid: 500, balance: 1000, openLabel: 'Pending'),
        'Hire-In - Partial',
      );
      expect(
        ExportService.formatOrderTypeStatus(typeLabel: 'Hire-In', isCompleted: false, paid: 0, balance: 1500, openLabel: 'Pending'),
        'Hire-In - Pending',
      );
    });
  });

  group('CPAY / CREF / SPAY / SREF & EXP / REV / TRF sequential voucher IDs', () {
    test('payments, refunds, and E&R entries generate independent vouchers without burning no-ops', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'test_all_vouchers.db'});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseHelper.setTestDatabase(db);
      try {
        await db.into(db.businessInfos).insert(
          BusinessInfosCompanion.insert(name: const Value('Test Biz'), fyStartMonth: const Value(4)),
        );
        final itemId = await db.into(db.items).insert(ItemsCompanion.insert(name: 'Item A'));
        final orderId = await db.into(db.orders).insert(
          OrdersCompanion.insert(customerName: const Value('Cust A'), invoiceNumber: const Value('INV-2026-1')),
        );
        final rId = await db.into(db.rentals).insert(
          RentalsCompanion.insert(
            itemId: Value(itemId),
            orderId: Value(orderId),
            contractor: const Value('Cust A'),
            qty: const Value(1),
            checkoutDate: const Value('2026-12-10T10:00:00'),
            rentalRate: const Value(100.0),
          ),
        );
        final poId = await db.into(db.purchaseOrders).insert(
          PurchaseOrdersCompanion.insert(
            supplierId: const Value(1),
            poNumber: const Value('PO-2026-1'),
            orderDate: const Value('2026-12-10T10:00:00'),
            grandTotal: const Value(500.0),
          ),
        );

        // No-op payment should NOT insert a row or burn CPAY-2026-1
        final noopId = await db.financeDao.addPaymentToRentalGroup(
          rId, 0.0, false, [rId], paidAt: '2026-12-15T10:00:00', isSettledFn: (_, __, ___) => false,
        );
        expect(noopId, isNull);

        // A/R payments -> CPAY-, customer refund -> CREF-
        final arLog1 = await db.financeDao.addPaymentToRentalGroup(
          rId, 50.0, false, [rId], paymentMethod: 'UPI', paidAt: '2026-12-15T10:00:00', isSettledFn: (_, __, ___) => false,
        );
        final arLog2 = await db.financeDao.addPaymentToRentalGroup(
          rId, 50.0, true, [rId], paymentMethod: 'Cash', paidAt: '2026-12-16T10:00:00', isSettledFn: (_, __, ___) => true,
        );
        final arRef = await db.financeDao.addPaymentToRentalGroup(
          rId, -20.0, false, [rId], paymentMethod: 'UPI', paidAt: '2026-12-17T10:00:00', isSettledFn: (_, __, ___) => false,
        );
        final arLogs = await db.select(db.paymentLogs).get();
        expect([arLog1, arLog2, arRef].every((id) => id != null), isTrue);
        expect(arLogs.map((l) => l.batchId).toList(), ['CPAY-2026-1', 'CPAY-2026-2', 'CREF-2026-1']);

        // A/P payment -> SPAY-, supplier refund -> SREF-
        final apLog1 = await db.financeDao.recordPOPayment(poId, 250.0, 'Bank', '2026-12-15T11:00:00');
        final apRef = await db.financeDao.recordPOPayment(poId, -50.0, 'Bank', '2026-12-16T11:00:00');
        final apLogs = await db.select(db.vendorPaymentLogs).get();
        expect(apLog1, isNotNull);
        expect(apRef, isNotNull);
        expect(apLogs.map((l) => l.batchId).toList(), ['SPAY-2026-1', 'SREF-2026-1']);

        // Expense / Revenue / Transfer -> EXP- / REV- / TRF-
        await db.financeDao.insertExpenseRevenue('2026-12-15T09:00:00', 'Expense', 'Fuel & Transport', 100.0, 'Cash', 'Pump', 'Diesel');
        await db.financeDao.insertExpenseRevenue('2026-12-15T10:00:00', 'Revenue', 'Scrap Material', 300.0, 'Cash', 'Yard', 'Scrap');
        await db.financeDao.insertExpenseRevenue('2026-12-15T11:00:00', 'Transfer', 'Cash → Bank', 200.0, 'Transfer', '', 'Deposit');
        final expRows = await db.select(db.expenses).get();
        expect(expRows.map((e) => e.voucherNo).toList(), ['EXP-2026-1', 'REV-2026-1', 'TRF-2026-1']);
      } finally {
        await DatabaseHelper.closeDatabase();
      }
    });

    test('DemoBusinessSeeder assigns CPAY/CREF/SPAY/SREF/EXP/REV/TRF vouchers with aligned sequences', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({'active_db_file': 'test_demo_vouchers.db'});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      await DatabaseHelper.setTestDatabase(db);
      final tmpDir = await Directory.systemTemp.createTemp('rm_demo_vouchers_');
      try {
        await DemoBusinessSeeder.seedDatabase(db, tmpDir);
        final arLogs = await db.select(db.paymentLogs).get();
        final apLogs = await db.select(db.vendorPaymentLogs).get();
        final expRows = await db.select(db.expenses).get();
        expect(arLogs, isNotEmpty);
        expect(apLogs, isNotEmpty);
        expect(expRows, isNotEmpty);

        for (final l in arLogs) {
          expect(l.batchId, isNotNull);
          final isCn = (l.method ?? '') == 'Credit Note';
          if (!isCn && l.amount < -0.0001) {
            expect(l.batchId!, startsWith('CREF-'));
          } else {
            expect(l.batchId!, startsWith('CPAY-'));
          }
        }
        for (final l in apLogs) {
          expect(l.batchId, isNotNull);
          final isDn = l.method == 'Debit Note';
          if (!isDn && l.amount < -0.0001) {
            expect(l.batchId!, startsWith('SREF-'));
          } else {
            expect(l.batchId!, startsWith('SPAY-'));
          }
        }
        for (final e in expRows) {
          expect(e.voucherNo, isNotNull);
          final expected = e.type == 'Revenue' ? 'REV-' : (e.type == 'Transfer' ? 'TRF-' : 'EXP-');
          expect(e.voucherNo!, startsWith(expected));
        }

        final seqs = await db.select(db.sequences).get();
        final seqKeys = seqs.map((s) => s.seqKey).toSet();
        expect(seqKeys.any((k) => k.startsWith('PAY-')), isFalse);
        expect(seqKeys.any((k) => k.startsWith('VPAY-')), isFalse);
        for (final p in ['CPAY-', 'CREF-', 'SPAY-', 'SREF-', 'EXP-', 'REV-', 'TRF-']) {
          expect(seqKeys.any((k) => k.startsWith(p)), isTrue, reason: 'Missing sequence for $p');
        }

        // Verify Expense/Revenue/Transfer vouchers are chronologically ordered within each series
        for (final prefix in ['EXP', 'REV', 'TRF']) {
          final seriesRows = expRows.where((e) => (e.voucherNo ?? '').startsWith('$prefix-')).toList()
            ..sort((a, b) {
              final ai = int.parse(a.voucherNo!.split('-').last);
              final bi = int.parse(b.voucherNo!.split('-').last);
              return ai.compareTo(bi);
            });
          for (var i = 1; i < seriesRows.length; i++) {
            expect(
              seriesRows[i].date.compareTo(seriesRows[i - 1].date) >= 0,
              isTrue,
              reason: '$prefix sequence out of chronological order',
            );
          }
        }
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmpDir.exists()) await tmpDir.delete(recursive: true);
      }
    });
  });
}
