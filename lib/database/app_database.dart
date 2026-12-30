//---------------------------------------------------------------------
// Rental Manager — Drift AppDatabase & Legacy Migration Bridge (v53)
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
  static const int currentSchemaVersion = 62;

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
    rawDb.execute('PRAGMA foreign_keys = OFF;');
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
          if (oldV < 53) {
            await _runLegacyUpgrades(oldV);
          }
          if (newV > 53) {
            final stepFrom = oldV < 53 ? 53 : oldV;
            await stepByStep(
              from53To54: (m, schema) async {
                Future<void> safeAddDriftCol(TableInfo<Table, dynamic> table, GeneratedColumn col) async {
                  final tblExists = await rawQuery(
                    "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
                    [table.actualTableName],
                  );
                  if (tblExists.isEmpty) return; // healSchema() will create the table with all v54 columns
                  final cols = await rawQuery('PRAGMA table_info("${table.actualTableName}")');
                  if (cols.any((c) => c['name'] == col.name)) return;
                  await m.addColumn(table, col);
                }

                await safeAddDriftCol(schema.businessInfo, schema.businessInfo.openingCashBalance);
                await safeAddDriftCol(schema.businessInfo, schema.businessInfo.openingBankBalance);
                await safeAddDriftCol(schema.businessInfo, schema.businessInfo.openingBalanceDate);
                await safeAddDriftCol(schema.expenses, schema.expenses.accountType);
                await safeAddDriftCol(schema.expenses, schema.expenses.toAccountType);
                await safeAddDriftCol(schema.expenses, schema.expenses.isReimbursement);
              },
              from54To55: (m, schema) async {
                await m.createTable(schema.creditDebitNotes);
                await m.createTable(schema.noteAllocations);
                await m.createTable(schema.creditDebitNoteItems);
              },
              from55To56: (m, schema) async {
                final tblExists = await rawQuery(
                  "SELECT name FROM sqlite_master WHERE type='table' AND name='expenses'",
                );
                if (tblExists.isNotEmpty) {
                  final expCols = await rawQuery('PRAGMA table_info("expenses")');
                  if (!expCols.any((c) => c['name'] == 'subcategory')) {
                    await m.addColumn(schema.expenses, schema.expenses.subcategory);
                  }
                }
                final itemsExists = await rawQuery(
                  "SELECT name FROM sqlite_master WHERE type='table' AND name='items'",
                );
                if (itemsExists.isNotEmpty) {
                  final itemCols = await rawQuery('PRAGMA table_info("items")');
                  if (!itemCols.any((c) => c['name'] == 'unit')) {
                    await m.addColumn(schema.items, schema.items.unit);
                  }
                }
                await m.createTable(schema.expenseCategories);
              },
              from56To57: (m, schema) async {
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

                await safeAddCol('customers', schema.customers, schema.customers.stateCode);
                await safeAddCol('business_info', schema.businessInfo, schema.businessInfo.stateCode);
              },
              from57To58: (m, schema) async {
                final tblExists = await rawQuery(
                  "SELECT name FROM sqlite_master WHERE type='table' AND name='expenses'",
                );
                if (tblExists.isNotEmpty) {
                  final cols = await rawQuery('PRAGMA table_info("expenses")');
                  if (!cols.any((c) => c['name'] == 'voucherNo')) {
                    await m.addColumn(schema.expenses, schema.expenses.voucherNo);
                  }
                }
              },
              from58To59: (m, schema) async {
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

                await safeAddCol('rentals', schema.rentals, schema.rentals.costBasis);
                await safeAddCol('payment_logs', schema.paymentLogs, schema.paymentLogs.kind);
                await safeAddCol('vendor_payment_logs', schema.vendorPaymentLogs, schema.vendorPaymentLogs.kind);
              },
              from59To60: (m, schema) async {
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

                await safeAddCol('payment_logs', schema.paymentLogs, schema.paymentLogs.notes);
                await safeAddCol('vendor_payment_logs', schema.vendorPaymentLogs, schema.vendorPaymentLogs.notes);
                await safeAddCol('orders', schema.orders, schema.orders.vendorOrderRef);
                await safeAddCol('purchase_orders', schema.purchaseOrders, schema.purchaseOrders.vendorOrderRef);
              },
              from61To62: (m, schema) async {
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

                await safeAddCol('items', schema.items, schema.items.itemType);
                await safeAddCol('items', schema.items, schema.items.rentalTaxCode);
              },
            )(m, stepFrom, newV);
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = OFF;');
          try {
            await customStatement('PRAGMA journal_mode = WAL;');
            await customStatement('PRAGMA synchronous = NORMAL;');
            await customStatement('PRAGMA cache_size = -16000;');
          } catch (_) {}
          await healSchema();
          await _createIndexes();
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
  }

  Future<void> _runLegacyUpgrades(int oldV) async {
    if (oldV < 29) {
      try {
        await execute(
          "CREATE TABLE suppliers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT, email TEXT, address TEXT, taxRegNo TEXT, notes TEXT, joinedDate TEXT)",
        );
        await execute("ALTER TABLE items ADD COLUMN supplierId INTEGER DEFAULT NULL");
      } catch (e, st) {
        debugPrint('Migration v29 error: $e\n$st');
      }
    }

    if (oldV < 30) {
      try {
        await execute(
          "CREATE TABLE purchase_orders(id INTEGER PRIMARY KEY AUTOINCREMENT, supplierId INTEGER, poNumber TEXT, orderDate TEXT, subtotal REAL DEFAULT 0, taxAmount REAL DEFAULT 0, grandTotal REAL DEFAULT 0, amountPaid REAL DEFAULT 0, notes TEXT)",
        );
        await execute(
          "CREATE TABLE purchase_order_items(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER, itemId INTEGER, qty INTEGER, unitCost REAL, lineTotal REAL)",
        );
      } catch (e, st) {
        debugPrint('Migration v30 error: $e\n$st');
      }
    }

    if (oldV < 31) {
      try {
        await execute("ALTER TABLE purchase_orders ADD COLUMN billNumber TEXT DEFAULT ''");
      } catch (e, st) {
        debugPrint('Migration v31 error: $e\n$st');
      }
    }

    if (oldV < 32) {
      try {
        await execute("ALTER TABLE purchase_orders ADD COLUMN isCancelled INTEGER DEFAULT 0");
      } catch (e, st) {
        debugPrint('Migration v32 error: $e\n$st');
      }
    }

    if (oldV < 33) {
      try {
        await execute("CREATE TABLE IF NOT EXISTS sequences(seqKey TEXT PRIMARY KEY, seqValue INTEGER)");
        await execute("CREATE TABLE IF NOT EXISTS expenses(id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, category TEXT NOT NULL, amount REAL NOT NULL, paymentMethod TEXT, vendor TEXT, receiptPath TEXT, notes TEXT)");
        await execute("CREATE TABLE IF NOT EXISTS suppliers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT, email TEXT, address TEXT, taxRegNo TEXT, notes TEXT, joinedDate TEXT)");
        await execute("CREATE TABLE IF NOT EXISTS purchase_orders(id INTEGER PRIMARY KEY AUTOINCREMENT, supplierId INTEGER, poNumber TEXT, billNumber TEXT DEFAULT '', orderDate TEXT, subtotal REAL DEFAULT 0, taxAmount REAL DEFAULT 0, grandTotal REAL DEFAULT 0, amountPaid REAL DEFAULT 0, notes TEXT, isCancelled INTEGER DEFAULT 0)");
        await execute("CREATE TABLE IF NOT EXISTS purchase_order_items(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER, itemId INTEGER, qty INTEGER, unitCost REAL, lineTotal REAL)");
        await execute("CREATE TABLE IF NOT EXISTS vendor_payment_logs(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER NOT NULL, amount REAL NOT NULL, method TEXT NOT NULL, paidAt TEXT NOT NULL)");
        await execute("CREATE TABLE IF NOT EXISTS maintenance_logs(id INTEGER PRIMARY KEY AUTOINCREMENT, itemId INTEGER NOT NULL, description TEXT NOT NULL, cost REAL NOT NULL, logDate TEXT NOT NULL, FOREIGN KEY (itemId) REFERENCES items (id) ON DELETE CASCADE)");

        await _safeAddColumnNoCache("items", "supplierId INTEGER DEFAULT NULL");
        await _safeAddColumnNoCache("purchase_orders", "billNumber TEXT DEFAULT ''");
        await _safeAddColumnNoCache("purchase_orders", "isCancelled INTEGER DEFAULT 0");
        await _safeAddColumnNoCache("rentals", "isCancelled INTEGER DEFAULT 0");
        await _safeAddColumnNoCache("rentals", "invoiceNumber TEXT DEFAULT ''");
        await _safeAddColumnNoCache("rentals", "voidedAt TEXT DEFAULT ''");
        await _safeAddColumnNoCache("orders", "invoiceNumber TEXT DEFAULT ''");
        await _safeAddColumnNoCache("orders", "voidedAt TEXT DEFAULT ''");
        await _safeAddColumnNoCache("customers", "partyType TEXT DEFAULT 'Customer'");
        await _safeAddColumnNoCache("customers", "taxRegNo TEXT DEFAULT ''");

        await _safeAddColumnNoCache("business_info", "taxProfile TEXT DEFAULT 'No Tax'");
        await _safeAddColumnNoCache("business_info", "taxType TEXT DEFAULT 'none'");
        await _safeAddColumnNoCache("business_info", "taxRate REAL DEFAULT 0");
        await _safeAddColumnNoCache("business_info", "taxMode TEXT DEFAULT 'exclusive'");
        await _safeAddColumnNoCache("business_info", "taxRegNo TEXT DEFAULT ''");
        await _safeAddColumnNoCache("business_info", "fyStartMonth INTEGER DEFAULT 4");
      } catch (e, st) {
        debugPrint('Critical Migration v33 error: $e\n$st');
      }
    }

    if (oldV < 34) {
      try {
        await _safeAddColumnNoCache("expenses", "type TEXT DEFAULT 'Expense'");
      } catch (e, st) {
        debugPrint('Migration v34 error: $e\n$st');
      }
    }

    if (oldV < 35) {
      try {
        await _safeAddColumnNoCache("orders", "taxType TEXT DEFAULT 'none'");
        await _safeAddColumnNoCache("orders", "taxRate REAL DEFAULT 0");
        await _safeAddColumnNoCache("orders", "taxMode TEXT DEFAULT 'exclusive'");
        await _safeAddColumnNoCache("orders", "taxRegNo TEXT DEFAULT ''");

        final bizRows = await queryRows('business_info', where: 'id=1');
        if (bizRows.isNotEmpty) {
          final biz = bizRows.first;
          await updateRows(
            'orders',
            {
              'taxType': biz['taxType'] ?? 'none',
              'taxRate': biz['taxRate'] ?? 0.0,
              'taxMode': biz['taxMode'] ?? 'exclusive',
              'taxRegNo': biz['taxRegNo'] ?? '',
            },
            where: "taxType = 'none' OR taxType IS NULL",
          );
        }
      } catch (e, st) {
        debugPrint('Migration v35 error: $e\n$st');
      }
    }

    if (oldV < 36) {
      try {
        await rawUpdate("UPDATE orders SET taxType = 'none', taxRate = 0, taxRegNo = ''");
      } catch (e, st) {
        debugPrint('Migration v36 error: $e\n$st');
      }
    }

    if (oldV < 37) {
      try {
        await rawUpdate('''
          UPDATE rentals 
          SET discount = (
            (qty * rentalRate * MAX(1, CAST(julianday(date(IFNULL(NULLIF(returnDate, ''), date('now', 'localtime')))) - julianday(date(checkoutDate)) AS INTEGER))) 
            + penaltyFee - advanceDeposit - badDebt
          )
          WHERE isSettled = 1 AND isCancelled = 0
        ''');
      } catch (e, st) {
        debugPrint('Migration v37 error: $e\n$st');
      }
    }

    if (oldV < 38) {
      try {
        await _safeAddColumnNoCache("customers", "customerNumber TEXT DEFAULT ''");
        await _safeAddColumnNoCache("suppliers", "vendorNumber TEXT DEFAULT ''");
      } catch (e, st) {
        debugPrint('Migration v38 error: $e\n$st');
      }
    }

    if (oldV < 39) {
      try {
        await _safeAddColumnNoCache("business_info", "logoPath TEXT DEFAULT ''");
        await execute("CREATE TABLE IF NOT EXISTS attachments(id INTEGER PRIMARY KEY AUTOINCREMENT, entityType TEXT NOT NULL, entityId INTEGER NOT NULL, attachmentUuid TEXT NOT NULL, storedRelPath TEXT NOT NULL, originalName TEXT NOT NULL, mimeType TEXT DEFAULT '', byteSize INTEGER DEFAULT 0, sha256 TEXT DEFAULT '', notes TEXT DEFAULT '', createdAt TEXT NOT NULL)");
        await execute("CREATE INDEX IF NOT EXISTS idx_attachments_entity ON attachments(entityType, entityId)");
      } catch (e, st) {
        debugPrint('Migration v39 error: $e\n$st');
      }
    }

    if (oldV < 40) {
      try {
        await _safeAddColumnNoCache("items", "defaultTaxRate REAL DEFAULT NULL");
        await _safeAddColumnNoCache("items", "taxCode TEXT DEFAULT ''");
        await _safeAddColumnNoCache("items", "billingUnit TEXT DEFAULT 'day'");

        await _safeAddColumnNoCache("rentals", "taxRate REAL DEFAULT NULL");
        await _safeAddColumnNoCache("rentals", "taxType TEXT DEFAULT ''");
        await _safeAddColumnNoCache("rentals", "taxMode TEXT DEFAULT ''");
        await _safeAddColumnNoCache("rentals", "taxCode TEXT DEFAULT ''");
        await _safeAddColumnNoCache("rentals", "billingUnit TEXT DEFAULT 'day'");

        await _safeAddColumnNoCache("purchase_orders", "taxType TEXT DEFAULT 'none'");
        await _safeAddColumnNoCache("purchase_orders", "taxMode TEXT DEFAULT 'exclusive'");
        await _safeAddColumnNoCache("purchase_order_items", "taxRate REAL DEFAULT 0");
        await _safeAddColumnNoCache("purchase_order_items", "taxAmount REAL DEFAULT 0");
        await _safeAddColumnNoCache("purchase_order_items", "taxCode TEXT DEFAULT ''");
      } catch (e, st) {
        debugPrint('Migration v40 error: $e\n$st');
      }
    }

    if (oldV < 41) {
      try {
        await _safeAddColumnNoCache("purchase_orders", "isReceived INTEGER DEFAULT 1");
        await _safeAddColumnNoCache("purchase_orders", "receivedDate TEXT DEFAULT ''");
        await _safeAddColumnNoCache("purchase_order_items", "receivedQty INTEGER DEFAULT 0");
        await rawUpdate(
          "UPDATE purchase_order_items SET receivedQty = qty WHERE poId IN (SELECT id FROM purchase_orders WHERE COALESCE(isReceived, 1) = 1)",
        );
      } catch (e, st) {
        debugPrint('Migration v41 error: $e\n$st');
      }
    }

    if (oldV < 42) {
      try {
        await _safeAddColumnNoCache("business_info", "countryCode TEXT DEFAULT 'IN'");
        await _safeAddColumnNoCache("business_info", "currencySymbol TEXT DEFAULT ''");
        await _safeAddColumnNoCache("business_info", "bankName TEXT DEFAULT ''");
        await _safeAddColumnNoCache("business_info", "bankAccountName TEXT DEFAULT ''");
        await _safeAddColumnNoCache("business_info", "bankAccountNo TEXT DEFAULT ''");
        await _safeAddColumnNoCache("business_info", "bankCode TEXT DEFAULT ''");
        await _safeAddColumnNoCache("business_info", "bankExtra TEXT DEFAULT ''");
        await _safeAddColumnNoCache("business_info", "paymentLink TEXT DEFAULT ''");
      } catch (e, st) {
        debugPrint('Migration v42 error: $e\n$st');
      }
    }

    if (oldV < 43) {
      try {
        await ensureVendorPaymentLogsTableExists();
        await _safeAddColumnNoCache("payment_logs", "batchId TEXT DEFAULT ''");
        await _safeAddColumnNoCache("payment_logs", "referenceNo TEXT DEFAULT ''");
        await _safeAddColumnNoCache("vendor_payment_logs", "batchId TEXT DEFAULT ''");
        await _safeAddColumnNoCache("vendor_payment_logs", "referenceNo TEXT DEFAULT ''");
      } catch (e, st) {
        debugPrint('Migration v43 error: $e\n$st');
      }
    }

    if (oldV < 44) {
      try {
        await _safeAddColumnNoCache("items", "defaultRentalRate REAL DEFAULT NULL");
        await _safeAddColumnNoCache("rentals", "expectedReturnDate TEXT DEFAULT ''");
      } catch (e, st) {
        debugPrint('Migration v44 error: $e\n$st');
      }
    }

    if (oldV < 45) {
      try {
        await execute("ALTER TABLE purchase_orders ADD COLUMN expectedDeliveryDate TEXT DEFAULT ''");
      } catch (_) {}
    }

    if (oldV < 46) {
      try {
        await _safeAddColumnNoCache("customers", "bankName TEXT DEFAULT ''");
        await _safeAddColumnNoCache("customers", "bankAccountName TEXT DEFAULT ''");
        await _safeAddColumnNoCache("customers", "bankAccountNo TEXT DEFAULT ''");
        await _safeAddColumnNoCache("customers", "bankCode TEXT DEFAULT ''");
        await _safeAddColumnNoCache("customers", "bankExtra TEXT DEFAULT ''");
        await _safeAddColumnNoCache("customers", "upiId TEXT DEFAULT ''");
        await _safeAddColumnNoCache("customers", "upiName TEXT DEFAULT ''");
        await _safeAddColumnNoCache("customers", "paymentLink TEXT DEFAULT ''");
      } catch (e, st) {
        debugPrint('Migration v46 error: $e\n$st');
      }
    }

    if (oldV < 47) {
      try {
        await execute("ALTER TABLE purchase_order_items ADD COLUMN receivedDate TEXT DEFAULT ''");
      } catch (_) {}
      try {
        await migrateSplitPoItems(wrapTransaction: false);
      } catch (e, st) {
        debugPrint('Migration v47 error: $e\n$st');
      }
    }

    if (oldV < 48) {
      try {
        await execute("ALTER TABLE orders ADD COLUMN customerRefNo TEXT DEFAULT ''");
      } catch (_) {}
    }

    if (oldV < 49) {
      try {
        await execute("ALTER TABLE payment_logs ADD COLUMN discount REAL DEFAULT 0");
      } catch (_) {}
      try {
        await execute("ALTER TABLE vendor_payment_logs ADD COLUMN discount REAL DEFAULT 0");
      } catch (_) {}
    }

    if (oldV < 51) {
      try {
        await execute("ALTER TABLE rentals ADD COLUMN roundOff REAL DEFAULT 0");
      } catch (_) {}
      try {
        await execute("ALTER TABLE purchase_orders ADD COLUMN roundOff REAL DEFAULT 0");
      } catch (_) {}
      try {
        await execute("ALTER TABLE payment_logs ADD COLUMN roundOff REAL DEFAULT 0");
      } catch (_) {}
      try {
        await execute("ALTER TABLE vendor_payment_logs ADD COLUMN roundOff REAL DEFAULT 0");
      } catch (_) {}
    }

    if (oldV < 52) {
      try {
        await execute("ALTER TABLE items ADD COLUMN defaultSalePrice REAL DEFAULT NULL");
      } catch (_) {}
      try {
        await execute("ALTER TABLE orders ADD COLUMN orderType TEXT DEFAULT 'rental'");
      } catch (_) {}
      try {
        await execute("ALTER TABLE rentals ADD COLUMN orderType TEXT DEFAULT 'rental'");
      } catch (_) {}
      try {
        await execute("ALTER TABLE purchase_orders ADD COLUMN orderType TEXT DEFAULT 'purchase'");
      } catch (_) {}
      try {
        await execute("ALTER TABLE purchase_order_items ADD COLUMN billingUnit TEXT DEFAULT 'day'");
      } catch (_) {}
    }

    if (oldV < 53) {
      try {
        await execute("ALTER TABLE rentals ADD COLUMN deduction REAL DEFAULT 0");
      } catch (_) {}
    }
  }

  Future<void> _safeAddColumnNoCache(String table, String definition) async {
    try {
      await execute("ALTER TABLE $table ADD COLUMN $definition");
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
        roundOff REAL DEFAULT 0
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

  Future<void> migrateSplitPoItems({bool wrapTransaction = true}) async {
    Future<void> body() async {
      final legacyPartial = await rawQuery('''
        SELECT poi.*, po.receivedDate AS poReceivedDate, po.orderDate AS poOrderDate
        FROM purchase_order_items poi
        JOIN purchase_orders po ON po.id = poi.poId
        WHERE (COALESCE(poi.receivedQty, 0) + COALESCE(poi.damagedQty, 0)) > 0
          AND (COALESCE(poi.receivedQty, 0) + COALESCE(poi.damagedQty, 0)) < COALESCE(poi.qty, 0)
      ''');

      for (final row in legacyPartial) {
        final rowId = row['id'] as int;
        final qty = row['qty'] as int? ?? 0;
        final rec = row['receivedQty'] as int? ?? 0;
        final dmg = row['damagedQty'] as int? ?? 0;
        final doneQty = rec + dmg;
        final remQty = qty - doneQty;
        if (doneQty <= 0 || remQty <= 0) continue;

        final lineTotal = (row['lineTotal'] as num?)?.toDouble() ?? 0.0;
        final taxAmount = (row['taxAmount'] as num?)?.toDouble() ?? 0.0;
        final recLineTotal = qty > 0
            ? double.parse((lineTotal * doneQty / qty).toStringAsFixed(2))
            : 0.0;
        final remLineTotal = double.parse((lineTotal - recLineTotal).toStringAsFixed(2));
        final recTaxAmount = qty > 0
            ? double.parse((taxAmount * doneQty / qty).toStringAsFixed(2))
            : 0.0;
        final remTaxAmount = double.parse((taxAmount - recTaxAmount).toStringAsFixed(2));

        final lineRecDate = (row['receivedDate'] as String? ?? '').trim();
        final poRecDate = (row['poReceivedDate'] as String? ?? '').trim();
        final poOrdDate = (row['poOrderDate'] as String? ?? '').trim();
        final effRecDate = lineRecDate.isNotEmpty
            ? lineRecDate
            : (poRecDate.isNotEmpty ? poRecDate : poOrdDate);

        await insertRow('purchase_order_items', {
          'poId': row['poId'],
          'itemId': row['itemId'],
          'qty': doneQty,
          'receivedQty': rec,
          'damagedQty': dmg,
          'unitCost': row['unitCost'],
          'lineTotal': recLineTotal,
          'taxRate': row['taxRate'] ?? 0.0,
          'taxAmount': recTaxAmount,
          'taxCode': row['taxCode'] ?? '',
          'receivedDate': effRecDate,
        });

        await updateRows(
          'purchase_order_items',
          {
            'qty': remQty,
            'receivedQty': 0,
            'damagedQty': 0,
            'lineTotal': remLineTotal,
            'taxAmount': remTaxAmount,
            'receivedDate': '',
          },
          where: 'id = ?',
          whereArgs: [rowId],
        );
      }

      await rawUpdate('''
        UPDATE purchase_order_items
        SET receivedDate = COALESCE(
          (SELECT CASE WHEN COALESCE(receivedDate, '') != '' THEN receivedDate ELSE orderDate END FROM purchase_orders WHERE id = purchase_order_items.poId),
          ''
        )
        WHERE COALESCE(receivedDate, '') = ''
          AND (
            (COALESCE(receivedQty, 0) + COALESCE(damagedQty, 0)) >= COALESCE(qty, 0)
            OR poId IN (SELECT id FROM purchase_orders WHERE COALESCE(isReceived, 1) = 1)
          )
      ''');
    }

    if (wrapTransaction) {
      await transaction(() => body());
    } else {
      await body();
    }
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

    await execute("CREATE TABLE IF NOT EXISTS sequences(seqKey TEXT PRIMARY KEY, seqValue INTEGER)");
    await execute("CREATE TABLE IF NOT EXISTS expenses(id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, category TEXT NOT NULL, amount REAL NOT NULL, paymentMethod TEXT, vendor TEXT, receiptPath TEXT, notes TEXT, type TEXT DEFAULT 'Expense')");
    await execute("CREATE TABLE IF NOT EXISTS suppliers(id INTEGER PRIMARY KEY AUTOINCREMENT, vendorNumber TEXT DEFAULT '', name TEXT NOT NULL, phone TEXT, email TEXT, address TEXT, taxRegNo TEXT, notes TEXT, joinedDate TEXT)");
    await execute("CREATE TABLE IF NOT EXISTS purchase_orders(id INTEGER PRIMARY KEY AUTOINCREMENT, supplierId INTEGER, poNumber TEXT, billNumber TEXT DEFAULT '', orderDate TEXT, receivedDate TEXT DEFAULT '', expectedDeliveryDate TEXT DEFAULT '', isReceived INTEGER DEFAULT 1, subtotal REAL DEFAULT 0, taxAmount REAL DEFAULT 0, discount REAL DEFAULT 0, penaltyFee REAL DEFAULT 0, grandTotal REAL DEFAULT 0, amountPaid REAL DEFAULT 0, notes TEXT, isCancelled INTEGER DEFAULT 0, taxType TEXT DEFAULT 'none', taxMode TEXT DEFAULT 'exclusive')");
    await execute("CREATE TABLE IF NOT EXISTS purchase_order_items(id INTEGER PRIMARY KEY AUTOINCREMENT, poId INTEGER, itemId INTEGER, qty INTEGER, receivedQty INTEGER DEFAULT 0, damagedQty INTEGER DEFAULT 0, unitCost REAL, lineTotal REAL, taxRate REAL DEFAULT 0, taxAmount REAL DEFAULT 0, taxCode TEXT DEFAULT '', receivedDate TEXT DEFAULT '')");
    await ensureVendorPaymentLogsTableExists();
    await ensureMaintenanceTableExists();
    await execute("CREATE TABLE IF NOT EXISTS attachments(id INTEGER PRIMARY KEY AUTOINCREMENT, entityType TEXT NOT NULL, entityId INTEGER NOT NULL, attachmentUuid TEXT NOT NULL, storedRelPath TEXT NOT NULL, originalName TEXT NOT NULL, mimeType TEXT DEFAULT '', byteSize INTEGER DEFAULT 0, sha256 TEXT DEFAULT '', notes TEXT DEFAULT '', createdAt TEXT NOT NULL)");

    await safeAddColumn("items", "supplierId INTEGER DEFAULT NULL");
    await safeAddColumn("items", "defaultTaxRate REAL DEFAULT NULL");
    await safeAddColumn("items", "taxCode TEXT DEFAULT ''");
    await safeAddColumn("items", "billingUnit TEXT DEFAULT 'day'");
    await safeAddColumn("items", "unit TEXT DEFAULT ''");
    await safeAddColumn("items", "defaultRentalRate REAL DEFAULT NULL");
    await safeAddColumn("items", "defaultSalePrice REAL DEFAULT NULL");

    await safeAddColumn("customers", "customerNumber TEXT DEFAULT ''");
    await safeAddColumn("customers", "phone2 TEXT DEFAULT ''");
    await safeAddColumn("customers", "partyType TEXT DEFAULT 'Customer'");
    await safeAddColumn("customers", "taxRegNo TEXT DEFAULT ''");
    await safeAddColumn("customers", "stateCode TEXT DEFAULT ''");
    await safeAddColumn("customers", "isBlacklisted INTEGER DEFAULT 0");
    await safeAddColumn("customers", "bankName TEXT DEFAULT ''");
    await safeAddColumn("customers", "bankAccountName TEXT DEFAULT ''");
    await safeAddColumn("customers", "bankAccountNo TEXT DEFAULT ''");
    await safeAddColumn("customers", "bankCode TEXT DEFAULT ''");
    await safeAddColumn("customers", "bankExtra TEXT DEFAULT ''");
    await safeAddColumn("customers", "upiId TEXT DEFAULT ''");
    await safeAddColumn("customers", "upiName TEXT DEFAULT ''");
    await safeAddColumn("customers", "paymentLink TEXT DEFAULT ''");
    await safeAddColumn("customers", "paymentTermDays INTEGER DEFAULT NULL");

    await safeAddColumn("suppliers", "vendorNumber TEXT DEFAULT ''");
    await safeAddColumn("suppliers", "taxRegNo TEXT DEFAULT ''");

    await safeAddColumn("rentals", "phone2 TEXT DEFAULT ''");
    await safeAddColumn("rentals", "isCancelled INTEGER DEFAULT 0");
    await safeAddColumn("rentals", "invoiceNumber TEXT DEFAULT ''");
    await safeAddColumn("rentals", "voidedAt TEXT DEFAULT ''");
    await safeAddColumn("rentals", "taxRate REAL DEFAULT NULL");
    await safeAddColumn("rentals", "taxType TEXT DEFAULT ''");
    await safeAddColumn("rentals", "taxMode TEXT DEFAULT ''");
    await safeAddColumn("rentals", "taxCode TEXT DEFAULT ''");
    await safeAddColumn("rentals", "billingUnit TEXT DEFAULT 'day'");
    await safeAddColumn("rentals", "expectedReturnDate TEXT DEFAULT ''");
    await safeAddColumn("rentals", "roundOff REAL DEFAULT 0");
    await safeAddColumn("rentals", "orderType TEXT DEFAULT 'rental'");
    await safeAddColumn("rentals", "deduction REAL DEFAULT 0");
    await safeAddColumn("rentals", "costBasis REAL DEFAULT 0");

    await safeAddColumn("orders", "proformaNumber TEXT DEFAULT ''");
    await safeAddColumn("orders", "invoiceNumber TEXT DEFAULT ''");
    await safeAddColumn("orders", "customerRefNo TEXT DEFAULT ''");
    await safeAddColumn("orders", "paymentTermDays INTEGER DEFAULT NULL");
    await safeAddColumn("orders", "dueDate TEXT DEFAULT ''");
    await safeAddColumn("orders", "voidedAt TEXT DEFAULT ''");
    await safeAddColumn("orders", "taxType TEXT DEFAULT 'none'");
    await safeAddColumn("orders", "taxRate REAL DEFAULT 0");
    await safeAddColumn("orders", "taxMode TEXT DEFAULT 'exclusive'");
    await safeAddColumn("orders", "taxRegNo TEXT DEFAULT ''");
    await safeAddColumn("orders", "orderType TEXT DEFAULT 'rental'");

    await safeAddColumn("purchase_orders", "billNumber TEXT DEFAULT ''");
    await safeAddColumn("purchase_orders", "receivedDate TEXT DEFAULT ''");
    await safeAddColumn("purchase_orders", "expectedDeliveryDate TEXT DEFAULT ''");
    await safeAddColumn("purchase_orders", "paymentTermDays INTEGER DEFAULT NULL");
    await safeAddColumn("purchase_orders", "dueDate TEXT DEFAULT ''");
    await safeAddColumn("purchase_orders", "isReceived INTEGER DEFAULT 1");
    await safeAddColumn("purchase_orders", "discount REAL DEFAULT 0");
    await safeAddColumn("purchase_orders", "penaltyFee REAL DEFAULT 0");
    await safeAddColumn("purchase_orders", "roundOff REAL DEFAULT 0");
    await safeAddColumn("purchase_orders", "isCancelled INTEGER DEFAULT 0");
    await safeAddColumn("purchase_orders", "taxType TEXT DEFAULT 'none'");
    await safeAddColumn("purchase_orders", "taxMode TEXT DEFAULT 'exclusive'");
    await safeAddColumn("purchase_orders", "orderType TEXT DEFAULT 'purchase'");

    await safeAddColumn("purchase_order_items", "receivedQty INTEGER DEFAULT 0");
    await safeAddColumn("purchase_order_items", "damagedQty INTEGER DEFAULT 0");
    await safeAddColumn("purchase_order_items", "taxRate REAL DEFAULT 0");
    await safeAddColumn("purchase_order_items", "taxAmount REAL DEFAULT 0");
    await safeAddColumn("purchase_order_items", "taxCode TEXT DEFAULT ''");
    await safeAddColumn("purchase_order_items", "receivedDate TEXT DEFAULT ''");
    await safeAddColumn("purchase_order_items", "billingUnit TEXT DEFAULT 'day'");

    try {
      await rawUpdate(
        "UPDATE purchase_order_items SET receivedQty = qty WHERE COALESCE(receivedQty, 0) = 0 AND COALESCE(damagedQty, 0) = 0 AND poId IN (SELECT id FROM purchase_orders WHERE COALESCE(isReceived, 1) = 1)",
      );
      await migrateSplitPoItems(wrapTransaction: false);
    } catch (_) {}

    await safeAddColumn("business_info", "phone2 TEXT DEFAULT ''");
    await safeAddColumn("business_info", "taxProfile TEXT DEFAULT 'No Tax'");
    await safeAddColumn("business_info", "taxType TEXT DEFAULT 'none'");
    await safeAddColumn("business_info", "taxRate REAL DEFAULT 0");
    await safeAddColumn("business_info", "taxMode TEXT DEFAULT 'exclusive'");
    await safeAddColumn("business_info", "taxRegNo TEXT DEFAULT ''");
    await safeAddColumn("business_info", "stateCode TEXT DEFAULT ''");
    await safeAddColumn("business_info", "fyStartMonth INTEGER DEFAULT 4");
    await safeAddColumn("business_info", "logoPath TEXT DEFAULT ''");
    await safeAddColumn("business_info", "countryCode TEXT DEFAULT 'IN'");
    await safeAddColumn("business_info", "currencySymbol TEXT DEFAULT ''");
    await safeAddColumn("business_info", "bankName TEXT DEFAULT ''");
    await safeAddColumn("business_info", "bankAccountName TEXT DEFAULT ''");
    await safeAddColumn("business_info", "bankAccountNo TEXT DEFAULT ''");
    await safeAddColumn("business_info", "bankCode TEXT DEFAULT ''");
    await safeAddColumn("business_info", "bankExtra TEXT DEFAULT ''");
    await safeAddColumn("business_info", "paymentLink TEXT DEFAULT ''");
    await safeAddColumn("business_info", "openingCashBalance REAL DEFAULT 0");
    await safeAddColumn("business_info", "openingBankBalance REAL DEFAULT 0");
    await safeAddColumn("business_info", "openingBalanceDate TEXT DEFAULT ''");

    await safeAddColumn("expenses", "type TEXT DEFAULT 'Expense'");
    await safeAddColumn("expenses", "subcategory TEXT DEFAULT ''");
    await safeAddColumn("expenses", "accountType TEXT DEFAULT ''");
    await safeAddColumn("expenses", "toAccountType TEXT DEFAULT ''");
    await safeAddColumn("expenses", "isReimbursement INTEGER DEFAULT 0");
    await safeAddColumn("expenses", "voucherNo TEXT DEFAULT ''");

    await safeAddColumn("payment_logs", "batchId TEXT DEFAULT ''");
    await safeAddColumn("payment_logs", "referenceNo TEXT DEFAULT ''");
    await safeAddColumn("payment_logs", "discount REAL DEFAULT 0");
    await safeAddColumn("payment_logs", "roundOff REAL DEFAULT 0");
    await safeAddColumn("payment_logs", "isRecovery INTEGER DEFAULT 0");
    await safeAddColumn("payment_logs", "kind TEXT DEFAULT 'payment'");
    await safeAddColumn("vendor_payment_logs", "batchId TEXT DEFAULT ''");
    await safeAddColumn("vendor_payment_logs", "referenceNo TEXT DEFAULT ''");
    await safeAddColumn("vendor_payment_logs", "discount REAL DEFAULT 0");
    await safeAddColumn("vendor_payment_logs", "roundOff REAL DEFAULT 0");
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
        openingBalance REAL DEFAULT 0,
        isActive INTEGER DEFAULT 1,
        notes TEXT DEFAULT ''
      )
    ''');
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
