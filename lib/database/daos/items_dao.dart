//---------------------------------------------------------------------
// Rental Manager — Items & Maintenance Typed Drift DAO
// Copyright (C) 2026 wjust4435
// License: GNU General Public License v3.0 or later (GPL-3.0-or-later)
//---------------------------------------------------------------------

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../app_database.dart';
import '../tables.dart';

part 'items_dao.g.dart';

@DriftAccessor(tables: [Items, Rentals, Orders, MaintenanceLogs, Expenses])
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
  }) async {
    final canonicalCategory = await _resolveCanonicalCategory(category);
    return into(items).insert(
      ItemsCompanion.insert(
        name: name,
        total: Value(total),
        rented: const Value(0),
        category: Value(canonicalCategory),
        notes: Value(notes),
        purchasePrice: Value(purchasePrice),
        purchaseDate: Value(purchaseDate),
        expectedLifeMonths: Value(expectedLifeMonths),
        defaultTaxRate: Value(defaultTaxRate),
        taxCode: Value(taxCode),
        billingUnit: Value(billingUnit == 'month' ? 'month' : 'day'),
        unit: Value(unit.trim()),
        defaultRentalRate: Value(defaultRentalRate),
        defaultSalePrice: Value(defaultSalePrice),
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
  }) async {
    final canonicalCategory = await _resolveCanonicalCategory(category);
    final row = await (select(items)..where((i) => i.id.equals(id))).getSingleOrNull();
    final rented = row?.rented ?? 0;
    final clampedRented = rented > total ? total : rented;
    final currentLost = row?.lostQty ?? 0;
    final maxLost = (total - clampedRented).clamp(0, total);
    final clampedLost = (lostQty ?? currentLost).clamp(0, maxLost);

    await (update(items)..where((i) => i.id.equals(id))).write(
      ItemsCompanion(
        name: Value(name),
        total: Value(total),
        rented: Value(clampedRented),
        lostQty: Value(clampedLost),
        category: Value(canonicalCategory),
        notes: Value(notes),
        purchasePrice: Value(purchasePrice),
        purchaseDate: Value(purchaseDate),
        expectedLifeMonths: Value(expectedLifeMonths),
        defaultTaxRate: Value(defaultTaxRate),
        taxCode: Value(taxCode),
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
    String date,
  ) async {
    await attachedDatabase.ensureMaintenanceTableExists();
    await into(maintenanceLogs).insert(
      MaintenanceLogsCompanion.insert(
        itemId: itemId,
        description: description,
        cost: cost,
        logDate: date,
      ),
    );
    try {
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
    } catch (e) {
      debugPrint('Warning: Expense ledger injection failed. Check expenses table schema. Error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getMaintenanceHistory(int itemId) async {
    await attachedDatabase.ensureMaintenanceTableExists();
    final rows = await (select(maintenanceLogs)
          ..where((m) => m.itemId.equals(itemId))
          ..orderBy([(m) => OrderingTerm.desc(m.logDate)]))
        .get();
    return rows.map((m) => m.toJson()).toList();
  }
}
