//---------------------------------------------------------------------
// Rental Manager — Drift AppDatabase & Migration Bridge (v55+ / v3.0.0+)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'daos/finance_dao.dart';
import 'daos/items_dao.dart';
import 'daos/orders_dao.dart';
import 'daos/parties_dao.dart';
import 'daos/purchase_orders_dao.dart';
import 'daos/reports_dao.dart';
import 'schema_versions.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Items,
    Rentals,
    Customers,
    Orders,
    PaymentLogs,
    VendorPaymentLogs,
    BusinessInfos,
    Sequences,
    Expenses,
    Suppliers,
    PurchaseOrders,
    PurchaseOrderItems,
    Attachments,
    MaintenanceLogs,
    CreditDebitNotes,
    NoteAllocations,
    CreditDebitNoteItems,
    ExpenseCategories,
    AssetUnits,
    CashAccounts,
    AuditLogs,
    ChartOfAccounts,
    JournalEntries,
    JournalLines,
  ],
  daos: [
    ItemsDao,
    PartiesDao,
    OrdersDao,
    PurchaseOrdersDao,
    FinanceDao,
    ReportsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  static const int currentSchemaVersion = 63;
  static const int minSupportedSchemaVersion = 55; // v3.0.0

  AppDatabase(super.e);

  factory AppDatabase.openFile(File file, {bool logStatements = false}) {
    return AppDatabase(
      NativeDatabase.createInBackground(
        file,
        logStatements: logStatements,
        setup: _sqliteSetup,
      ),
    );
  }

  factory AppDatabase.openSyncFile(File file, {bool logStatements = false}) {
    return AppDatabase(
      NativeDatabase(
        file,
        logStatements: logStatements,
        setup: _sqliteSetup,
      ),
    );
  }

  AppDatabase.forTesting(super.e);

  bool _isClosed = false;
  bool get isOpen => !_isClosed;

  @override
  Future<void> close() async {
    _isClosed = true;
    await super.close();
  }

  static void _sqliteSetup(sqlite.Database rawDb) {
    rawDb.execute('PRAGMA busy_timeout = 5000;');
    rawDb.execute('PRAGMA foreign_keys = ON;');
  }

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createIndexes();
          await into(businessInfos).insert(
            BusinessInfosCompanion.insert(id: const Value(1)),
            mode: InsertMode.insertOrIgnore,
          );
        },
        onUpgrade: (Migrator m, int oldV, int newV) async {
          if (oldV < minSupportedSchemaVersion) {
            throw UnsupportedError(
              'Database schema v$oldV is older than the minimum supported '
              'v$minSupportedSchemaVersion (v3.0.0). Update through v3.5.0 first.',
            );
          }
          Future<void> safeAddCol(String tbl, TableInfo<Table, dynamic> table, GeneratedColumn col) async {
            final tblExists = await rawQuery(
              "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
              [tbl],
            );
            if (tblExists.isEmpty) return;
            final cols = await rawQuery('PRAGMA table_info("$tbl")');
            if (cols.any((c) => c['name'] == col.name)) return;
            await m.addColumn(table, col);
          }

          await stepByStep(
            from55To56: (m, schema) async {
              await safeAddCol('expenses', schema.expenses, schema.expenses.subcategory);
              await safeAddCol('items', schema.items, schema.items.unit);
              await m.createTable(schema.expenseCategories);
            },
            from56To57: (m, schema) async {
              await safeAddCol('customers', schema.customers, schema.customers.stateCode);
              await safeAddCol('business_info', schema.businessInfo, schema.businessInfo.stateCode);
            },
            from57To58: (m, schema) async {
              await safeAddCol('expenses', schema.expenses, schema.expenses.voucherNo);
            },
            from58To59: (m, schema) async {
              await safeAddCol('rentals', schema.rentals, schema.rentals.costBasis);
              await safeAddCol('payment_logs', schema.paymentLogs, schema.paymentLogs.kind);
              await safeAddCol('vendor_payment_logs', schema.vendorPaymentLogs, schema.vendorPaymentLogs.kind);
            },
            from59To60: (m, schema) async {
              await safeAddCol('items', schema.items, schema.items.underRepairQty);
              await safeAddCol('items', schema.items, schema.items.trackSerials);
              await safeAddCol('customers', schema.customers, schema.customers.taxExempt);
              await safeAddCol('customers', schema.customers, schema.customers.exemptionCertNo);
              await safeAddCol('orders', schema.orders, schema.orders.isReverseCharge);
              await safeAddCol('purchase_orders', schema.purchaseOrders, schema.purchaseOrders.isReverseCharge);
              await safeAddCol('payment_logs', schema.paymentLogs, schema.paymentLogs.cashAccountId);
              await safeAddCol('vendor_payment_logs', schema.vendorPaymentLogs, schema.vendorPaymentLogs.isCleared);
              await safeAddCol('vendor_payment_logs', schema.vendorPaymentLogs, schema.vendorPaymentLogs.cashAccountId);
              await safeAddCol('expenses', schema.expenses, schema.expenses.cashAccountId);
              await safeAddCol('expenses', schema.expenses, schema.expenses.toCashAccountId);
              await safeAddCol('business_info', schema.businessInfo, schema.businessInfo.enableRcm);
              await safeAddCol('business_info', schema.businessInfo, schema.businessInfo.b2clThreshold);
              await m.createTable(schema.assetUnits);
              await m.createTable(schema.cashAccounts);
              await m.createTable(schema.auditLogs);
              await m.createTable(schema.chartOfAccounts);
              await m.createTable(schema.journalEntries);
              await m.createTable(schema.journalLines);
            },
            from60To61: (m, schema) async {
              await safeAddCol('payment_logs', schema.paymentLogs, schema.paymentLogs.notes);
              await safeAddCol('vendor_payment_logs', schema.vendorPaymentLogs, schema.vendorPaymentLogs.notes);
              await safeAddCol('orders', schema.orders, schema.orders.vendorOrderRef);
              await safeAddCol('purchase_orders', schema.purchaseOrders, schema.purchaseOrders.vendorOrderRef);
            },
            from61To62: (m, schema) async {
              await safeAddCol('items', schema.items, schema.items.itemType);
              await safeAddCol('items', schema.items, schema.items.rentalTaxCode);
            },
            from62To63: (m, schema) async {
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.accountSubtype);
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.openingBalanceDate);
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.bankName);
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.bankAccountName);
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.bankAccountNo);
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.bankCode);
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.bankExtra);
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.upiId);
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.upiName);
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.paymentLink);
              await safeAddCol('cash_accounts', schema.cashAccounts, schema.cashAccounts.showOnPdf);
            },
          )(m, oldV, newV);
        },
        beforeOpen: (OpeningDetails details) async {
          try {
            await customStatement('PRAGMA journal_mode = WAL;');
            await customStatement('PRAGMA synchronous = NORMAL;');
            await customStatement('PRAGMA cache_size = -16000;');
          } catch (_) {}
          await healSchema();
          await _createIndexes();
          // One-time orphan cleanup before enforcing SQLite foreign key constraints.
          try {
            await customStatement('PRAGMA foreign_keys = OFF;');
            await execute("DELETE FROM maintenance_logs WHERE itemId NOT IN (SELECT id FROM items)");
            await execute("DELETE FROM asset_units WHERE itemId NOT IN (SELECT id FROM items)");
            await execute("DELETE FROM journal_lines WHERE journalEntryId NOT IN (SELECT id FROM journal_entries)");
          } catch (_) {}
          await customStatement('PRAGMA foreign_keys = ON;');
          await into(businessInfos).insert(
            BusinessInfosCompanion.insert(id: const Value(1)),
            mode: InsertMode.insertOrIgnore,
          );
        },
      );

  Future<void> _createIndexes() async {
    await execute("CREATE INDEX IF NOT EXISTS idx_items_name ON items(name)");
    await execute("CREATE INDEX IF NOT EXISTS idx_rentals_checkout ON rentals(checkoutDate)");
    await execute("CREATE INDEX IF NOT EXISTS idx_rentals_returned ON rentals(returned)");
    await execute("CREATE INDEX IF NOT EXISTS idx_rentals_order ON rentals(orderId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_rentals_customer ON rentals(customerId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_rentals_item ON rentals(itemId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customerId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_payment_logs_order ON payment_logs(orderId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_payment_logs_fallback ON payment_logs(fallbackRentalId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_vendor_payment_logs_po ON vendor_payment_logs(poId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_po_supplier ON purchase_orders(supplierId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_po_received ON purchase_orders(isReceived)");
    await execute("CREATE INDEX IF NOT EXISTS idx_po_date ON purchase_orders(orderDate)");
    await execute("CREATE INDEX IF NOT EXISTS idx_poi_po ON purchase_order_items(poId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_poi_item ON purchase_order_items(itemId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_maintenance_item ON maintenance_logs(itemId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_attachments_entity ON attachments(entityType, entityId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_cdn_source ON credit_debit_notes(sourceDocType, sourceDocId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_cdn_side_status ON credit_debit_notes(side, status)");
    await execute("CREATE INDEX IF NOT EXISTS idx_note_alloc_note ON note_allocations(noteId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_note_alloc_target ON note_allocations(targetDocType, targetDocId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_cdn_items_note ON credit_debit_note_items(noteId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_cdn_items_item ON credit_debit_note_items(itemId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_exp_cat_type_parent ON expense_categories(type, parentId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_payment_logs_batch ON payment_logs(batchId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_payment_logs_paid_at ON payment_logs(paidAt)");
    await execute("CREATE INDEX IF NOT EXISTS idx_vendor_payment_logs_batch ON vendor_payment_logs(batchId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_vendor_payment_logs_paid_at ON vendor_payment_logs(paidAt)");
    await execute("CREATE INDEX IF NOT EXISTS idx_expenses_date ON expenses(date)");
    await execute("CREATE INDEX IF NOT EXISTS idx_expenses_voucher ON expenses(voucherNo)");
    await execute("CREATE INDEX IF NOT EXISTS idx_orders_due_date ON orders(dueDate)");
    await execute("CREATE INDEX IF NOT EXISTS idx_orders_invoice_num ON orders(invoiceNumber)");
    await execute("CREATE INDEX IF NOT EXISTS idx_rentals_invoice_num ON rentals(invoiceNumber)");
    await execute("CREATE INDEX IF NOT EXISTS idx_customers_party_type ON customers(partyType)");
    await execute("CREATE INDEX IF NOT EXISTS idx_asset_units_item ON asset_units(itemId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_asset_units_serial ON asset_units(serialNo)");
    await execute("CREATE INDEX IF NOT EXISTS idx_audit_logs_entity ON audit_logs(entityType, entityId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_audit_logs_created ON audit_logs(createdAt)");
    await execute("CREATE INDEX IF NOT EXISTS idx_journal_entries_date ON journal_entries(entryDate)");
    await execute("CREATE INDEX IF NOT EXISTS idx_journal_lines_entry ON journal_lines(journalEntryId)");
    await execute("CREATE INDEX IF NOT EXISTS idx_journal_lines_acct ON journal_lines(accountCode)");
    try {
      await execute("CREATE UNIQUE INDEX IF NOT EXISTS idx_asset_units_item_serial ON asset_units(itemId, serialNo)");
    } catch (_) {}
    try {
      await execute("CREATE UNIQUE INDEX IF NOT EXISTS idx_orders_invoice_num_uniq ON orders(invoiceNumber) WHERE COALESCE(invoiceNumber, '') != ''");
    } catch (_) {}
    try {
      await execute("CREATE UNIQUE INDEX IF NOT EXISTS idx_po_number_uniq ON purchase_orders(poNumber) WHERE COALESCE(poNumber, '') != ''");
    } catch (_) {}
  }

  Future<void> ensureVendorPaymentLogsTableExists() async {
    await execute('''
      CREATE TABLE IF NOT EXISTS vendor_payment_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        poId INTEGER NOT NULL,
        amount REAL NOT NULL,
        method TEXT NOT NULL,
        paidAt TEXT NOT NULL,
        batchId TEXT DEFAULT '',
        referenceNo TEXT DEFAULT '',
        discount REAL DEFAULT 0,
        roundOff REAL DEFAULT 0,
        isCleared INTEGER DEFAULT 0,
        cashAccountId INTEGER,
        kind TEXT DEFAULT 'payment',
        notes TEXT DEFAULT ''
      )
    ''');
  }

  Future<void> ensureMaintenanceTableExists() async {
    await execute('''
      CREATE TABLE IF NOT EXISTS maintenance_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        itemId INTEGER NOT NULL,
        description TEXT NOT NULL,
        cost REAL NOT NULL,
        logDate TEXT NOT NULL,
        FOREIGN KEY (itemId) REFERENCES items (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> healSchema() async {
    final Map<String, Set<String>> tableColsCache = {};

    Future<void> safeAddColumn(String table, String definition) async {
      final colName = definition.trim().split(RegExp(r'\s+')).first.toLowerCase();
      final cols = tableColsCache.putIfAbsent(table, () => <String>{});
      if (cols.isEmpty) {
        final info = await rawQuery('PRAGMA table_info($table)');
        for (final row in info) {
          final name = row['name']?.toString().toLowerCase();
          if (name != null) cols.add(name);
        }
      }
      if (cols.contains(colName)) return;
      try {
        await execute("ALTER TABLE $table ADD COLUMN $definition");
        cols.add(colName);
      } catch (_) {}
    }

    // v55+ (v3.0.0+) schema self-heal only — pre-v3.0.0 legacy upgrades were retired.
    await safeAddColumn("items", "unit TEXT DEFAULT ''");
    await safeAddColumn("customers", "stateCode TEXT DEFAULT ''");
    await safeAddColumn("rentals", "costBasis REAL DEFAULT 0");
    await safeAddColumn("business_info", "stateCode TEXT DEFAULT ''");
    await safeAddColumn("expenses", "subcategory TEXT DEFAULT ''");
    await safeAddColumn("expenses", "voucherNo TEXT DEFAULT ''");
    await safeAddColumn("payment_logs", "kind TEXT DEFAULT 'payment'");
    await safeAddColumn("vendor_payment_logs", "kind TEXT DEFAULT 'payment'");

    await execute('''
      CREATE TABLE IF NOT EXISTS credit_debit_notes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        noteNumber TEXT DEFAULT '',
        side TEXT NOT NULL DEFAULT 'AR',
        sourceDocType TEXT NOT NULL DEFAULT 'order',
        sourceDocId INTEGER NOT NULL,
        partyId INTEGER,
        partyName TEXT DEFAULT '',
        issueDate TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'issued',
        externalRefNo TEXT DEFAULT '',
        reasonCode TEXT DEFAULT 'Other',
        affectsTax INTEGER DEFAULT 1,
        subtotal REAL NOT NULL DEFAULT 0,
        taxRate REAL DEFAULT 0,
        taxAmount REAL DEFAULT 0,
        grandTotal REAL NOT NULL DEFAULT 0,
        refundedAmount REAL DEFAULT 0,
        notes TEXT DEFAULT '',
        voidedAt TEXT DEFAULT ''
      )
    ''');
    await execute('''
      CREATE TABLE IF NOT EXISTS note_allocations(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        noteId INTEGER NOT NULL,
        targetDocType TEXT NOT NULL DEFAULT 'order',
        targetDocId INTEGER NOT NULL,
        amount REAL NOT NULL,
        allocatedAt TEXT NOT NULL
      )
    ''');
    await execute('''
      CREATE TABLE IF NOT EXISTS credit_debit_note_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        noteId INTEGER NOT NULL,
        itemId INTEGER,
        itemName TEXT NOT NULL,
        qty REAL NOT NULL DEFAULT 1,
        unitRate REAL NOT NULL DEFAULT 0,
        taxRate REAL DEFAULT 0,
        taxAmount REAL DEFAULT 0,
        taxCode TEXT DEFAULT '',
        lineTotal REAL NOT NULL DEFAULT 0
      )
    ''');
    await execute('''
      CREATE TABLE IF NOT EXISTS expense_categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        name TEXT NOT NULL,
        parentId INTEGER,
        iconKey TEXT NOT NULL DEFAULT 'category',
        isSystem INTEGER NOT NULL DEFAULT 0,
        sortOrder INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await safeAddColumn("items", "underRepairQty INTEGER DEFAULT 0");
    await safeAddColumn("items", "trackSerials INTEGER DEFAULT 0");
    await safeAddColumn("customers", "taxExempt INTEGER DEFAULT 0");
    await safeAddColumn("customers", "exemptionCertNo TEXT DEFAULT ''");
    await safeAddColumn("orders", "isReverseCharge INTEGER DEFAULT 0");
    await safeAddColumn("purchase_orders", "isReverseCharge INTEGER DEFAULT 0");
    await safeAddColumn("payment_logs", "cashAccountId INTEGER DEFAULT NULL");
    await safeAddColumn("vendor_payment_logs", "isCleared INTEGER DEFAULT 0");
    await safeAddColumn("vendor_payment_logs", "cashAccountId INTEGER DEFAULT NULL");
    await safeAddColumn("expenses", "cashAccountId INTEGER DEFAULT NULL");
    await safeAddColumn("expenses", "toCashAccountId INTEGER DEFAULT NULL");
    await safeAddColumn("business_info", "enableRcm INTEGER DEFAULT 0");
    await safeAddColumn("business_info", "b2clThreshold REAL DEFAULT 100000");
    await safeAddColumn("payment_logs", "notes TEXT DEFAULT ''");
    await safeAddColumn("vendor_payment_logs", "notes TEXT DEFAULT ''");
    await safeAddColumn("orders", "vendorOrderRef TEXT DEFAULT ''");
    await safeAddColumn("purchase_orders", "vendorOrderRef TEXT DEFAULT ''");
    await safeAddColumn("items", "itemType TEXT DEFAULT 'goods'");
    await safeAddColumn("items", "rentalTaxCode TEXT DEFAULT ''");
    await execute('''
      CREATE TABLE IF NOT EXISTS asset_units(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        itemId INTEGER NOT NULL,
        serialNo TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'available',
        purchaseDate TEXT DEFAULT '',
        purchaseCost REAL DEFAULT 0,
        currentOrderId INTEGER,
        notes TEXT DEFAULT '',
        FOREIGN KEY (itemId) REFERENCES items (id) ON DELETE CASCADE
      )
    ''');
    await execute('''
      CREATE TABLE IF NOT EXISTS cash_accounts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        baseType TEXT NOT NULL DEFAULT 'bank',
        accountSubtype TEXT DEFAULT 'bank',
        openingBalance REAL DEFAULT 0,
        openingBalanceDate TEXT DEFAULT '',
        bankName TEXT DEFAULT '',
        bankAccountName TEXT DEFAULT '',
        bankAccountNo TEXT DEFAULT '',
        bankCode TEXT DEFAULT '',
        bankExtra TEXT DEFAULT '',
        upiId TEXT DEFAULT '',
        upiName TEXT DEFAULT '',
        paymentLink TEXT DEFAULT '',
        showOnPdf INTEGER DEFAULT 0,
        isActive INTEGER DEFAULT 1,
        notes TEXT DEFAULT ''
      )
    ''');
    await safeAddColumn("cash_accounts", "accountSubtype TEXT DEFAULT 'bank'");
    await safeAddColumn("cash_accounts", "openingBalanceDate TEXT DEFAULT ''");
    await safeAddColumn("cash_accounts", "bankName TEXT DEFAULT ''");
    await safeAddColumn("cash_accounts", "bankAccountName TEXT DEFAULT ''");
    await safeAddColumn("cash_accounts", "bankAccountNo TEXT DEFAULT ''");
    await safeAddColumn("cash_accounts", "bankCode TEXT DEFAULT ''");
    await safeAddColumn("cash_accounts", "bankExtra TEXT DEFAULT ''");
    await safeAddColumn("cash_accounts", "upiId TEXT DEFAULT ''");
    await safeAddColumn("cash_accounts", "upiName TEXT DEFAULT ''");
    await safeAddColumn("cash_accounts", "paymentLink TEXT DEFAULT ''");
    await safeAddColumn("cash_accounts", "showOnPdf INTEGER DEFAULT 0");
    await _migrateLegacyBusinessAccounts();
    await execute('''
      CREATE TABLE IF NOT EXISTS audit_logs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entityType TEXT NOT NULL,
        entityId INTEGER,
        action TEXT NOT NULL,
        summary TEXT DEFAULT '',
        beforeJson TEXT DEFAULT '',
        afterJson TEXT DEFAULT '',
        createdAt TEXT NOT NULL
      )
    ''');
    await execute('''
      CREATE TABLE IF NOT EXISTS chart_of_accounts(
        code TEXT PRIMARY KEY NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        isSystem INTEGER DEFAULT 1
      )
    ''');
    await execute('''
      CREATE TABLE IF NOT EXISTS journal_entries(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entryNo TEXT DEFAULT '',
        entryDate TEXT NOT NULL,
        sourceType TEXT DEFAULT '',
        sourceId INTEGER,
        memo TEXT DEFAULT '',
        createdAt TEXT NOT NULL
      )
    ''');
    await execute('''
      CREATE TABLE IF NOT EXISTS journal_lines(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        journalEntryId INTEGER NOT NULL,
        accountCode TEXT NOT NULL,
        debit REAL NOT NULL DEFAULT 0,
        credit REAL NOT NULL DEFAULT 0,
        memo TEXT DEFAULT '',
        FOREIGN KEY (journalEntryId) REFERENCES journal_entries (id) ON DELETE CASCADE
      )
    ''');
  }

  /// Idempotently backfills `cash_accounts.accountSubtype` and migrates any legacy
  /// `business_info` opening balances / bank / UPI fields into unified `cash_accounts`
  /// rows once, zeroing legacy opening balances to prevent double-counting.
  Future<void> _migrateLegacyBusinessAccounts() async {
    try {
      await rawUpdate(
        "UPDATE cash_accounts SET accountSubtype = baseType "
        "WHERE COALESCE(TRIM(accountSubtype), '') = ''",
      );
      final biz = await (select(businessInfos)..where((b) => b.id.equals(1))).getSingleOrNull();
      if (biz == null) return;
      final openCash = biz.openingCashBalance ?? 0.0;
      final openBank = biz.openingBankBalance ?? 0.0;
      final openDate = (biz.openingBalanceDate ?? '').trim();
      final bName = (biz.bankName ?? '').trim();
      final bAcctName = (biz.bankAccountName ?? '').trim();
      final bAcctNo = (biz.bankAccountNo ?? '').trim();
      final bCode = (biz.bankCode ?? '').trim();
      final bExtra = (biz.bankExtra ?? '').trim();
      final upiId = (biz.upiId ?? '').trim();
      final upiName = (biz.upiName ?? '').trim();
      final pLink = (biz.paymentLink ?? '').trim();

      final hasLegacyOpening = openCash.abs() > 0.005 || openBank.abs() > 0.005;
      final hasLegacyBank = bName.isNotEmpty || bAcctNo.isNotEmpty || bCode.isNotEmpty;
      final hasLegacyUpi = upiId.isNotEmpty || pLink.isNotEmpty;
      if (!hasLegacyOpening && !hasLegacyBank && !hasLegacyUpi) return;

      final existing = await select(cashAccounts).get();
      if (hasLegacyOpening && existing.isEmpty) {
        if (openCash.abs() > 0.005) {
          await into(cashAccounts).insert(
            CashAccountsCompanion.insert(
              name: 'Cash on Hand',
              baseType: const Value('cash'),
              accountSubtype: const Value('cash'),
              openingBalance: Value(openCash),
              openingBalanceDate: Value(openDate),
              showOnPdf: const Value(0),
              isActive: const Value(1),
            ),
          );
        }
        if (openBank.abs() > 0.005 || hasLegacyBank) {
          final hasBankPdf = existing.any((a) => (a.accountSubtype ?? a.baseType) == 'bank' && (a.showOnPdf ?? 0) == 1);
          await into(cashAccounts).insert(
            CashAccountsCompanion.insert(
              name: bName.isNotEmpty ? bName : 'Primary Bank',
              baseType: const Value('bank'),
              accountSubtype: const Value('bank'),
              openingBalance: Value(openBank),
              openingBalanceDate: Value(openDate),
              bankName: Value(bName),
              bankAccountName: Value(bAcctName),
              bankAccountNo: Value(bAcctNo),
              bankCode: Value(bCode),
              bankExtra: Value(bExtra),
              showOnPdf: Value(hasLegacyBank && !hasBankPdf ? 1 : 0),
              isActive: const Value(1),
            ),
          );
        }
        if (hasLegacyUpi) {
          final hasUpiPdf = existing.any((a) => (a.accountSubtype ?? a.baseType) == 'upi' && (a.showOnPdf ?? 0) == 1);
          await into(cashAccounts).insert(
            CashAccountsCompanion.insert(
              name: upiName.isNotEmpty ? upiName : 'UPI / Digital Wallet',
              baseType: const Value('bank'),
              accountSubtype: const Value('upi'),
              openingBalance: const Value(0.0),
              openingBalanceDate: Value(openDate),
              upiId: Value(upiId),
              upiName: Value(upiName),
              paymentLink: Value(pLink),
              showOnPdf: Value(!hasUpiPdf ? 1 : 0),
              isActive: const Value(1),
            ),
          );
        }
        await (update(businessInfos)..where((b) => b.id.equals(1))).write(
          const BusinessInfosCompanion(
            openingCashBalance: Value(0.0),
            openingBankBalance: Value(0.0),
            openingBalanceDate: Value(''),
          ),
        );
      } else if (hasLegacyOpening && existing.isNotEmpty) {
        // Carry over legacy opening balances into first matching cash/bank row only if unmigrated.
        if (openCash.abs() > 0.005) {
          final hasCash = existing.any((a) => a.baseType == 'cash' && a.name == 'Cash on Hand');
          if (!hasCash) {
            await into(cashAccounts).insert(
              CashAccountsCompanion.insert(
                name: 'Cash on Hand',
                baseType: const Value('cash'),
                accountSubtype: const Value('cash'),
                openingBalance: Value(openCash),
                openingBalanceDate: Value(openDate),
                showOnPdf: const Value(0),
                isActive: const Value(1),
              ),
            );
          }
        }
        if (openBank.abs() > 0.005) {
          final hasBank = existing.any((a) {
            final sub = (a.accountSubtype ?? '').trim().toLowerCase();
            final isBank = sub == 'bank' || (sub.isEmpty && a.baseType == 'bank');
            if (!isBank) return false;
            final eAcctNo = (a.bankAccountNo ?? '').trim();
            if (bAcctNo.isNotEmpty && eAcctNo == bAcctNo) return true;
            if (bName.isNotEmpty && a.name.trim().toLowerCase() == bName.toLowerCase()) return true;
            if (a.name.trim().toLowerCase() == 'primary bank') return true;
            return bAcctNo.isEmpty && bName.isEmpty;
          });
          if (!hasBank) {
            final hasBankPdf = existing.any((a) => (a.accountSubtype ?? a.baseType) == 'bank' && (a.showOnPdf ?? 0) == 1);
            await into(cashAccounts).insert(
              CashAccountsCompanion.insert(
                name: bName.isNotEmpty ? bName : 'Primary Bank',
                baseType: const Value('bank'),
                accountSubtype: const Value('bank'),
                openingBalance: Value(openBank),
                openingBalanceDate: Value(openDate),
                bankName: Value(bName),
                bankAccountName: Value(bAcctName),
                bankAccountNo: Value(bAcctNo),
                bankCode: Value(bCode),
                bankExtra: Value(bExtra),
                showOnPdf: Value(hasLegacyBank && !hasBankPdf ? 1 : 0),
                isActive: const Value(1),
              ),
            );
          }
        }
        await (update(businessInfos)..where((b) => b.id.equals(1))).write(
          const BusinessInfosCompanion(
            openingCashBalance: Value(0.0),
            openingBankBalance: Value(0.0),
            openingBalanceDate: Value(''),
          ),
        );
      }
    } catch (e) {
      debugPrint('Legacy account migration skipped: $e');
    }
  }

  // ------------------------------------------
  // Drift SQL / CRUD Interop Helpers (Phase 1)
  // ------------------------------------------

  static List<Variable<Object>> toVariables(List<Object?>? args) {
    if (args == null || args.isEmpty) return const [];
    return args.map<Variable<Object>>((v) {
      if (v == null) return const Variable<Object>(null);
      if (v is int) return Variable.withInt(v);
      if (v is double) return Variable.withReal(v);
      if (v is num) return Variable.withReal(v.toDouble());
      if (v is bool) return Variable.withInt(v ? 1 : 0);
      if (v is Uint8List) return Variable.withBlob(v);
      return Variable.withString(v.toString());
    }).toList();
  }

  static int? firstIntValue(List<Map<String, Object?>> list) {
    if (list.isEmpty) return null;
    final firstRow = list.first;
    if (firstRow.isEmpty) return null;
    final val = firstRow.values.first;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val?.toString() ?? '');
  }

  Future<void> execute(String sql, [List<Object?>? args]) {
    return customStatement(sql, args);
  }

  Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<Object?>? args,
  ]) async {
    final rows = await customSelect(sql, variables: toVariables(args)).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<List<Map<String, dynamic>>> queryRows(
    String table, {
    bool distinct = false,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    final sb = StringBuffer('SELECT ');
    if (distinct) sb.write('DISTINCT ');
    sb.write(columns == null || columns.isEmpty ? '*' : columns.join(', '));
    sb.write(' FROM ');
    sb.write(table);
    if (where != null && where.trim().isNotEmpty) {
      sb.write(' WHERE ');
      sb.write(where);
    }
    if (groupBy != null && groupBy.trim().isNotEmpty) {
      sb.write(' GROUP BY ');
      sb.write(groupBy);
    }
    if (having != null && having.trim().isNotEmpty) {
      sb.write(' HAVING ');
      sb.write(having);
    }
    if (orderBy != null && orderBy.trim().isNotEmpty) {
      sb.write(' ORDER BY ');
      sb.write(orderBy);
    }
    if (limit != null) {
      sb.write(' LIMIT ');
      sb.write(limit);
    }
    if (offset != null) {
      sb.write(' OFFSET ');
      sb.write(offset);
    }
    return rawQuery(sb.toString(), whereArgs);
  }

  Future<int> insertRow(String table, Map<String, Object?> values) async {
    if (values.isEmpty) {
      return customInsert('INSERT INTO $table DEFAULT VALUES');
    }
    final keys = values.keys.toList();
    final placeholders = List.filled(keys.length, '?').join(', ');
    final sql = 'INSERT INTO $table (${keys.join(', ')}) VALUES ($placeholders)';
    final args = keys.map((k) => values[k]).toList();
    return customInsert(sql, variables: toVariables(args));
  }

  Future<int> updateRows(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    if (values.isEmpty) return 0;
    final keys = values.keys.toList();
    final setClause = keys.map((k) => '$k = ?').join(', ');
    final sb = StringBuffer('UPDATE $table SET $setClause');
    final args = <Object?>[...keys.map((k) => values[k])];
    if (where != null && where.trim().isNotEmpty) {
      sb.write(' WHERE ');
      sb.write(where);
      if (whereArgs != null) args.addAll(whereArgs);
    }
    return customUpdate(
      sb.toString(),
      variables: toVariables(args),
      updateKind: UpdateKind.update,
    );
  }

  Future<int> deleteRows(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final sb = StringBuffer('DELETE FROM $table');
    if (where != null && where.trim().isNotEmpty) {
      sb.write(' WHERE ');
      sb.write(where);
    }
    return customUpdate(
      sb.toString(),
      variables: toVariables(whereArgs),
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> rawUpdate(String sql, [List<Object?>? args]) {
    return customUpdate(
      sql,
      variables: toVariables(args),
      updateKind: UpdateKind.update,
    );
  }

  Future<int> rawDelete(String sql, [List<Object?>? args]) {
    return customUpdate(
      sql,
      variables: toVariables(args),
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> rawInsert(String sql, [List<Object?>? args]) {
    return customInsert(sql, variables: toVariables(args));
  }

  Future<T> runTxn<T>(Future<T> Function(AppDatabase txn) action) {
    return transaction(() => action(this));
  }
}
