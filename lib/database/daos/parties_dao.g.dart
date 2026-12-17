// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parties_dao.dart';

// ignore_for_file: type=lint
mixin _$PartiesDaoMixin on DatabaseAccessor<AppDatabase> {
  $ItemsTable get items => attachedDatabase.items;
  $CustomersTable get customers => attachedDatabase.customers;
  $OrdersTable get orders => attachedDatabase.orders;
  $RentalsTable get rentals => attachedDatabase.rentals;
  $PurchaseOrdersTable get purchaseOrders => attachedDatabase.purchaseOrders;
  $PurchaseOrderItemsTable get purchaseOrderItems =>
      attachedDatabase.purchaseOrderItems;
  $SuppliersTable get suppliers => attachedDatabase.suppliers;
  $BusinessInfosTable get businessInfos => attachedDatabase.businessInfos;
  PartiesDaoManager get managers => PartiesDaoManager(this);
}

class PartiesDaoManager {
  final _$PartiesDaoMixin _db;
  PartiesDaoManager(this._db);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db.attachedDatabase, _db.items);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db.attachedDatabase, _db.customers);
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
  $$SuppliersTableTableManager get suppliers =>
      $$SuppliersTableTableManager(_db.attachedDatabase, _db.suppliers);
  $$BusinessInfosTableTableManager get businessInfos =>
      $$BusinessInfosTableTableManager(_db.attachedDatabase, _db.businessInfos);
}
