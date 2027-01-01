//---------------------------------------------------------------------
// Rental Manager — Items & Maintenance Typed Drift DAO
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'items_dao.g.dart';

@DriftAccessor(tables: [Items, Rentals, Orders, MaintenanceLogs, Expenses, AssetUnits, AuditLogs])
class ItemsDao extends DatabaseAccessor<AppDatabase> with _$ItemsDaoMixin {
  ItemsDao(super.attachedDatabase);

  static String normalizeCategory(String raw) {
    final collapsed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    return collapsed.isEmpty ? 'General' : collapsed;
  }

  Future<String> _resolveCanonicalCategory(String raw) async {
    final normalized = normalizeCategory(raw);
    final q = selectOnly(items, distinct: true)..addColumns([items.category]);
    final rows = await q.get();
    String? fallbackMatch;
    for (final r in rows) {
      final existing = r.read(items.category);
      if (existing == null || existing.trim().isEmpty) continue;
      final existingNorm = normalizeCategory(existing);
      if (existingNorm.toLowerCase() == normalized.toLowerCase()) {
        if (existing == existingNorm) return existing;
        fallbackMatch ??= existingNorm;
      }
    }
    return fallbackMatch ?? normalized;
  }

  Future<List<Map<String, dynamic>>> getItems({
    String? search,
    String? category,
  }) async {
    final q = select(items);
    if (search != null && search.isNotEmpty) {
      final pattern = '%$search%';
      q.where(
        (i) =>
            i.name.like(pattern) |
            i.category.like(pattern) |
            i.taxCode.like(pattern) |
            i.notes.like(pattern),
      );
    }
    q.orderBy([(i) => OrderingTerm.asc(i.name)]);
    final rows = await q.get();
    final filterNorm = (category != null && category != 'All')
        ? normalizeCategory(category).toLowerCase()
        : null;
    return rows
        .where((e) =>
            filterNorm == null ||
            normalizeCategory(e.category ?? 'General').toLowerCase() == filterNorm)
        .map((e) => e.toJson())
        .toList();
  }

  Future<List<String>> getCategories() async {
    final q = selectOnly(items, distinct: true)
      ..addColumns([items.category])
      ..orderBy([OrderingTerm.asc(items.category)]);
    final rows = await q.get();
    final deduped = <String, String>{};
    for (final r in rows) {
      final raw = r.read(items.category) ?? 'General';
      final norm = normalizeCategory(raw);
      final key = norm.toLowerCase();
      if (!deduped.containsKey(key) || (raw == norm && deduped[key] != norm)) {
        deduped[key] = norm;
      }
    }
    final list = deduped.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  Future<int> renameCategory(String oldCategory, String newCategory) async {
    final oldKey = normalizeCategory(oldCategory).toLowerCase();
    final target = await _resolveCanonicalCategory(newCategory);
    final allRows = await select(items).get();
    final idsToUpdate = allRows
        .where((e) => normalizeCategory(e.category ?? 'General').toLowerCase() == oldKey)
        .map((e) => e.id)
        .toList();
    if (idsToUpdate.isEmpty) return 0;
    await (update(items)..where((i) => i.id.isIn(idsToUpdate))).write(
      ItemsCompanion(category: Value(target)),
    );
    return idsToUpdate.length;
  }

  Future<int> insertItem(
    String name,
    int total,
    String category,
    String notes, {
    double purchasePrice = 0.0,
    String purchaseDate = '',
    int expectedLifeMonths = 0,
    double? defaultTaxRate,
    String taxCode = '',
    String billingUnit = 'day',
    String unit = '',
    double? defaultRentalRate,
    double? defaultSalePrice,
    int lostQty = 0,
    int underRepairQty = 0,
    int trackSerials = 0,
    String itemType = 'goods',
    String rentalTaxCode = '',
  }) async {
    final canonicalCategory = await _resolveCanonicalCategory(category);
    final normType = itemType.trim().toLowerCase() == 'service' ? 'service' : 'goods';
    final isService = normType == 'service';
    final effTotal = isService ? 0 : total;
    final clampedLost = isService ? 0 : lostQty.clamp(0, effTotal);
    final clampedRepair = isService ? 0 : underRepairQty.clamp(0, (effTotal - clampedLost).clamp(0, effTotal));
    return into(items).insert(
      ItemsCompanion.insert(
        name: name,
        total: Value(effTotal),
        rented: const Value(0),
        lostQty: Value(clampedLost),
        category: Value(canonicalCategory),
        notes: Value(notes),
        purchasePrice: Value(isService ? 0.0 : purchasePrice),
        purchaseDate: Value(isService ? '' : purchaseDate),
        expectedLifeMonths: Value(isService ? 0 : expectedLifeMonths),
        defaultTaxRate: Value(defaultTaxRate),
        taxCode: Value(taxCode.trim()),
        rentalTaxCode: Value(rentalTaxCode.trim()),
        itemType: Value(normType),
        billingUnit: Value(billingUnit == 'month' ? 'month' : 'day'),
        unit: Value(unit.trim()),
        defaultRentalRate: Value(defaultRentalRate),
        defaultSalePrice: Value(defaultSalePrice),
        underRepairQty: Value(clampedRepair),
        trackSerials: Value(isService ? 0 : (trackSerials == 1 ? 1 : 0)),
      ),
    );
  }

  Future<void> updateItem(
    int id,
    String name,
    int total,
    String category,
    String notes, {
    double purchasePrice = 0.0,
    String purchaseDate = '',
    int expectedLifeMonths = 0,
    double? defaultTaxRate,
    String taxCode = '',
    String billingUnit = 'day',
    String unit = '',
    double? defaultRentalRate,
    double? defaultSalePrice,
    int? lostQty,
    int? underRepairQty,
    int? trackSerials,
    String? itemType,
    String? rentalTaxCode,
  }) async {
    final canonicalCategory = await _resolveCanonicalCategory(category);
    final row = await (select(items)..where((i) => i.id.equals(id))).getSingleOrNull();
    final normType = (itemType ?? row?.itemType ?? 'goods').trim().toLowerCase() == 'service'
        ? 'service'
        : 'goods';
    final isService = normType == 'service';
    final effTotal = isService ? 0 : total;
    final rented = row?.rented ?? 0;
    final currentLost = row?.lostQty ?? 0;
    final currentRepair = row?.underRepairQty ?? 0;
    if (isService && (row?.itemType ?? 'goods').toLowerCase() != 'service') {
      final activeRentals = await (select(rentals)
            ..where((r) =>
                r.itemId.equals(id) &
                (r.returned.equals(0) | r.returned.isNull()) &
                (r.isCancelled.equals(0) | r.isCancelled.isNull())))
          .get();
      if (activeRentals.isNotEmpty || rented > 0 || currentLost > 0 || currentRepair > 0) {
        throw Exception('Cannot convert item to Service while active rentals, lost, or under-repair units exist.');
      }
    }
    if (!isService) {
      final minAllowed = rented + (lostQty ?? currentLost) + (underRepairQty ?? currentRepair);
      if (effTotal < minAllowed) {
        throw Exception('Total stock ($effTotal) cannot be less than rented + lost + under-repair ($minAllowed).');
      }
    }
    final clampedRented = isService ? 0 : rented;
    final maxLost = (effTotal - clampedRented).clamp(0, effTotal);
    final clampedLost = isService ? 0 : (lostQty ?? currentLost).clamp(0, maxLost);
    final maxRepair = (effTotal - clampedRented - clampedLost).clamp(0, effTotal);
    final clampedRepair = isService ? 0 : (underRepairQty ?? currentRepair).clamp(0, maxRepair);

    await (update(items)..where((i) => i.id.equals(id))).write(
      ItemsCompanion(
        name: Value(name),
        total: Value(effTotal),
        rented: Value(clampedRented),
        lostQty: Value(clampedLost),
        underRepairQty: Value(clampedRepair),
        trackSerials: isService
            ? const Value(0)
            : (trackSerials != null
                ? Value(trackSerials == 1 ? 1 : 0)
                : const Value.absent()),
        itemType: Value(normType),
        category: Value(canonicalCategory),
        notes: Value(notes),
        purchasePrice: Value(isService ? 0.0 : purchasePrice),
        purchaseDate: Value(isService ? '' : purchaseDate),
        expectedLifeMonths: Value(isService ? 0 : expectedLifeMonths),
        defaultTaxRate: Value(defaultTaxRate),
        taxCode: Value(taxCode.trim()),
        rentalTaxCode: rentalTaxCode != null
            ? Value(rentalTaxCode.trim())
            : const Value.absent(),
        billingUnit: Value(billingUnit == 'month' ? 'month' : 'day'),
        unit: Value(unit.trim()),
        defaultRentalRate: Value(defaultRentalRate),
        defaultSalePrice: Value(defaultSalePrice),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> getActiveHoldersForItem(int itemId) async {
    final rows = await customSelect(
      '''
      SELECT r.id, r.orderId, r.contractor, r.phone, r.qty, r.checkoutDate,
             COALESCE(r.expectedReturnDate, '') as expectedReturnDate,
             r.rentalRate, COALESCE(r.billingUnit, 'day') as billingUnit,
             COALESCE(NULLIF(o.orderType, ''), r.orderType, 'rental') as orderType,
             COALESCE(o.proformaNumber, '') as proformaNumber
      FROM rentals r
      LEFT JOIN orders o ON o.id = r.orderId
      WHERE r.itemId = ? AND (r.returned = 0 OR r.returned IS NULL) AND COALESCE(r.isCancelled, 0) = 0
      ORDER BY r.checkoutDate ASC, r.id ASC
      ''',
      variables: [Variable.withInt(itemId)],
      readsFrom: {rentals, orders},
    ).get();
    return rows.map((r) => Map<String, dynamic>.from(r.data)).toList();
  }

  Future<void> logMaintenance(
    int itemId,
    String itemName,
    String description,
    double cost,
    String date, {
    int outOfServiceQty = 0,
  }) async {
    await attachedDatabase.ensureMaintenanceTableExists();
    await attachedDatabase.transaction(() async {
      final targetItem = await (select(items)..where((i) => i.id.equals(itemId))).getSingleOrNull();
      if (targetItem != null && (targetItem.itemType ?? 'goods').toLowerCase() == 'service') {
        throw ArgumentError('Cannot log repair/maintenance on a service item.');
      }
      await into(maintenanceLogs).insert(
        MaintenanceLogsCompanion.insert(
          itemId: itemId,
          description: description,
          cost: cost,
          logDate: date,
        ),
      );
      if (outOfServiceQty > 0) {
        final row = await (select(items)..where((i) => i.id.equals(itemId))).getSingleOrNull();
        if (row != null) {
          final maxRepair = (row.total - (row.rented ?? 0) - (row.lostQty ?? 0)).clamp(0, row.total);
          final nextRepair = ((row.underRepairQty ?? 0) + outOfServiceQty).clamp(0, maxRepair);
          await (update(items)..where((i) => i.id.equals(itemId))).write(
            ItemsCompanion(underRepairQty: Value(nextRepair)),
          );
        }
      }
      await into(expenses).insert(
        ExpensesCompanion.insert(
          date: date,
          category: 'Repairs & Maintenance',
          amount: cost,
          paymentMethod: const Value(''),
          notes: Value('Auto-logged: [$itemName] $description'),
          type: const Value('Expense'),
        ),
      );
    });
  }

  /// Returns units from Under-Repair back into rentable stock.
  Future<int> resolveUnderRepair(int itemId, int qty) async {
    if (qty <= 0) return 0;
    final row = await (select(items)..where((i) => i.id.equals(itemId))).getSingleOrNull();
    if (row == null) return 0;
    final cur = row.underRepairQty ?? 0;
    final next = (cur - qty).clamp(0, cur);
    await (update(items)..where((i) => i.id.equals(itemId))).write(
      ItemsCompanion(underRepairQty: Value(next)),
    );
    return cur - next;
  }

  Future<List<Map<String, dynamic>>> getMaintenanceHistory(int itemId) async {
    await attachedDatabase.ensureMaintenanceTableExists();
    final rows = await (select(maintenanceLogs)
          ..where((m) => m.itemId.equals(itemId))
          ..orderBy([(m) => OrderingTerm.desc(m.logDate)]))
        .get();
    return rows.map((m) => m.toJson()).toList();
  }

  // ---- Optional Serialized Asset Units ----

  Future<List<Map<String, dynamic>>> getAssetUnits(int itemId) async {
    final rows = await (select(assetUnits)
          ..where((u) => u.itemId.equals(itemId))
          ..orderBy([(u) => OrderingTerm.asc(u.serialNo)]))
        .get();
    return rows.map((u) => u.toJson()).toList();
  }

  Future<int> addAssetUnit({
    required int itemId,
    required String serialNo,
    String status = 'available',
    String purchaseDate = '',
    double purchaseCost = 0.0,
    String notes = '',
  }) async {
    final trimmed = serialNo.trim();
    if (trimmed.isEmpty) {
      throw Exception('Serial number is required');
    }
    if (purchaseCost < 0) {
      throw Exception('Purchase cost cannot be negative');
    }
    final item = await (select(items)..where((i) => i.id.equals(itemId))).getSingleOrNull();
    if (item == null) throw Exception('Item not found');
    if ((item.itemType ?? 'goods').toLowerCase() == 'service') {
      throw Exception('Cannot track serial numbers for a Service item.');
    }
    final dup = await (select(assetUnits)
          ..where((u) => u.itemId.equals(itemId) & u.serialNo.equals(trimmed)))
        .getSingleOrNull();
    if (dup != null) {
      throw Exception('Serial number "$trimmed" already exists for this item.');
    }
    return attachedDatabase.transaction(() async {
      final curLost = item.lostQty ?? 0;
      final curRep = item.underRepairQty ?? 0;
      if (status == 'repair' || status == 'lost') {
        final freeSlots = (item.total - (item.rented ?? 0) - curLost - curRep).clamp(0, item.total);
        if (freeSlots <= 0) {
          throw Exception(
            'Cannot add serialized unit as $status: all ${item.total} units are already rented, lost, or under repair.',
          );
        }
      }
      final id = await into(assetUnits).insert(
        AssetUnitsCompanion.insert(
          itemId: itemId,
          serialNo: trimmed,
          status: Value(status),
          purchaseDate: Value(purchaseDate),
          purchaseCost: Value(purchaseCost),
          notes: Value(notes.trim()),
        ),
      );
      if (status == 'repair' || status == 'lost') {
        await (update(items)..where((i) => i.id.equals(itemId))).write(
          ItemsCompanion(
            lostQty: status == 'lost' ? Value((curLost + 1).clamp(0, item.total)) : const Value.absent(),
            underRepairQty: status == 'repair' ? Value((curRep + 1).clamp(0, item.total)) : const Value.absent(),
          ),
        );
      }
      return id;
    });
  }

  Future<void> updateAssetUnitStatus(
    int unitId,
    String status, {
    int? currentOrderId,
    bool clearOrderId = false,
    String? notes,
  }) async {
    await attachedDatabase.transaction(() async {
      final unit = await (select(assetUnits)..where((u) => u.id.equals(unitId))).getSingleOrNull();
      if (unit == null) throw Exception('Serialized unit not found');
      final oldStatus = unit.status;
      await (update(assetUnits)..where((u) => u.id.equals(unitId))).write(
        AssetUnitsCompanion(
          status: Value(status),
          currentOrderId: clearOrderId
              ? const Value(null)
              : (currentOrderId != null ? Value(currentOrderId) : const Value.absent()),
          notes: notes != null ? Value(notes.trim()) : const Value.absent(),
        ),
      );
      if (oldStatus != status) {
        final item = await (select(items)..where((i) => i.id.equals(unit.itemId))).getSingleOrNull();
        if (item != null && (item.itemType ?? 'goods').toLowerCase() != 'service') {
          int nextLost = item.lostQty ?? 0;
          int nextRep = item.underRepairQty ?? 0;
          if (oldStatus == 'lost') nextLost = (nextLost - 1).clamp(0, item.total);
          if (oldStatus == 'repair') nextRep = (nextRep - 1).clamp(0, item.total);
          final freeSlots = (item.total - (item.rented ?? 0) - nextLost - nextRep).clamp(0, item.total);
          if (status == 'lost') {
            if (freeSlots <= 0) {
              throw Exception('Cannot mark unit as lost: all ${item.total} units are already rented, lost, or under repair.');
            }
            nextLost++;
          }
          if (status == 'repair') {
            if (freeSlots <= 0) {
              throw Exception('Cannot mark unit as repair: all ${item.total} units are already rented, lost, or under repair.');
            }
            nextRep++;
          }
          await (update(items)..where((i) => i.id.equals(unit.itemId))).write(
            ItemsCompanion(
              lostQty: Value(nextLost),
              underRepairQty: Value(nextRep),
            ),
          );
        }
      }
    });
  }

  Future<void> deleteAssetUnit(int unitId) async {
    await attachedDatabase.transaction(() async {
      final unit = await (select(assetUnits)..where((u) => u.id.equals(unitId))).getSingleOrNull();
      if (unit == null) return;
      if (unit.status == 'rented') {
        throw Exception('Cannot delete a serialized unit while it is currently rented out.');
      }
      if (unit.status == 'lost' || unit.status == 'repair') {
        final item = await (select(items)..where((i) => i.id.equals(unit.itemId))).getSingleOrNull();
        if (item != null && (item.itemType ?? 'goods').toLowerCase() != 'service') {
          await (update(items)..where((i) => i.id.equals(unit.itemId))).write(
            ItemsCompanion(
              lostQty: unit.status == 'lost'
                  ? Value(((item.lostQty ?? 0) - 1).clamp(0, item.total))
                  : const Value.absent(),
              underRepairQty: unit.status == 'repair'
                  ? Value(((item.underRepairQty ?? 0) - 1).clamp(0, item.total))
                  : const Value.absent(),
            ),
          );
        }
      }
      await (delete(assetUnits)..where((u) => u.id.equals(unitId))).go();
    });
  }
}
