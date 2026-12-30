// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'items_dao.dart';

// ignore_for_file: type=lint
mixin _$ItemsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ItemsTable get items => attachedDatabase.items;
  $RentalsTable get rentals => attachedDatabase.rentals;
  $OrdersTable get orders => attachedDatabase.orders;
  $MaintenanceLogsTable get maintenanceLogs => attachedDatabase.maintenanceLogs;
  $ExpensesTable get expenses => attachedDatabase.expenses;
  $AssetUnitsTable get assetUnits => attachedDatabase.assetUnits;
  $AuditLogsTable get auditLogs => attachedDatabase.auditLogs;
  ItemsDaoManager get managers => ItemsDaoManager(this);
}

class ItemsDaoManager {
  final _$ItemsDaoMixin _db;
  ItemsDaoManager(this._db);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db.attachedDatabase, _db.items);
  $$RentalsTableTableManager get rentals =>
      $$RentalsTableTableManager(_db.attachedDatabase, _db.rentals);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db.attachedDatabase, _db.orders);
  $$MaintenanceLogsTableTableManager get maintenanceLogs =>
      $$MaintenanceLogsTableTableManager(
          _db.attachedDatabase, _db.maintenanceLogs);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db.attachedDatabase, _db.expenses);
  $$AssetUnitsTableTableManager get assetUnits =>
      $$AssetUnitsTableTableManager(_db.attachedDatabase, _db.assetUnits);
  $$AuditLogsTableTableManager get auditLogs =>
      $$AuditLogsTableTableManager(_db.attachedDatabase, _db.auditLogs);
}
