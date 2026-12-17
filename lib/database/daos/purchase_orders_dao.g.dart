// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_orders_dao.dart';

// ignore_for_file: type=lint
mixin _$PurchaseOrdersDaoMixin on DatabaseAccessor<AppDatabase> {
  $PurchaseOrdersTable get purchaseOrders => attachedDatabase.purchaseOrders;
  $PurchaseOrderItemsTable get purchaseOrderItems =>
      attachedDatabase.purchaseOrderItems;
  $ItemsTable get items => attachedDatabase.items;
  $CustomersTable get customers => attachedDatabase.customers;
  $SuppliersTable get suppliers => attachedDatabase.suppliers;
  $VendorPaymentLogsTable get vendorPaymentLogs =>
      attachedDatabase.vendorPaymentLogs;
  $BusinessInfosTable get businessInfos => attachedDatabase.businessInfos;
  $SequencesTable get sequences => attachedDatabase.sequences;
  PurchaseOrdersDaoManager get managers => PurchaseOrdersDaoManager(this);
}

class PurchaseOrdersDaoManager {
  final _$PurchaseOrdersDaoMixin _db;
  PurchaseOrdersDaoManager(this._db);
  $$PurchaseOrdersTableTableManager get purchaseOrders =>
      $$PurchaseOrdersTableTableManager(
          _db.attachedDatabase, _db.purchaseOrders);
  $$PurchaseOrderItemsTableTableManager get purchaseOrderItems =>
      $$PurchaseOrderItemsTableTableManager(
          _db.attachedDatabase, _db.purchaseOrderItems);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db.attachedDatabase, _db.items);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db.attachedDatabase, _db.customers);
  $$SuppliersTableTableManager get suppliers =>
      $$SuppliersTableTableManager(_db.attachedDatabase, _db.suppliers);
  $$VendorPaymentLogsTableTableManager get vendorPaymentLogs =>
      $$VendorPaymentLogsTableTableManager(
          _db.attachedDatabase, _db.vendorPaymentLogs);
  $$BusinessInfosTableTableManager get businessInfos =>
      $$BusinessInfosTableTableManager(_db.attachedDatabase, _db.businessInfos);
  $$SequencesTableTableManager get sequences =>
      $$SequencesTableTableManager(_db.attachedDatabase, _db.sequences);
}
