// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'finance_dao.dart';

// ignore_for_file: type=lint
mixin _$FinanceDaoMixin on DatabaseAccessor<AppDatabase> {
  $PaymentLogsTable get paymentLogs => attachedDatabase.paymentLogs;
  $VendorPaymentLogsTable get vendorPaymentLogs =>
      attachedDatabase.vendorPaymentLogs;
  $OrdersTable get orders => attachedDatabase.orders;
  $RentalsTable get rentals => attachedDatabase.rentals;
  $PurchaseOrdersTable get purchaseOrders => attachedDatabase.purchaseOrders;
  $PurchaseOrderItemsTable get purchaseOrderItems =>
      attachedDatabase.purchaseOrderItems;
  $CustomersTable get customers => attachedDatabase.customers;
  $ExpensesTable get expenses => attachedDatabase.expenses;
  $ExpenseCategoriesTable get expenseCategories =>
      attachedDatabase.expenseCategories;
  $AttachmentsTable get attachments => attachedDatabase.attachments;
  $SequencesTable get sequences => attachedDatabase.sequences;
  $BusinessInfosTable get businessInfos => attachedDatabase.businessInfos;
  $CreditDebitNotesTable get creditDebitNotes =>
      attachedDatabase.creditDebitNotes;
  $NoteAllocationsTable get noteAllocations => attachedDatabase.noteAllocations;
  $CreditDebitNoteItemsTable get creditDebitNoteItems =>
      attachedDatabase.creditDebitNoteItems;
  $ItemsTable get items => attachedDatabase.items;
  $CashAccountsTable get cashAccounts => attachedDatabase.cashAccounts;
  $AuditLogsTable get auditLogs => attachedDatabase.auditLogs;
  FinanceDaoManager get managers => FinanceDaoManager(this);
}

class FinanceDaoManager {
  final _$FinanceDaoMixin _db;
  FinanceDaoManager(this._db);
  $$PaymentLogsTableTableManager get paymentLogs =>
      $$PaymentLogsTableTableManager(_db.attachedDatabase, _db.paymentLogs);
  $$VendorPaymentLogsTableTableManager get vendorPaymentLogs =>
      $$VendorPaymentLogsTableTableManager(
          _db.attachedDatabase, _db.vendorPaymentLogs);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db.attachedDatabase, _db.orders);
  $$RentalsTableTableManager get rentals =>
      $$RentalsTableTableManager(_db.attachedDatabase, _db.rentals);
  $$PurchaseOrdersTableTableManager get purchaseOrders =>
      $$PurchaseOrdersTableTableManager(
          _db.attachedDatabase, _db.purchaseOrders);
  $$PurchaseOrderItemsTableTableManager get purchaseOrderItems =>
      $$PurchaseOrderItemsTableTableManager(
          _db.attachedDatabase, _db.purchaseOrderItems);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db.attachedDatabase, _db.customers);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db.attachedDatabase, _db.expenses);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(
          _db.attachedDatabase, _db.expenseCategories);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db.attachedDatabase, _db.attachments);
  $$SequencesTableTableManager get sequences =>
      $$SequencesTableTableManager(_db.attachedDatabase, _db.sequences);
  $$BusinessInfosTableTableManager get businessInfos =>
      $$BusinessInfosTableTableManager(_db.attachedDatabase, _db.businessInfos);
  $$CreditDebitNotesTableTableManager get creditDebitNotes =>
      $$CreditDebitNotesTableTableManager(
          _db.attachedDatabase, _db.creditDebitNotes);
  $$NoteAllocationsTableTableManager get noteAllocations =>
      $$NoteAllocationsTableTableManager(
          _db.attachedDatabase, _db.noteAllocations);
  $$CreditDebitNoteItemsTableTableManager get creditDebitNoteItems =>
      $$CreditDebitNoteItemsTableTableManager(
          _db.attachedDatabase, _db.creditDebitNoteItems);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db.attachedDatabase, _db.items);
  $$CashAccountsTableTableManager get cashAccounts =>
      $$CashAccountsTableTableManager(_db.attachedDatabase, _db.cashAccounts);
  $$AuditLogsTableTableManager get auditLogs =>
      $$AuditLogsTableTableManager(_db.attachedDatabase, _db.auditLogs);
}
