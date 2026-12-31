//---------------------------------------------------------------------
// Rental Manager — Drift Schema Tables (v53 Parity)
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:drift/drift.dart';

/// Inventory assets & stock catalog.
class Items extends Table {
  @override
  String get tableName => 'items';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get category =>
      text().nullable().withDefault(const Constant('General'))();
  IntColumn get total => integer().withDefault(const Constant(0))();
  IntColumn get rented =>
      integer().nullable().withDefault(const Constant(0))();
  IntColumn get lostQty =>
      integer().named('lostQty').nullable().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable().withDefault(const Constant(''))();
  RealColumn get purchasePrice =>
      real().named('purchasePrice').nullable().withDefault(const Constant(0.0))();
  TextColumn get purchaseDate =>
      text().named('purchaseDate').nullable().withDefault(const Constant(''))();
  IntColumn get expectedLifeMonths =>
      integer().named('expectedLifeMonths').nullable().withDefault(const Constant(0))();
  IntColumn get supplierId => integer().named('supplierId').nullable()();
  RealColumn get defaultTaxRate => real().named('defaultTaxRate').nullable()();
  TextColumn get taxCode =>
      text().named('taxCode').nullable().withDefault(const Constant(''))();
  TextColumn get billingUnit =>
      text().named('billingUnit').nullable().withDefault(const Constant('day'))();
  TextColumn get unit =>
      text().named('unit').nullable().withDefault(const Constant(''))();
  RealColumn get defaultRentalRate =>
      real().named('defaultRentalRate').nullable()();
  RealColumn get defaultSalePrice =>
      real().named('defaultSalePrice').nullable()();
  IntColumn get underRepairQty =>
      integer().named('underRepairQty').nullable().withDefault(const Constant(0))();
  IntColumn get trackSerials =>
      integer().named('trackSerials').nullable().withDefault(const Constant(0))();
  TextColumn get itemType =>
      text().named('itemType').nullable().withDefault(const Constant('goods'))();
  TextColumn get rentalTaxCode =>
      text().named('rentalTaxCode').nullable().withDefault(const Constant(''))();
}

/// Customer rental & direct sale order line items.
class Rentals extends Table {
  @override
  String get tableName => 'rentals';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemId => integer().named('itemId').nullable()();
  IntColumn get orderId => integer().named('orderId').nullable()();
  IntColumn get customerId => integer().named('customerId').nullable()();
  TextColumn get contractor => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get phone2 => text().nullable().withDefault(const Constant(''))();
  TextColumn get address => text().nullable()();
  RealColumn get advanceDeposit =>
      real().named('advanceDeposit').nullable().withDefault(const Constant(0.0))();
  RealColumn get discount =>
      real().nullable().withDefault(const Constant(0.0))();
  RealColumn get roundOff =>
      real().named('roundOff').nullable().withDefault(const Constant(0.0))();
  RealColumn get badDebt =>
      real().named('badDebt').nullable().withDefault(const Constant(0.0))();
  IntColumn get qty => integer().nullable()();
  TextColumn get checkoutDate => text().named('checkoutDate').nullable()();
  RealColumn get rentalRate =>
      real().named('rentalRate').nullable().withDefault(const Constant(0.0))();
  IntColumn get returned =>
      integer().nullable().withDefault(const Constant(0))();
  TextColumn get returnDate => text().named('returnDate').nullable()();
  TextColumn get notes => text().nullable().withDefault(const Constant(''))();
  IntColumn get isSettled =>
      integer().named('isSettled').nullable().withDefault(const Constant(0))();
  TextColumn get paymentMethod =>
      text().named('paymentMethod').nullable().withDefault(const Constant(''))();
  RealColumn get penaltyFee =>
      real().named('penaltyFee').nullable().withDefault(const Constant(0.0))();
  IntColumn get damagedQty =>
      integer().named('damagedQty').nullable().withDefault(const Constant(0))();
  RealColumn get deduction =>
      real().nullable().withDefault(const Constant(0.0))();
  IntColumn get isCancelled =>
      integer().named('isCancelled').nullable().withDefault(const Constant(0))();
  TextColumn get invoiceNumber =>
      text().named('invoiceNumber').nullable().withDefault(const Constant(''))();
  TextColumn get voidedAt =>
      text().named('voidedAt').nullable().withDefault(const Constant(''))();
  RealColumn get taxRate => real().named('taxRate').nullable()();
  TextColumn get taxType =>
      text().named('taxType').nullable().withDefault(const Constant(''))();
  TextColumn get taxMode =>
      text().named('taxMode').nullable().withDefault(const Constant(''))();
  TextColumn get taxCode =>
      text().named('taxCode').nullable().withDefault(const Constant(''))();
  TextColumn get billingUnit =>
      text().named('billingUnit').nullable().withDefault(const Constant('day'))();
  TextColumn get expectedReturnDate =>
      text().named('expectedReturnDate').nullable().withDefault(const Constant(''))();
  TextColumn get orderType =>
      text().named('orderType').nullable().withDefault(const Constant('rental'))();
  RealColumn get costBasis =>
      real().named('costBasis').nullable().withDefault(const Constant(0.0))();
}

/// Unified Customers & Suppliers directory.
class Customers extends Table {
  @override
  String get tableName => 'customers';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get customerNumber =>
      text().named('customerNumber').nullable().withDefault(const Constant(''))();
  TextColumn get name => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get phone2 => text().nullable().withDefault(const Constant(''))();
  TextColumn get email => text().nullable().withDefault(const Constant(''))();
  TextColumn get address => text().nullable()();
  TextColumn get notes => text().nullable().withDefault(const Constant(''))();
  TextColumn get joinedDate =>
      text().named('joinedDate').nullable().withDefault(const Constant(''))();
  IntColumn get isBlacklisted =>
      integer().named('isBlacklisted').nullable().withDefault(const Constant(0))();
  TextColumn get partyType =>
      text().named('partyType').nullable().withDefault(const Constant('Customer'))();
  TextColumn get taxRegNo =>
      text().named('taxRegNo').nullable().withDefault(const Constant(''))();
  TextColumn get stateCode =>
      text().named('stateCode').nullable().withDefault(const Constant(''))();
  TextColumn get bankName =>
      text().named('bankName').nullable().withDefault(const Constant(''))();
  TextColumn get bankAccountName =>
      text().named('bankAccountName').nullable().withDefault(const Constant(''))();
  TextColumn get bankAccountNo =>
      text().named('bankAccountNo').nullable().withDefault(const Constant(''))();
  TextColumn get bankCode =>
      text().named('bankCode').nullable().withDefault(const Constant(''))();
  TextColumn get bankExtra =>
      text().named('bankExtra').nullable().withDefault(const Constant(''))();
  TextColumn get upiId =>
      text().named('upiId').nullable().withDefault(const Constant(''))();
  TextColumn get upiName =>
      text().named('upiName').nullable().withDefault(const Constant(''))();
  TextColumn get paymentLink =>
      text().named('paymentLink').nullable().withDefault(const Constant(''))();
  IntColumn get paymentTermDays =>
      integer().named('paymentTermDays').nullable()();
  IntColumn get taxExempt =>
      integer().named('taxExempt').nullable().withDefault(const Constant(0))();
  TextColumn get exemptionCertNo =>
      text().named('exemptionCertNo').nullable().withDefault(const Constant(''))();
}

/// Customer order headers (Proforma / Final Invoice & frozen tax snapshot).
class Orders extends Table {
  @override
  String get tableName => 'orders';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId => integer().named('customerId').nullable()();
  TextColumn get customerName => text().named('customerName').nullable()();
  TextColumn get createdDate => text().named('createdDate').nullable()();
  TextColumn get proformaNumber =>
      text().named('proformaNumber').nullable().withDefault(const Constant(''))();
  TextColumn get invoiceNumber =>
      text().named('invoiceNumber').nullable().withDefault(const Constant(''))();
  TextColumn get customerRefNo =>
      text().named('customerRefNo').nullable().withDefault(const Constant(''))();
  TextColumn get voidedAt =>
      text().named('voidedAt').nullable().withDefault(const Constant(''))();
  TextColumn get taxType =>
      text().named('taxType').nullable().withDefault(const Constant('none'))();
  RealColumn get taxRate =>
      real().named('taxRate').nullable().withDefault(const Constant(0.0))();
  TextColumn get taxMode =>
      text().named('taxMode').nullable().withDefault(const Constant('exclusive'))();
  TextColumn get taxRegNo =>
      text().named('taxRegNo').nullable().withDefault(const Constant(''))();
  IntColumn get paymentTermDays =>
      integer().named('paymentTermDays').nullable()();
  TextColumn get dueDate =>
      text().named('dueDate').nullable().withDefault(const Constant(''))();
  TextColumn get orderType =>
      text().named('orderType').nullable().withDefault(const Constant('rental'))();
  IntColumn get isReverseCharge =>
      integer().named('isReverseCharge').nullable().withDefault(const Constant(0))();
  TextColumn get vendorOrderRef =>
      text().named('vendorOrderRef').nullable().withDefault(const Constant(''))();
}

/// Customer (A/R) payment & bad-debt recovery logs.
class PaymentLogs extends Table {
  @override
  String get tableName => 'payment_logs';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get orderId => integer().named('orderId').nullable()();
  IntColumn get fallbackRentalId =>
      integer().named('fallbackRentalId').nullable()();
  RealColumn get amount => real()();
  TextColumn get method => text().nullable().withDefault(const Constant(''))();
  TextColumn get paidAt =>
      text().named('paidAt').nullable().withDefault(const Constant(''))();
  IntColumn get isCleared =>
      integer().named('isCleared').nullable().withDefault(const Constant(0))();
  TextColumn get batchId =>
      text().named('batchId').nullable().withDefault(const Constant(''))();
  TextColumn get referenceNo =>
      text().named('referenceNo').nullable().withDefault(const Constant(''))();
  RealColumn get discount =>
      real().nullable().withDefault(const Constant(0.0))();
  RealColumn get roundOff =>
      real().named('roundOff').nullable().withDefault(const Constant(0.0))();
  IntColumn get isRecovery =>
      integer().named('isRecovery').nullable().withDefault(const Constant(0))();
  TextColumn get kind =>
      text().named('kind').nullable().withDefault(const Constant('payment'))();
  IntColumn get cashAccountId => integer().named('cashAccountId').nullable()();
  TextColumn get notes => text().nullable().withDefault(const Constant(''))();
}

/// Vendor (A/P) payment logs linked to purchase_orders.
class VendorPaymentLogs extends Table {
  @override
  String get tableName => 'vendor_payment_logs';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get poId => integer().named('poId')();
  RealColumn get amount => real()();
  TextColumn get method => text()();
  TextColumn get paidAt => text().named('paidAt')();
  TextColumn get batchId =>
      text().named('batchId').nullable().withDefault(const Constant(''))();
  TextColumn get referenceNo =>
      text().named('referenceNo').nullable().withDefault(const Constant(''))();
  RealColumn get discount =>
      real().nullable().withDefault(const Constant(0.0))();
  RealColumn get roundOff =>
      real().named('roundOff').nullable().withDefault(const Constant(0.0))();
  TextColumn get kind =>
      text().named('kind').nullable().withDefault(const Constant('payment'))();
  IntColumn get isCleared =>
      integer().named('isCleared').nullable().withDefault(const Constant(0))();
  IntColumn get cashAccountId => integer().named('cashAccountId').nullable()();
  TextColumn get notes => text().nullable().withDefault(const Constant(''))();
}

/// Company profile, tax config, currency & payment details (singleton id = 1).
class BusinessInfos extends Table {
  @override
  String get tableName => 'business_info';

  @override
  Set<Column> get primaryKey => {id};

  IntColumn get id => integer()();
  TextColumn get name => text().nullable().withDefault(const Constant(''))();
  TextColumn get phone => text().nullable().withDefault(const Constant(''))();
  TextColumn get phone2 => text().nullable().withDefault(const Constant(''))();
  TextColumn get email => text().nullable().withDefault(const Constant(''))();
  TextColumn get address => text().nullable().withDefault(const Constant(''))();
  TextColumn get upiId =>
      text().named('upiId').nullable().withDefault(const Constant(''))();
  TextColumn get upiName =>
      text().named('upiName').nullable().withDefault(const Constant(''))();
  TextColumn get taxProfile =>
      text().named('taxProfile').nullable().withDefault(const Constant('No Tax'))();
  TextColumn get taxType =>
      text().named('taxType').nullable().withDefault(const Constant('none'))();
  RealColumn get taxRate =>
      real().named('taxRate').nullable().withDefault(const Constant(0.0))();
  TextColumn get taxMode =>
      text().named('taxMode').nullable().withDefault(const Constant('exclusive'))();
  TextColumn get taxRegNo =>
      text().named('taxRegNo').nullable().withDefault(const Constant(''))();
  TextColumn get stateCode =>
      text().named('stateCode').nullable().withDefault(const Constant(''))();
  IntColumn get fyStartMonth =>
      integer().named('fyStartMonth').nullable().withDefault(const Constant(4))();
  TextColumn get logoPath =>
      text().named('logoPath').nullable().withDefault(const Constant(''))();
  TextColumn get countryCode =>
      text().named('countryCode').nullable().withDefault(const Constant('IN'))();
  TextColumn get currencySymbol =>
      text().named('currencySymbol').nullable().withDefault(const Constant('\u20B9'))();
  TextColumn get bankName =>
      text().named('bankName').nullable().withDefault(const Constant(''))();
  TextColumn get bankAccountName =>
      text().named('bankAccountName').nullable().withDefault(const Constant(''))();
  TextColumn get bankAccountNo =>
      text().named('bankAccountNo').nullable().withDefault(const Constant(''))();
  TextColumn get bankCode =>
      text().named('bankCode').nullable().withDefault(const Constant(''))();
  TextColumn get bankExtra =>
      text().named('bankExtra').nullable().withDefault(const Constant(''))();
  TextColumn get paymentLink =>
      text().named('paymentLink').nullable().withDefault(const Constant(''))();
  RealColumn get openingCashBalance =>
      real().named('openingCashBalance').nullable().withDefault(const Constant(0.0))();
  RealColumn get openingBankBalance =>
      real().named('openingBankBalance').nullable().withDefault(const Constant(0.0))();
  TextColumn get openingBalanceDate =>
      text().named('openingBalanceDate').nullable().withDefault(const Constant(''))();
  IntColumn get enableRcm =>
      integer().named('enableRcm').nullable().withDefault(const Constant(0))();
  RealColumn get b2clThreshold =>
      real().named('b2clThreshold').nullable().withDefault(const Constant(100000.0))();
}

/// Auto-increment document numbering sequences (INV, PRO, PO, BILL, CUST, VEND).
class Sequences extends Table {
  @override
  String get tableName => 'sequences';

  @override
  Set<Column> get primaryKey => {seqKey};

  TextColumn get seqKey => text().named('seqKey')();
  IntColumn get seqValue => integer().named('seqValue').nullable()();
}

/// General expense & non-operational revenue ledger.
class Expenses extends Table {
  @override
  String get tableName => 'expenses';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text()();
  TextColumn get category => text()();
  TextColumn get subcategory =>
      text().nullable().withDefault(const Constant(''))();
  RealColumn get amount => real()();
  TextColumn get paymentMethod => text().named('paymentMethod').nullable()();
  TextColumn get vendor => text().nullable()();
  TextColumn get receiptPath => text().named('receiptPath').nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get type =>
      text().nullable().withDefault(const Constant('Expense'))();
  TextColumn get accountType =>
      text().named('accountType').nullable().withDefault(const Constant(''))();
  TextColumn get toAccountType =>
      text().named('toAccountType').nullable().withDefault(const Constant(''))();
  IntColumn get isReimbursement =>
      integer().named('isReimbursement').nullable().withDefault(const Constant(0))();
  TextColumn get voucherNo =>
      text().named('voucherNo').nullable().withDefault(const Constant(''))();
  IntColumn get cashAccountId => integer().named('cashAccountId').nullable()();
  IntColumn get toCashAccountId => integer().named('toCashAccountId').nullable()();
}

/// Legacy suppliers table (kept for migration compatibility).
class Suppliers extends Table {
  @override
  String get tableName => 'suppliers';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get vendorNumber =>
      text().named('vendorNumber').nullable().withDefault(const Constant(''))();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get taxRegNo => text().named('taxRegNo').nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get joinedDate => text().named('joinedDate').nullable()();
}

/// Vendor Purchase Orders, Vendor Bills, and Hire-In (Vendor Rental) orders.
class PurchaseOrders extends Table {
  @override
  String get tableName => 'purchase_orders';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get supplierId => integer().named('supplierId').nullable()();
  TextColumn get poNumber => text().named('poNumber').nullable()();
  TextColumn get billNumber =>
      text().named('billNumber').nullable().withDefault(const Constant(''))();
  TextColumn get orderDate => text().named('orderDate').nullable()();
  TextColumn get receivedDate =>
      text().named('receivedDate').nullable().withDefault(const Constant(''))();
  TextColumn get expectedDeliveryDate =>
      text().named('expectedDeliveryDate').nullable().withDefault(const Constant(''))();
  IntColumn get isReceived =>
      integer().named('isReceived').nullable().withDefault(const Constant(1))();
  RealColumn get subtotal =>
      real().nullable().withDefault(const Constant(0.0))();
  RealColumn get taxAmount =>
      real().named('taxAmount').nullable().withDefault(const Constant(0.0))();
  RealColumn get discount =>
      real().nullable().withDefault(const Constant(0.0))();
  RealColumn get penaltyFee =>
      real().named('penaltyFee').nullable().withDefault(const Constant(0.0))();
  RealColumn get grandTotal =>
      real().named('grandTotal').nullable().withDefault(const Constant(0.0))();
  RealColumn get roundOff =>
      real().named('roundOff').nullable().withDefault(const Constant(0.0))();
  RealColumn get amountPaid =>
      real().named('amountPaid').nullable().withDefault(const Constant(0.0))();
  TextColumn get notes => text().nullable()();
  IntColumn get isCancelled =>
      integer().named('isCancelled').nullable().withDefault(const Constant(0))();
  TextColumn get taxType =>
      text().named('taxType').nullable().withDefault(const Constant('none'))();
  TextColumn get taxMode =>
      text().named('taxMode').nullable().withDefault(const Constant('exclusive'))();
  IntColumn get paymentTermDays =>
      integer().named('paymentTermDays').nullable()();
  TextColumn get dueDate =>
      text().named('dueDate').nullable().withDefault(const Constant(''))();
  TextColumn get orderType =>
      text().named('orderType').nullable().withDefault(const Constant('purchase'))();
  IntColumn get isReverseCharge =>
      integer().named('isReverseCharge').nullable().withDefault(const Constant(0))();
  TextColumn get vendorOrderRef =>
      text().named('vendorOrderRef').nullable().withDefault(const Constant(''))();
}

/// Line items belonging to purchase_orders.
class PurchaseOrderItems extends Table {
  @override
  String get tableName => 'purchase_order_items';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get poId => integer().named('poId').nullable()();
  IntColumn get itemId => integer().named('itemId').nullable()();
  IntColumn get qty => integer().nullable()();
  IntColumn get receivedQty =>
      integer().named('receivedQty').nullable().withDefault(const Constant(0))();
  IntColumn get damagedQty =>
      integer().named('damagedQty').nullable().withDefault(const Constant(0))();
  RealColumn get unitCost => real().named('unitCost').nullable()();
  RealColumn get lineTotal => real().named('lineTotal').nullable()();
  RealColumn get taxRate =>
      real().named('taxRate').nullable().withDefault(const Constant(0.0))();
  RealColumn get taxAmount =>
      real().named('taxAmount').nullable().withDefault(const Constant(0.0))();
  TextColumn get taxCode =>
      text().named('taxCode').nullable().withDefault(const Constant(''))();
  TextColumn get receivedDate =>
      text().named('receivedDate').nullable().withDefault(const Constant(''))();
  TextColumn get billingUnit =>
      text().named('billingUnit').nullable().withDefault(const Constant('day'))();
}

/// SHA-256 verified file attachments linked to orders, POs, parties, items, expenses.
class Attachments extends Table {
  @override
  String get tableName => 'attachments';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text().named('entityType')();
  IntColumn get entityId => integer().named('entityId')();
  TextColumn get attachmentUuid => text().named('attachmentUuid')();
  TextColumn get storedRelPath => text().named('storedRelPath')();
  TextColumn get originalName => text().named('originalName')();
  TextColumn get mimeType =>
      text().named('mimeType').nullable().withDefault(const Constant(''))();
  IntColumn get byteSize =>
      integer().named('byteSize').nullable().withDefault(const Constant(0))();
  TextColumn get sha256 =>
      text().nullable().withDefault(const Constant(''))();
  TextColumn get notes => text().nullable().withDefault(const Constant(''))();
  TextColumn get createdAt => text().named('createdAt')();
}

/// Asset repairs & OPEX maintenance history linked to items.
class MaintenanceLogs extends Table {
  @override
  String get tableName => 'maintenance_logs';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemId => integer()
      .named('itemId')
      .references(Items, #id, onDelete: KeyAction.cascade)();
  TextColumn get description => text()();
  RealColumn get cost => real()();
  TextColumn get logDate => text().named('logDate')();
}

/// Credit Notes (A/R), Debit Notes (A/P), and Deduction Claims linked to a source Invoice/Bill.
class CreditDebitNotes extends Table {
  @override
  String get tableName => 'credit_debit_notes';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get noteNumber =>
      text().named('noteNumber').nullable().withDefault(const Constant(''))();
  TextColumn get side => text().withDefault(const Constant('AR'))(); // 'AR' or 'AP'
  TextColumn get sourceDocType =>
      text().named('sourceDocType').withDefault(const Constant('order'))(); // 'order' or 'purchase_order'
  IntColumn get sourceDocId => integer().named('sourceDocId')();
  IntColumn get partyId => integer().named('partyId').nullable()();
  TextColumn get partyName =>
      text().named('partyName').nullable().withDefault(const Constant(''))();
  TextColumn get issueDate => text().named('issueDate')();
  TextColumn get status =>
      text().withDefault(const Constant('issued'))(); // 'pending' | 'issued' | 'rejected' | 'voided'
  TextColumn get externalRefNo =>
      text().named('externalRefNo').nullable().withDefault(const Constant(''))();
  TextColumn get reasonCode =>
      text().named('reasonCode').nullable().withDefault(const Constant('Other'))();
  IntColumn get affectsTax =>
      integer().named('affectsTax').nullable().withDefault(const Constant(1))();
  RealColumn get subtotal => real().withDefault(const Constant(0.0))();
  RealColumn get taxRate =>
      real().named('taxRate').nullable().withDefault(const Constant(0.0))();
  RealColumn get taxAmount =>
      real().named('taxAmount').nullable().withDefault(const Constant(0.0))();
  RealColumn get grandTotal =>
      real().named('grandTotal').withDefault(const Constant(0.0))();
  RealColumn get refundedAmount =>
      real().named('refundedAmount').nullable().withDefault(const Constant(0.0))();
  TextColumn get notes =>
      text().nullable().withDefault(const Constant(''))();
  TextColumn get voidedAt =>
      text().named('voidedAt').nullable().withDefault(const Constant(''))();
}

/// Application links mapping Credit/Debit Note value onto target Invoice/Bill balances.
class NoteAllocations extends Table {
  @override
  String get tableName => 'note_allocations';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get noteId => integer().named('noteId')();
  TextColumn get targetDocType =>
      text().named('targetDocType').withDefault(const Constant('order'))();
  IntColumn get targetDocId => integer().named('targetDocId')();
  RealColumn get amount => real()();
  TextColumn get allocatedAt => text().named('allocatedAt')();
}

/// Line items belonging to credit_debit_notes (mirrors invoice/PO line items).
class CreditDebitNoteItems extends Table {
  @override
  String get tableName => 'credit_debit_note_items';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get noteId => integer().named('noteId')();
  IntColumn get itemId => integer().named('itemId').nullable()();
  TextColumn get itemName => text().named('itemName')();
  RealColumn get qty => real().withDefault(const Constant(1.0))();
  RealColumn get unitRate => real().named('unitRate').withDefault(const Constant(0.0))();
  RealColumn get taxRate =>
      real().named('taxRate').nullable().withDefault(const Constant(0.0))();
  RealColumn get taxAmount =>
      real().named('taxAmount').nullable().withDefault(const Constant(0.0))();
  TextColumn get taxCode =>
      text().named('taxCode').nullable().withDefault(const Constant(''))();
  RealColumn get lineTotal => real().named('lineTotal').withDefault(const Constant(0.0))();
}

/// Hierarchical categories & sub-categories for Expenses & Revenues (with string icon keys).
class ExpenseCategories extends Table {
  @override
  String get tableName => 'expense_categories';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()(); // 'Expense' | 'Revenue'
  TextColumn get name => text()();
  IntColumn get parentId => integer().named('parentId').nullable()();
  TextColumn get iconKey =>
      text().named('iconKey').withDefault(const Constant('category'))();
  IntColumn get isSystem =>
      integer().named('isSystem').withDefault(const Constant(0))();
  IntColumn get sortOrder =>
      integer().named('sortOrder').withDefault(const Constant(0))();
}

/// Optional serialized individual units linked to items where trackSerials = 1.
class AssetUnits extends Table {
  @override
  String get tableName => 'asset_units';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get itemId => integer()
      .named('itemId')
      .references(Items, #id, onDelete: KeyAction.cascade)();
  TextColumn get serialNo => text().named('serialNo')();
  TextColumn get status =>
      text().withDefault(const Constant('available'))(); // available|rented|repair|lost|sold
  TextColumn get purchaseDate =>
      text().named('purchaseDate').nullable().withDefault(const Constant(''))();
  RealColumn get purchaseCost =>
      real().named('purchaseCost').nullable().withDefault(const Constant(0.0))();
  IntColumn get currentOrderId => integer().named('currentOrderId').nullable()();
  TextColumn get notes => text().nullable().withDefault(const Constant(''))();
}

/// User-defined Cash/Bank/UPI sub-accounts (unified opening balances & PDF payment details).
class CashAccounts extends Table {
  @override
  String get tableName => 'cash_accounts';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get baseType =>
      text().named('baseType').withDefault(const Constant('bank'))(); // cash|bank (GL bucket)
  TextColumn get accountSubtype =>
      text().named('accountSubtype').nullable().withDefault(const Constant('bank'))(); // cash|bank|upi (UI label)
  RealColumn get openingBalance =>
      real().named('openingBalance').nullable().withDefault(const Constant(0.0))();
  TextColumn get openingBalanceDate =>
      text().named('openingBalanceDate').nullable().withDefault(const Constant(''))();
  TextColumn get bankName =>
      text().named('bankName').nullable().withDefault(const Constant(''))();
  TextColumn get bankAccountName =>
      text().named('bankAccountName').nullable().withDefault(const Constant(''))();
  TextColumn get bankAccountNo =>
      text().named('bankAccountNo').nullable().withDefault(const Constant(''))();
  TextColumn get bankCode =>
      text().named('bankCode').nullable().withDefault(const Constant(''))();
  TextColumn get bankExtra =>
      text().named('bankExtra').nullable().withDefault(const Constant(''))();
  TextColumn get upiId =>
      text().named('upiId').nullable().withDefault(const Constant(''))();
  TextColumn get upiName =>
      text().named('upiName').nullable().withDefault(const Constant(''))();
  TextColumn get paymentLink =>
      text().named('paymentLink').nullable().withDefault(const Constant(''))();
  IntColumn get showOnPdf =>
      integer().named('showOnPdf').nullable().withDefault(const Constant(0))(); // max 1 bank + max 1 upi
  IntColumn get isActive =>
      integer().named('isActive').nullable().withDefault(const Constant(1))();
  TextColumn get notes => text().nullable().withDefault(const Constant(''))();
}

/// Append-only audit trail capturing create/edit/void/delete events silently.
class AuditLogs extends Table {
  @override
  String get tableName => 'audit_logs';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get entityType => text().named('entityType')();
  IntColumn get entityId => integer().named('entityId').nullable()();
  TextColumn get action => text()();
  TextColumn get summary => text().nullable().withDefault(const Constant(''))();
  TextColumn get beforeJson =>
      text().named('beforeJson').nullable().withDefault(const Constant(''))();
  TextColumn get afterJson =>
      text().named('afterJson').nullable().withDefault(const Constant(''))();
  TextColumn get createdAt => text().named('createdAt')();
}

/// Standard double-entry Chart of Accounts (used by opt-in GL & Trial Balance / Balance Sheet).
class ChartOfAccounts extends Table {
  @override
  String get tableName => 'chart_of_accounts';

  @override
  Set<Column> get primaryKey => {code};

  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get type => text()(); // asset|liability|equity|income|expense
  IntColumn get isSystem =>
      integer().named('isSystem').nullable().withDefault(const Constant(1))();
}

/// Balanced double-entry journal headers.
class JournalEntries extends Table {
  @override
  String get tableName => 'journal_entries';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get entryNo =>
      text().named('entryNo').nullable().withDefault(const Constant(''))();
  TextColumn get entryDate => text().named('entryDate')();
  TextColumn get sourceType =>
      text().named('sourceType').nullable().withDefault(const Constant(''))();
  IntColumn get sourceId => integer().named('sourceId').nullable()();
  TextColumn get memo => text().nullable().withDefault(const Constant(''))();
  TextColumn get createdAt => text().named('createdAt')();
}

/// Double-entry debit/credit posting lines (SUM(debit) == SUM(credit)).
class JournalLines extends Table {
  @override
  String get tableName => 'journal_lines';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get journalEntryId => integer()
      .named('journalEntryId')
      .references(JournalEntries, #id, onDelete: KeyAction.cascade)();
  TextColumn get accountCode => text().named('accountCode')();
  RealColumn get debit => real().withDefault(const Constant(0.0))();
  RealColumn get credit => real().withDefault(const Constant(0.0))();
  TextColumn get memo => text().nullable().withDefault(const Constant(''))();
}
