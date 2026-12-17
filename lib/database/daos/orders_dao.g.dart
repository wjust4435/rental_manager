// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'orders_dao.dart';

// ignore_for_file: type=lint
mixin _$OrdersDaoMixin on DatabaseAccessor<AppDatabase> {
  $OrdersTable get orders => attachedDatabase.orders;
  $RentalsTable get rentals => attachedDatabase.rentals;
  $ItemsTable get items => attachedDatabase.items;
  $CustomersTable get customers => attachedDatabase.customers;
  $PaymentLogsTable get paymentLogs => attachedDatabase.paymentLogs;
  $BusinessInfosTable get businessInfos => attachedDatabase.businessInfos;
  $SequencesTable get sequences => attachedDatabase.sequences;
  OrdersDaoManager get managers => OrdersDaoManager(this);
}

class OrdersDaoManager {
  final _$OrdersDaoMixin _db;
  OrdersDaoManager(this._db);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db.attachedDatabase, _db.orders);
  $$RentalsTableTableManager get rentals =>
      $$RentalsTableTableManager(_db.attachedDatabase, _db.rentals);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db.attachedDatabase, _db.items);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db.attachedDatabase, _db.customers);
  $$PaymentLogsTableTableManager get paymentLogs =>
      $$PaymentLogsTableTableManager(_db.attachedDatabase, _db.paymentLogs);
  $$BusinessInfosTableTableManager get businessInfos =>
      $$BusinessInfosTableTableManager(_db.attachedDatabase, _db.businessInfos);
  $$SequencesTableTableManager get sequences =>
      $$SequencesTableTableManager(_db.attachedDatabase, _db.sequences);
}
