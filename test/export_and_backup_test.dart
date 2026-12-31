import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_manager/database/app_database.dart';
import 'package:rental_manager/database/database_helper.dart';
import 'package:rental_manager/demo_business_seeder.dart';
import 'package:rental_manager/main.dart' show AppProvider, AppSettingsNotifier;
import 'package:rental_manager/services/auto_backup_scheduler.dart';
import 'package:rental_manager/services/backup_service.dart';
import 'package:rental_manager/services/cloud_backup_service.dart';
import 'package:rental_manager/services/erp_ledger_service.dart';
import 'package:rental_manager/services/export_service.dart';
import 'package:rental_manager/services/pdf_service.dart';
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
        final expectedNet = tc.cc == 'US'
            ? TaxReportFormatter.roundMoney(report.grossOutputTax - report.outputCnTax)
            : TaxReportFormatter.roundMoney(
                (report.grossOutputTax - report.outputCnTax) -
                    (report.grossInputTax - report.inputDnTax),
              );
        expect(report.netPayable, expectedNet);
        expect(report.netPayable, tc.cc == 'US' ? 162.0 : 81.0);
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
            {'itemName': 'Item A', 'qty': 1.0, 'unitRate': 100.0, 'lineTotal': 118.0, 'taxRate': 18.0, 'taxAmount': 18.0, 'taxCode': '7308'},
            {'itemName': 'Item B', 'qty': 2.0, 'unitRate': 100.0, 'lineTotal': 236.0, 'taxRate': 18.0, 'taxAmount': 36.0, 'taxCode': '4403'},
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
        final sumGross = items.fold<double>(0.0, (s, i) => s + ((i['lineTotal'] as num).toDouble()));
        final sumTax = items.fold<double>(0.0, (s, i) => s + ((i['taxAmount'] as num).toDouble()));
        expect(sumGross, closeTo(177.0, 0.001));
        expect(sumTax, closeTo(27.0, 0.001));
        expect(sumGross - sumTax, closeTo(150.0, 0.001));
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
      FlutterSecureStorage.setMockInitialValues({});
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
      FlutterSecureStorage.setMockInitialValues({});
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
      await tester.ensureVisible(find.text('Backup Password'));
      await tester.pumpAndSettle();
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

  group('v59 Batch 4 CPA upgrades (COGS, Deposits kind, US Sales Tax, undated cutoff)', () {
    test('Direct sale snapshots costBasis for P&L COGS, tags deposits vs payments (A/R & A/P), and guards US tax + undated rows', () async {
      final tmpDir = await Directory.systemTemp.createTemp('rm_v59_cpa_');
      final db = AppDatabase.openSyncFile(File('${tmpDir.path}/v59_cpa.db'));
      await DatabaseHelper.setTestDatabase(db);
      try {
        // India GST special territory codes exist
        expect(TaxReportFormatter.indiaGstStates['97'], 'Other Territory');
        expect(TaxReportFormatter.indiaGstStates['99'], 'Centre Jurisdiction');

        // Configure US business with openingBalanceDate cutoff
        await (db.update(db.businessInfos)..where((b) => b.id.equals(1))).write(
          const BusinessInfosCompanion(
            countryCode: Value('US'),
            taxType: Value('sales'),
            taxMode: Value('exclusive'),
            openingCashBalance: Value(1000.0),
            openingBankBalance: Value(0.0),
            openingBalanceDate: Value('2026-12-01'),
          ),
        );
        DatabaseHelper.clearBizInfoCache();

        final itemId = await db.into(db.items).insert(
              ItemsCompanion.insert(
                name: 'Concrete Vibrator',
                total: const Value(10),
                purchasePrice: const Value(400.0),
              ),
            );
        final custId = await db.into(db.customers).insert(
              CustomersCompanion.insert(name: const Value('US Buyer')),
            );
        final supId = await db.into(db.customers).insert(
              CustomersCompanion.insert(
                name: const Value('US Supplier'),
                partyType: const Value('Supplier'),
              ),
            );

        // Undated legacy cash entry must NOT leak into Cash/Bank balances past openingBalanceDate
        await db.into(db.paymentLogs).insert(
              PaymentLogsCompanion.insert(
                amount: 999.0,
                method: const Value('Cash'),
                paidAt: const Value(''),
              ),
            );
        final balances = await db.financeDao.getCashBankBalances();
        expect(balances['cash'], closeTo(1000.0, 0.01));

        // 1. Rental order with advance -> tagged 'deposit'
        final rOrdId = await db.ordersDao.createOrder(
          custId,
          'US Buyer',
          '2026-12-05T10:00:00',
          orderType: 'rental',
        );
        await db.ordersDao.createOrderRentals(
          rOrdId,
          [
            {
              'itemId': itemId,
              'qty': 1,
              'rate': 50.0,
              'advanceDeposit': 200.0,
              'paymentMethod': 'Cash',
              'checkoutDate': '2026-12-05T10:00:00',
              'contractor': 'US Buyer',
              'customerId': custId,
            }
          ],
          orderType: 'rental',
        );
        expect(await DatabaseHelper.getSecurityDepositsHeld(), closeTo(200.0, 0.01));

        // 2. Hire-in supplier PO with advance -> mirrored 'deposit'
        await db.purchaseOrdersDao.createPurchaseOrder(
          {
            'supplierId': supId,
            'orderDate': '2026-12-05T10:00:00',
            'orderType': 'rental',
            'subtotal': 300.0,
            'taxAmount': 30.0,
            'grandTotal': 330.0,
            'amountPaid': 150.0,
            'paymentMethod': 'Bank',
            'taxType': 'sales',
            'taxMode': 'exclusive',
          },
          [
            {'itemId': itemId, 'qty': 1, 'unitCost': 300.0, 'taxRate': 10.0, 'taxType': 'sales', 'taxMode': 'exclusive'}
          ],
        );
        expect(await DatabaseHelper.getSupplierDepositsPaid(), closeTo(150.0, 0.01));

        // 3. Direct sale snapshots costBasis (2 * 400 = 800) and records 'payment' (not 'deposit')
        final sOrdId = await db.ordersDao.createOrder(
          custId,
          'US Buyer',
          '2026-12-06T10:00:00',
          taxModeOverride: 'exclusive',
          orderType: 'sale',
        );
        await db.ordersDao.createOrderRentals(
          sOrdId,
          [
            {
              'itemId': itemId,
              'qty': 2,
              'rate': 1000.0,
              'advanceDeposit': 500.0,
              'paymentMethod': 'Cash',
              'checkoutDate': '2026-12-06T10:00:00',
              'contractor': 'US Buyer',
              'customerId': custId,
              'taxType': 'sales',
              'taxRate': 10.0,
              'taxMode': 'exclusive',
            }
          ],
          orderType: 'sale',
        );
        // Deposit liability must stay 200 (direct sale payment is NOT a deposit)
        expect(await DatabaseHelper.getSecurityDepositsHeld(), closeTo(200.0, 0.01));

        // Mark direct sale delivered so it accrues into P&L and Tax Liability
        final saleRow = (await (db.select(db.rentals)..where((r) => r.orderId.equals(sOrdId))).get()).single;
        expect(saleRow.costBasis, closeTo(400.0, 0.01));
        await (db.update(db.rentals)..where((r) => r.id.equals(saleRow.id))).write(
          const RentalsCompanion(returned: Value(1), returnDate: Value('2026-12-06T11:00:00')),
        );

        final pl = await DatabaseHelper.getProfitAndLoss('All Time');
        expect(pl['salesRevenue'], closeTo(2000.0, 0.01));
        expect(pl['cogs'], closeTo(800.0, 0.01));
        final rentalRev = (pl['rentalRevenue'] as num).toDouble();
        expect(rentalRev, greaterThan(0.0)); // active rental accrues days from Dec 5 to today
        expect(pl['grossProfit'], closeTo(2000.0 + rentalRev - 800.0, 0.01));
        expect(pl['net'], closeTo((pl['grossProfit'] as num).toDouble() - (pl['vendorRentals'] as num).toDouble(), 0.01));

        // US retail sales tax must NOT subtract vendor input tax paid (30.0)
        final tax = await DatabaseHelper.getTaxLiability('All Time');
        expect(tax['collected'], closeTo(200.0, 0.01));
        expect(tax['netPayable'], closeTo(200.0, 0.01));
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmpDir.exists()) await tmpDir.delete(recursive: true);
      }
    });

    test('Phase 1: Year (FY) chart buckets, immutable A/P po.grandTotal, and Payment Voucher PDFs (A4 & 57mm)', () async {
      final tmpDir = await Directory.systemTemp.createTemp('rm_phase1_test_');
      final db = AppDatabase.openSyncFile(File('${tmpDir.path}/phase1.db'));
      await DatabaseHelper.setTestDatabase(db);
      try {

        // 1. FY Year chart (fyStartMonth = 4 -> Apr..Mar)
        final analytics = DatabaseHelper.computeDashboardAnalytics(
          rentalRows: const [],
          receivedActivePOs: const [],
          vendorRentalRows: const [],
          nonPoExpenses: const [
            {'type': 'Revenue', 'amount': 1200.0, 'date': '2026-04-15'},
            {'type': 'Expense', 'amount': 200.0, 'date': '2026-12-10'},
            {'type': 'Revenue', 'amount': 500.0, 'date': '2025-05-10'}, // prev FY
          ],
          issuedNotes: const [],
          fyStartMonth: 4,
          now: DateTime(2026, 12, 28),
        );
        final yearPeriod = (analytics['periods'] as Map)['year'] as Map<String, dynamic>;
        final yearBuckets = yearPeriod['buckets'] as List;
        expect(yearBuckets.length, equals(12));
        expect((yearBuckets.first as Map)['label'], equals('Apr'));
        expect((yearBuckets.last as Map)['label'], equals('Mar'));
        expect(yearPeriod['netProfit'], closeTo(1000.0, 0.01));
        expect(yearPeriod['prevNetProfit'], closeTo(500.0, 0.01));
        expect(yearPeriod['deltaPercent'], closeTo(100.0, 0.01));

        // 2. A/P settlement discount keeps po.grandTotal immutable
        final supId = await db.partiesDao.insertCustomer('Atlas', '9000000001', '', '', '', partyType: 'Supplier');
        final poId = await db.purchaseOrdersDao.createPurchaseOrder(
          {
            'supplierId': supId,
            'orderDate': '2026-12-01T10:00:00',
            'isReceived': true,
            'subtotal': 1000.0,
            'taxAmount': 0.0,
            'grandTotal': 1000.0,
            'amountPaid': 0.0,
          },
          const [],
        );
        final logId = await db.financeDao.recordPOPayment(
          poId,
          900.0,
          'Bank',
          '2026-12-15T10:00:00',
          discountAmount: 100.0,
        );
        expect(logId, isNotNull);
        final poAfterPay = (await DatabaseHelper.getPurchaseOrders()).firstWhere((p) => p['id'] == poId);
        expect((poAfterPay['grandTotal'] as num).toDouble(), closeTo(1000.0, 0.01)); // immutable!
        expect((poAfterPay['settlementDiscount'] as num).toDouble(), closeTo(100.0, 0.01));
        expect(DatabaseHelper.poBalance(poAfterPay), closeTo(0.0, 0.01));

        await db.financeDao.deleteVendorPaymentLog(logId!);
        final poAfterDel = (await DatabaseHelper.getPurchaseOrders()).firstWhere((p) => p['id'] == poId);
        expect((poAfterDel['grandTotal'] as num).toDouble(), closeTo(1000.0, 0.01));
        expect(DatabaseHelper.poBalance(poAfterDel), closeTo(1000.0, 0.01));

        // 3. Mirrored Payment Voucher PDFs (A/P Remittance Advice A4 + 57mm, A/R Receipt, non-cash CN offset)
        final apPdfA4 = await DatabaseHelper.generatePdfPaymentVoucher(
          rows: [
            {'id': 1, 'batchId': 'SPAY-2026-1', 'customerName': 'Atlas Supply', 'paidAt': '2026-12-15T10:00:00', 'method': 'Bank', 'amount': 900.0, 'discount': 100.0, 'roundOff': -2.0, 'billNumber': 'BILL-1', 'referenceNo': 'UTR123'},
            {'id': 2, 'batchId': 'SPAY-2026-1', 'customerName': 'Atlas Supply', 'paidAt': '2026-12-15T10:00:00', 'method': 'Debit Note', 'amount': -200.0, 'discount': 0.0, 'roundOff': 0.0, 'referenceNo': 'DN-2026-1'},
          ],
          isVendor: true,
          pageSize: 'A4',
        );
        final apPdf57 = await DatabaseHelper.generatePdfPaymentVoucher(
          rows: [
            {'id': 1, 'batchId': 'SPAY-2026-1', 'customerName': 'Atlas Supply', 'paidAt': '2026-12-15T10:00:00', 'method': 'Bank', 'amount': 900.0, 'discount': 100.0, 'roundOff': 0.0, 'billNumber': 'BILL-1'},
          ],
          isVendor: true,
          pageSize: '57mm',
        );
        final arZeroCashPdf = await DatabaseHelper.generatePdfPaymentVoucher(
          rows: [
            {'id': 3, 'batchId': 'CPAY-2026-9', 'customerName': 'Alpha Builders', 'paidAt': '2026-12-16T10:00:00', 'method': 'Credit Note', 'amount': -500.0, 'discount': 0.0, 'roundOff': 0.0, 'referenceNo': 'CN-2026-2'},
          ],
          isVendor: false,
          pageSize: 'A4',
        );
        for (final pdf in [apPdfA4, apPdf57, arZeroCashPdf]) {
          expect(pdf.length, greaterThan(500));
          expect(String.fromCharCodes(pdf.sublist(0, 4)), equals('%PDF'));
        }
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmpDir.exists()) await tmpDir.delete(recursive: true);
      }
    });
  });

  group('Phase 2 & 3 Progressive Complexity (v60)', () {
    test('defaults keep all advanced ERP toggles hidden; under-repair, serial units, Challan/GRN PDFs, multi-account, reconciliation, GL & audit work cleanly', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      final settings = AppSettingsNotifier();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(settings.enableUnderRepairTracking, isFalse);
      expect(settings.enableSerializedAssets, isFalse);
      expect(settings.enableMultiAccounts, isFalse);
      expect(settings.enableRcmTaxOptions, isFalse);
      expect(settings.enableAdvancedGL, isFalse);

      final tmpDir = await Directory.systemTemp.createTemp('rm_v60_erp_');
      final db = AppDatabase.openSyncFile(File('${tmpDir.path}/v60_erp.db'));
      await DatabaseHelper.setTestDatabase(db);
      try {
        // Seed business info
        await DatabaseHelper.saveBusinessInfo(
          'Test ERP Shop',
          '9999999999',
          '',
          'test@example.com',
          'Delhi',
          '',
          '',
          taxProfile: 'India GST',
          taxType: 'gst',
          taxRate: 18.0,
          taxMode: 'exclusive',
          taxRegNo: '07AAAAA0000A1Z5',
          stateCode: '07',
          countryCode: 'IN',
          enableRcm: 1,
          b2clThreshold: 50000.0,
        );
        final biz = await DatabaseHelper.getBusinessInfo();
        expect((biz['enableRcm'] as num?)?.toInt(), 1);
        expect((biz['b2clThreshold'] as num?)?.toDouble(), 50000.0);

        // 1. Under-Repair stock reduces rentable availability
        final itemId = await db.itemsDao.insertItem(
          'Plate Compactor',
          5,
          'Machinery',
          '',
          purchasePrice: 12000.0,
          defaultRentalRate: 500.0,
          trackSerials: 1,
        );
        await db.itemsDao.logMaintenance(
          itemId,
          'Plate Compactor',
          'Clutch replacement',
          1500.0,
          '2026-12-20',
          outOfServiceQty: 2,
        );
        var itemRows = await db.itemsDao.getItems();
        expect(itemRows.first['underRepairQty'], 2);

        final custId = await db.into(db.customers).insert(
          CustomersCompanion.insert(name: const Value('Metro Build'), stateCode: const Value('07')),
        );
        final supId = await db.into(db.customers).insert(
          CustomersCompanion.insert(name: const Value('Atlas Tools'), partyType: const Value('Supplier')),
        );

        // Attempting to rent 4 when only 3 are rentable (5 total - 2 under repair) must fail
        final orderId = await db.ordersDao.createOrder(
          custId,
          'Metro Build',
          '2026-12-21',
        );
        await expectLater(
          () => db.ordersDao.createOrderRentals(
            orderId,
            [
              {
                'itemId': itemId,
                'customerId': custId,
                'contractor': 'Metro Build',
                'qty': 4,
                'rate': 500.0,
                'checkoutDate': '2026-12-21',
              }
            ],
          ),
          throwsA(isA<Exception>()),
        );

        // Renting 2 succeeds, then resolving 1 repair brings underRepairQty to 1
        await db.ordersDao.createOrderRentals(
          orderId,
          [
            {
              'itemId': itemId,
              'customerId': custId,
              'contractor': 'Metro Build',
              'qty': 2,
              'rate': 500.0,
              'checkoutDate': '2026-12-21',
            }
          ],
        );
        final restored = await db.itemsDao.resolveUnderRepair(itemId, 1);
        expect(restored, 1);
        itemRows = await db.itemsDao.getItems();
        expect(itemRows.first['underRepairQty'], 1);

        // 2. Optional Serialized Assets CRUD
        final unitId = await DatabaseHelper.addAssetUnit(
          itemId: itemId,
          serialNo: 'PC-2026-001',
          purchaseCost: 12000.0,
        );
        var units = await DatabaseHelper.getAssetUnits(itemId);
        expect(units.length, 1);
        expect(units.first['serialNo'], 'PC-2026-001');
        await DatabaseHelper.updateAssetUnitStatus(unitId, 'rented', currentOrderId: orderId);
        units = await DatabaseHelper.getAssetUnits(itemId);
        expect(units.first['status'], 'rented');
        await expectLater(DatabaseHelper.deleteAssetUnit(unitId), throwsA(isA<Exception>()));
        await DatabaseHelper.updateAssetUnitStatus(unitId, 'available');
        await DatabaseHelper.deleteAssetUnit(unitId);
        expect(await DatabaseHelper.getAssetUnits(itemId), isEmpty);

        // 3. Delivery Challan (A/R) & GRN (A/P) PDFs (A4 & 57mm)
        final poId = await db.purchaseOrdersDao.createPurchaseOrder(
          {
            'supplierId': supId,
            'billNumber': 'BILL-1',
            'orderDate': '2026-12-18',
            'subtotal': 12000.0,
            'taxAmount': 2160.0,
            'grandTotal': 14160.0,
            'amountPaid': 5000.0,
            'paymentMethod': 'Bank',
            'isReceived': true,
          },
          [
            {'itemId': itemId, 'qty': 1, 'unitCost': 12000.0, 'lineTotal': 12000.0, 'taxRate': 18.0, 'taxAmount': 2160.0},
          ],
        );
        for (final size in ['A4', '57mm']) {
          final challan = await DatabaseHelper.generatePdfDispatchOrReceiptNote(
            docId: orderId,
            isVendor: false,
            pageSize: size,
          );
          final grn = await DatabaseHelper.generatePdfDispatchOrReceiptNote(
            docId: poId,
            isVendor: true,
            pageSize: size,
          );
          expect(String.fromCharCodes(challan.sublist(0, 4)), equals('%PDF'));
          expect(String.fromCharCodes(grn.sublist(0, 4)), equals('%PDF'));
        }

        // 4. Multi-Account Cash/Bank & Audit Log
        final acctId = await DatabaseHelper.insertCashAccount(
          name: 'HDFC Current',
          baseType: 'bank',
          openingBalance: 25000.0,
        );
        final balMap = await DatabaseHelper.getCashBankBalances();
        final accounts = List<Map<String, dynamic>>.from(balMap['accounts'] as List);
        expect(accounts.length, 1);
        expect(accounts.first['id'], acctId);
        expect((accounts.first['balance'] as num).toDouble(), 25000.0);

        final auditLogs = await ErpLedgerService.getAuditLogs();
        expect(auditLogs.any((a) => a['entityType'] == 'account' && a['action'] == 'create'), isTrue);

        // 5. Double-Entry General Ledger (Trial Balance & Balance Sheet always balance!)
        final tb = await ErpLedgerService.rebuildGeneralLedger();
        expect(tb.rows, isNotEmpty);
        expect(tb.isBalanced, isTrue, reason: 'Trial balance DR=${tb.totalDebits} vs CR=${tb.totalCredits}');
        final bs = await ErpLedgerService.getBalanceSheet();
        expect(bs.isBalanced, isTrue, reason: 'Balance sheet A=${bs.totalAssets} vs L+E=${bs.totalLiabilities + bs.totalEquity}');

        // 6. Tax filing export runs cleanly with configurable B2CL threshold & CN split deduction
        final taxExport = await ExportService.generateReport(
          reportType: ExportReportType.taxFiling,
          format: ExportFormat.xlsx,
          period: 'All Time',
        );
        expect(taxExport.bytes, isNotEmpty);

        // 7. Secure storage transparent one-time migration purges legacy SharedPreferences plaintext
        FlutterSecureStorage.setMockInitialValues({});
        SharedPreferences.setMockInitialValues({BackupService.prefPassword: 'legacy-secret-pw'});
        final migrated = await BackupService.getSavedEncryptionPassword();
        expect(migrated, 'legacy-secret-pw');
        final prefsAfter = await SharedPreferences.getInstance();
        expect(prefsAfter.getString(BackupService.prefPassword), isNull);
        await BackupService.setSavedEncryptionPassword(null);
        expect(await BackupService.getSavedEncryptionPassword(), isNull);

        // 8. taxExempt/exemptionCertNo & isReverseCharge persist on A/R and A/P mirrors
        final exemptCustId = await DatabaseHelper.insertCustomer(
          'Exempt Hospital',
          '8888888888',
          '',
          '',
          'Delhi',
          partyType: 'Customer',
          taxExempt: 1,
          exemptionCertNo: 'EX-2026-99',
        );
        final exemptParty = await db.partiesDao.getPartyById(exemptCustId);
        expect(exemptParty?['taxExempt'], 1);
        expect(exemptParty?['exemptionCertNo'], 'EX-2026-99');

        final rcmOrderId = await DatabaseHelper.createOrder(
          exemptCustId,
          'Exempt Hospital',
          '2026-12-22',
          isReverseCharge: true,
        );
        final rcmOrder = await db.ordersDao.getOrderById(rcmOrderId);
        expect(rcmOrder?['isReverseCharge'], 1);

        final rcmPoId = await db.purchaseOrdersDao.createPurchaseOrder(
          {
            'supplierId': supId,
            'billNumber': 'RCM-1',
            'orderDate': '2026-12-22',
            'subtotal': 1000.0,
            'taxAmount': 0.0,
            'grandTotal': 1000.0,
            'amountPaid': 0.0,
            'isReceived': true,
            'isReverseCharge': 1,
          },
          [
            {'itemId': itemId, 'qty': 1, 'unitCost': 1000.0, 'lineTotal': 1000.0, 'taxRate': 0.0, 'taxAmount': 0.0},
          ],
        );
        final rcmPo = await db.purchaseOrdersDao.getPurchaseOrderById(rcmPoId);
        expect(rcmPo?['isReverseCharge'], 1);

        // 9. v61: vendorOrderRef create/edit, advance cashAccountId, payment notes, RCM tax separation & PDF smoke
        final refPoId = await db.purchaseOrdersDao.createPurchaseOrder(
          {
            'supplierId': supId,
            'billNumber': '',
            'vendorOrderRef': 'VSO-100',
            'orderDate': '2026-12-23',
            'subtotal': 500.0,
            'taxAmount': 0.0,
            'grandTotal': 500.0,
            'amountPaid': 200.0,
            'paymentMethod': 'Bank',
            'cashAccountId': acctId,
            'isReceived': false,
          },
          [
            {'itemId': itemId, 'qty': 1, 'unitCost': 500.0, 'lineTotal': 500.0, 'taxRate': 0.0, 'taxAmount': 0.0},
          ],
        );
        expect((await db.purchaseOrdersDao.getPurchaseOrderById(refPoId))?['vendorOrderRef'], 'VSO-100');
        await DatabaseHelper.updatePurchaseOrder(
          poId: refPoId,
          isVendorRental: false,
          isReceivedBill: false,
          allowFinalInvoiceEditing: true,
          billNumber: 'BILL-VSO-1',
          vendorOrderRef: 'VSO-101',
          orderDateIso: '2026-12-23',
          expectedDeliveryIso: '',
          notes: '',
          newAmountPaid: 200.0,
          paymentMethod: 'Bank',
          fallbackReceivedDate: '',
          formatMoneyFn: (v) => v.toStringAsFixed(2),
        );
        expect((await db.purchaseOrdersDao.getPurchaseOrderById(refPoId))?['vendorOrderRef'], 'VSO-101');
        final apHist = await DatabaseHelper.getVendorPaymentHistory(poId: refPoId);
        expect(apHist, isNotEmpty);
        expect(apHist.first['cashAccountId'], acctId);
        expect(apHist.first['cashAccountName'], 'HDFC Current');
        expect(apHist.first['vendorOrderRef'], 'VSO-101');

        final apPayId = await DatabaseHelper.recordPOPayment(
          refPoId,
          100.0,
          'Bank',
          '2026-12-24',
          '',
          '',
          notes: 'Cheque handed over',
          cashAccountId: acctId,
        );
        final apHist2 = await DatabaseHelper.getVendorPaymentHistory(poId: refPoId);
        final apRow = apHist2.firstWhere((r) => r['id'] == apPayId);
        expect(apRow['notes'], 'Cheque handed over');

        // A/R initial advance cashAccountId + payment notes
        final arAdvOrderId = await DatabaseHelper.createOrder(
          exemptCustId,
          'Exempt Hospital',
          '2026-12-23',
          isReverseCharge: true,
          taxModeOverride: 'exclusive',
        );
        await DatabaseHelper.createOrderRentals(
          arAdvOrderId,
          [
            {
              'itemId': itemId,
              'customerId': exemptCustId,
              'contractor': 'Exempt Hospital',
              'qty': 1,
              'rate': 1000.0,
              'advanceDeposit': 300.0,
              'paymentMethod': 'Bank',
              'cashAccountId': acctId,
              'taxRate': 18.0,
              'taxType': 'gst',
              'checkoutDate': '2026-12-23',
            },
          ],
        );
        final arAdvHist = await DatabaseHelper.getPaymentHistory(orderId: arAdvOrderId);
        expect(arAdvHist, isNotEmpty);
        expect(arAdvHist.first['cashAccountId'], acctId);
        expect(arAdvHist.first['cashAccountName'], 'HDFC Current');

        final arRcmTax = await DatabaseHelper.getTaxLiability('All Time');
        expect((arRcmTax['rcmOutputTax'] as num).toDouble(), greaterThan(0.0));
        expect((arRcmTax['rcmInputBase'] as num).toDouble(), greaterThanOrEqualTo(1000.0));

        // GSTIN state prefix helper
        expect(TaxReportFormatter.extractIndiaGstStateCode('07DEMO0000A1Z0'), '07');
        expect(TaxReportFormatter.extractIndiaGstStateCode('09ABCDE1234F1Z5'), '09');
        expect(TaxReportFormatter.extractIndiaGstStateCode('99'), '99');
        expect(TaxReportFormatter.extractIndiaGstStateCode('00ABCDE'), isNull);
        expect(TaxReportFormatter.extractIndiaGstStateCode('98ABCDE'), isNull);
        expect(TaxReportFormatter.extractIndiaGstStateCode('0'), isNull);

        // PDF smoke checks (A4 & 57mm)
        expect((await PdfService.generatePdfPaymentVoucher(rows: apHist2, isVendor: true, pageSize: 'A4')).isNotEmpty, isTrue);
        expect((await PdfService.generatePdfPaymentVoucher(rows: apHist2, isVendor: true, pageSize: '57mm')).isNotEmpty, isTrue);
        expect((await PdfService.generatePdfPaymentVoucher(rows: arAdvHist, isVendor: false, pageSize: 'A4')).isNotEmpty, isTrue);
        expect((await PdfService.generatePdfPurchaseOrder(refPoId, pageSize: 'A4')).isNotEmpty, isTrue);
        expect((await PdfService.generatePdfDispatchOrReceiptNote(docId: arAdvOrderId, isVendor: false, pageSize: 'A4')).isNotEmpty, isTrue);
        expect((await PdfService.generatePdfDispatchOrReceiptNote(docId: refPoId, isVendor: true, pageSize: '57mm')).isNotEmpty, isTrue);
      } finally {
        await DatabaseHelper.closeDatabase();
        if (await tmpDir.exists()) await tmpDir.delete(recursive: true);
      }
    });
  });
}
