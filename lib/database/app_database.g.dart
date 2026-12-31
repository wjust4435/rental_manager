// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ItemsTable extends Items with TableInfo<$ItemsTable, Item> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('General'));
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
      'total', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _rentedMeta = const VerificationMeta('rented');
  @override
  late final GeneratedColumn<int> rented = GeneratedColumn<int>(
      'rented', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lostQtyMeta =
      const VerificationMeta('lostQty');
  @override
  late final GeneratedColumn<int> lostQty = GeneratedColumn<int>(
      'lostQty', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _purchasePriceMeta =
      const VerificationMeta('purchasePrice');
  @override
  late final GeneratedColumn<double> purchasePrice = GeneratedColumn<double>(
      'purchasePrice', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _purchaseDateMeta =
      const VerificationMeta('purchaseDate');
  @override
  late final GeneratedColumn<String> purchaseDate = GeneratedColumn<String>(
      'purchaseDate', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _expectedLifeMonthsMeta =
      const VerificationMeta('expectedLifeMonths');
  @override
  late final GeneratedColumn<int> expectedLifeMonths = GeneratedColumn<int>(
      'expectedLifeMonths', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _supplierIdMeta =
      const VerificationMeta('supplierId');
  @override
  late final GeneratedColumn<int> supplierId = GeneratedColumn<int>(
      'supplierId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _defaultTaxRateMeta =
      const VerificationMeta('defaultTaxRate');
  @override
  late final GeneratedColumn<double> defaultTaxRate = GeneratedColumn<double>(
      'defaultTaxRate', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _taxCodeMeta =
      const VerificationMeta('taxCode');
  @override
  late final GeneratedColumn<String> taxCode = GeneratedColumn<String>(
      'taxCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _billingUnitMeta =
      const VerificationMeta('billingUnit');
  @override
  late final GeneratedColumn<String> billingUnit = GeneratedColumn<String>(
      'billingUnit', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('day'));
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
      'unit', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _defaultRentalRateMeta =
      const VerificationMeta('defaultRentalRate');
  @override
  late final GeneratedColumn<double> defaultRentalRate =
      GeneratedColumn<double>('defaultRentalRate', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _defaultSalePriceMeta =
      const VerificationMeta('defaultSalePrice');
  @override
  late final GeneratedColumn<double> defaultSalePrice = GeneratedColumn<double>(
      'defaultSalePrice', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _underRepairQtyMeta =
      const VerificationMeta('underRepairQty');
  @override
  late final GeneratedColumn<int> underRepairQty = GeneratedColumn<int>(
      'underRepairQty', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _trackSerialsMeta =
      const VerificationMeta('trackSerials');
  @override
  late final GeneratedColumn<int> trackSerials = GeneratedColumn<int>(
      'trackSerials', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _itemTypeMeta =
      const VerificationMeta('itemType');
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
      'itemType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('goods'));
  static const VerificationMeta _rentalTaxCodeMeta =
      const VerificationMeta('rentalTaxCode');
  @override
  late final GeneratedColumn<String> rentalTaxCode = GeneratedColumn<String>(
      'rentalTaxCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        category,
        total,
        rented,
        lostQty,
        notes,
        purchasePrice,
        purchaseDate,
        expectedLifeMonths,
        supplierId,
        defaultTaxRate,
        taxCode,
        billingUnit,
        unit,
        defaultRentalRate,
        defaultSalePrice,
        underRepairQty,
        trackSerials,
        itemType,
        rentalTaxCode
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(Insertable<Item> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('total')) {
      context.handle(
          _totalMeta, total.isAcceptableOrUnknown(data['total']!, _totalMeta));
    }
    if (data.containsKey('rented')) {
      context.handle(_rentedMeta,
          rented.isAcceptableOrUnknown(data['rented']!, _rentedMeta));
    }
    if (data.containsKey('lostQty')) {
      context.handle(_lostQtyMeta,
          lostQty.isAcceptableOrUnknown(data['lostQty']!, _lostQtyMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('purchasePrice')) {
      context.handle(
          _purchasePriceMeta,
          purchasePrice.isAcceptableOrUnknown(
              data['purchasePrice']!, _purchasePriceMeta));
    }
    if (data.containsKey('purchaseDate')) {
      context.handle(
          _purchaseDateMeta,
          purchaseDate.isAcceptableOrUnknown(
              data['purchaseDate']!, _purchaseDateMeta));
    }
    if (data.containsKey('expectedLifeMonths')) {
      context.handle(
          _expectedLifeMonthsMeta,
          expectedLifeMonths.isAcceptableOrUnknown(
              data['expectedLifeMonths']!, _expectedLifeMonthsMeta));
    }
    if (data.containsKey('supplierId')) {
      context.handle(
          _supplierIdMeta,
          supplierId.isAcceptableOrUnknown(
              data['supplierId']!, _supplierIdMeta));
    }
    if (data.containsKey('defaultTaxRate')) {
      context.handle(
          _defaultTaxRateMeta,
          defaultTaxRate.isAcceptableOrUnknown(
              data['defaultTaxRate']!, _defaultTaxRateMeta));
    }
    if (data.containsKey('taxCode')) {
      context.handle(_taxCodeMeta,
          taxCode.isAcceptableOrUnknown(data['taxCode']!, _taxCodeMeta));
    }
    if (data.containsKey('billingUnit')) {
      context.handle(
          _billingUnitMeta,
          billingUnit.isAcceptableOrUnknown(
              data['billingUnit']!, _billingUnitMeta));
    }
    if (data.containsKey('unit')) {
      context.handle(
          _unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    }
    if (data.containsKey('defaultRentalRate')) {
      context.handle(
          _defaultRentalRateMeta,
          defaultRentalRate.isAcceptableOrUnknown(
              data['defaultRentalRate']!, _defaultRentalRateMeta));
    }
    if (data.containsKey('defaultSalePrice')) {
      context.handle(
          _defaultSalePriceMeta,
          defaultSalePrice.isAcceptableOrUnknown(
              data['defaultSalePrice']!, _defaultSalePriceMeta));
    }
    if (data.containsKey('underRepairQty')) {
      context.handle(
          _underRepairQtyMeta,
          underRepairQty.isAcceptableOrUnknown(
              data['underRepairQty']!, _underRepairQtyMeta));
    }
    if (data.containsKey('trackSerials')) {
      context.handle(
          _trackSerialsMeta,
          trackSerials.isAcceptableOrUnknown(
              data['trackSerials']!, _trackSerialsMeta));
    }
    if (data.containsKey('itemType')) {
      context.handle(_itemTypeMeta,
          itemType.isAcceptableOrUnknown(data['itemType']!, _itemTypeMeta));
    }
    if (data.containsKey('rentalTaxCode')) {
      context.handle(
          _rentalTaxCodeMeta,
          rentalTaxCode.isAcceptableOrUnknown(
              data['rentalTaxCode']!, _rentalTaxCodeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Item map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Item(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category']),
      total: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total'])!,
      rented: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rented']),
      lostQty: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}lostQty']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      purchasePrice: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}purchasePrice']),
      purchaseDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}purchaseDate']),
      expectedLifeMonths: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}expectedLifeMonths']),
      supplierId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}supplierId']),
      defaultTaxRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}defaultTaxRate']),
      taxCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxCode']),
      billingUnit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}billingUnit']),
      unit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit']),
      defaultRentalRate: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}defaultRentalRate']),
      defaultSalePrice: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}defaultSalePrice']),
      underRepairQty: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}underRepairQty']),
      trackSerials: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}trackSerials']),
      itemType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}itemType']),
      rentalTaxCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}rentalTaxCode']),
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }
}

class Item extends DataClass implements Insertable<Item> {
  final int id;
  final String name;
  final String? category;
  final int total;
  final int? rented;
  final int? lostQty;
  final String? notes;
  final double? purchasePrice;
  final String? purchaseDate;
  final int? expectedLifeMonths;
  final int? supplierId;
  final double? defaultTaxRate;
  final String? taxCode;
  final String? billingUnit;
  final String? unit;
  final double? defaultRentalRate;
  final double? defaultSalePrice;
  final int? underRepairQty;
  final int? trackSerials;
  final String? itemType;
  final String? rentalTaxCode;
  const Item(
      {required this.id,
      required this.name,
      this.category,
      required this.total,
      this.rented,
      this.lostQty,
      this.notes,
      this.purchasePrice,
      this.purchaseDate,
      this.expectedLifeMonths,
      this.supplierId,
      this.defaultTaxRate,
      this.taxCode,
      this.billingUnit,
      this.unit,
      this.defaultRentalRate,
      this.defaultSalePrice,
      this.underRepairQty,
      this.trackSerials,
      this.itemType,
      this.rentalTaxCode});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['total'] = Variable<int>(total);
    if (!nullToAbsent || rented != null) {
      map['rented'] = Variable<int>(rented);
    }
    if (!nullToAbsent || lostQty != null) {
      map['lostQty'] = Variable<int>(lostQty);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || purchasePrice != null) {
      map['purchasePrice'] = Variable<double>(purchasePrice);
    }
    if (!nullToAbsent || purchaseDate != null) {
      map['purchaseDate'] = Variable<String>(purchaseDate);
    }
    if (!nullToAbsent || expectedLifeMonths != null) {
      map['expectedLifeMonths'] = Variable<int>(expectedLifeMonths);
    }
    if (!nullToAbsent || supplierId != null) {
      map['supplierId'] = Variable<int>(supplierId);
    }
    if (!nullToAbsent || defaultTaxRate != null) {
      map['defaultTaxRate'] = Variable<double>(defaultTaxRate);
    }
    if (!nullToAbsent || taxCode != null) {
      map['taxCode'] = Variable<String>(taxCode);
    }
    if (!nullToAbsent || billingUnit != null) {
      map['billingUnit'] = Variable<String>(billingUnit);
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || defaultRentalRate != null) {
      map['defaultRentalRate'] = Variable<double>(defaultRentalRate);
    }
    if (!nullToAbsent || defaultSalePrice != null) {
      map['defaultSalePrice'] = Variable<double>(defaultSalePrice);
    }
    if (!nullToAbsent || underRepairQty != null) {
      map['underRepairQty'] = Variable<int>(underRepairQty);
    }
    if (!nullToAbsent || trackSerials != null) {
      map['trackSerials'] = Variable<int>(trackSerials);
    }
    if (!nullToAbsent || itemType != null) {
      map['itemType'] = Variable<String>(itemType);
    }
    if (!nullToAbsent || rentalTaxCode != null) {
      map['rentalTaxCode'] = Variable<String>(rentalTaxCode);
    }
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      name: Value(name),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      total: Value(total),
      rented:
          rented == null && nullToAbsent ? const Value.absent() : Value(rented),
      lostQty: lostQty == null && nullToAbsent
          ? const Value.absent()
          : Value(lostQty),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      purchasePrice: purchasePrice == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasePrice),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      expectedLifeMonths: expectedLifeMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedLifeMonths),
      supplierId: supplierId == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierId),
      defaultTaxRate: defaultTaxRate == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultTaxRate),
      taxCode: taxCode == null && nullToAbsent
          ? const Value.absent()
          : Value(taxCode),
      billingUnit: billingUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(billingUnit),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      defaultRentalRate: defaultRentalRate == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultRentalRate),
      defaultSalePrice: defaultSalePrice == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultSalePrice),
      underRepairQty: underRepairQty == null && nullToAbsent
          ? const Value.absent()
          : Value(underRepairQty),
      trackSerials: trackSerials == null && nullToAbsent
          ? const Value.absent()
          : Value(trackSerials),
      itemType: itemType == null && nullToAbsent
          ? const Value.absent()
          : Value(itemType),
      rentalTaxCode: rentalTaxCode == null && nullToAbsent
          ? const Value.absent()
          : Value(rentalTaxCode),
    );
  }

  factory Item.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Item(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String?>(json['category']),
      total: serializer.fromJson<int>(json['total']),
      rented: serializer.fromJson<int?>(json['rented']),
      lostQty: serializer.fromJson<int?>(json['lostQty']),
      notes: serializer.fromJson<String?>(json['notes']),
      purchasePrice: serializer.fromJson<double?>(json['purchasePrice']),
      purchaseDate: serializer.fromJson<String?>(json['purchaseDate']),
      expectedLifeMonths: serializer.fromJson<int?>(json['expectedLifeMonths']),
      supplierId: serializer.fromJson<int?>(json['supplierId']),
      defaultTaxRate: serializer.fromJson<double?>(json['defaultTaxRate']),
      taxCode: serializer.fromJson<String?>(json['taxCode']),
      billingUnit: serializer.fromJson<String?>(json['billingUnit']),
      unit: serializer.fromJson<String?>(json['unit']),
      defaultRentalRate:
          serializer.fromJson<double?>(json['defaultRentalRate']),
      defaultSalePrice: serializer.fromJson<double?>(json['defaultSalePrice']),
      underRepairQty: serializer.fromJson<int?>(json['underRepairQty']),
      trackSerials: serializer.fromJson<int?>(json['trackSerials']),
      itemType: serializer.fromJson<String?>(json['itemType']),
      rentalTaxCode: serializer.fromJson<String?>(json['rentalTaxCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String?>(category),
      'total': serializer.toJson<int>(total),
      'rented': serializer.toJson<int?>(rented),
      'lostQty': serializer.toJson<int?>(lostQty),
      'notes': serializer.toJson<String?>(notes),
      'purchasePrice': serializer.toJson<double?>(purchasePrice),
      'purchaseDate': serializer.toJson<String?>(purchaseDate),
      'expectedLifeMonths': serializer.toJson<int?>(expectedLifeMonths),
      'supplierId': serializer.toJson<int?>(supplierId),
      'defaultTaxRate': serializer.toJson<double?>(defaultTaxRate),
      'taxCode': serializer.toJson<String?>(taxCode),
      'billingUnit': serializer.toJson<String?>(billingUnit),
      'unit': serializer.toJson<String?>(unit),
      'defaultRentalRate': serializer.toJson<double?>(defaultRentalRate),
      'defaultSalePrice': serializer.toJson<double?>(defaultSalePrice),
      'underRepairQty': serializer.toJson<int?>(underRepairQty),
      'trackSerials': serializer.toJson<int?>(trackSerials),
      'itemType': serializer.toJson<String?>(itemType),
      'rentalTaxCode': serializer.toJson<String?>(rentalTaxCode),
    };
  }

  Item copyWith(
          {int? id,
          String? name,
          Value<String?> category = const Value.absent(),
          int? total,
          Value<int?> rented = const Value.absent(),
          Value<int?> lostQty = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<double?> purchasePrice = const Value.absent(),
          Value<String?> purchaseDate = const Value.absent(),
          Value<int?> expectedLifeMonths = const Value.absent(),
          Value<int?> supplierId = const Value.absent(),
          Value<double?> defaultTaxRate = const Value.absent(),
          Value<String?> taxCode = const Value.absent(),
          Value<String?> billingUnit = const Value.absent(),
          Value<String?> unit = const Value.absent(),
          Value<double?> defaultRentalRate = const Value.absent(),
          Value<double?> defaultSalePrice = const Value.absent(),
          Value<int?> underRepairQty = const Value.absent(),
          Value<int?> trackSerials = const Value.absent(),
          Value<String?> itemType = const Value.absent(),
          Value<String?> rentalTaxCode = const Value.absent()}) =>
      Item(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category.present ? category.value : this.category,
        total: total ?? this.total,
        rented: rented.present ? rented.value : this.rented,
        lostQty: lostQty.present ? lostQty.value : this.lostQty,
        notes: notes.present ? notes.value : this.notes,
        purchasePrice:
            purchasePrice.present ? purchasePrice.value : this.purchasePrice,
        purchaseDate:
            purchaseDate.present ? purchaseDate.value : this.purchaseDate,
        expectedLifeMonths: expectedLifeMonths.present
            ? expectedLifeMonths.value
            : this.expectedLifeMonths,
        supplierId: supplierId.present ? supplierId.value : this.supplierId,
        defaultTaxRate:
            defaultTaxRate.present ? defaultTaxRate.value : this.defaultTaxRate,
        taxCode: taxCode.present ? taxCode.value : this.taxCode,
        billingUnit: billingUnit.present ? billingUnit.value : this.billingUnit,
        unit: unit.present ? unit.value : this.unit,
        defaultRentalRate: defaultRentalRate.present
            ? defaultRentalRate.value
            : this.defaultRentalRate,
        defaultSalePrice: defaultSalePrice.present
            ? defaultSalePrice.value
            : this.defaultSalePrice,
        underRepairQty:
            underRepairQty.present ? underRepairQty.value : this.underRepairQty,
        trackSerials:
            trackSerials.present ? trackSerials.value : this.trackSerials,
        itemType: itemType.present ? itemType.value : this.itemType,
        rentalTaxCode:
            rentalTaxCode.present ? rentalTaxCode.value : this.rentalTaxCode,
      );
  Item copyWithCompanion(ItemsCompanion data) {
    return Item(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      total: data.total.present ? data.total.value : this.total,
      rented: data.rented.present ? data.rented.value : this.rented,
      lostQty: data.lostQty.present ? data.lostQty.value : this.lostQty,
      notes: data.notes.present ? data.notes.value : this.notes,
      purchasePrice: data.purchasePrice.present
          ? data.purchasePrice.value
          : this.purchasePrice,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      expectedLifeMonths: data.expectedLifeMonths.present
          ? data.expectedLifeMonths.value
          : this.expectedLifeMonths,
      supplierId:
          data.supplierId.present ? data.supplierId.value : this.supplierId,
      defaultTaxRate: data.defaultTaxRate.present
          ? data.defaultTaxRate.value
          : this.defaultTaxRate,
      taxCode: data.taxCode.present ? data.taxCode.value : this.taxCode,
      billingUnit:
          data.billingUnit.present ? data.billingUnit.value : this.billingUnit,
      unit: data.unit.present ? data.unit.value : this.unit,
      defaultRentalRate: data.defaultRentalRate.present
          ? data.defaultRentalRate.value
          : this.defaultRentalRate,
      defaultSalePrice: data.defaultSalePrice.present
          ? data.defaultSalePrice.value
          : this.defaultSalePrice,
      underRepairQty: data.underRepairQty.present
          ? data.underRepairQty.value
          : this.underRepairQty,
      trackSerials: data.trackSerials.present
          ? data.trackSerials.value
          : this.trackSerials,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      rentalTaxCode: data.rentalTaxCode.present
          ? data.rentalTaxCode.value
          : this.rentalTaxCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Item(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('total: $total, ')
          ..write('rented: $rented, ')
          ..write('lostQty: $lostQty, ')
          ..write('notes: $notes, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('expectedLifeMonths: $expectedLifeMonths, ')
          ..write('supplierId: $supplierId, ')
          ..write('defaultTaxRate: $defaultTaxRate, ')
          ..write('taxCode: $taxCode, ')
          ..write('billingUnit: $billingUnit, ')
          ..write('unit: $unit, ')
          ..write('defaultRentalRate: $defaultRentalRate, ')
          ..write('defaultSalePrice: $defaultSalePrice, ')
          ..write('underRepairQty: $underRepairQty, ')
          ..write('trackSerials: $trackSerials, ')
          ..write('itemType: $itemType, ')
          ..write('rentalTaxCode: $rentalTaxCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        category,
        total,
        rented,
        lostQty,
        notes,
        purchasePrice,
        purchaseDate,
        expectedLifeMonths,
        supplierId,
        defaultTaxRate,
        taxCode,
        billingUnit,
        unit,
        defaultRentalRate,
        defaultSalePrice,
        underRepairQty,
        trackSerials,
        itemType,
        rentalTaxCode
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Item &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.total == this.total &&
          other.rented == this.rented &&
          other.lostQty == this.lostQty &&
          other.notes == this.notes &&
          other.purchasePrice == this.purchasePrice &&
          other.purchaseDate == this.purchaseDate &&
          other.expectedLifeMonths == this.expectedLifeMonths &&
          other.supplierId == this.supplierId &&
          other.defaultTaxRate == this.defaultTaxRate &&
          other.taxCode == this.taxCode &&
          other.billingUnit == this.billingUnit &&
          other.unit == this.unit &&
          other.defaultRentalRate == this.defaultRentalRate &&
          other.defaultSalePrice == this.defaultSalePrice &&
          other.underRepairQty == this.underRepairQty &&
          other.trackSerials == this.trackSerials &&
          other.itemType == this.itemType &&
          other.rentalTaxCode == this.rentalTaxCode);
}

class ItemsCompanion extends UpdateCompanion<Item> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> category;
  final Value<int> total;
  final Value<int?> rented;
  final Value<int?> lostQty;
  final Value<String?> notes;
  final Value<double?> purchasePrice;
  final Value<String?> purchaseDate;
  final Value<int?> expectedLifeMonths;
  final Value<int?> supplierId;
  final Value<double?> defaultTaxRate;
  final Value<String?> taxCode;
  final Value<String?> billingUnit;
  final Value<String?> unit;
  final Value<double?> defaultRentalRate;
  final Value<double?> defaultSalePrice;
  final Value<int?> underRepairQty;
  final Value<int?> trackSerials;
  final Value<String?> itemType;
  final Value<String?> rentalTaxCode;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.total = const Value.absent(),
    this.rented = const Value.absent(),
    this.lostQty = const Value.absent(),
    this.notes = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.expectedLifeMonths = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.defaultTaxRate = const Value.absent(),
    this.taxCode = const Value.absent(),
    this.billingUnit = const Value.absent(),
    this.unit = const Value.absent(),
    this.defaultRentalRate = const Value.absent(),
    this.defaultSalePrice = const Value.absent(),
    this.underRepairQty = const Value.absent(),
    this.trackSerials = const Value.absent(),
    this.itemType = const Value.absent(),
    this.rentalTaxCode = const Value.absent(),
  });
  ItemsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.category = const Value.absent(),
    this.total = const Value.absent(),
    this.rented = const Value.absent(),
    this.lostQty = const Value.absent(),
    this.notes = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.expectedLifeMonths = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.defaultTaxRate = const Value.absent(),
    this.taxCode = const Value.absent(),
    this.billingUnit = const Value.absent(),
    this.unit = const Value.absent(),
    this.defaultRentalRate = const Value.absent(),
    this.defaultSalePrice = const Value.absent(),
    this.underRepairQty = const Value.absent(),
    this.trackSerials = const Value.absent(),
    this.itemType = const Value.absent(),
    this.rentalTaxCode = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Item> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<int>? total,
    Expression<int>? rented,
    Expression<int>? lostQty,
    Expression<String>? notes,
    Expression<double>? purchasePrice,
    Expression<String>? purchaseDate,
    Expression<int>? expectedLifeMonths,
    Expression<int>? supplierId,
    Expression<double>? defaultTaxRate,
    Expression<String>? taxCode,
    Expression<String>? billingUnit,
    Expression<String>? unit,
    Expression<double>? defaultRentalRate,
    Expression<double>? defaultSalePrice,
    Expression<int>? underRepairQty,
    Expression<int>? trackSerials,
    Expression<String>? itemType,
    Expression<String>? rentalTaxCode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (total != null) 'total': total,
      if (rented != null) 'rented': rented,
      if (lostQty != null) 'lostQty': lostQty,
      if (notes != null) 'notes': notes,
      if (purchasePrice != null) 'purchasePrice': purchasePrice,
      if (purchaseDate != null) 'purchaseDate': purchaseDate,
      if (expectedLifeMonths != null) 'expectedLifeMonths': expectedLifeMonths,
      if (supplierId != null) 'supplierId': supplierId,
      if (defaultTaxRate != null) 'defaultTaxRate': defaultTaxRate,
      if (taxCode != null) 'taxCode': taxCode,
      if (billingUnit != null) 'billingUnit': billingUnit,
      if (unit != null) 'unit': unit,
      if (defaultRentalRate != null) 'defaultRentalRate': defaultRentalRate,
      if (defaultSalePrice != null) 'defaultSalePrice': defaultSalePrice,
      if (underRepairQty != null) 'underRepairQty': underRepairQty,
      if (trackSerials != null) 'trackSerials': trackSerials,
      if (itemType != null) 'itemType': itemType,
      if (rentalTaxCode != null) 'rentalTaxCode': rentalTaxCode,
    });
  }

  ItemsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String?>? category,
      Value<int>? total,
      Value<int?>? rented,
      Value<int?>? lostQty,
      Value<String?>? notes,
      Value<double?>? purchasePrice,
      Value<String?>? purchaseDate,
      Value<int?>? expectedLifeMonths,
      Value<int?>? supplierId,
      Value<double?>? defaultTaxRate,
      Value<String?>? taxCode,
      Value<String?>? billingUnit,
      Value<String?>? unit,
      Value<double?>? defaultRentalRate,
      Value<double?>? defaultSalePrice,
      Value<int?>? underRepairQty,
      Value<int?>? trackSerials,
      Value<String?>? itemType,
      Value<String?>? rentalTaxCode}) {
    return ItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      total: total ?? this.total,
      rented: rented ?? this.rented,
      lostQty: lostQty ?? this.lostQty,
      notes: notes ?? this.notes,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      expectedLifeMonths: expectedLifeMonths ?? this.expectedLifeMonths,
      supplierId: supplierId ?? this.supplierId,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      taxCode: taxCode ?? this.taxCode,
      billingUnit: billingUnit ?? this.billingUnit,
      unit: unit ?? this.unit,
      defaultRentalRate: defaultRentalRate ?? this.defaultRentalRate,
      defaultSalePrice: defaultSalePrice ?? this.defaultSalePrice,
      underRepairQty: underRepairQty ?? this.underRepairQty,
      trackSerials: trackSerials ?? this.trackSerials,
      itemType: itemType ?? this.itemType,
      rentalTaxCode: rentalTaxCode ?? this.rentalTaxCode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (rented.present) {
      map['rented'] = Variable<int>(rented.value);
    }
    if (lostQty.present) {
      map['lostQty'] = Variable<int>(lostQty.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (purchasePrice.present) {
      map['purchasePrice'] = Variable<double>(purchasePrice.value);
    }
    if (purchaseDate.present) {
      map['purchaseDate'] = Variable<String>(purchaseDate.value);
    }
    if (expectedLifeMonths.present) {
      map['expectedLifeMonths'] = Variable<int>(expectedLifeMonths.value);
    }
    if (supplierId.present) {
      map['supplierId'] = Variable<int>(supplierId.value);
    }
    if (defaultTaxRate.present) {
      map['defaultTaxRate'] = Variable<double>(defaultTaxRate.value);
    }
    if (taxCode.present) {
      map['taxCode'] = Variable<String>(taxCode.value);
    }
    if (billingUnit.present) {
      map['billingUnit'] = Variable<String>(billingUnit.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (defaultRentalRate.present) {
      map['defaultRentalRate'] = Variable<double>(defaultRentalRate.value);
    }
    if (defaultSalePrice.present) {
      map['defaultSalePrice'] = Variable<double>(defaultSalePrice.value);
    }
    if (underRepairQty.present) {
      map['underRepairQty'] = Variable<int>(underRepairQty.value);
    }
    if (trackSerials.present) {
      map['trackSerials'] = Variable<int>(trackSerials.value);
    }
    if (itemType.present) {
      map['itemType'] = Variable<String>(itemType.value);
    }
    if (rentalTaxCode.present) {
      map['rentalTaxCode'] = Variable<String>(rentalTaxCode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('total: $total, ')
          ..write('rented: $rented, ')
          ..write('lostQty: $lostQty, ')
          ..write('notes: $notes, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('expectedLifeMonths: $expectedLifeMonths, ')
          ..write('supplierId: $supplierId, ')
          ..write('defaultTaxRate: $defaultTaxRate, ')
          ..write('taxCode: $taxCode, ')
          ..write('billingUnit: $billingUnit, ')
          ..write('unit: $unit, ')
          ..write('defaultRentalRate: $defaultRentalRate, ')
          ..write('defaultSalePrice: $defaultSalePrice, ')
          ..write('underRepairQty: $underRepairQty, ')
          ..write('trackSerials: $trackSerials, ')
          ..write('itemType: $itemType, ')
          ..write('rentalTaxCode: $rentalTaxCode')
          ..write(')'))
        .toString();
  }
}

class $RentalsTable extends Rentals with TableInfo<$RentalsTable, Rental> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RentalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
      'itemId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _orderIdMeta =
      const VerificationMeta('orderId');
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
      'orderId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _customerIdMeta =
      const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<int> customerId = GeneratedColumn<int>(
      'customerId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _contractorMeta =
      const VerificationMeta('contractor');
  @override
  late final GeneratedColumn<String> contractor = GeneratedColumn<String>(
      'contractor', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phone2Meta = const VerificationMeta('phone2');
  @override
  late final GeneratedColumn<String> phone2 = GeneratedColumn<String>(
      'phone2', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _addressMeta =
      const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _advanceDepositMeta =
      const VerificationMeta('advanceDeposit');
  @override
  late final GeneratedColumn<double> advanceDeposit = GeneratedColumn<double>(
      'advanceDeposit', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _discountMeta =
      const VerificationMeta('discount');
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
      'discount', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _roundOffMeta =
      const VerificationMeta('roundOff');
  @override
  late final GeneratedColumn<double> roundOff = GeneratedColumn<double>(
      'roundOff', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _badDebtMeta =
      const VerificationMeta('badDebt');
  @override
  late final GeneratedColumn<double> badDebt = GeneratedColumn<double>(
      'badDebt', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<int> qty = GeneratedColumn<int>(
      'qty', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _checkoutDateMeta =
      const VerificationMeta('checkoutDate');
  @override
  late final GeneratedColumn<String> checkoutDate = GeneratedColumn<String>(
      'checkoutDate', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _rentalRateMeta =
      const VerificationMeta('rentalRate');
  @override
  late final GeneratedColumn<double> rentalRate = GeneratedColumn<double>(
      'rentalRate', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _returnedMeta =
      const VerificationMeta('returned');
  @override
  late final GeneratedColumn<int> returned = GeneratedColumn<int>(
      'returned', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _returnDateMeta =
      const VerificationMeta('returnDate');
  @override
  late final GeneratedColumn<String> returnDate = GeneratedColumn<String>(
      'returnDate', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isSettledMeta =
      const VerificationMeta('isSettled');
  @override
  late final GeneratedColumn<int> isSettled = GeneratedColumn<int>(
      'isSettled', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _paymentMethodMeta =
      const VerificationMeta('paymentMethod');
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
      'paymentMethod', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _penaltyFeeMeta =
      const VerificationMeta('penaltyFee');
  @override
  late final GeneratedColumn<double> penaltyFee = GeneratedColumn<double>(
      'penaltyFee', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _damagedQtyMeta =
      const VerificationMeta('damagedQty');
  @override
  late final GeneratedColumn<int> damagedQty = GeneratedColumn<int>(
      'damagedQty', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _deductionMeta =
      const VerificationMeta('deduction');
  @override
  late final GeneratedColumn<double> deduction = GeneratedColumn<double>(
      'deduction', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _isCancelledMeta =
      const VerificationMeta('isCancelled');
  @override
  late final GeneratedColumn<int> isCancelled = GeneratedColumn<int>(
      'isCancelled', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _invoiceNumberMeta =
      const VerificationMeta('invoiceNumber');
  @override
  late final GeneratedColumn<String> invoiceNumber = GeneratedColumn<String>(
      'invoiceNumber', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _voidedAtMeta =
      const VerificationMeta('voidedAt');
  @override
  late final GeneratedColumn<String> voidedAt = GeneratedColumn<String>(
      'voidedAt', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _taxRateMeta =
      const VerificationMeta('taxRate');
  @override
  late final GeneratedColumn<double> taxRate = GeneratedColumn<double>(
      'taxRate', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _taxTypeMeta =
      const VerificationMeta('taxType');
  @override
  late final GeneratedColumn<String> taxType = GeneratedColumn<String>(
      'taxType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _taxModeMeta =
      const VerificationMeta('taxMode');
  @override
  late final GeneratedColumn<String> taxMode = GeneratedColumn<String>(
      'taxMode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _taxCodeMeta =
      const VerificationMeta('taxCode');
  @override
  late final GeneratedColumn<String> taxCode = GeneratedColumn<String>(
      'taxCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _billingUnitMeta =
      const VerificationMeta('billingUnit');
  @override
  late final GeneratedColumn<String> billingUnit = GeneratedColumn<String>(
      'billingUnit', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('day'));
  static const VerificationMeta _expectedReturnDateMeta =
      const VerificationMeta('expectedReturnDate');
  @override
  late final GeneratedColumn<String> expectedReturnDate =
      GeneratedColumn<String>('expectedReturnDate', aliasedName, true,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant(''));
  static const VerificationMeta _orderTypeMeta =
      const VerificationMeta('orderType');
  @override
  late final GeneratedColumn<String> orderType = GeneratedColumn<String>(
      'orderType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('rental'));
  static const VerificationMeta _costBasisMeta =
      const VerificationMeta('costBasis');
  @override
  late final GeneratedColumn<double> costBasis = GeneratedColumn<double>(
      'costBasis', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        itemId,
        orderId,
        customerId,
        contractor,
        phone,
        phone2,
        address,
        advanceDeposit,
        discount,
        roundOff,
        badDebt,
        qty,
        checkoutDate,
        rentalRate,
        returned,
        returnDate,
        notes,
        isSettled,
        paymentMethod,
        penaltyFee,
        damagedQty,
        deduction,
        isCancelled,
        invoiceNumber,
        voidedAt,
        taxRate,
        taxType,
        taxMode,
        taxCode,
        billingUnit,
        expectedReturnDate,
        orderType,
        costBasis
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rentals';
  @override
  VerificationContext validateIntegrity(Insertable<Rental> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('itemId')) {
      context.handle(_itemIdMeta,
          itemId.isAcceptableOrUnknown(data['itemId']!, _itemIdMeta));
    }
    if (data.containsKey('orderId')) {
      context.handle(_orderIdMeta,
          orderId.isAcceptableOrUnknown(data['orderId']!, _orderIdMeta));
    }
    if (data.containsKey('customerId')) {
      context.handle(
          _customerIdMeta,
          customerId.isAcceptableOrUnknown(
              data['customerId']!, _customerIdMeta));
    }
    if (data.containsKey('contractor')) {
      context.handle(
          _contractorMeta,
          contractor.isAcceptableOrUnknown(
              data['contractor']!, _contractorMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('phone2')) {
      context.handle(_phone2Meta,
          phone2.isAcceptableOrUnknown(data['phone2']!, _phone2Meta));
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('advanceDeposit')) {
      context.handle(
          _advanceDepositMeta,
          advanceDeposit.isAcceptableOrUnknown(
              data['advanceDeposit']!, _advanceDepositMeta));
    }
    if (data.containsKey('discount')) {
      context.handle(_discountMeta,
          discount.isAcceptableOrUnknown(data['discount']!, _discountMeta));
    }
    if (data.containsKey('roundOff')) {
      context.handle(_roundOffMeta,
          roundOff.isAcceptableOrUnknown(data['roundOff']!, _roundOffMeta));
    }
    if (data.containsKey('badDebt')) {
      context.handle(_badDebtMeta,
          badDebt.isAcceptableOrUnknown(data['badDebt']!, _badDebtMeta));
    }
    if (data.containsKey('qty')) {
      context.handle(
          _qtyMeta, qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta));
    }
    if (data.containsKey('checkoutDate')) {
      context.handle(
          _checkoutDateMeta,
          checkoutDate.isAcceptableOrUnknown(
              data['checkoutDate']!, _checkoutDateMeta));
    }
    if (data.containsKey('rentalRate')) {
      context.handle(
          _rentalRateMeta,
          rentalRate.isAcceptableOrUnknown(
              data['rentalRate']!, _rentalRateMeta));
    }
    if (data.containsKey('returned')) {
      context.handle(_returnedMeta,
          returned.isAcceptableOrUnknown(data['returned']!, _returnedMeta));
    }
    if (data.containsKey('returnDate')) {
      context.handle(
          _returnDateMeta,
          returnDate.isAcceptableOrUnknown(
              data['returnDate']!, _returnDateMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('isSettled')) {
      context.handle(_isSettledMeta,
          isSettled.isAcceptableOrUnknown(data['isSettled']!, _isSettledMeta));
    }
    if (data.containsKey('paymentMethod')) {
      context.handle(
          _paymentMethodMeta,
          paymentMethod.isAcceptableOrUnknown(
              data['paymentMethod']!, _paymentMethodMeta));
    }
    if (data.containsKey('penaltyFee')) {
      context.handle(
          _penaltyFeeMeta,
          penaltyFee.isAcceptableOrUnknown(
              data['penaltyFee']!, _penaltyFeeMeta));
    }
    if (data.containsKey('damagedQty')) {
      context.handle(
          _damagedQtyMeta,
          damagedQty.isAcceptableOrUnknown(
              data['damagedQty']!, _damagedQtyMeta));
    }
    if (data.containsKey('deduction')) {
      context.handle(_deductionMeta,
          deduction.isAcceptableOrUnknown(data['deduction']!, _deductionMeta));
    }
    if (data.containsKey('isCancelled')) {
      context.handle(
          _isCancelledMeta,
          isCancelled.isAcceptableOrUnknown(
              data['isCancelled']!, _isCancelledMeta));
    }
    if (data.containsKey('invoiceNumber')) {
      context.handle(
          _invoiceNumberMeta,
          invoiceNumber.isAcceptableOrUnknown(
              data['invoiceNumber']!, _invoiceNumberMeta));
    }
    if (data.containsKey('voidedAt')) {
      context.handle(_voidedAtMeta,
          voidedAt.isAcceptableOrUnknown(data['voidedAt']!, _voidedAtMeta));
    }
    if (data.containsKey('taxRate')) {
      context.handle(_taxRateMeta,
          taxRate.isAcceptableOrUnknown(data['taxRate']!, _taxRateMeta));
    }
    if (data.containsKey('taxType')) {
      context.handle(_taxTypeMeta,
          taxType.isAcceptableOrUnknown(data['taxType']!, _taxTypeMeta));
    }
    if (data.containsKey('taxMode')) {
      context.handle(_taxModeMeta,
          taxMode.isAcceptableOrUnknown(data['taxMode']!, _taxModeMeta));
    }
    if (data.containsKey('taxCode')) {
      context.handle(_taxCodeMeta,
          taxCode.isAcceptableOrUnknown(data['taxCode']!, _taxCodeMeta));
    }
    if (data.containsKey('billingUnit')) {
      context.handle(
          _billingUnitMeta,
          billingUnit.isAcceptableOrUnknown(
              data['billingUnit']!, _billingUnitMeta));
    }
    if (data.containsKey('expectedReturnDate')) {
      context.handle(
          _expectedReturnDateMeta,
          expectedReturnDate.isAcceptableOrUnknown(
              data['expectedReturnDate']!, _expectedReturnDateMeta));
    }
    if (data.containsKey('orderType')) {
      context.handle(_orderTypeMeta,
          orderType.isAcceptableOrUnknown(data['orderType']!, _orderTypeMeta));
    }
    if (data.containsKey('costBasis')) {
      context.handle(_costBasisMeta,
          costBasis.isAcceptableOrUnknown(data['costBasis']!, _costBasisMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Rental map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rental(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      itemId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}itemId']),
      orderId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}orderId']),
      customerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}customerId']),
      contractor: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contractor']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      phone2: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone2']),
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address']),
      advanceDeposit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}advanceDeposit']),
      discount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}discount']),
      roundOff: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}roundOff']),
      badDebt: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}badDebt']),
      qty: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}qty']),
      checkoutDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}checkoutDate']),
      rentalRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rentalRate']),
      returned: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}returned']),
      returnDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}returnDate']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      isSettled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isSettled']),
      paymentMethod: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}paymentMethod']),
      penaltyFee: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}penaltyFee']),
      damagedQty: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}damagedQty']),
      deduction: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}deduction']),
      isCancelled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isCancelled']),
      invoiceNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoiceNumber']),
      voidedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}voidedAt']),
      taxRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}taxRate']),
      taxType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxType']),
      taxMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxMode']),
      taxCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxCode']),
      billingUnit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}billingUnit']),
      expectedReturnDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}expectedReturnDate']),
      orderType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}orderType']),
      costBasis: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}costBasis']),
    );
  }

  @override
  $RentalsTable createAlias(String alias) {
    return $RentalsTable(attachedDatabase, alias);
  }
}

class Rental extends DataClass implements Insertable<Rental> {
  final int id;
  final int? itemId;
  final int? orderId;
  final int? customerId;
  final String? contractor;
  final String? phone;
  final String? phone2;
  final String? address;
  final double? advanceDeposit;
  final double? discount;
  final double? roundOff;
  final double? badDebt;
  final int? qty;
  final String? checkoutDate;
  final double? rentalRate;
  final int? returned;
  final String? returnDate;
  final String? notes;
  final int? isSettled;
  final String? paymentMethod;
  final double? penaltyFee;
  final int? damagedQty;
  final double? deduction;
  final int? isCancelled;
  final String? invoiceNumber;
  final String? voidedAt;
  final double? taxRate;
  final String? taxType;
  final String? taxMode;
  final String? taxCode;
  final String? billingUnit;
  final String? expectedReturnDate;
  final String? orderType;
  final double? costBasis;
  const Rental(
      {required this.id,
      this.itemId,
      this.orderId,
      this.customerId,
      this.contractor,
      this.phone,
      this.phone2,
      this.address,
      this.advanceDeposit,
      this.discount,
      this.roundOff,
      this.badDebt,
      this.qty,
      this.checkoutDate,
      this.rentalRate,
      this.returned,
      this.returnDate,
      this.notes,
      this.isSettled,
      this.paymentMethod,
      this.penaltyFee,
      this.damagedQty,
      this.deduction,
      this.isCancelled,
      this.invoiceNumber,
      this.voidedAt,
      this.taxRate,
      this.taxType,
      this.taxMode,
      this.taxCode,
      this.billingUnit,
      this.expectedReturnDate,
      this.orderType,
      this.costBasis});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || itemId != null) {
      map['itemId'] = Variable<int>(itemId);
    }
    if (!nullToAbsent || orderId != null) {
      map['orderId'] = Variable<int>(orderId);
    }
    if (!nullToAbsent || customerId != null) {
      map['customerId'] = Variable<int>(customerId);
    }
    if (!nullToAbsent || contractor != null) {
      map['contractor'] = Variable<String>(contractor);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || phone2 != null) {
      map['phone2'] = Variable<String>(phone2);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || advanceDeposit != null) {
      map['advanceDeposit'] = Variable<double>(advanceDeposit);
    }
    if (!nullToAbsent || discount != null) {
      map['discount'] = Variable<double>(discount);
    }
    if (!nullToAbsent || roundOff != null) {
      map['roundOff'] = Variable<double>(roundOff);
    }
    if (!nullToAbsent || badDebt != null) {
      map['badDebt'] = Variable<double>(badDebt);
    }
    if (!nullToAbsent || qty != null) {
      map['qty'] = Variable<int>(qty);
    }
    if (!nullToAbsent || checkoutDate != null) {
      map['checkoutDate'] = Variable<String>(checkoutDate);
    }
    if (!nullToAbsent || rentalRate != null) {
      map['rentalRate'] = Variable<double>(rentalRate);
    }
    if (!nullToAbsent || returned != null) {
      map['returned'] = Variable<int>(returned);
    }
    if (!nullToAbsent || returnDate != null) {
      map['returnDate'] = Variable<String>(returnDate);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || isSettled != null) {
      map['isSettled'] = Variable<int>(isSettled);
    }
    if (!nullToAbsent || paymentMethod != null) {
      map['paymentMethod'] = Variable<String>(paymentMethod);
    }
    if (!nullToAbsent || penaltyFee != null) {
      map['penaltyFee'] = Variable<double>(penaltyFee);
    }
    if (!nullToAbsent || damagedQty != null) {
      map['damagedQty'] = Variable<int>(damagedQty);
    }
    if (!nullToAbsent || deduction != null) {
      map['deduction'] = Variable<double>(deduction);
    }
    if (!nullToAbsent || isCancelled != null) {
      map['isCancelled'] = Variable<int>(isCancelled);
    }
    if (!nullToAbsent || invoiceNumber != null) {
      map['invoiceNumber'] = Variable<String>(invoiceNumber);
    }
    if (!nullToAbsent || voidedAt != null) {
      map['voidedAt'] = Variable<String>(voidedAt);
    }
    if (!nullToAbsent || taxRate != null) {
      map['taxRate'] = Variable<double>(taxRate);
    }
    if (!nullToAbsent || taxType != null) {
      map['taxType'] = Variable<String>(taxType);
    }
    if (!nullToAbsent || taxMode != null) {
      map['taxMode'] = Variable<String>(taxMode);
    }
    if (!nullToAbsent || taxCode != null) {
      map['taxCode'] = Variable<String>(taxCode);
    }
    if (!nullToAbsent || billingUnit != null) {
      map['billingUnit'] = Variable<String>(billingUnit);
    }
    if (!nullToAbsent || expectedReturnDate != null) {
      map['expectedReturnDate'] = Variable<String>(expectedReturnDate);
    }
    if (!nullToAbsent || orderType != null) {
      map['orderType'] = Variable<String>(orderType);
    }
    if (!nullToAbsent || costBasis != null) {
      map['costBasis'] = Variable<double>(costBasis);
    }
    return map;
  }

  RentalsCompanion toCompanion(bool nullToAbsent) {
    return RentalsCompanion(
      id: Value(id),
      itemId:
          itemId == null && nullToAbsent ? const Value.absent() : Value(itemId),
      orderId: orderId == null && nullToAbsent
          ? const Value.absent()
          : Value(orderId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      contractor: contractor == null && nullToAbsent
          ? const Value.absent()
          : Value(contractor),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      phone2:
          phone2 == null && nullToAbsent ? const Value.absent() : Value(phone2),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      advanceDeposit: advanceDeposit == null && nullToAbsent
          ? const Value.absent()
          : Value(advanceDeposit),
      discount: discount == null && nullToAbsent
          ? const Value.absent()
          : Value(discount),
      roundOff: roundOff == null && nullToAbsent
          ? const Value.absent()
          : Value(roundOff),
      badDebt: badDebt == null && nullToAbsent
          ? const Value.absent()
          : Value(badDebt),
      qty: qty == null && nullToAbsent ? const Value.absent() : Value(qty),
      checkoutDate: checkoutDate == null && nullToAbsent
          ? const Value.absent()
          : Value(checkoutDate),
      rentalRate: rentalRate == null && nullToAbsent
          ? const Value.absent()
          : Value(rentalRate),
      returned: returned == null && nullToAbsent
          ? const Value.absent()
          : Value(returned),
      returnDate: returnDate == null && nullToAbsent
          ? const Value.absent()
          : Value(returnDate),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      isSettled: isSettled == null && nullToAbsent
          ? const Value.absent()
          : Value(isSettled),
      paymentMethod: paymentMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMethod),
      penaltyFee: penaltyFee == null && nullToAbsent
          ? const Value.absent()
          : Value(penaltyFee),
      damagedQty: damagedQty == null && nullToAbsent
          ? const Value.absent()
          : Value(damagedQty),
      deduction: deduction == null && nullToAbsent
          ? const Value.absent()
          : Value(deduction),
      isCancelled: isCancelled == null && nullToAbsent
          ? const Value.absent()
          : Value(isCancelled),
      invoiceNumber: invoiceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceNumber),
      voidedAt: voidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedAt),
      taxRate: taxRate == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRate),
      taxType: taxType == null && nullToAbsent
          ? const Value.absent()
          : Value(taxType),
      taxMode: taxMode == null && nullToAbsent
          ? const Value.absent()
          : Value(taxMode),
      taxCode: taxCode == null && nullToAbsent
          ? const Value.absent()
          : Value(taxCode),
      billingUnit: billingUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(billingUnit),
      expectedReturnDate: expectedReturnDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedReturnDate),
      orderType: orderType == null && nullToAbsent
          ? const Value.absent()
          : Value(orderType),
      costBasis: costBasis == null && nullToAbsent
          ? const Value.absent()
          : Value(costBasis),
    );
  }

  factory Rental.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Rental(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<int?>(json['itemId']),
      orderId: serializer.fromJson<int?>(json['orderId']),
      customerId: serializer.fromJson<int?>(json['customerId']),
      contractor: serializer.fromJson<String?>(json['contractor']),
      phone: serializer.fromJson<String?>(json['phone']),
      phone2: serializer.fromJson<String?>(json['phone2']),
      address: serializer.fromJson<String?>(json['address']),
      advanceDeposit: serializer.fromJson<double?>(json['advanceDeposit']),
      discount: serializer.fromJson<double?>(json['discount']),
      roundOff: serializer.fromJson<double?>(json['roundOff']),
      badDebt: serializer.fromJson<double?>(json['badDebt']),
      qty: serializer.fromJson<int?>(json['qty']),
      checkoutDate: serializer.fromJson<String?>(json['checkoutDate']),
      rentalRate: serializer.fromJson<double?>(json['rentalRate']),
      returned: serializer.fromJson<int?>(json['returned']),
      returnDate: serializer.fromJson<String?>(json['returnDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      isSettled: serializer.fromJson<int?>(json['isSettled']),
      paymentMethod: serializer.fromJson<String?>(json['paymentMethod']),
      penaltyFee: serializer.fromJson<double?>(json['penaltyFee']),
      damagedQty: serializer.fromJson<int?>(json['damagedQty']),
      deduction: serializer.fromJson<double?>(json['deduction']),
      isCancelled: serializer.fromJson<int?>(json['isCancelled']),
      invoiceNumber: serializer.fromJson<String?>(json['invoiceNumber']),
      voidedAt: serializer.fromJson<String?>(json['voidedAt']),
      taxRate: serializer.fromJson<double?>(json['taxRate']),
      taxType: serializer.fromJson<String?>(json['taxType']),
      taxMode: serializer.fromJson<String?>(json['taxMode']),
      taxCode: serializer.fromJson<String?>(json['taxCode']),
      billingUnit: serializer.fromJson<String?>(json['billingUnit']),
      expectedReturnDate:
          serializer.fromJson<String?>(json['expectedReturnDate']),
      orderType: serializer.fromJson<String?>(json['orderType']),
      costBasis: serializer.fromJson<double?>(json['costBasis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<int?>(itemId),
      'orderId': serializer.toJson<int?>(orderId),
      'customerId': serializer.toJson<int?>(customerId),
      'contractor': serializer.toJson<String?>(contractor),
      'phone': serializer.toJson<String?>(phone),
      'phone2': serializer.toJson<String?>(phone2),
      'address': serializer.toJson<String?>(address),
      'advanceDeposit': serializer.toJson<double?>(advanceDeposit),
      'discount': serializer.toJson<double?>(discount),
      'roundOff': serializer.toJson<double?>(roundOff),
      'badDebt': serializer.toJson<double?>(badDebt),
      'qty': serializer.toJson<int?>(qty),
      'checkoutDate': serializer.toJson<String?>(checkoutDate),
      'rentalRate': serializer.toJson<double?>(rentalRate),
      'returned': serializer.toJson<int?>(returned),
      'returnDate': serializer.toJson<String?>(returnDate),
      'notes': serializer.toJson<String?>(notes),
      'isSettled': serializer.toJson<int?>(isSettled),
      'paymentMethod': serializer.toJson<String?>(paymentMethod),
      'penaltyFee': serializer.toJson<double?>(penaltyFee),
      'damagedQty': serializer.toJson<int?>(damagedQty),
      'deduction': serializer.toJson<double?>(deduction),
      'isCancelled': serializer.toJson<int?>(isCancelled),
      'invoiceNumber': serializer.toJson<String?>(invoiceNumber),
      'voidedAt': serializer.toJson<String?>(voidedAt),
      'taxRate': serializer.toJson<double?>(taxRate),
      'taxType': serializer.toJson<String?>(taxType),
      'taxMode': serializer.toJson<String?>(taxMode),
      'taxCode': serializer.toJson<String?>(taxCode),
      'billingUnit': serializer.toJson<String?>(billingUnit),
      'expectedReturnDate': serializer.toJson<String?>(expectedReturnDate),
      'orderType': serializer.toJson<String?>(orderType),
      'costBasis': serializer.toJson<double?>(costBasis),
    };
  }

  Rental copyWith(
          {int? id,
          Value<int?> itemId = const Value.absent(),
          Value<int?> orderId = const Value.absent(),
          Value<int?> customerId = const Value.absent(),
          Value<String?> contractor = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          Value<String?> phone2 = const Value.absent(),
          Value<String?> address = const Value.absent(),
          Value<double?> advanceDeposit = const Value.absent(),
          Value<double?> discount = const Value.absent(),
          Value<double?> roundOff = const Value.absent(),
          Value<double?> badDebt = const Value.absent(),
          Value<int?> qty = const Value.absent(),
          Value<String?> checkoutDate = const Value.absent(),
          Value<double?> rentalRate = const Value.absent(),
          Value<int?> returned = const Value.absent(),
          Value<String?> returnDate = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<int?> isSettled = const Value.absent(),
          Value<String?> paymentMethod = const Value.absent(),
          Value<double?> penaltyFee = const Value.absent(),
          Value<int?> damagedQty = const Value.absent(),
          Value<double?> deduction = const Value.absent(),
          Value<int?> isCancelled = const Value.absent(),
          Value<String?> invoiceNumber = const Value.absent(),
          Value<String?> voidedAt = const Value.absent(),
          Value<double?> taxRate = const Value.absent(),
          Value<String?> taxType = const Value.absent(),
          Value<String?> taxMode = const Value.absent(),
          Value<String?> taxCode = const Value.absent(),
          Value<String?> billingUnit = const Value.absent(),
          Value<String?> expectedReturnDate = const Value.absent(),
          Value<String?> orderType = const Value.absent(),
          Value<double?> costBasis = const Value.absent()}) =>
      Rental(
        id: id ?? this.id,
        itemId: itemId.present ? itemId.value : this.itemId,
        orderId: orderId.present ? orderId.value : this.orderId,
        customerId: customerId.present ? customerId.value : this.customerId,
        contractor: contractor.present ? contractor.value : this.contractor,
        phone: phone.present ? phone.value : this.phone,
        phone2: phone2.present ? phone2.value : this.phone2,
        address: address.present ? address.value : this.address,
        advanceDeposit:
            advanceDeposit.present ? advanceDeposit.value : this.advanceDeposit,
        discount: discount.present ? discount.value : this.discount,
        roundOff: roundOff.present ? roundOff.value : this.roundOff,
        badDebt: badDebt.present ? badDebt.value : this.badDebt,
        qty: qty.present ? qty.value : this.qty,
        checkoutDate:
            checkoutDate.present ? checkoutDate.value : this.checkoutDate,
        rentalRate: rentalRate.present ? rentalRate.value : this.rentalRate,
        returned: returned.present ? returned.value : this.returned,
        returnDate: returnDate.present ? returnDate.value : this.returnDate,
        notes: notes.present ? notes.value : this.notes,
        isSettled: isSettled.present ? isSettled.value : this.isSettled,
        paymentMethod:
            paymentMethod.present ? paymentMethod.value : this.paymentMethod,
        penaltyFee: penaltyFee.present ? penaltyFee.value : this.penaltyFee,
        damagedQty: damagedQty.present ? damagedQty.value : this.damagedQty,
        deduction: deduction.present ? deduction.value : this.deduction,
        isCancelled: isCancelled.present ? isCancelled.value : this.isCancelled,
        invoiceNumber:
            invoiceNumber.present ? invoiceNumber.value : this.invoiceNumber,
        voidedAt: voidedAt.present ? voidedAt.value : this.voidedAt,
        taxRate: taxRate.present ? taxRate.value : this.taxRate,
        taxType: taxType.present ? taxType.value : this.taxType,
        taxMode: taxMode.present ? taxMode.value : this.taxMode,
        taxCode: taxCode.present ? taxCode.value : this.taxCode,
        billingUnit: billingUnit.present ? billingUnit.value : this.billingUnit,
        expectedReturnDate: expectedReturnDate.present
            ? expectedReturnDate.value
            : this.expectedReturnDate,
        orderType: orderType.present ? orderType.value : this.orderType,
        costBasis: costBasis.present ? costBasis.value : this.costBasis,
      );
  Rental copyWithCompanion(RentalsCompanion data) {
    return Rental(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      contractor:
          data.contractor.present ? data.contractor.value : this.contractor,
      phone: data.phone.present ? data.phone.value : this.phone,
      phone2: data.phone2.present ? data.phone2.value : this.phone2,
      address: data.address.present ? data.address.value : this.address,
      advanceDeposit: data.advanceDeposit.present
          ? data.advanceDeposit.value
          : this.advanceDeposit,
      discount: data.discount.present ? data.discount.value : this.discount,
      roundOff: data.roundOff.present ? data.roundOff.value : this.roundOff,
      badDebt: data.badDebt.present ? data.badDebt.value : this.badDebt,
      qty: data.qty.present ? data.qty.value : this.qty,
      checkoutDate: data.checkoutDate.present
          ? data.checkoutDate.value
          : this.checkoutDate,
      rentalRate:
          data.rentalRate.present ? data.rentalRate.value : this.rentalRate,
      returned: data.returned.present ? data.returned.value : this.returned,
      returnDate:
          data.returnDate.present ? data.returnDate.value : this.returnDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      isSettled: data.isSettled.present ? data.isSettled.value : this.isSettled,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      penaltyFee:
          data.penaltyFee.present ? data.penaltyFee.value : this.penaltyFee,
      damagedQty:
          data.damagedQty.present ? data.damagedQty.value : this.damagedQty,
      deduction: data.deduction.present ? data.deduction.value : this.deduction,
      isCancelled:
          data.isCancelled.present ? data.isCancelled.value : this.isCancelled,
      invoiceNumber: data.invoiceNumber.present
          ? data.invoiceNumber.value
          : this.invoiceNumber,
      voidedAt: data.voidedAt.present ? data.voidedAt.value : this.voidedAt,
      taxRate: data.taxRate.present ? data.taxRate.value : this.taxRate,
      taxType: data.taxType.present ? data.taxType.value : this.taxType,
      taxMode: data.taxMode.present ? data.taxMode.value : this.taxMode,
      taxCode: data.taxCode.present ? data.taxCode.value : this.taxCode,
      billingUnit:
          data.billingUnit.present ? data.billingUnit.value : this.billingUnit,
      expectedReturnDate: data.expectedReturnDate.present
          ? data.expectedReturnDate.value
          : this.expectedReturnDate,
      orderType: data.orderType.present ? data.orderType.value : this.orderType,
      costBasis: data.costBasis.present ? data.costBasis.value : this.costBasis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Rental(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('orderId: $orderId, ')
          ..write('customerId: $customerId, ')
          ..write('contractor: $contractor, ')
          ..write('phone: $phone, ')
          ..write('phone2: $phone2, ')
          ..write('address: $address, ')
          ..write('advanceDeposit: $advanceDeposit, ')
          ..write('discount: $discount, ')
          ..write('roundOff: $roundOff, ')
          ..write('badDebt: $badDebt, ')
          ..write('qty: $qty, ')
          ..write('checkoutDate: $checkoutDate, ')
          ..write('rentalRate: $rentalRate, ')
          ..write('returned: $returned, ')
          ..write('returnDate: $returnDate, ')
          ..write('notes: $notes, ')
          ..write('isSettled: $isSettled, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('penaltyFee: $penaltyFee, ')
          ..write('damagedQty: $damagedQty, ')
          ..write('deduction: $deduction, ')
          ..write('isCancelled: $isCancelled, ')
          ..write('invoiceNumber: $invoiceNumber, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxType: $taxType, ')
          ..write('taxMode: $taxMode, ')
          ..write('taxCode: $taxCode, ')
          ..write('billingUnit: $billingUnit, ')
          ..write('expectedReturnDate: $expectedReturnDate, ')
          ..write('orderType: $orderType, ')
          ..write('costBasis: $costBasis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        itemId,
        orderId,
        customerId,
        contractor,
        phone,
        phone2,
        address,
        advanceDeposit,
        discount,
        roundOff,
        badDebt,
        qty,
        checkoutDate,
        rentalRate,
        returned,
        returnDate,
        notes,
        isSettled,
        paymentMethod,
        penaltyFee,
        damagedQty,
        deduction,
        isCancelled,
        invoiceNumber,
        voidedAt,
        taxRate,
        taxType,
        taxMode,
        taxCode,
        billingUnit,
        expectedReturnDate,
        orderType,
        costBasis
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Rental &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.orderId == this.orderId &&
          other.customerId == this.customerId &&
          other.contractor == this.contractor &&
          other.phone == this.phone &&
          other.phone2 == this.phone2 &&
          other.address == this.address &&
          other.advanceDeposit == this.advanceDeposit &&
          other.discount == this.discount &&
          other.roundOff == this.roundOff &&
          other.badDebt == this.badDebt &&
          other.qty == this.qty &&
          other.checkoutDate == this.checkoutDate &&
          other.rentalRate == this.rentalRate &&
          other.returned == this.returned &&
          other.returnDate == this.returnDate &&
          other.notes == this.notes &&
          other.isSettled == this.isSettled &&
          other.paymentMethod == this.paymentMethod &&
          other.penaltyFee == this.penaltyFee &&
          other.damagedQty == this.damagedQty &&
          other.deduction == this.deduction &&
          other.isCancelled == this.isCancelled &&
          other.invoiceNumber == this.invoiceNumber &&
          other.voidedAt == this.voidedAt &&
          other.taxRate == this.taxRate &&
          other.taxType == this.taxType &&
          other.taxMode == this.taxMode &&
          other.taxCode == this.taxCode &&
          other.billingUnit == this.billingUnit &&
          other.expectedReturnDate == this.expectedReturnDate &&
          other.orderType == this.orderType &&
          other.costBasis == this.costBasis);
}

class RentalsCompanion extends UpdateCompanion<Rental> {
  final Value<int> id;
  final Value<int?> itemId;
  final Value<int?> orderId;
  final Value<int?> customerId;
  final Value<String?> contractor;
  final Value<String?> phone;
  final Value<String?> phone2;
  final Value<String?> address;
  final Value<double?> advanceDeposit;
  final Value<double?> discount;
  final Value<double?> roundOff;
  final Value<double?> badDebt;
  final Value<int?> qty;
  final Value<String?> checkoutDate;
  final Value<double?> rentalRate;
  final Value<int?> returned;
  final Value<String?> returnDate;
  final Value<String?> notes;
  final Value<int?> isSettled;
  final Value<String?> paymentMethod;
  final Value<double?> penaltyFee;
  final Value<int?> damagedQty;
  final Value<double?> deduction;
  final Value<int?> isCancelled;
  final Value<String?> invoiceNumber;
  final Value<String?> voidedAt;
  final Value<double?> taxRate;
  final Value<String?> taxType;
  final Value<String?> taxMode;
  final Value<String?> taxCode;
  final Value<String?> billingUnit;
  final Value<String?> expectedReturnDate;
  final Value<String?> orderType;
  final Value<double?> costBasis;
  const RentalsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.contractor = const Value.absent(),
    this.phone = const Value.absent(),
    this.phone2 = const Value.absent(),
    this.address = const Value.absent(),
    this.advanceDeposit = const Value.absent(),
    this.discount = const Value.absent(),
    this.roundOff = const Value.absent(),
    this.badDebt = const Value.absent(),
    this.qty = const Value.absent(),
    this.checkoutDate = const Value.absent(),
    this.rentalRate = const Value.absent(),
    this.returned = const Value.absent(),
    this.returnDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.isSettled = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.penaltyFee = const Value.absent(),
    this.damagedQty = const Value.absent(),
    this.deduction = const Value.absent(),
    this.isCancelled = const Value.absent(),
    this.invoiceNumber = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxType = const Value.absent(),
    this.taxMode = const Value.absent(),
    this.taxCode = const Value.absent(),
    this.billingUnit = const Value.absent(),
    this.expectedReturnDate = const Value.absent(),
    this.orderType = const Value.absent(),
    this.costBasis = const Value.absent(),
  });
  RentalsCompanion.insert({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.contractor = const Value.absent(),
    this.phone = const Value.absent(),
    this.phone2 = const Value.absent(),
    this.address = const Value.absent(),
    this.advanceDeposit = const Value.absent(),
    this.discount = const Value.absent(),
    this.roundOff = const Value.absent(),
    this.badDebt = const Value.absent(),
    this.qty = const Value.absent(),
    this.checkoutDate = const Value.absent(),
    this.rentalRate = const Value.absent(),
    this.returned = const Value.absent(),
    this.returnDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.isSettled = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.penaltyFee = const Value.absent(),
    this.damagedQty = const Value.absent(),
    this.deduction = const Value.absent(),
    this.isCancelled = const Value.absent(),
    this.invoiceNumber = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxType = const Value.absent(),
    this.taxMode = const Value.absent(),
    this.taxCode = const Value.absent(),
    this.billingUnit = const Value.absent(),
    this.expectedReturnDate = const Value.absent(),
    this.orderType = const Value.absent(),
    this.costBasis = const Value.absent(),
  });
  static Insertable<Rental> custom({
    Expression<int>? id,
    Expression<int>? itemId,
    Expression<int>? orderId,
    Expression<int>? customerId,
    Expression<String>? contractor,
    Expression<String>? phone,
    Expression<String>? phone2,
    Expression<String>? address,
    Expression<double>? advanceDeposit,
    Expression<double>? discount,
    Expression<double>? roundOff,
    Expression<double>? badDebt,
    Expression<int>? qty,
    Expression<String>? checkoutDate,
    Expression<double>? rentalRate,
    Expression<int>? returned,
    Expression<String>? returnDate,
    Expression<String>? notes,
    Expression<int>? isSettled,
    Expression<String>? paymentMethod,
    Expression<double>? penaltyFee,
    Expression<int>? damagedQty,
    Expression<double>? deduction,
    Expression<int>? isCancelled,
    Expression<String>? invoiceNumber,
    Expression<String>? voidedAt,
    Expression<double>? taxRate,
    Expression<String>? taxType,
    Expression<String>? taxMode,
    Expression<String>? taxCode,
    Expression<String>? billingUnit,
    Expression<String>? expectedReturnDate,
    Expression<String>? orderType,
    Expression<double>? costBasis,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'itemId': itemId,
      if (orderId != null) 'orderId': orderId,
      if (customerId != null) 'customerId': customerId,
      if (contractor != null) 'contractor': contractor,
      if (phone != null) 'phone': phone,
      if (phone2 != null) 'phone2': phone2,
      if (address != null) 'address': address,
      if (advanceDeposit != null) 'advanceDeposit': advanceDeposit,
      if (discount != null) 'discount': discount,
      if (roundOff != null) 'roundOff': roundOff,
      if (badDebt != null) 'badDebt': badDebt,
      if (qty != null) 'qty': qty,
      if (checkoutDate != null) 'checkoutDate': checkoutDate,
      if (rentalRate != null) 'rentalRate': rentalRate,
      if (returned != null) 'returned': returned,
      if (returnDate != null) 'returnDate': returnDate,
      if (notes != null) 'notes': notes,
      if (isSettled != null) 'isSettled': isSettled,
      if (paymentMethod != null) 'paymentMethod': paymentMethod,
      if (penaltyFee != null) 'penaltyFee': penaltyFee,
      if (damagedQty != null) 'damagedQty': damagedQty,
      if (deduction != null) 'deduction': deduction,
      if (isCancelled != null) 'isCancelled': isCancelled,
      if (invoiceNumber != null) 'invoiceNumber': invoiceNumber,
      if (voidedAt != null) 'voidedAt': voidedAt,
      if (taxRate != null) 'taxRate': taxRate,
      if (taxType != null) 'taxType': taxType,
      if (taxMode != null) 'taxMode': taxMode,
      if (taxCode != null) 'taxCode': taxCode,
      if (billingUnit != null) 'billingUnit': billingUnit,
      if (expectedReturnDate != null) 'expectedReturnDate': expectedReturnDate,
      if (orderType != null) 'orderType': orderType,
      if (costBasis != null) 'costBasis': costBasis,
    });
  }

  RentalsCompanion copyWith(
      {Value<int>? id,
      Value<int?>? itemId,
      Value<int?>? orderId,
      Value<int?>? customerId,
      Value<String?>? contractor,
      Value<String?>? phone,
      Value<String?>? phone2,
      Value<String?>? address,
      Value<double?>? advanceDeposit,
      Value<double?>? discount,
      Value<double?>? roundOff,
      Value<double?>? badDebt,
      Value<int?>? qty,
      Value<String?>? checkoutDate,
      Value<double?>? rentalRate,
      Value<int?>? returned,
      Value<String?>? returnDate,
      Value<String?>? notes,
      Value<int?>? isSettled,
      Value<String?>? paymentMethod,
      Value<double?>? penaltyFee,
      Value<int?>? damagedQty,
      Value<double?>? deduction,
      Value<int?>? isCancelled,
      Value<String?>? invoiceNumber,
      Value<String?>? voidedAt,
      Value<double?>? taxRate,
      Value<String?>? taxType,
      Value<String?>? taxMode,
      Value<String?>? taxCode,
      Value<String?>? billingUnit,
      Value<String?>? expectedReturnDate,
      Value<String?>? orderType,
      Value<double?>? costBasis}) {
    return RentalsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      contractor: contractor ?? this.contractor,
      phone: phone ?? this.phone,
      phone2: phone2 ?? this.phone2,
      address: address ?? this.address,
      advanceDeposit: advanceDeposit ?? this.advanceDeposit,
      discount: discount ?? this.discount,
      roundOff: roundOff ?? this.roundOff,
      badDebt: badDebt ?? this.badDebt,
      qty: qty ?? this.qty,
      checkoutDate: checkoutDate ?? this.checkoutDate,
      rentalRate: rentalRate ?? this.rentalRate,
      returned: returned ?? this.returned,
      returnDate: returnDate ?? this.returnDate,
      notes: notes ?? this.notes,
      isSettled: isSettled ?? this.isSettled,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      penaltyFee: penaltyFee ?? this.penaltyFee,
      damagedQty: damagedQty ?? this.damagedQty,
      deduction: deduction ?? this.deduction,
      isCancelled: isCancelled ?? this.isCancelled,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      voidedAt: voidedAt ?? this.voidedAt,
      taxRate: taxRate ?? this.taxRate,
      taxType: taxType ?? this.taxType,
      taxMode: taxMode ?? this.taxMode,
      taxCode: taxCode ?? this.taxCode,
      billingUnit: billingUnit ?? this.billingUnit,
      expectedReturnDate: expectedReturnDate ?? this.expectedReturnDate,
      orderType: orderType ?? this.orderType,
      costBasis: costBasis ?? this.costBasis,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['itemId'] = Variable<int>(itemId.value);
    }
    if (orderId.present) {
      map['orderId'] = Variable<int>(orderId.value);
    }
    if (customerId.present) {
      map['customerId'] = Variable<int>(customerId.value);
    }
    if (contractor.present) {
      map['contractor'] = Variable<String>(contractor.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (phone2.present) {
      map['phone2'] = Variable<String>(phone2.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (advanceDeposit.present) {
      map['advanceDeposit'] = Variable<double>(advanceDeposit.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (roundOff.present) {
      map['roundOff'] = Variable<double>(roundOff.value);
    }
    if (badDebt.present) {
      map['badDebt'] = Variable<double>(badDebt.value);
    }
    if (qty.present) {
      map['qty'] = Variable<int>(qty.value);
    }
    if (checkoutDate.present) {
      map['checkoutDate'] = Variable<String>(checkoutDate.value);
    }
    if (rentalRate.present) {
      map['rentalRate'] = Variable<double>(rentalRate.value);
    }
    if (returned.present) {
      map['returned'] = Variable<int>(returned.value);
    }
    if (returnDate.present) {
      map['returnDate'] = Variable<String>(returnDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isSettled.present) {
      map['isSettled'] = Variable<int>(isSettled.value);
    }
    if (paymentMethod.present) {
      map['paymentMethod'] = Variable<String>(paymentMethod.value);
    }
    if (penaltyFee.present) {
      map['penaltyFee'] = Variable<double>(penaltyFee.value);
    }
    if (damagedQty.present) {
      map['damagedQty'] = Variable<int>(damagedQty.value);
    }
    if (deduction.present) {
      map['deduction'] = Variable<double>(deduction.value);
    }
    if (isCancelled.present) {
      map['isCancelled'] = Variable<int>(isCancelled.value);
    }
    if (invoiceNumber.present) {
      map['invoiceNumber'] = Variable<String>(invoiceNumber.value);
    }
    if (voidedAt.present) {
      map['voidedAt'] = Variable<String>(voidedAt.value);
    }
    if (taxRate.present) {
      map['taxRate'] = Variable<double>(taxRate.value);
    }
    if (taxType.present) {
      map['taxType'] = Variable<String>(taxType.value);
    }
    if (taxMode.present) {
      map['taxMode'] = Variable<String>(taxMode.value);
    }
    if (taxCode.present) {
      map['taxCode'] = Variable<String>(taxCode.value);
    }
    if (billingUnit.present) {
      map['billingUnit'] = Variable<String>(billingUnit.value);
    }
    if (expectedReturnDate.present) {
      map['expectedReturnDate'] = Variable<String>(expectedReturnDate.value);
    }
    if (orderType.present) {
      map['orderType'] = Variable<String>(orderType.value);
    }
    if (costBasis.present) {
      map['costBasis'] = Variable<double>(costBasis.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RentalsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('orderId: $orderId, ')
          ..write('customerId: $customerId, ')
          ..write('contractor: $contractor, ')
          ..write('phone: $phone, ')
          ..write('phone2: $phone2, ')
          ..write('address: $address, ')
          ..write('advanceDeposit: $advanceDeposit, ')
          ..write('discount: $discount, ')
          ..write('roundOff: $roundOff, ')
          ..write('badDebt: $badDebt, ')
          ..write('qty: $qty, ')
          ..write('checkoutDate: $checkoutDate, ')
          ..write('rentalRate: $rentalRate, ')
          ..write('returned: $returned, ')
          ..write('returnDate: $returnDate, ')
          ..write('notes: $notes, ')
          ..write('isSettled: $isSettled, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('penaltyFee: $penaltyFee, ')
          ..write('damagedQty: $damagedQty, ')
          ..write('deduction: $deduction, ')
          ..write('isCancelled: $isCancelled, ')
          ..write('invoiceNumber: $invoiceNumber, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxType: $taxType, ')
          ..write('taxMode: $taxMode, ')
          ..write('taxCode: $taxCode, ')
          ..write('billingUnit: $billingUnit, ')
          ..write('expectedReturnDate: $expectedReturnDate, ')
          ..write('orderType: $orderType, ')
          ..write('costBasis: $costBasis')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, Customer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _customerNumberMeta =
      const VerificationMeta('customerNumber');
  @override
  late final GeneratedColumn<String> customerNumber = GeneratedColumn<String>(
      'customerNumber', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phone2Meta = const VerificationMeta('phone2');
  @override
  late final GeneratedColumn<String> phone2 = GeneratedColumn<String>(
      'phone2', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _addressMeta =
      const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _joinedDateMeta =
      const VerificationMeta('joinedDate');
  @override
  late final GeneratedColumn<String> joinedDate = GeneratedColumn<String>(
      'joinedDate', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isBlacklistedMeta =
      const VerificationMeta('isBlacklisted');
  @override
  late final GeneratedColumn<int> isBlacklisted = GeneratedColumn<int>(
      'isBlacklisted', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _partyTypeMeta =
      const VerificationMeta('partyType');
  @override
  late final GeneratedColumn<String> partyType = GeneratedColumn<String>(
      'partyType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Customer'));
  static const VerificationMeta _taxRegNoMeta =
      const VerificationMeta('taxRegNo');
  @override
  late final GeneratedColumn<String> taxRegNo = GeneratedColumn<String>(
      'taxRegNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _stateCodeMeta =
      const VerificationMeta('stateCode');
  @override
  late final GeneratedColumn<String> stateCode = GeneratedColumn<String>(
      'stateCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankNameMeta =
      const VerificationMeta('bankName');
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
      'bankName', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankAccountNameMeta =
      const VerificationMeta('bankAccountName');
  @override
  late final GeneratedColumn<String> bankAccountName = GeneratedColumn<String>(
      'bankAccountName', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankAccountNoMeta =
      const VerificationMeta('bankAccountNo');
  @override
  late final GeneratedColumn<String> bankAccountNo = GeneratedColumn<String>(
      'bankAccountNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankCodeMeta =
      const VerificationMeta('bankCode');
  @override
  late final GeneratedColumn<String> bankCode = GeneratedColumn<String>(
      'bankCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankExtraMeta =
      const VerificationMeta('bankExtra');
  @override
  late final GeneratedColumn<String> bankExtra = GeneratedColumn<String>(
      'bankExtra', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _upiIdMeta = const VerificationMeta('upiId');
  @override
  late final GeneratedColumn<String> upiId = GeneratedColumn<String>(
      'upiId', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _upiNameMeta =
      const VerificationMeta('upiName');
  @override
  late final GeneratedColumn<String> upiName = GeneratedColumn<String>(
      'upiName', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _paymentLinkMeta =
      const VerificationMeta('paymentLink');
  @override
  late final GeneratedColumn<String> paymentLink = GeneratedColumn<String>(
      'paymentLink', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _paymentTermDaysMeta =
      const VerificationMeta('paymentTermDays');
  @override
  late final GeneratedColumn<int> paymentTermDays = GeneratedColumn<int>(
      'paymentTermDays', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _taxExemptMeta =
      const VerificationMeta('taxExempt');
  @override
  late final GeneratedColumn<int> taxExempt = GeneratedColumn<int>(
      'taxExempt', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _exemptionCertNoMeta =
      const VerificationMeta('exemptionCertNo');
  @override
  late final GeneratedColumn<String> exemptionCertNo = GeneratedColumn<String>(
      'exemptionCertNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        customerNumber,
        name,
        phone,
        phone2,
        email,
        address,
        notes,
        joinedDate,
        isBlacklisted,
        partyType,
        taxRegNo,
        stateCode,
        bankName,
        bankAccountName,
        bankAccountNo,
        bankCode,
        bankExtra,
        upiId,
        upiName,
        paymentLink,
        paymentTermDays,
        taxExempt,
        exemptionCertNo
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(Insertable<Customer> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('customerNumber')) {
      context.handle(
          _customerNumberMeta,
          customerNumber.isAcceptableOrUnknown(
              data['customerNumber']!, _customerNumberMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('phone2')) {
      context.handle(_phone2Meta,
          phone2.isAcceptableOrUnknown(data['phone2']!, _phone2Meta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('joinedDate')) {
      context.handle(
          _joinedDateMeta,
          joinedDate.isAcceptableOrUnknown(
              data['joinedDate']!, _joinedDateMeta));
    }
    if (data.containsKey('isBlacklisted')) {
      context.handle(
          _isBlacklistedMeta,
          isBlacklisted.isAcceptableOrUnknown(
              data['isBlacklisted']!, _isBlacklistedMeta));
    }
    if (data.containsKey('partyType')) {
      context.handle(_partyTypeMeta,
          partyType.isAcceptableOrUnknown(data['partyType']!, _partyTypeMeta));
    }
    if (data.containsKey('taxRegNo')) {
      context.handle(_taxRegNoMeta,
          taxRegNo.isAcceptableOrUnknown(data['taxRegNo']!, _taxRegNoMeta));
    }
    if (data.containsKey('stateCode')) {
      context.handle(_stateCodeMeta,
          stateCode.isAcceptableOrUnknown(data['stateCode']!, _stateCodeMeta));
    }
    if (data.containsKey('bankName')) {
      context.handle(_bankNameMeta,
          bankName.isAcceptableOrUnknown(data['bankName']!, _bankNameMeta));
    }
    if (data.containsKey('bankAccountName')) {
      context.handle(
          _bankAccountNameMeta,
          bankAccountName.isAcceptableOrUnknown(
              data['bankAccountName']!, _bankAccountNameMeta));
    }
    if (data.containsKey('bankAccountNo')) {
      context.handle(
          _bankAccountNoMeta,
          bankAccountNo.isAcceptableOrUnknown(
              data['bankAccountNo']!, _bankAccountNoMeta));
    }
    if (data.containsKey('bankCode')) {
      context.handle(_bankCodeMeta,
          bankCode.isAcceptableOrUnknown(data['bankCode']!, _bankCodeMeta));
    }
    if (data.containsKey('bankExtra')) {
      context.handle(_bankExtraMeta,
          bankExtra.isAcceptableOrUnknown(data['bankExtra']!, _bankExtraMeta));
    }
    if (data.containsKey('upiId')) {
      context.handle(
          _upiIdMeta, upiId.isAcceptableOrUnknown(data['upiId']!, _upiIdMeta));
    }
    if (data.containsKey('upiName')) {
      context.handle(_upiNameMeta,
          upiName.isAcceptableOrUnknown(data['upiName']!, _upiNameMeta));
    }
    if (data.containsKey('paymentLink')) {
      context.handle(
          _paymentLinkMeta,
          paymentLink.isAcceptableOrUnknown(
              data['paymentLink']!, _paymentLinkMeta));
    }
    if (data.containsKey('paymentTermDays')) {
      context.handle(
          _paymentTermDaysMeta,
          paymentTermDays.isAcceptableOrUnknown(
              data['paymentTermDays']!, _paymentTermDaysMeta));
    }
    if (data.containsKey('taxExempt')) {
      context.handle(_taxExemptMeta,
          taxExempt.isAcceptableOrUnknown(data['taxExempt']!, _taxExemptMeta));
    }
    if (data.containsKey('exemptionCertNo')) {
      context.handle(
          _exemptionCertNoMeta,
          exemptionCertNo.isAcceptableOrUnknown(
              data['exemptionCertNo']!, _exemptionCertNoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Customer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Customer(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      customerNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customerNumber']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      phone2: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone2']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      joinedDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}joinedDate']),
      isBlacklisted: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isBlacklisted']),
      partyType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}partyType']),
      taxRegNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxRegNo']),
      stateCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stateCode']),
      bankName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankName']),
      bankAccountName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankAccountName']),
      bankAccountNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankAccountNo']),
      bankCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankCode']),
      bankExtra: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankExtra']),
      upiId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upiId']),
      upiName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upiName']),
      paymentLink: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}paymentLink']),
      paymentTermDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paymentTermDays']),
      taxExempt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}taxExempt']),
      exemptionCertNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}exemptionCertNo']),
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class Customer extends DataClass implements Insertable<Customer> {
  final int id;
  final String? customerNumber;
  final String? name;
  final String? phone;
  final String? phone2;
  final String? email;
  final String? address;
  final String? notes;
  final String? joinedDate;
  final int? isBlacklisted;
  final String? partyType;
  final String? taxRegNo;
  final String? stateCode;
  final String? bankName;
  final String? bankAccountName;
  final String? bankAccountNo;
  final String? bankCode;
  final String? bankExtra;
  final String? upiId;
  final String? upiName;
  final String? paymentLink;
  final int? paymentTermDays;
  final int? taxExempt;
  final String? exemptionCertNo;
  const Customer(
      {required this.id,
      this.customerNumber,
      this.name,
      this.phone,
      this.phone2,
      this.email,
      this.address,
      this.notes,
      this.joinedDate,
      this.isBlacklisted,
      this.partyType,
      this.taxRegNo,
      this.stateCode,
      this.bankName,
      this.bankAccountName,
      this.bankAccountNo,
      this.bankCode,
      this.bankExtra,
      this.upiId,
      this.upiName,
      this.paymentLink,
      this.paymentTermDays,
      this.taxExempt,
      this.exemptionCertNo});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || customerNumber != null) {
      map['customerNumber'] = Variable<String>(customerNumber);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || phone2 != null) {
      map['phone2'] = Variable<String>(phone2);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || joinedDate != null) {
      map['joinedDate'] = Variable<String>(joinedDate);
    }
    if (!nullToAbsent || isBlacklisted != null) {
      map['isBlacklisted'] = Variable<int>(isBlacklisted);
    }
    if (!nullToAbsent || partyType != null) {
      map['partyType'] = Variable<String>(partyType);
    }
    if (!nullToAbsent || taxRegNo != null) {
      map['taxRegNo'] = Variable<String>(taxRegNo);
    }
    if (!nullToAbsent || stateCode != null) {
      map['stateCode'] = Variable<String>(stateCode);
    }
    if (!nullToAbsent || bankName != null) {
      map['bankName'] = Variable<String>(bankName);
    }
    if (!nullToAbsent || bankAccountName != null) {
      map['bankAccountName'] = Variable<String>(bankAccountName);
    }
    if (!nullToAbsent || bankAccountNo != null) {
      map['bankAccountNo'] = Variable<String>(bankAccountNo);
    }
    if (!nullToAbsent || bankCode != null) {
      map['bankCode'] = Variable<String>(bankCode);
    }
    if (!nullToAbsent || bankExtra != null) {
      map['bankExtra'] = Variable<String>(bankExtra);
    }
    if (!nullToAbsent || upiId != null) {
      map['upiId'] = Variable<String>(upiId);
    }
    if (!nullToAbsent || upiName != null) {
      map['upiName'] = Variable<String>(upiName);
    }
    if (!nullToAbsent || paymentLink != null) {
      map['paymentLink'] = Variable<String>(paymentLink);
    }
    if (!nullToAbsent || paymentTermDays != null) {
      map['paymentTermDays'] = Variable<int>(paymentTermDays);
    }
    if (!nullToAbsent || taxExempt != null) {
      map['taxExempt'] = Variable<int>(taxExempt);
    }
    if (!nullToAbsent || exemptionCertNo != null) {
      map['exemptionCertNo'] = Variable<String>(exemptionCertNo);
    }
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      customerNumber: customerNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(customerNumber),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      phone2:
          phone2 == null && nullToAbsent ? const Value.absent() : Value(phone2),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      joinedDate: joinedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(joinedDate),
      isBlacklisted: isBlacklisted == null && nullToAbsent
          ? const Value.absent()
          : Value(isBlacklisted),
      partyType: partyType == null && nullToAbsent
          ? const Value.absent()
          : Value(partyType),
      taxRegNo: taxRegNo == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRegNo),
      stateCode: stateCode == null && nullToAbsent
          ? const Value.absent()
          : Value(stateCode),
      bankName: bankName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankName),
      bankAccountName: bankAccountName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankAccountName),
      bankAccountNo: bankAccountNo == null && nullToAbsent
          ? const Value.absent()
          : Value(bankAccountNo),
      bankCode: bankCode == null && nullToAbsent
          ? const Value.absent()
          : Value(bankCode),
      bankExtra: bankExtra == null && nullToAbsent
          ? const Value.absent()
          : Value(bankExtra),
      upiId:
          upiId == null && nullToAbsent ? const Value.absent() : Value(upiId),
      upiName: upiName == null && nullToAbsent
          ? const Value.absent()
          : Value(upiName),
      paymentLink: paymentLink == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentLink),
      paymentTermDays: paymentTermDays == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentTermDays),
      taxExempt: taxExempt == null && nullToAbsent
          ? const Value.absent()
          : Value(taxExempt),
      exemptionCertNo: exemptionCertNo == null && nullToAbsent
          ? const Value.absent()
          : Value(exemptionCertNo),
    );
  }

  factory Customer.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Customer(
      id: serializer.fromJson<int>(json['id']),
      customerNumber: serializer.fromJson<String?>(json['customerNumber']),
      name: serializer.fromJson<String?>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      phone2: serializer.fromJson<String?>(json['phone2']),
      email: serializer.fromJson<String?>(json['email']),
      address: serializer.fromJson<String?>(json['address']),
      notes: serializer.fromJson<String?>(json['notes']),
      joinedDate: serializer.fromJson<String?>(json['joinedDate']),
      isBlacklisted: serializer.fromJson<int?>(json['isBlacklisted']),
      partyType: serializer.fromJson<String?>(json['partyType']),
      taxRegNo: serializer.fromJson<String?>(json['taxRegNo']),
      stateCode: serializer.fromJson<String?>(json['stateCode']),
      bankName: serializer.fromJson<String?>(json['bankName']),
      bankAccountName: serializer.fromJson<String?>(json['bankAccountName']),
      bankAccountNo: serializer.fromJson<String?>(json['bankAccountNo']),
      bankCode: serializer.fromJson<String?>(json['bankCode']),
      bankExtra: serializer.fromJson<String?>(json['bankExtra']),
      upiId: serializer.fromJson<String?>(json['upiId']),
      upiName: serializer.fromJson<String?>(json['upiName']),
      paymentLink: serializer.fromJson<String?>(json['paymentLink']),
      paymentTermDays: serializer.fromJson<int?>(json['paymentTermDays']),
      taxExempt: serializer.fromJson<int?>(json['taxExempt']),
      exemptionCertNo: serializer.fromJson<String?>(json['exemptionCertNo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'customerNumber': serializer.toJson<String?>(customerNumber),
      'name': serializer.toJson<String?>(name),
      'phone': serializer.toJson<String?>(phone),
      'phone2': serializer.toJson<String?>(phone2),
      'email': serializer.toJson<String?>(email),
      'address': serializer.toJson<String?>(address),
      'notes': serializer.toJson<String?>(notes),
      'joinedDate': serializer.toJson<String?>(joinedDate),
      'isBlacklisted': serializer.toJson<int?>(isBlacklisted),
      'partyType': serializer.toJson<String?>(partyType),
      'taxRegNo': serializer.toJson<String?>(taxRegNo),
      'stateCode': serializer.toJson<String?>(stateCode),
      'bankName': serializer.toJson<String?>(bankName),
      'bankAccountName': serializer.toJson<String?>(bankAccountName),
      'bankAccountNo': serializer.toJson<String?>(bankAccountNo),
      'bankCode': serializer.toJson<String?>(bankCode),
      'bankExtra': serializer.toJson<String?>(bankExtra),
      'upiId': serializer.toJson<String?>(upiId),
      'upiName': serializer.toJson<String?>(upiName),
      'paymentLink': serializer.toJson<String?>(paymentLink),
      'paymentTermDays': serializer.toJson<int?>(paymentTermDays),
      'taxExempt': serializer.toJson<int?>(taxExempt),
      'exemptionCertNo': serializer.toJson<String?>(exemptionCertNo),
    };
  }

  Customer copyWith(
          {int? id,
          Value<String?> customerNumber = const Value.absent(),
          Value<String?> name = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          Value<String?> phone2 = const Value.absent(),
          Value<String?> email = const Value.absent(),
          Value<String?> address = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<String?> joinedDate = const Value.absent(),
          Value<int?> isBlacklisted = const Value.absent(),
          Value<String?> partyType = const Value.absent(),
          Value<String?> taxRegNo = const Value.absent(),
          Value<String?> stateCode = const Value.absent(),
          Value<String?> bankName = const Value.absent(),
          Value<String?> bankAccountName = const Value.absent(),
          Value<String?> bankAccountNo = const Value.absent(),
          Value<String?> bankCode = const Value.absent(),
          Value<String?> bankExtra = const Value.absent(),
          Value<String?> upiId = const Value.absent(),
          Value<String?> upiName = const Value.absent(),
          Value<String?> paymentLink = const Value.absent(),
          Value<int?> paymentTermDays = const Value.absent(),
          Value<int?> taxExempt = const Value.absent(),
          Value<String?> exemptionCertNo = const Value.absent()}) =>
      Customer(
        id: id ?? this.id,
        customerNumber:
            customerNumber.present ? customerNumber.value : this.customerNumber,
        name: name.present ? name.value : this.name,
        phone: phone.present ? phone.value : this.phone,
        phone2: phone2.present ? phone2.value : this.phone2,
        email: email.present ? email.value : this.email,
        address: address.present ? address.value : this.address,
        notes: notes.present ? notes.value : this.notes,
        joinedDate: joinedDate.present ? joinedDate.value : this.joinedDate,
        isBlacklisted:
            isBlacklisted.present ? isBlacklisted.value : this.isBlacklisted,
        partyType: partyType.present ? partyType.value : this.partyType,
        taxRegNo: taxRegNo.present ? taxRegNo.value : this.taxRegNo,
        stateCode: stateCode.present ? stateCode.value : this.stateCode,
        bankName: bankName.present ? bankName.value : this.bankName,
        bankAccountName: bankAccountName.present
            ? bankAccountName.value
            : this.bankAccountName,
        bankAccountNo:
            bankAccountNo.present ? bankAccountNo.value : this.bankAccountNo,
        bankCode: bankCode.present ? bankCode.value : this.bankCode,
        bankExtra: bankExtra.present ? bankExtra.value : this.bankExtra,
        upiId: upiId.present ? upiId.value : this.upiId,
        upiName: upiName.present ? upiName.value : this.upiName,
        paymentLink: paymentLink.present ? paymentLink.value : this.paymentLink,
        paymentTermDays: paymentTermDays.present
            ? paymentTermDays.value
            : this.paymentTermDays,
        taxExempt: taxExempt.present ? taxExempt.value : this.taxExempt,
        exemptionCertNo: exemptionCertNo.present
            ? exemptionCertNo.value
            : this.exemptionCertNo,
      );
  Customer copyWithCompanion(CustomersCompanion data) {
    return Customer(
      id: data.id.present ? data.id.value : this.id,
      customerNumber: data.customerNumber.present
          ? data.customerNumber.value
          : this.customerNumber,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      phone2: data.phone2.present ? data.phone2.value : this.phone2,
      email: data.email.present ? data.email.value : this.email,
      address: data.address.present ? data.address.value : this.address,
      notes: data.notes.present ? data.notes.value : this.notes,
      joinedDate:
          data.joinedDate.present ? data.joinedDate.value : this.joinedDate,
      isBlacklisted: data.isBlacklisted.present
          ? data.isBlacklisted.value
          : this.isBlacklisted,
      partyType: data.partyType.present ? data.partyType.value : this.partyType,
      taxRegNo: data.taxRegNo.present ? data.taxRegNo.value : this.taxRegNo,
      stateCode: data.stateCode.present ? data.stateCode.value : this.stateCode,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      bankAccountName: data.bankAccountName.present
          ? data.bankAccountName.value
          : this.bankAccountName,
      bankAccountNo: data.bankAccountNo.present
          ? data.bankAccountNo.value
          : this.bankAccountNo,
      bankCode: data.bankCode.present ? data.bankCode.value : this.bankCode,
      bankExtra: data.bankExtra.present ? data.bankExtra.value : this.bankExtra,
      upiId: data.upiId.present ? data.upiId.value : this.upiId,
      upiName: data.upiName.present ? data.upiName.value : this.upiName,
      paymentLink:
          data.paymentLink.present ? data.paymentLink.value : this.paymentLink,
      paymentTermDays: data.paymentTermDays.present
          ? data.paymentTermDays.value
          : this.paymentTermDays,
      taxExempt: data.taxExempt.present ? data.taxExempt.value : this.taxExempt,
      exemptionCertNo: data.exemptionCertNo.present
          ? data.exemptionCertNo.value
          : this.exemptionCertNo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Customer(')
          ..write('id: $id, ')
          ..write('customerNumber: $customerNumber, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('phone2: $phone2, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('notes: $notes, ')
          ..write('joinedDate: $joinedDate, ')
          ..write('isBlacklisted: $isBlacklisted, ')
          ..write('partyType: $partyType, ')
          ..write('taxRegNo: $taxRegNo, ')
          ..write('stateCode: $stateCode, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountName: $bankAccountName, ')
          ..write('bankAccountNo: $bankAccountNo, ')
          ..write('bankCode: $bankCode, ')
          ..write('bankExtra: $bankExtra, ')
          ..write('upiId: $upiId, ')
          ..write('upiName: $upiName, ')
          ..write('paymentLink: $paymentLink, ')
          ..write('paymentTermDays: $paymentTermDays, ')
          ..write('taxExempt: $taxExempt, ')
          ..write('exemptionCertNo: $exemptionCertNo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        customerNumber,
        name,
        phone,
        phone2,
        email,
        address,
        notes,
        joinedDate,
        isBlacklisted,
        partyType,
        taxRegNo,
        stateCode,
        bankName,
        bankAccountName,
        bankAccountNo,
        bankCode,
        bankExtra,
        upiId,
        upiName,
        paymentLink,
        paymentTermDays,
        taxExempt,
        exemptionCertNo
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Customer &&
          other.id == this.id &&
          other.customerNumber == this.customerNumber &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.phone2 == this.phone2 &&
          other.email == this.email &&
          other.address == this.address &&
          other.notes == this.notes &&
          other.joinedDate == this.joinedDate &&
          other.isBlacklisted == this.isBlacklisted &&
          other.partyType == this.partyType &&
          other.taxRegNo == this.taxRegNo &&
          other.stateCode == this.stateCode &&
          other.bankName == this.bankName &&
          other.bankAccountName == this.bankAccountName &&
          other.bankAccountNo == this.bankAccountNo &&
          other.bankCode == this.bankCode &&
          other.bankExtra == this.bankExtra &&
          other.upiId == this.upiId &&
          other.upiName == this.upiName &&
          other.paymentLink == this.paymentLink &&
          other.paymentTermDays == this.paymentTermDays &&
          other.taxExempt == this.taxExempt &&
          other.exemptionCertNo == this.exemptionCertNo);
}

class CustomersCompanion extends UpdateCompanion<Customer> {
  final Value<int> id;
  final Value<String?> customerNumber;
  final Value<String?> name;
  final Value<String?> phone;
  final Value<String?> phone2;
  final Value<String?> email;
  final Value<String?> address;
  final Value<String?> notes;
  final Value<String?> joinedDate;
  final Value<int?> isBlacklisted;
  final Value<String?> partyType;
  final Value<String?> taxRegNo;
  final Value<String?> stateCode;
  final Value<String?> bankName;
  final Value<String?> bankAccountName;
  final Value<String?> bankAccountNo;
  final Value<String?> bankCode;
  final Value<String?> bankExtra;
  final Value<String?> upiId;
  final Value<String?> upiName;
  final Value<String?> paymentLink;
  final Value<int?> paymentTermDays;
  final Value<int?> taxExempt;
  final Value<String?> exemptionCertNo;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.customerNumber = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.phone2 = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.notes = const Value.absent(),
    this.joinedDate = const Value.absent(),
    this.isBlacklisted = const Value.absent(),
    this.partyType = const Value.absent(),
    this.taxRegNo = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountName = const Value.absent(),
    this.bankAccountNo = const Value.absent(),
    this.bankCode = const Value.absent(),
    this.bankExtra = const Value.absent(),
    this.upiId = const Value.absent(),
    this.upiName = const Value.absent(),
    this.paymentLink = const Value.absent(),
    this.paymentTermDays = const Value.absent(),
    this.taxExempt = const Value.absent(),
    this.exemptionCertNo = const Value.absent(),
  });
  CustomersCompanion.insert({
    this.id = const Value.absent(),
    this.customerNumber = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.phone2 = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.notes = const Value.absent(),
    this.joinedDate = const Value.absent(),
    this.isBlacklisted = const Value.absent(),
    this.partyType = const Value.absent(),
    this.taxRegNo = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountName = const Value.absent(),
    this.bankAccountNo = const Value.absent(),
    this.bankCode = const Value.absent(),
    this.bankExtra = const Value.absent(),
    this.upiId = const Value.absent(),
    this.upiName = const Value.absent(),
    this.paymentLink = const Value.absent(),
    this.paymentTermDays = const Value.absent(),
    this.taxExempt = const Value.absent(),
    this.exemptionCertNo = const Value.absent(),
  });
  static Insertable<Customer> custom({
    Expression<int>? id,
    Expression<String>? customerNumber,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? phone2,
    Expression<String>? email,
    Expression<String>? address,
    Expression<String>? notes,
    Expression<String>? joinedDate,
    Expression<int>? isBlacklisted,
    Expression<String>? partyType,
    Expression<String>? taxRegNo,
    Expression<String>? stateCode,
    Expression<String>? bankName,
    Expression<String>? bankAccountName,
    Expression<String>? bankAccountNo,
    Expression<String>? bankCode,
    Expression<String>? bankExtra,
    Expression<String>? upiId,
    Expression<String>? upiName,
    Expression<String>? paymentLink,
    Expression<int>? paymentTermDays,
    Expression<int>? taxExempt,
    Expression<String>? exemptionCertNo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerNumber != null) 'customerNumber': customerNumber,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (phone2 != null) 'phone2': phone2,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
      if (notes != null) 'notes': notes,
      if (joinedDate != null) 'joinedDate': joinedDate,
      if (isBlacklisted != null) 'isBlacklisted': isBlacklisted,
      if (partyType != null) 'partyType': partyType,
      if (taxRegNo != null) 'taxRegNo': taxRegNo,
      if (stateCode != null) 'stateCode': stateCode,
      if (bankName != null) 'bankName': bankName,
      if (bankAccountName != null) 'bankAccountName': bankAccountName,
      if (bankAccountNo != null) 'bankAccountNo': bankAccountNo,
      if (bankCode != null) 'bankCode': bankCode,
      if (bankExtra != null) 'bankExtra': bankExtra,
      if (upiId != null) 'upiId': upiId,
      if (upiName != null) 'upiName': upiName,
      if (paymentLink != null) 'paymentLink': paymentLink,
      if (paymentTermDays != null) 'paymentTermDays': paymentTermDays,
      if (taxExempt != null) 'taxExempt': taxExempt,
      if (exemptionCertNo != null) 'exemptionCertNo': exemptionCertNo,
    });
  }

  CustomersCompanion copyWith(
      {Value<int>? id,
      Value<String?>? customerNumber,
      Value<String?>? name,
      Value<String?>? phone,
      Value<String?>? phone2,
      Value<String?>? email,
      Value<String?>? address,
      Value<String?>? notes,
      Value<String?>? joinedDate,
      Value<int?>? isBlacklisted,
      Value<String?>? partyType,
      Value<String?>? taxRegNo,
      Value<String?>? stateCode,
      Value<String?>? bankName,
      Value<String?>? bankAccountName,
      Value<String?>? bankAccountNo,
      Value<String?>? bankCode,
      Value<String?>? bankExtra,
      Value<String?>? upiId,
      Value<String?>? upiName,
      Value<String?>? paymentLink,
      Value<int?>? paymentTermDays,
      Value<int?>? taxExempt,
      Value<String?>? exemptionCertNo}) {
    return CustomersCompanion(
      id: id ?? this.id,
      customerNumber: customerNumber ?? this.customerNumber,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      phone2: phone2 ?? this.phone2,
      email: email ?? this.email,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      joinedDate: joinedDate ?? this.joinedDate,
      isBlacklisted: isBlacklisted ?? this.isBlacklisted,
      partyType: partyType ?? this.partyType,
      taxRegNo: taxRegNo ?? this.taxRegNo,
      stateCode: stateCode ?? this.stateCode,
      bankName: bankName ?? this.bankName,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      bankAccountNo: bankAccountNo ?? this.bankAccountNo,
      bankCode: bankCode ?? this.bankCode,
      bankExtra: bankExtra ?? this.bankExtra,
      upiId: upiId ?? this.upiId,
      upiName: upiName ?? this.upiName,
      paymentLink: paymentLink ?? this.paymentLink,
      paymentTermDays: paymentTermDays ?? this.paymentTermDays,
      taxExempt: taxExempt ?? this.taxExempt,
      exemptionCertNo: exemptionCertNo ?? this.exemptionCertNo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (customerNumber.present) {
      map['customerNumber'] = Variable<String>(customerNumber.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (phone2.present) {
      map['phone2'] = Variable<String>(phone2.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (joinedDate.present) {
      map['joinedDate'] = Variable<String>(joinedDate.value);
    }
    if (isBlacklisted.present) {
      map['isBlacklisted'] = Variable<int>(isBlacklisted.value);
    }
    if (partyType.present) {
      map['partyType'] = Variable<String>(partyType.value);
    }
    if (taxRegNo.present) {
      map['taxRegNo'] = Variable<String>(taxRegNo.value);
    }
    if (stateCode.present) {
      map['stateCode'] = Variable<String>(stateCode.value);
    }
    if (bankName.present) {
      map['bankName'] = Variable<String>(bankName.value);
    }
    if (bankAccountName.present) {
      map['bankAccountName'] = Variable<String>(bankAccountName.value);
    }
    if (bankAccountNo.present) {
      map['bankAccountNo'] = Variable<String>(bankAccountNo.value);
    }
    if (bankCode.present) {
      map['bankCode'] = Variable<String>(bankCode.value);
    }
    if (bankExtra.present) {
      map['bankExtra'] = Variable<String>(bankExtra.value);
    }
    if (upiId.present) {
      map['upiId'] = Variable<String>(upiId.value);
    }
    if (upiName.present) {
      map['upiName'] = Variable<String>(upiName.value);
    }
    if (paymentLink.present) {
      map['paymentLink'] = Variable<String>(paymentLink.value);
    }
    if (paymentTermDays.present) {
      map['paymentTermDays'] = Variable<int>(paymentTermDays.value);
    }
    if (taxExempt.present) {
      map['taxExempt'] = Variable<int>(taxExempt.value);
    }
    if (exemptionCertNo.present) {
      map['exemptionCertNo'] = Variable<String>(exemptionCertNo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('customerNumber: $customerNumber, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('phone2: $phone2, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('notes: $notes, ')
          ..write('joinedDate: $joinedDate, ')
          ..write('isBlacklisted: $isBlacklisted, ')
          ..write('partyType: $partyType, ')
          ..write('taxRegNo: $taxRegNo, ')
          ..write('stateCode: $stateCode, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountName: $bankAccountName, ')
          ..write('bankAccountNo: $bankAccountNo, ')
          ..write('bankCode: $bankCode, ')
          ..write('bankExtra: $bankExtra, ')
          ..write('upiId: $upiId, ')
          ..write('upiName: $upiName, ')
          ..write('paymentLink: $paymentLink, ')
          ..write('paymentTermDays: $paymentTermDays, ')
          ..write('taxExempt: $taxExempt, ')
          ..write('exemptionCertNo: $exemptionCertNo')
          ..write(')'))
        .toString();
  }
}

class $OrdersTable extends Orders with TableInfo<$OrdersTable, Order> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _customerIdMeta =
      const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<int> customerId = GeneratedColumn<int>(
      'customerId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _customerNameMeta =
      const VerificationMeta('customerName');
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
      'customerName', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdDateMeta =
      const VerificationMeta('createdDate');
  @override
  late final GeneratedColumn<String> createdDate = GeneratedColumn<String>(
      'createdDate', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _proformaNumberMeta =
      const VerificationMeta('proformaNumber');
  @override
  late final GeneratedColumn<String> proformaNumber = GeneratedColumn<String>(
      'proformaNumber', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _invoiceNumberMeta =
      const VerificationMeta('invoiceNumber');
  @override
  late final GeneratedColumn<String> invoiceNumber = GeneratedColumn<String>(
      'invoiceNumber', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _customerRefNoMeta =
      const VerificationMeta('customerRefNo');
  @override
  late final GeneratedColumn<String> customerRefNo = GeneratedColumn<String>(
      'customerRefNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _voidedAtMeta =
      const VerificationMeta('voidedAt');
  @override
  late final GeneratedColumn<String> voidedAt = GeneratedColumn<String>(
      'voidedAt', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _taxTypeMeta =
      const VerificationMeta('taxType');
  @override
  late final GeneratedColumn<String> taxType = GeneratedColumn<String>(
      'taxType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _taxRateMeta =
      const VerificationMeta('taxRate');
  @override
  late final GeneratedColumn<double> taxRate = GeneratedColumn<double>(
      'taxRate', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxModeMeta =
      const VerificationMeta('taxMode');
  @override
  late final GeneratedColumn<String> taxMode = GeneratedColumn<String>(
      'taxMode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('exclusive'));
  static const VerificationMeta _taxRegNoMeta =
      const VerificationMeta('taxRegNo');
  @override
  late final GeneratedColumn<String> taxRegNo = GeneratedColumn<String>(
      'taxRegNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _paymentTermDaysMeta =
      const VerificationMeta('paymentTermDays');
  @override
  late final GeneratedColumn<int> paymentTermDays = GeneratedColumn<int>(
      'paymentTermDays', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
      'dueDate', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _orderTypeMeta =
      const VerificationMeta('orderType');
  @override
  late final GeneratedColumn<String> orderType = GeneratedColumn<String>(
      'orderType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('rental'));
  static const VerificationMeta _isReverseChargeMeta =
      const VerificationMeta('isReverseCharge');
  @override
  late final GeneratedColumn<int> isReverseCharge = GeneratedColumn<int>(
      'isReverseCharge', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _vendorOrderRefMeta =
      const VerificationMeta('vendorOrderRef');
  @override
  late final GeneratedColumn<String> vendorOrderRef = GeneratedColumn<String>(
      'vendorOrderRef', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        customerId,
        customerName,
        createdDate,
        proformaNumber,
        invoiceNumber,
        customerRefNo,
        voidedAt,
        taxType,
        taxRate,
        taxMode,
        taxRegNo,
        paymentTermDays,
        dueDate,
        orderType,
        isReverseCharge,
        vendorOrderRef
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'orders';
  @override
  VerificationContext validateIntegrity(Insertable<Order> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('customerId')) {
      context.handle(
          _customerIdMeta,
          customerId.isAcceptableOrUnknown(
              data['customerId']!, _customerIdMeta));
    }
    if (data.containsKey('customerName')) {
      context.handle(
          _customerNameMeta,
          customerName.isAcceptableOrUnknown(
              data['customerName']!, _customerNameMeta));
    }
    if (data.containsKey('createdDate')) {
      context.handle(
          _createdDateMeta,
          createdDate.isAcceptableOrUnknown(
              data['createdDate']!, _createdDateMeta));
    }
    if (data.containsKey('proformaNumber')) {
      context.handle(
          _proformaNumberMeta,
          proformaNumber.isAcceptableOrUnknown(
              data['proformaNumber']!, _proformaNumberMeta));
    }
    if (data.containsKey('invoiceNumber')) {
      context.handle(
          _invoiceNumberMeta,
          invoiceNumber.isAcceptableOrUnknown(
              data['invoiceNumber']!, _invoiceNumberMeta));
    }
    if (data.containsKey('customerRefNo')) {
      context.handle(
          _customerRefNoMeta,
          customerRefNo.isAcceptableOrUnknown(
              data['customerRefNo']!, _customerRefNoMeta));
    }
    if (data.containsKey('voidedAt')) {
      context.handle(_voidedAtMeta,
          voidedAt.isAcceptableOrUnknown(data['voidedAt']!, _voidedAtMeta));
    }
    if (data.containsKey('taxType')) {
      context.handle(_taxTypeMeta,
          taxType.isAcceptableOrUnknown(data['taxType']!, _taxTypeMeta));
    }
    if (data.containsKey('taxRate')) {
      context.handle(_taxRateMeta,
          taxRate.isAcceptableOrUnknown(data['taxRate']!, _taxRateMeta));
    }
    if (data.containsKey('taxMode')) {
      context.handle(_taxModeMeta,
          taxMode.isAcceptableOrUnknown(data['taxMode']!, _taxModeMeta));
    }
    if (data.containsKey('taxRegNo')) {
      context.handle(_taxRegNoMeta,
          taxRegNo.isAcceptableOrUnknown(data['taxRegNo']!, _taxRegNoMeta));
    }
    if (data.containsKey('paymentTermDays')) {
      context.handle(
          _paymentTermDaysMeta,
          paymentTermDays.isAcceptableOrUnknown(
              data['paymentTermDays']!, _paymentTermDaysMeta));
    }
    if (data.containsKey('dueDate')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['dueDate']!, _dueDateMeta));
    }
    if (data.containsKey('orderType')) {
      context.handle(_orderTypeMeta,
          orderType.isAcceptableOrUnknown(data['orderType']!, _orderTypeMeta));
    }
    if (data.containsKey('isReverseCharge')) {
      context.handle(
          _isReverseChargeMeta,
          isReverseCharge.isAcceptableOrUnknown(
              data['isReverseCharge']!, _isReverseChargeMeta));
    }
    if (data.containsKey('vendorOrderRef')) {
      context.handle(
          _vendorOrderRefMeta,
          vendorOrderRef.isAcceptableOrUnknown(
              data['vendorOrderRef']!, _vendorOrderRefMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Order map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Order(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      customerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}customerId']),
      customerName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customerName']),
      createdDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}createdDate']),
      proformaNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}proformaNumber']),
      invoiceNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoiceNumber']),
      customerRefNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customerRefNo']),
      voidedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}voidedAt']),
      taxType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxType']),
      taxRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}taxRate']),
      taxMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxMode']),
      taxRegNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxRegNo']),
      paymentTermDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paymentTermDays']),
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dueDate']),
      orderType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}orderType']),
      isReverseCharge: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isReverseCharge']),
      vendorOrderRef: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vendorOrderRef']),
    );
  }

  @override
  $OrdersTable createAlias(String alias) {
    return $OrdersTable(attachedDatabase, alias);
  }
}

class Order extends DataClass implements Insertable<Order> {
  final int id;
  final int? customerId;
  final String? customerName;
  final String? createdDate;
  final String? proformaNumber;
  final String? invoiceNumber;
  final String? customerRefNo;
  final String? voidedAt;
  final String? taxType;
  final double? taxRate;
  final String? taxMode;
  final String? taxRegNo;
  final int? paymentTermDays;
  final String? dueDate;
  final String? orderType;
  final int? isReverseCharge;
  final String? vendorOrderRef;
  const Order(
      {required this.id,
      this.customerId,
      this.customerName,
      this.createdDate,
      this.proformaNumber,
      this.invoiceNumber,
      this.customerRefNo,
      this.voidedAt,
      this.taxType,
      this.taxRate,
      this.taxMode,
      this.taxRegNo,
      this.paymentTermDays,
      this.dueDate,
      this.orderType,
      this.isReverseCharge,
      this.vendorOrderRef});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || customerId != null) {
      map['customerId'] = Variable<int>(customerId);
    }
    if (!nullToAbsent || customerName != null) {
      map['customerName'] = Variable<String>(customerName);
    }
    if (!nullToAbsent || createdDate != null) {
      map['createdDate'] = Variable<String>(createdDate);
    }
    if (!nullToAbsent || proformaNumber != null) {
      map['proformaNumber'] = Variable<String>(proformaNumber);
    }
    if (!nullToAbsent || invoiceNumber != null) {
      map['invoiceNumber'] = Variable<String>(invoiceNumber);
    }
    if (!nullToAbsent || customerRefNo != null) {
      map['customerRefNo'] = Variable<String>(customerRefNo);
    }
    if (!nullToAbsent || voidedAt != null) {
      map['voidedAt'] = Variable<String>(voidedAt);
    }
    if (!nullToAbsent || taxType != null) {
      map['taxType'] = Variable<String>(taxType);
    }
    if (!nullToAbsent || taxRate != null) {
      map['taxRate'] = Variable<double>(taxRate);
    }
    if (!nullToAbsent || taxMode != null) {
      map['taxMode'] = Variable<String>(taxMode);
    }
    if (!nullToAbsent || taxRegNo != null) {
      map['taxRegNo'] = Variable<String>(taxRegNo);
    }
    if (!nullToAbsent || paymentTermDays != null) {
      map['paymentTermDays'] = Variable<int>(paymentTermDays);
    }
    if (!nullToAbsent || dueDate != null) {
      map['dueDate'] = Variable<String>(dueDate);
    }
    if (!nullToAbsent || orderType != null) {
      map['orderType'] = Variable<String>(orderType);
    }
    if (!nullToAbsent || isReverseCharge != null) {
      map['isReverseCharge'] = Variable<int>(isReverseCharge);
    }
    if (!nullToAbsent || vendorOrderRef != null) {
      map['vendorOrderRef'] = Variable<String>(vendorOrderRef);
    }
    return map;
  }

  OrdersCompanion toCompanion(bool nullToAbsent) {
    return OrdersCompanion(
      id: Value(id),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      customerName: customerName == null && nullToAbsent
          ? const Value.absent()
          : Value(customerName),
      createdDate: createdDate == null && nullToAbsent
          ? const Value.absent()
          : Value(createdDate),
      proformaNumber: proformaNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(proformaNumber),
      invoiceNumber: invoiceNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceNumber),
      customerRefNo: customerRefNo == null && nullToAbsent
          ? const Value.absent()
          : Value(customerRefNo),
      voidedAt: voidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedAt),
      taxType: taxType == null && nullToAbsent
          ? const Value.absent()
          : Value(taxType),
      taxRate: taxRate == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRate),
      taxMode: taxMode == null && nullToAbsent
          ? const Value.absent()
          : Value(taxMode),
      taxRegNo: taxRegNo == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRegNo),
      paymentTermDays: paymentTermDays == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentTermDays),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      orderType: orderType == null && nullToAbsent
          ? const Value.absent()
          : Value(orderType),
      isReverseCharge: isReverseCharge == null && nullToAbsent
          ? const Value.absent()
          : Value(isReverseCharge),
      vendorOrderRef: vendorOrderRef == null && nullToAbsent
          ? const Value.absent()
          : Value(vendorOrderRef),
    );
  }

  factory Order.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Order(
      id: serializer.fromJson<int>(json['id']),
      customerId: serializer.fromJson<int?>(json['customerId']),
      customerName: serializer.fromJson<String?>(json['customerName']),
      createdDate: serializer.fromJson<String?>(json['createdDate']),
      proformaNumber: serializer.fromJson<String?>(json['proformaNumber']),
      invoiceNumber: serializer.fromJson<String?>(json['invoiceNumber']),
      customerRefNo: serializer.fromJson<String?>(json['customerRefNo']),
      voidedAt: serializer.fromJson<String?>(json['voidedAt']),
      taxType: serializer.fromJson<String?>(json['taxType']),
      taxRate: serializer.fromJson<double?>(json['taxRate']),
      taxMode: serializer.fromJson<String?>(json['taxMode']),
      taxRegNo: serializer.fromJson<String?>(json['taxRegNo']),
      paymentTermDays: serializer.fromJson<int?>(json['paymentTermDays']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      orderType: serializer.fromJson<String?>(json['orderType']),
      isReverseCharge: serializer.fromJson<int?>(json['isReverseCharge']),
      vendorOrderRef: serializer.fromJson<String?>(json['vendorOrderRef']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'customerId': serializer.toJson<int?>(customerId),
      'customerName': serializer.toJson<String?>(customerName),
      'createdDate': serializer.toJson<String?>(createdDate),
      'proformaNumber': serializer.toJson<String?>(proformaNumber),
      'invoiceNumber': serializer.toJson<String?>(invoiceNumber),
      'customerRefNo': serializer.toJson<String?>(customerRefNo),
      'voidedAt': serializer.toJson<String?>(voidedAt),
      'taxType': serializer.toJson<String?>(taxType),
      'taxRate': serializer.toJson<double?>(taxRate),
      'taxMode': serializer.toJson<String?>(taxMode),
      'taxRegNo': serializer.toJson<String?>(taxRegNo),
      'paymentTermDays': serializer.toJson<int?>(paymentTermDays),
      'dueDate': serializer.toJson<String?>(dueDate),
      'orderType': serializer.toJson<String?>(orderType),
      'isReverseCharge': serializer.toJson<int?>(isReverseCharge),
      'vendorOrderRef': serializer.toJson<String?>(vendorOrderRef),
    };
  }

  Order copyWith(
          {int? id,
          Value<int?> customerId = const Value.absent(),
          Value<String?> customerName = const Value.absent(),
          Value<String?> createdDate = const Value.absent(),
          Value<String?> proformaNumber = const Value.absent(),
          Value<String?> invoiceNumber = const Value.absent(),
          Value<String?> customerRefNo = const Value.absent(),
          Value<String?> voidedAt = const Value.absent(),
          Value<String?> taxType = const Value.absent(),
          Value<double?> taxRate = const Value.absent(),
          Value<String?> taxMode = const Value.absent(),
          Value<String?> taxRegNo = const Value.absent(),
          Value<int?> paymentTermDays = const Value.absent(),
          Value<String?> dueDate = const Value.absent(),
          Value<String?> orderType = const Value.absent(),
          Value<int?> isReverseCharge = const Value.absent(),
          Value<String?> vendorOrderRef = const Value.absent()}) =>
      Order(
        id: id ?? this.id,
        customerId: customerId.present ? customerId.value : this.customerId,
        customerName:
            customerName.present ? customerName.value : this.customerName,
        createdDate: createdDate.present ? createdDate.value : this.createdDate,
        proformaNumber:
            proformaNumber.present ? proformaNumber.value : this.proformaNumber,
        invoiceNumber:
            invoiceNumber.present ? invoiceNumber.value : this.invoiceNumber,
        customerRefNo:
            customerRefNo.present ? customerRefNo.value : this.customerRefNo,
        voidedAt: voidedAt.present ? voidedAt.value : this.voidedAt,
        taxType: taxType.present ? taxType.value : this.taxType,
        taxRate: taxRate.present ? taxRate.value : this.taxRate,
        taxMode: taxMode.present ? taxMode.value : this.taxMode,
        taxRegNo: taxRegNo.present ? taxRegNo.value : this.taxRegNo,
        paymentTermDays: paymentTermDays.present
            ? paymentTermDays.value
            : this.paymentTermDays,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        orderType: orderType.present ? orderType.value : this.orderType,
        isReverseCharge: isReverseCharge.present
            ? isReverseCharge.value
            : this.isReverseCharge,
        vendorOrderRef:
            vendorOrderRef.present ? vendorOrderRef.value : this.vendorOrderRef,
      );
  Order copyWithCompanion(OrdersCompanion data) {
    return Order(
      id: data.id.present ? data.id.value : this.id,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      createdDate:
          data.createdDate.present ? data.createdDate.value : this.createdDate,
      proformaNumber: data.proformaNumber.present
          ? data.proformaNumber.value
          : this.proformaNumber,
      invoiceNumber: data.invoiceNumber.present
          ? data.invoiceNumber.value
          : this.invoiceNumber,
      customerRefNo: data.customerRefNo.present
          ? data.customerRefNo.value
          : this.customerRefNo,
      voidedAt: data.voidedAt.present ? data.voidedAt.value : this.voidedAt,
      taxType: data.taxType.present ? data.taxType.value : this.taxType,
      taxRate: data.taxRate.present ? data.taxRate.value : this.taxRate,
      taxMode: data.taxMode.present ? data.taxMode.value : this.taxMode,
      taxRegNo: data.taxRegNo.present ? data.taxRegNo.value : this.taxRegNo,
      paymentTermDays: data.paymentTermDays.present
          ? data.paymentTermDays.value
          : this.paymentTermDays,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      orderType: data.orderType.present ? data.orderType.value : this.orderType,
      isReverseCharge: data.isReverseCharge.present
          ? data.isReverseCharge.value
          : this.isReverseCharge,
      vendorOrderRef: data.vendorOrderRef.present
          ? data.vendorOrderRef.value
          : this.vendorOrderRef,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Order(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('customerName: $customerName, ')
          ..write('createdDate: $createdDate, ')
          ..write('proformaNumber: $proformaNumber, ')
          ..write('invoiceNumber: $invoiceNumber, ')
          ..write('customerRefNo: $customerRefNo, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('taxType: $taxType, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxMode: $taxMode, ')
          ..write('taxRegNo: $taxRegNo, ')
          ..write('paymentTermDays: $paymentTermDays, ')
          ..write('dueDate: $dueDate, ')
          ..write('orderType: $orderType, ')
          ..write('isReverseCharge: $isReverseCharge, ')
          ..write('vendorOrderRef: $vendorOrderRef')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      customerId,
      customerName,
      createdDate,
      proformaNumber,
      invoiceNumber,
      customerRefNo,
      voidedAt,
      taxType,
      taxRate,
      taxMode,
      taxRegNo,
      paymentTermDays,
      dueDate,
      orderType,
      isReverseCharge,
      vendorOrderRef);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Order &&
          other.id == this.id &&
          other.customerId == this.customerId &&
          other.customerName == this.customerName &&
          other.createdDate == this.createdDate &&
          other.proformaNumber == this.proformaNumber &&
          other.invoiceNumber == this.invoiceNumber &&
          other.customerRefNo == this.customerRefNo &&
          other.voidedAt == this.voidedAt &&
          other.taxType == this.taxType &&
          other.taxRate == this.taxRate &&
          other.taxMode == this.taxMode &&
          other.taxRegNo == this.taxRegNo &&
          other.paymentTermDays == this.paymentTermDays &&
          other.dueDate == this.dueDate &&
          other.orderType == this.orderType &&
          other.isReverseCharge == this.isReverseCharge &&
          other.vendorOrderRef == this.vendorOrderRef);
}

class OrdersCompanion extends UpdateCompanion<Order> {
  final Value<int> id;
  final Value<int?> customerId;
  final Value<String?> customerName;
  final Value<String?> createdDate;
  final Value<String?> proformaNumber;
  final Value<String?> invoiceNumber;
  final Value<String?> customerRefNo;
  final Value<String?> voidedAt;
  final Value<String?> taxType;
  final Value<double?> taxRate;
  final Value<String?> taxMode;
  final Value<String?> taxRegNo;
  final Value<int?> paymentTermDays;
  final Value<String?> dueDate;
  final Value<String?> orderType;
  final Value<int?> isReverseCharge;
  final Value<String?> vendorOrderRef;
  const OrdersCompanion({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.customerName = const Value.absent(),
    this.createdDate = const Value.absent(),
    this.proformaNumber = const Value.absent(),
    this.invoiceNumber = const Value.absent(),
    this.customerRefNo = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.taxType = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxMode = const Value.absent(),
    this.taxRegNo = const Value.absent(),
    this.paymentTermDays = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.orderType = const Value.absent(),
    this.isReverseCharge = const Value.absent(),
    this.vendorOrderRef = const Value.absent(),
  });
  OrdersCompanion.insert({
    this.id = const Value.absent(),
    this.customerId = const Value.absent(),
    this.customerName = const Value.absent(),
    this.createdDate = const Value.absent(),
    this.proformaNumber = const Value.absent(),
    this.invoiceNumber = const Value.absent(),
    this.customerRefNo = const Value.absent(),
    this.voidedAt = const Value.absent(),
    this.taxType = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxMode = const Value.absent(),
    this.taxRegNo = const Value.absent(),
    this.paymentTermDays = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.orderType = const Value.absent(),
    this.isReverseCharge = const Value.absent(),
    this.vendorOrderRef = const Value.absent(),
  });
  static Insertable<Order> custom({
    Expression<int>? id,
    Expression<int>? customerId,
    Expression<String>? customerName,
    Expression<String>? createdDate,
    Expression<String>? proformaNumber,
    Expression<String>? invoiceNumber,
    Expression<String>? customerRefNo,
    Expression<String>? voidedAt,
    Expression<String>? taxType,
    Expression<double>? taxRate,
    Expression<String>? taxMode,
    Expression<String>? taxRegNo,
    Expression<int>? paymentTermDays,
    Expression<String>? dueDate,
    Expression<String>? orderType,
    Expression<int>? isReverseCharge,
    Expression<String>? vendorOrderRef,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customerId != null) 'customerId': customerId,
      if (customerName != null) 'customerName': customerName,
      if (createdDate != null) 'createdDate': createdDate,
      if (proformaNumber != null) 'proformaNumber': proformaNumber,
      if (invoiceNumber != null) 'invoiceNumber': invoiceNumber,
      if (customerRefNo != null) 'customerRefNo': customerRefNo,
      if (voidedAt != null) 'voidedAt': voidedAt,
      if (taxType != null) 'taxType': taxType,
      if (taxRate != null) 'taxRate': taxRate,
      if (taxMode != null) 'taxMode': taxMode,
      if (taxRegNo != null) 'taxRegNo': taxRegNo,
      if (paymentTermDays != null) 'paymentTermDays': paymentTermDays,
      if (dueDate != null) 'dueDate': dueDate,
      if (orderType != null) 'orderType': orderType,
      if (isReverseCharge != null) 'isReverseCharge': isReverseCharge,
      if (vendorOrderRef != null) 'vendorOrderRef': vendorOrderRef,
    });
  }

  OrdersCompanion copyWith(
      {Value<int>? id,
      Value<int?>? customerId,
      Value<String?>? customerName,
      Value<String?>? createdDate,
      Value<String?>? proformaNumber,
      Value<String?>? invoiceNumber,
      Value<String?>? customerRefNo,
      Value<String?>? voidedAt,
      Value<String?>? taxType,
      Value<double?>? taxRate,
      Value<String?>? taxMode,
      Value<String?>? taxRegNo,
      Value<int?>? paymentTermDays,
      Value<String?>? dueDate,
      Value<String?>? orderType,
      Value<int?>? isReverseCharge,
      Value<String?>? vendorOrderRef}) {
    return OrdersCompanion(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      createdDate: createdDate ?? this.createdDate,
      proformaNumber: proformaNumber ?? this.proformaNumber,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerRefNo: customerRefNo ?? this.customerRefNo,
      voidedAt: voidedAt ?? this.voidedAt,
      taxType: taxType ?? this.taxType,
      taxRate: taxRate ?? this.taxRate,
      taxMode: taxMode ?? this.taxMode,
      taxRegNo: taxRegNo ?? this.taxRegNo,
      paymentTermDays: paymentTermDays ?? this.paymentTermDays,
      dueDate: dueDate ?? this.dueDate,
      orderType: orderType ?? this.orderType,
      isReverseCharge: isReverseCharge ?? this.isReverseCharge,
      vendorOrderRef: vendorOrderRef ?? this.vendorOrderRef,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (customerId.present) {
      map['customerId'] = Variable<int>(customerId.value);
    }
    if (customerName.present) {
      map['customerName'] = Variable<String>(customerName.value);
    }
    if (createdDate.present) {
      map['createdDate'] = Variable<String>(createdDate.value);
    }
    if (proformaNumber.present) {
      map['proformaNumber'] = Variable<String>(proformaNumber.value);
    }
    if (invoiceNumber.present) {
      map['invoiceNumber'] = Variable<String>(invoiceNumber.value);
    }
    if (customerRefNo.present) {
      map['customerRefNo'] = Variable<String>(customerRefNo.value);
    }
    if (voidedAt.present) {
      map['voidedAt'] = Variable<String>(voidedAt.value);
    }
    if (taxType.present) {
      map['taxType'] = Variable<String>(taxType.value);
    }
    if (taxRate.present) {
      map['taxRate'] = Variable<double>(taxRate.value);
    }
    if (taxMode.present) {
      map['taxMode'] = Variable<String>(taxMode.value);
    }
    if (taxRegNo.present) {
      map['taxRegNo'] = Variable<String>(taxRegNo.value);
    }
    if (paymentTermDays.present) {
      map['paymentTermDays'] = Variable<int>(paymentTermDays.value);
    }
    if (dueDate.present) {
      map['dueDate'] = Variable<String>(dueDate.value);
    }
    if (orderType.present) {
      map['orderType'] = Variable<String>(orderType.value);
    }
    if (isReverseCharge.present) {
      map['isReverseCharge'] = Variable<int>(isReverseCharge.value);
    }
    if (vendorOrderRef.present) {
      map['vendorOrderRef'] = Variable<String>(vendorOrderRef.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrdersCompanion(')
          ..write('id: $id, ')
          ..write('customerId: $customerId, ')
          ..write('customerName: $customerName, ')
          ..write('createdDate: $createdDate, ')
          ..write('proformaNumber: $proformaNumber, ')
          ..write('invoiceNumber: $invoiceNumber, ')
          ..write('customerRefNo: $customerRefNo, ')
          ..write('voidedAt: $voidedAt, ')
          ..write('taxType: $taxType, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxMode: $taxMode, ')
          ..write('taxRegNo: $taxRegNo, ')
          ..write('paymentTermDays: $paymentTermDays, ')
          ..write('dueDate: $dueDate, ')
          ..write('orderType: $orderType, ')
          ..write('isReverseCharge: $isReverseCharge, ')
          ..write('vendorOrderRef: $vendorOrderRef')
          ..write(')'))
        .toString();
  }
}

class $PaymentLogsTable extends PaymentLogs
    with TableInfo<$PaymentLogsTable, PaymentLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _orderIdMeta =
      const VerificationMeta('orderId');
  @override
  late final GeneratedColumn<int> orderId = GeneratedColumn<int>(
      'orderId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _fallbackRentalIdMeta =
      const VerificationMeta('fallbackRentalId');
  @override
  late final GeneratedColumn<int> fallbackRentalId = GeneratedColumn<int>(
      'fallbackRentalId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
      'method', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<String> paidAt = GeneratedColumn<String>(
      'paidAt', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isClearedMeta =
      const VerificationMeta('isCleared');
  @override
  late final GeneratedColumn<int> isCleared = GeneratedColumn<int>(
      'isCleared', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _batchIdMeta =
      const VerificationMeta('batchId');
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
      'batchId', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _referenceNoMeta =
      const VerificationMeta('referenceNo');
  @override
  late final GeneratedColumn<String> referenceNo = GeneratedColumn<String>(
      'referenceNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _discountMeta =
      const VerificationMeta('discount');
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
      'discount', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _roundOffMeta =
      const VerificationMeta('roundOff');
  @override
  late final GeneratedColumn<double> roundOff = GeneratedColumn<double>(
      'roundOff', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _isRecoveryMeta =
      const VerificationMeta('isRecovery');
  @override
  late final GeneratedColumn<int> isRecovery = GeneratedColumn<int>(
      'isRecovery', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('payment'));
  static const VerificationMeta _cashAccountIdMeta =
      const VerificationMeta('cashAccountId');
  @override
  late final GeneratedColumn<int> cashAccountId = GeneratedColumn<int>(
      'cashAccountId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        orderId,
        fallbackRentalId,
        amount,
        method,
        paidAt,
        isCleared,
        batchId,
        referenceNo,
        discount,
        roundOff,
        isRecovery,
        kind,
        cashAccountId,
        notes
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_logs';
  @override
  VerificationContext validateIntegrity(Insertable<PaymentLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('orderId')) {
      context.handle(_orderIdMeta,
          orderId.isAcceptableOrUnknown(data['orderId']!, _orderIdMeta));
    }
    if (data.containsKey('fallbackRentalId')) {
      context.handle(
          _fallbackRentalIdMeta,
          fallbackRentalId.isAcceptableOrUnknown(
              data['fallbackRentalId']!, _fallbackRentalIdMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta,
          method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    }
    if (data.containsKey('paidAt')) {
      context.handle(_paidAtMeta,
          paidAt.isAcceptableOrUnknown(data['paidAt']!, _paidAtMeta));
    }
    if (data.containsKey('isCleared')) {
      context.handle(_isClearedMeta,
          isCleared.isAcceptableOrUnknown(data['isCleared']!, _isClearedMeta));
    }
    if (data.containsKey('batchId')) {
      context.handle(_batchIdMeta,
          batchId.isAcceptableOrUnknown(data['batchId']!, _batchIdMeta));
    }
    if (data.containsKey('referenceNo')) {
      context.handle(
          _referenceNoMeta,
          referenceNo.isAcceptableOrUnknown(
              data['referenceNo']!, _referenceNoMeta));
    }
    if (data.containsKey('discount')) {
      context.handle(_discountMeta,
          discount.isAcceptableOrUnknown(data['discount']!, _discountMeta));
    }
    if (data.containsKey('roundOff')) {
      context.handle(_roundOffMeta,
          roundOff.isAcceptableOrUnknown(data['roundOff']!, _roundOffMeta));
    }
    if (data.containsKey('isRecovery')) {
      context.handle(
          _isRecoveryMeta,
          isRecovery.isAcceptableOrUnknown(
              data['isRecovery']!, _isRecoveryMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('cashAccountId')) {
      context.handle(
          _cashAccountIdMeta,
          cashAccountId.isAcceptableOrUnknown(
              data['cashAccountId']!, _cashAccountIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      orderId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}orderId']),
      fallbackRentalId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fallbackRentalId']),
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      method: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}method']),
      paidAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}paidAt']),
      isCleared: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isCleared']),
      batchId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}batchId']),
      referenceNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}referenceNo']),
      discount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}discount']),
      roundOff: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}roundOff']),
      isRecovery: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isRecovery']),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind']),
      cashAccountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cashAccountId']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
    );
  }

  @override
  $PaymentLogsTable createAlias(String alias) {
    return $PaymentLogsTable(attachedDatabase, alias);
  }
}

class PaymentLog extends DataClass implements Insertable<PaymentLog> {
  final int id;
  final int? orderId;
  final int? fallbackRentalId;
  final double amount;
  final String? method;
  final String? paidAt;
  final int? isCleared;
  final String? batchId;
  final String? referenceNo;
  final double? discount;
  final double? roundOff;
  final int? isRecovery;
  final String? kind;
  final int? cashAccountId;
  final String? notes;
  const PaymentLog(
      {required this.id,
      this.orderId,
      this.fallbackRentalId,
      required this.amount,
      this.method,
      this.paidAt,
      this.isCleared,
      this.batchId,
      this.referenceNo,
      this.discount,
      this.roundOff,
      this.isRecovery,
      this.kind,
      this.cashAccountId,
      this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || orderId != null) {
      map['orderId'] = Variable<int>(orderId);
    }
    if (!nullToAbsent || fallbackRentalId != null) {
      map['fallbackRentalId'] = Variable<int>(fallbackRentalId);
    }
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || method != null) {
      map['method'] = Variable<String>(method);
    }
    if (!nullToAbsent || paidAt != null) {
      map['paidAt'] = Variable<String>(paidAt);
    }
    if (!nullToAbsent || isCleared != null) {
      map['isCleared'] = Variable<int>(isCleared);
    }
    if (!nullToAbsent || batchId != null) {
      map['batchId'] = Variable<String>(batchId);
    }
    if (!nullToAbsent || referenceNo != null) {
      map['referenceNo'] = Variable<String>(referenceNo);
    }
    if (!nullToAbsent || discount != null) {
      map['discount'] = Variable<double>(discount);
    }
    if (!nullToAbsent || roundOff != null) {
      map['roundOff'] = Variable<double>(roundOff);
    }
    if (!nullToAbsent || isRecovery != null) {
      map['isRecovery'] = Variable<int>(isRecovery);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || cashAccountId != null) {
      map['cashAccountId'] = Variable<int>(cashAccountId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  PaymentLogsCompanion toCompanion(bool nullToAbsent) {
    return PaymentLogsCompanion(
      id: Value(id),
      orderId: orderId == null && nullToAbsent
          ? const Value.absent()
          : Value(orderId),
      fallbackRentalId: fallbackRentalId == null && nullToAbsent
          ? const Value.absent()
          : Value(fallbackRentalId),
      amount: Value(amount),
      method:
          method == null && nullToAbsent ? const Value.absent() : Value(method),
      paidAt:
          paidAt == null && nullToAbsent ? const Value.absent() : Value(paidAt),
      isCleared: isCleared == null && nullToAbsent
          ? const Value.absent()
          : Value(isCleared),
      batchId: batchId == null && nullToAbsent
          ? const Value.absent()
          : Value(batchId),
      referenceNo: referenceNo == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceNo),
      discount: discount == null && nullToAbsent
          ? const Value.absent()
          : Value(discount),
      roundOff: roundOff == null && nullToAbsent
          ? const Value.absent()
          : Value(roundOff),
      isRecovery: isRecovery == null && nullToAbsent
          ? const Value.absent()
          : Value(isRecovery),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      cashAccountId: cashAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(cashAccountId),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory PaymentLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentLog(
      id: serializer.fromJson<int>(json['id']),
      orderId: serializer.fromJson<int?>(json['orderId']),
      fallbackRentalId: serializer.fromJson<int?>(json['fallbackRentalId']),
      amount: serializer.fromJson<double>(json['amount']),
      method: serializer.fromJson<String?>(json['method']),
      paidAt: serializer.fromJson<String?>(json['paidAt']),
      isCleared: serializer.fromJson<int?>(json['isCleared']),
      batchId: serializer.fromJson<String?>(json['batchId']),
      referenceNo: serializer.fromJson<String?>(json['referenceNo']),
      discount: serializer.fromJson<double?>(json['discount']),
      roundOff: serializer.fromJson<double?>(json['roundOff']),
      isRecovery: serializer.fromJson<int?>(json['isRecovery']),
      kind: serializer.fromJson<String?>(json['kind']),
      cashAccountId: serializer.fromJson<int?>(json['cashAccountId']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'orderId': serializer.toJson<int?>(orderId),
      'fallbackRentalId': serializer.toJson<int?>(fallbackRentalId),
      'amount': serializer.toJson<double>(amount),
      'method': serializer.toJson<String?>(method),
      'paidAt': serializer.toJson<String?>(paidAt),
      'isCleared': serializer.toJson<int?>(isCleared),
      'batchId': serializer.toJson<String?>(batchId),
      'referenceNo': serializer.toJson<String?>(referenceNo),
      'discount': serializer.toJson<double?>(discount),
      'roundOff': serializer.toJson<double?>(roundOff),
      'isRecovery': serializer.toJson<int?>(isRecovery),
      'kind': serializer.toJson<String?>(kind),
      'cashAccountId': serializer.toJson<int?>(cashAccountId),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  PaymentLog copyWith(
          {int? id,
          Value<int?> orderId = const Value.absent(),
          Value<int?> fallbackRentalId = const Value.absent(),
          double? amount,
          Value<String?> method = const Value.absent(),
          Value<String?> paidAt = const Value.absent(),
          Value<int?> isCleared = const Value.absent(),
          Value<String?> batchId = const Value.absent(),
          Value<String?> referenceNo = const Value.absent(),
          Value<double?> discount = const Value.absent(),
          Value<double?> roundOff = const Value.absent(),
          Value<int?> isRecovery = const Value.absent(),
          Value<String?> kind = const Value.absent(),
          Value<int?> cashAccountId = const Value.absent(),
          Value<String?> notes = const Value.absent()}) =>
      PaymentLog(
        id: id ?? this.id,
        orderId: orderId.present ? orderId.value : this.orderId,
        fallbackRentalId: fallbackRentalId.present
            ? fallbackRentalId.value
            : this.fallbackRentalId,
        amount: amount ?? this.amount,
        method: method.present ? method.value : this.method,
        paidAt: paidAt.present ? paidAt.value : this.paidAt,
        isCleared: isCleared.present ? isCleared.value : this.isCleared,
        batchId: batchId.present ? batchId.value : this.batchId,
        referenceNo: referenceNo.present ? referenceNo.value : this.referenceNo,
        discount: discount.present ? discount.value : this.discount,
        roundOff: roundOff.present ? roundOff.value : this.roundOff,
        isRecovery: isRecovery.present ? isRecovery.value : this.isRecovery,
        kind: kind.present ? kind.value : this.kind,
        cashAccountId:
            cashAccountId.present ? cashAccountId.value : this.cashAccountId,
        notes: notes.present ? notes.value : this.notes,
      );
  PaymentLog copyWithCompanion(PaymentLogsCompanion data) {
    return PaymentLog(
      id: data.id.present ? data.id.value : this.id,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      fallbackRentalId: data.fallbackRentalId.present
          ? data.fallbackRentalId.value
          : this.fallbackRentalId,
      amount: data.amount.present ? data.amount.value : this.amount,
      method: data.method.present ? data.method.value : this.method,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      isCleared: data.isCleared.present ? data.isCleared.value : this.isCleared,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      referenceNo:
          data.referenceNo.present ? data.referenceNo.value : this.referenceNo,
      discount: data.discount.present ? data.discount.value : this.discount,
      roundOff: data.roundOff.present ? data.roundOff.value : this.roundOff,
      isRecovery:
          data.isRecovery.present ? data.isRecovery.value : this.isRecovery,
      kind: data.kind.present ? data.kind.value : this.kind,
      cashAccountId: data.cashAccountId.present
          ? data.cashAccountId.value
          : this.cashAccountId,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentLog(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('fallbackRentalId: $fallbackRentalId, ')
          ..write('amount: $amount, ')
          ..write('method: $method, ')
          ..write('paidAt: $paidAt, ')
          ..write('isCleared: $isCleared, ')
          ..write('batchId: $batchId, ')
          ..write('referenceNo: $referenceNo, ')
          ..write('discount: $discount, ')
          ..write('roundOff: $roundOff, ')
          ..write('isRecovery: $isRecovery, ')
          ..write('kind: $kind, ')
          ..write('cashAccountId: $cashAccountId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      orderId,
      fallbackRentalId,
      amount,
      method,
      paidAt,
      isCleared,
      batchId,
      referenceNo,
      discount,
      roundOff,
      isRecovery,
      kind,
      cashAccountId,
      notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentLog &&
          other.id == this.id &&
          other.orderId == this.orderId &&
          other.fallbackRentalId == this.fallbackRentalId &&
          other.amount == this.amount &&
          other.method == this.method &&
          other.paidAt == this.paidAt &&
          other.isCleared == this.isCleared &&
          other.batchId == this.batchId &&
          other.referenceNo == this.referenceNo &&
          other.discount == this.discount &&
          other.roundOff == this.roundOff &&
          other.isRecovery == this.isRecovery &&
          other.kind == this.kind &&
          other.cashAccountId == this.cashAccountId &&
          other.notes == this.notes);
}

class PaymentLogsCompanion extends UpdateCompanion<PaymentLog> {
  final Value<int> id;
  final Value<int?> orderId;
  final Value<int?> fallbackRentalId;
  final Value<double> amount;
  final Value<String?> method;
  final Value<String?> paidAt;
  final Value<int?> isCleared;
  final Value<String?> batchId;
  final Value<String?> referenceNo;
  final Value<double?> discount;
  final Value<double?> roundOff;
  final Value<int?> isRecovery;
  final Value<String?> kind;
  final Value<int?> cashAccountId;
  final Value<String?> notes;
  const PaymentLogsCompanion({
    this.id = const Value.absent(),
    this.orderId = const Value.absent(),
    this.fallbackRentalId = const Value.absent(),
    this.amount = const Value.absent(),
    this.method = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.isCleared = const Value.absent(),
    this.batchId = const Value.absent(),
    this.referenceNo = const Value.absent(),
    this.discount = const Value.absent(),
    this.roundOff = const Value.absent(),
    this.isRecovery = const Value.absent(),
    this.kind = const Value.absent(),
    this.cashAccountId = const Value.absent(),
    this.notes = const Value.absent(),
  });
  PaymentLogsCompanion.insert({
    this.id = const Value.absent(),
    this.orderId = const Value.absent(),
    this.fallbackRentalId = const Value.absent(),
    required double amount,
    this.method = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.isCleared = const Value.absent(),
    this.batchId = const Value.absent(),
    this.referenceNo = const Value.absent(),
    this.discount = const Value.absent(),
    this.roundOff = const Value.absent(),
    this.isRecovery = const Value.absent(),
    this.kind = const Value.absent(),
    this.cashAccountId = const Value.absent(),
    this.notes = const Value.absent(),
  }) : amount = Value(amount);
  static Insertable<PaymentLog> custom({
    Expression<int>? id,
    Expression<int>? orderId,
    Expression<int>? fallbackRentalId,
    Expression<double>? amount,
    Expression<String>? method,
    Expression<String>? paidAt,
    Expression<int>? isCleared,
    Expression<String>? batchId,
    Expression<String>? referenceNo,
    Expression<double>? discount,
    Expression<double>? roundOff,
    Expression<int>? isRecovery,
    Expression<String>? kind,
    Expression<int>? cashAccountId,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (orderId != null) 'orderId': orderId,
      if (fallbackRentalId != null) 'fallbackRentalId': fallbackRentalId,
      if (amount != null) 'amount': amount,
      if (method != null) 'method': method,
      if (paidAt != null) 'paidAt': paidAt,
      if (isCleared != null) 'isCleared': isCleared,
      if (batchId != null) 'batchId': batchId,
      if (referenceNo != null) 'referenceNo': referenceNo,
      if (discount != null) 'discount': discount,
      if (roundOff != null) 'roundOff': roundOff,
      if (isRecovery != null) 'isRecovery': isRecovery,
      if (kind != null) 'kind': kind,
      if (cashAccountId != null) 'cashAccountId': cashAccountId,
      if (notes != null) 'notes': notes,
    });
  }

  PaymentLogsCompanion copyWith(
      {Value<int>? id,
      Value<int?>? orderId,
      Value<int?>? fallbackRentalId,
      Value<double>? amount,
      Value<String?>? method,
      Value<String?>? paidAt,
      Value<int?>? isCleared,
      Value<String?>? batchId,
      Value<String?>? referenceNo,
      Value<double?>? discount,
      Value<double?>? roundOff,
      Value<int?>? isRecovery,
      Value<String?>? kind,
      Value<int?>? cashAccountId,
      Value<String?>? notes}) {
    return PaymentLogsCompanion(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      fallbackRentalId: fallbackRentalId ?? this.fallbackRentalId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      paidAt: paidAt ?? this.paidAt,
      isCleared: isCleared ?? this.isCleared,
      batchId: batchId ?? this.batchId,
      referenceNo: referenceNo ?? this.referenceNo,
      discount: discount ?? this.discount,
      roundOff: roundOff ?? this.roundOff,
      isRecovery: isRecovery ?? this.isRecovery,
      kind: kind ?? this.kind,
      cashAccountId: cashAccountId ?? this.cashAccountId,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (orderId.present) {
      map['orderId'] = Variable<int>(orderId.value);
    }
    if (fallbackRentalId.present) {
      map['fallbackRentalId'] = Variable<int>(fallbackRentalId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (paidAt.present) {
      map['paidAt'] = Variable<String>(paidAt.value);
    }
    if (isCleared.present) {
      map['isCleared'] = Variable<int>(isCleared.value);
    }
    if (batchId.present) {
      map['batchId'] = Variable<String>(batchId.value);
    }
    if (referenceNo.present) {
      map['referenceNo'] = Variable<String>(referenceNo.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (roundOff.present) {
      map['roundOff'] = Variable<double>(roundOff.value);
    }
    if (isRecovery.present) {
      map['isRecovery'] = Variable<int>(isRecovery.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (cashAccountId.present) {
      map['cashAccountId'] = Variable<int>(cashAccountId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentLogsCompanion(')
          ..write('id: $id, ')
          ..write('orderId: $orderId, ')
          ..write('fallbackRentalId: $fallbackRentalId, ')
          ..write('amount: $amount, ')
          ..write('method: $method, ')
          ..write('paidAt: $paidAt, ')
          ..write('isCleared: $isCleared, ')
          ..write('batchId: $batchId, ')
          ..write('referenceNo: $referenceNo, ')
          ..write('discount: $discount, ')
          ..write('roundOff: $roundOff, ')
          ..write('isRecovery: $isRecovery, ')
          ..write('kind: $kind, ')
          ..write('cashAccountId: $cashAccountId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $VendorPaymentLogsTable extends VendorPaymentLogs
    with TableInfo<$VendorPaymentLogsTable, VendorPaymentLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VendorPaymentLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _poIdMeta = const VerificationMeta('poId');
  @override
  late final GeneratedColumn<int> poId = GeneratedColumn<int>(
      'poId', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
      'method', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<String> paidAt = GeneratedColumn<String>(
      'paidAt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _batchIdMeta =
      const VerificationMeta('batchId');
  @override
  late final GeneratedColumn<String> batchId = GeneratedColumn<String>(
      'batchId', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _referenceNoMeta =
      const VerificationMeta('referenceNo');
  @override
  late final GeneratedColumn<String> referenceNo = GeneratedColumn<String>(
      'referenceNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _discountMeta =
      const VerificationMeta('discount');
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
      'discount', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _roundOffMeta =
      const VerificationMeta('roundOff');
  @override
  late final GeneratedColumn<double> roundOff = GeneratedColumn<double>(
      'roundOff', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('payment'));
  static const VerificationMeta _isClearedMeta =
      const VerificationMeta('isCleared');
  @override
  late final GeneratedColumn<int> isCleared = GeneratedColumn<int>(
      'isCleared', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _cashAccountIdMeta =
      const VerificationMeta('cashAccountId');
  @override
  late final GeneratedColumn<int> cashAccountId = GeneratedColumn<int>(
      'cashAccountId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        poId,
        amount,
        method,
        paidAt,
        batchId,
        referenceNo,
        discount,
        roundOff,
        kind,
        isCleared,
        cashAccountId,
        notes
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vendor_payment_logs';
  @override
  VerificationContext validateIntegrity(Insertable<VendorPaymentLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('poId')) {
      context.handle(
          _poIdMeta, poId.isAcceptableOrUnknown(data['poId']!, _poIdMeta));
    } else if (isInserting) {
      context.missing(_poIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('method')) {
      context.handle(_methodMeta,
          method.isAcceptableOrUnknown(data['method']!, _methodMeta));
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('paidAt')) {
      context.handle(_paidAtMeta,
          paidAt.isAcceptableOrUnknown(data['paidAt']!, _paidAtMeta));
    } else if (isInserting) {
      context.missing(_paidAtMeta);
    }
    if (data.containsKey('batchId')) {
      context.handle(_batchIdMeta,
          batchId.isAcceptableOrUnknown(data['batchId']!, _batchIdMeta));
    }
    if (data.containsKey('referenceNo')) {
      context.handle(
          _referenceNoMeta,
          referenceNo.isAcceptableOrUnknown(
              data['referenceNo']!, _referenceNoMeta));
    }
    if (data.containsKey('discount')) {
      context.handle(_discountMeta,
          discount.isAcceptableOrUnknown(data['discount']!, _discountMeta));
    }
    if (data.containsKey('roundOff')) {
      context.handle(_roundOffMeta,
          roundOff.isAcceptableOrUnknown(data['roundOff']!, _roundOffMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('isCleared')) {
      context.handle(_isClearedMeta,
          isCleared.isAcceptableOrUnknown(data['isCleared']!, _isClearedMeta));
    }
    if (data.containsKey('cashAccountId')) {
      context.handle(
          _cashAccountIdMeta,
          cashAccountId.isAcceptableOrUnknown(
              data['cashAccountId']!, _cashAccountIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VendorPaymentLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VendorPaymentLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      poId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}poId'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      method: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}method'])!,
      paidAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}paidAt'])!,
      batchId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}batchId']),
      referenceNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}referenceNo']),
      discount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}discount']),
      roundOff: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}roundOff']),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind']),
      isCleared: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isCleared']),
      cashAccountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cashAccountId']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
    );
  }

  @override
  $VendorPaymentLogsTable createAlias(String alias) {
    return $VendorPaymentLogsTable(attachedDatabase, alias);
  }
}

class VendorPaymentLog extends DataClass
    implements Insertable<VendorPaymentLog> {
  final int id;
  final int poId;
  final double amount;
  final String method;
  final String paidAt;
  final String? batchId;
  final String? referenceNo;
  final double? discount;
  final double? roundOff;
  final String? kind;
  final int? isCleared;
  final int? cashAccountId;
  final String? notes;
  const VendorPaymentLog(
      {required this.id,
      required this.poId,
      required this.amount,
      required this.method,
      required this.paidAt,
      this.batchId,
      this.referenceNo,
      this.discount,
      this.roundOff,
      this.kind,
      this.isCleared,
      this.cashAccountId,
      this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['poId'] = Variable<int>(poId);
    map['amount'] = Variable<double>(amount);
    map['method'] = Variable<String>(method);
    map['paidAt'] = Variable<String>(paidAt);
    if (!nullToAbsent || batchId != null) {
      map['batchId'] = Variable<String>(batchId);
    }
    if (!nullToAbsent || referenceNo != null) {
      map['referenceNo'] = Variable<String>(referenceNo);
    }
    if (!nullToAbsent || discount != null) {
      map['discount'] = Variable<double>(discount);
    }
    if (!nullToAbsent || roundOff != null) {
      map['roundOff'] = Variable<double>(roundOff);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<String>(kind);
    }
    if (!nullToAbsent || isCleared != null) {
      map['isCleared'] = Variable<int>(isCleared);
    }
    if (!nullToAbsent || cashAccountId != null) {
      map['cashAccountId'] = Variable<int>(cashAccountId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  VendorPaymentLogsCompanion toCompanion(bool nullToAbsent) {
    return VendorPaymentLogsCompanion(
      id: Value(id),
      poId: Value(poId),
      amount: Value(amount),
      method: Value(method),
      paidAt: Value(paidAt),
      batchId: batchId == null && nullToAbsent
          ? const Value.absent()
          : Value(batchId),
      referenceNo: referenceNo == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceNo),
      discount: discount == null && nullToAbsent
          ? const Value.absent()
          : Value(discount),
      roundOff: roundOff == null && nullToAbsent
          ? const Value.absent()
          : Value(roundOff),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      isCleared: isCleared == null && nullToAbsent
          ? const Value.absent()
          : Value(isCleared),
      cashAccountId: cashAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(cashAccountId),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory VendorPaymentLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VendorPaymentLog(
      id: serializer.fromJson<int>(json['id']),
      poId: serializer.fromJson<int>(json['poId']),
      amount: serializer.fromJson<double>(json['amount']),
      method: serializer.fromJson<String>(json['method']),
      paidAt: serializer.fromJson<String>(json['paidAt']),
      batchId: serializer.fromJson<String?>(json['batchId']),
      referenceNo: serializer.fromJson<String?>(json['referenceNo']),
      discount: serializer.fromJson<double?>(json['discount']),
      roundOff: serializer.fromJson<double?>(json['roundOff']),
      kind: serializer.fromJson<String?>(json['kind']),
      isCleared: serializer.fromJson<int?>(json['isCleared']),
      cashAccountId: serializer.fromJson<int?>(json['cashAccountId']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'poId': serializer.toJson<int>(poId),
      'amount': serializer.toJson<double>(amount),
      'method': serializer.toJson<String>(method),
      'paidAt': serializer.toJson<String>(paidAt),
      'batchId': serializer.toJson<String?>(batchId),
      'referenceNo': serializer.toJson<String?>(referenceNo),
      'discount': serializer.toJson<double?>(discount),
      'roundOff': serializer.toJson<double?>(roundOff),
      'kind': serializer.toJson<String?>(kind),
      'isCleared': serializer.toJson<int?>(isCleared),
      'cashAccountId': serializer.toJson<int?>(cashAccountId),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  VendorPaymentLog copyWith(
          {int? id,
          int? poId,
          double? amount,
          String? method,
          String? paidAt,
          Value<String?> batchId = const Value.absent(),
          Value<String?> referenceNo = const Value.absent(),
          Value<double?> discount = const Value.absent(),
          Value<double?> roundOff = const Value.absent(),
          Value<String?> kind = const Value.absent(),
          Value<int?> isCleared = const Value.absent(),
          Value<int?> cashAccountId = const Value.absent(),
          Value<String?> notes = const Value.absent()}) =>
      VendorPaymentLog(
        id: id ?? this.id,
        poId: poId ?? this.poId,
        amount: amount ?? this.amount,
        method: method ?? this.method,
        paidAt: paidAt ?? this.paidAt,
        batchId: batchId.present ? batchId.value : this.batchId,
        referenceNo: referenceNo.present ? referenceNo.value : this.referenceNo,
        discount: discount.present ? discount.value : this.discount,
        roundOff: roundOff.present ? roundOff.value : this.roundOff,
        kind: kind.present ? kind.value : this.kind,
        isCleared: isCleared.present ? isCleared.value : this.isCleared,
        cashAccountId:
            cashAccountId.present ? cashAccountId.value : this.cashAccountId,
        notes: notes.present ? notes.value : this.notes,
      );
  VendorPaymentLog copyWithCompanion(VendorPaymentLogsCompanion data) {
    return VendorPaymentLog(
      id: data.id.present ? data.id.value : this.id,
      poId: data.poId.present ? data.poId.value : this.poId,
      amount: data.amount.present ? data.amount.value : this.amount,
      method: data.method.present ? data.method.value : this.method,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      batchId: data.batchId.present ? data.batchId.value : this.batchId,
      referenceNo:
          data.referenceNo.present ? data.referenceNo.value : this.referenceNo,
      discount: data.discount.present ? data.discount.value : this.discount,
      roundOff: data.roundOff.present ? data.roundOff.value : this.roundOff,
      kind: data.kind.present ? data.kind.value : this.kind,
      isCleared: data.isCleared.present ? data.isCleared.value : this.isCleared,
      cashAccountId: data.cashAccountId.present
          ? data.cashAccountId.value
          : this.cashAccountId,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VendorPaymentLog(')
          ..write('id: $id, ')
          ..write('poId: $poId, ')
          ..write('amount: $amount, ')
          ..write('method: $method, ')
          ..write('paidAt: $paidAt, ')
          ..write('batchId: $batchId, ')
          ..write('referenceNo: $referenceNo, ')
          ..write('discount: $discount, ')
          ..write('roundOff: $roundOff, ')
          ..write('kind: $kind, ')
          ..write('isCleared: $isCleared, ')
          ..write('cashAccountId: $cashAccountId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, poId, amount, method, paidAt, batchId,
      referenceNo, discount, roundOff, kind, isCleared, cashAccountId, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VendorPaymentLog &&
          other.id == this.id &&
          other.poId == this.poId &&
          other.amount == this.amount &&
          other.method == this.method &&
          other.paidAt == this.paidAt &&
          other.batchId == this.batchId &&
          other.referenceNo == this.referenceNo &&
          other.discount == this.discount &&
          other.roundOff == this.roundOff &&
          other.kind == this.kind &&
          other.isCleared == this.isCleared &&
          other.cashAccountId == this.cashAccountId &&
          other.notes == this.notes);
}

class VendorPaymentLogsCompanion extends UpdateCompanion<VendorPaymentLog> {
  final Value<int> id;
  final Value<int> poId;
  final Value<double> amount;
  final Value<String> method;
  final Value<String> paidAt;
  final Value<String?> batchId;
  final Value<String?> referenceNo;
  final Value<double?> discount;
  final Value<double?> roundOff;
  final Value<String?> kind;
  final Value<int?> isCleared;
  final Value<int?> cashAccountId;
  final Value<String?> notes;
  const VendorPaymentLogsCompanion({
    this.id = const Value.absent(),
    this.poId = const Value.absent(),
    this.amount = const Value.absent(),
    this.method = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.batchId = const Value.absent(),
    this.referenceNo = const Value.absent(),
    this.discount = const Value.absent(),
    this.roundOff = const Value.absent(),
    this.kind = const Value.absent(),
    this.isCleared = const Value.absent(),
    this.cashAccountId = const Value.absent(),
    this.notes = const Value.absent(),
  });
  VendorPaymentLogsCompanion.insert({
    this.id = const Value.absent(),
    required int poId,
    required double amount,
    required String method,
    required String paidAt,
    this.batchId = const Value.absent(),
    this.referenceNo = const Value.absent(),
    this.discount = const Value.absent(),
    this.roundOff = const Value.absent(),
    this.kind = const Value.absent(),
    this.isCleared = const Value.absent(),
    this.cashAccountId = const Value.absent(),
    this.notes = const Value.absent(),
  })  : poId = Value(poId),
        amount = Value(amount),
        method = Value(method),
        paidAt = Value(paidAt);
  static Insertable<VendorPaymentLog> custom({
    Expression<int>? id,
    Expression<int>? poId,
    Expression<double>? amount,
    Expression<String>? method,
    Expression<String>? paidAt,
    Expression<String>? batchId,
    Expression<String>? referenceNo,
    Expression<double>? discount,
    Expression<double>? roundOff,
    Expression<String>? kind,
    Expression<int>? isCleared,
    Expression<int>? cashAccountId,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (poId != null) 'poId': poId,
      if (amount != null) 'amount': amount,
      if (method != null) 'method': method,
      if (paidAt != null) 'paidAt': paidAt,
      if (batchId != null) 'batchId': batchId,
      if (referenceNo != null) 'referenceNo': referenceNo,
      if (discount != null) 'discount': discount,
      if (roundOff != null) 'roundOff': roundOff,
      if (kind != null) 'kind': kind,
      if (isCleared != null) 'isCleared': isCleared,
      if (cashAccountId != null) 'cashAccountId': cashAccountId,
      if (notes != null) 'notes': notes,
    });
  }

  VendorPaymentLogsCompanion copyWith(
      {Value<int>? id,
      Value<int>? poId,
      Value<double>? amount,
      Value<String>? method,
      Value<String>? paidAt,
      Value<String?>? batchId,
      Value<String?>? referenceNo,
      Value<double?>? discount,
      Value<double?>? roundOff,
      Value<String?>? kind,
      Value<int?>? isCleared,
      Value<int?>? cashAccountId,
      Value<String?>? notes}) {
    return VendorPaymentLogsCompanion(
      id: id ?? this.id,
      poId: poId ?? this.poId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      paidAt: paidAt ?? this.paidAt,
      batchId: batchId ?? this.batchId,
      referenceNo: referenceNo ?? this.referenceNo,
      discount: discount ?? this.discount,
      roundOff: roundOff ?? this.roundOff,
      kind: kind ?? this.kind,
      isCleared: isCleared ?? this.isCleared,
      cashAccountId: cashAccountId ?? this.cashAccountId,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (poId.present) {
      map['poId'] = Variable<int>(poId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (paidAt.present) {
      map['paidAt'] = Variable<String>(paidAt.value);
    }
    if (batchId.present) {
      map['batchId'] = Variable<String>(batchId.value);
    }
    if (referenceNo.present) {
      map['referenceNo'] = Variable<String>(referenceNo.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (roundOff.present) {
      map['roundOff'] = Variable<double>(roundOff.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (isCleared.present) {
      map['isCleared'] = Variable<int>(isCleared.value);
    }
    if (cashAccountId.present) {
      map['cashAccountId'] = Variable<int>(cashAccountId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VendorPaymentLogsCompanion(')
          ..write('id: $id, ')
          ..write('poId: $poId, ')
          ..write('amount: $amount, ')
          ..write('method: $method, ')
          ..write('paidAt: $paidAt, ')
          ..write('batchId: $batchId, ')
          ..write('referenceNo: $referenceNo, ')
          ..write('discount: $discount, ')
          ..write('roundOff: $roundOff, ')
          ..write('kind: $kind, ')
          ..write('isCleared: $isCleared, ')
          ..write('cashAccountId: $cashAccountId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $BusinessInfosTable extends BusinessInfos
    with TableInfo<$BusinessInfosTable, BusinessInfo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessInfosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _phone2Meta = const VerificationMeta('phone2');
  @override
  late final GeneratedColumn<String> phone2 = GeneratedColumn<String>(
      'phone2', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _addressMeta =
      const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _upiIdMeta = const VerificationMeta('upiId');
  @override
  late final GeneratedColumn<String> upiId = GeneratedColumn<String>(
      'upiId', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _upiNameMeta =
      const VerificationMeta('upiName');
  @override
  late final GeneratedColumn<String> upiName = GeneratedColumn<String>(
      'upiName', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _taxProfileMeta =
      const VerificationMeta('taxProfile');
  @override
  late final GeneratedColumn<String> taxProfile = GeneratedColumn<String>(
      'taxProfile', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('No Tax'));
  static const VerificationMeta _taxTypeMeta =
      const VerificationMeta('taxType');
  @override
  late final GeneratedColumn<String> taxType = GeneratedColumn<String>(
      'taxType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _taxRateMeta =
      const VerificationMeta('taxRate');
  @override
  late final GeneratedColumn<double> taxRate = GeneratedColumn<double>(
      'taxRate', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxModeMeta =
      const VerificationMeta('taxMode');
  @override
  late final GeneratedColumn<String> taxMode = GeneratedColumn<String>(
      'taxMode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('exclusive'));
  static const VerificationMeta _taxRegNoMeta =
      const VerificationMeta('taxRegNo');
  @override
  late final GeneratedColumn<String> taxRegNo = GeneratedColumn<String>(
      'taxRegNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _stateCodeMeta =
      const VerificationMeta('stateCode');
  @override
  late final GeneratedColumn<String> stateCode = GeneratedColumn<String>(
      'stateCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _fyStartMonthMeta =
      const VerificationMeta('fyStartMonth');
  @override
  late final GeneratedColumn<int> fyStartMonth = GeneratedColumn<int>(
      'fyStartMonth', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(4));
  static const VerificationMeta _logoPathMeta =
      const VerificationMeta('logoPath');
  @override
  late final GeneratedColumn<String> logoPath = GeneratedColumn<String>(
      'logoPath', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _countryCodeMeta =
      const VerificationMeta('countryCode');
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
      'countryCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('IN'));
  static const VerificationMeta _currencySymbolMeta =
      const VerificationMeta('currencySymbol');
  @override
  late final GeneratedColumn<String> currencySymbol = GeneratedColumn<String>(
      'currencySymbol', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('\u20B9'));
  static const VerificationMeta _bankNameMeta =
      const VerificationMeta('bankName');
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
      'bankName', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankAccountNameMeta =
      const VerificationMeta('bankAccountName');
  @override
  late final GeneratedColumn<String> bankAccountName = GeneratedColumn<String>(
      'bankAccountName', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankAccountNoMeta =
      const VerificationMeta('bankAccountNo');
  @override
  late final GeneratedColumn<String> bankAccountNo = GeneratedColumn<String>(
      'bankAccountNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankCodeMeta =
      const VerificationMeta('bankCode');
  @override
  late final GeneratedColumn<String> bankCode = GeneratedColumn<String>(
      'bankCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankExtraMeta =
      const VerificationMeta('bankExtra');
  @override
  late final GeneratedColumn<String> bankExtra = GeneratedColumn<String>(
      'bankExtra', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _paymentLinkMeta =
      const VerificationMeta('paymentLink');
  @override
  late final GeneratedColumn<String> paymentLink = GeneratedColumn<String>(
      'paymentLink', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _openingCashBalanceMeta =
      const VerificationMeta('openingCashBalance');
  @override
  late final GeneratedColumn<double> openingCashBalance =
      GeneratedColumn<double>('openingCashBalance', aliasedName, true,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _openingBankBalanceMeta =
      const VerificationMeta('openingBankBalance');
  @override
  late final GeneratedColumn<double> openingBankBalance =
      GeneratedColumn<double>('openingBankBalance', aliasedName, true,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _openingBalanceDateMeta =
      const VerificationMeta('openingBalanceDate');
  @override
  late final GeneratedColumn<String> openingBalanceDate =
      GeneratedColumn<String>('openingBalanceDate', aliasedName, true,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant(''));
  static const VerificationMeta _enableRcmMeta =
      const VerificationMeta('enableRcm');
  @override
  late final GeneratedColumn<int> enableRcm = GeneratedColumn<int>(
      'enableRcm', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _b2clThresholdMeta =
      const VerificationMeta('b2clThreshold');
  @override
  late final GeneratedColumn<double> b2clThreshold = GeneratedColumn<double>(
      'b2clThreshold', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(100000.0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        phone,
        phone2,
        email,
        address,
        upiId,
        upiName,
        taxProfile,
        taxType,
        taxRate,
        taxMode,
        taxRegNo,
        stateCode,
        fyStartMonth,
        logoPath,
        countryCode,
        currencySymbol,
        bankName,
        bankAccountName,
        bankAccountNo,
        bankCode,
        bankExtra,
        paymentLink,
        openingCashBalance,
        openingBankBalance,
        openingBalanceDate,
        enableRcm,
        b2clThreshold
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'business_info';
  @override
  VerificationContext validateIntegrity(Insertable<BusinessInfo> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('phone2')) {
      context.handle(_phone2Meta,
          phone2.isAcceptableOrUnknown(data['phone2']!, _phone2Meta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('upiId')) {
      context.handle(
          _upiIdMeta, upiId.isAcceptableOrUnknown(data['upiId']!, _upiIdMeta));
    }
    if (data.containsKey('upiName')) {
      context.handle(_upiNameMeta,
          upiName.isAcceptableOrUnknown(data['upiName']!, _upiNameMeta));
    }
    if (data.containsKey('taxProfile')) {
      context.handle(
          _taxProfileMeta,
          taxProfile.isAcceptableOrUnknown(
              data['taxProfile']!, _taxProfileMeta));
    }
    if (data.containsKey('taxType')) {
      context.handle(_taxTypeMeta,
          taxType.isAcceptableOrUnknown(data['taxType']!, _taxTypeMeta));
    }
    if (data.containsKey('taxRate')) {
      context.handle(_taxRateMeta,
          taxRate.isAcceptableOrUnknown(data['taxRate']!, _taxRateMeta));
    }
    if (data.containsKey('taxMode')) {
      context.handle(_taxModeMeta,
          taxMode.isAcceptableOrUnknown(data['taxMode']!, _taxModeMeta));
    }
    if (data.containsKey('taxRegNo')) {
      context.handle(_taxRegNoMeta,
          taxRegNo.isAcceptableOrUnknown(data['taxRegNo']!, _taxRegNoMeta));
    }
    if (data.containsKey('stateCode')) {
      context.handle(_stateCodeMeta,
          stateCode.isAcceptableOrUnknown(data['stateCode']!, _stateCodeMeta));
    }
    if (data.containsKey('fyStartMonth')) {
      context.handle(
          _fyStartMonthMeta,
          fyStartMonth.isAcceptableOrUnknown(
              data['fyStartMonth']!, _fyStartMonthMeta));
    }
    if (data.containsKey('logoPath')) {
      context.handle(_logoPathMeta,
          logoPath.isAcceptableOrUnknown(data['logoPath']!, _logoPathMeta));
    }
    if (data.containsKey('countryCode')) {
      context.handle(
          _countryCodeMeta,
          countryCode.isAcceptableOrUnknown(
              data['countryCode']!, _countryCodeMeta));
    }
    if (data.containsKey('currencySymbol')) {
      context.handle(
          _currencySymbolMeta,
          currencySymbol.isAcceptableOrUnknown(
              data['currencySymbol']!, _currencySymbolMeta));
    }
    if (data.containsKey('bankName')) {
      context.handle(_bankNameMeta,
          bankName.isAcceptableOrUnknown(data['bankName']!, _bankNameMeta));
    }
    if (data.containsKey('bankAccountName')) {
      context.handle(
          _bankAccountNameMeta,
          bankAccountName.isAcceptableOrUnknown(
              data['bankAccountName']!, _bankAccountNameMeta));
    }
    if (data.containsKey('bankAccountNo')) {
      context.handle(
          _bankAccountNoMeta,
          bankAccountNo.isAcceptableOrUnknown(
              data['bankAccountNo']!, _bankAccountNoMeta));
    }
    if (data.containsKey('bankCode')) {
      context.handle(_bankCodeMeta,
          bankCode.isAcceptableOrUnknown(data['bankCode']!, _bankCodeMeta));
    }
    if (data.containsKey('bankExtra')) {
      context.handle(_bankExtraMeta,
          bankExtra.isAcceptableOrUnknown(data['bankExtra']!, _bankExtraMeta));
    }
    if (data.containsKey('paymentLink')) {
      context.handle(
          _paymentLinkMeta,
          paymentLink.isAcceptableOrUnknown(
              data['paymentLink']!, _paymentLinkMeta));
    }
    if (data.containsKey('openingCashBalance')) {
      context.handle(
          _openingCashBalanceMeta,
          openingCashBalance.isAcceptableOrUnknown(
              data['openingCashBalance']!, _openingCashBalanceMeta));
    }
    if (data.containsKey('openingBankBalance')) {
      context.handle(
          _openingBankBalanceMeta,
          openingBankBalance.isAcceptableOrUnknown(
              data['openingBankBalance']!, _openingBankBalanceMeta));
    }
    if (data.containsKey('openingBalanceDate')) {
      context.handle(
          _openingBalanceDateMeta,
          openingBalanceDate.isAcceptableOrUnknown(
              data['openingBalanceDate']!, _openingBalanceDateMeta));
    }
    if (data.containsKey('enableRcm')) {
      context.handle(_enableRcmMeta,
          enableRcm.isAcceptableOrUnknown(data['enableRcm']!, _enableRcmMeta));
    }
    if (data.containsKey('b2clThreshold')) {
      context.handle(
          _b2clThresholdMeta,
          b2clThreshold.isAcceptableOrUnknown(
              data['b2clThreshold']!, _b2clThresholdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BusinessInfo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessInfo(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      phone2: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone2']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address']),
      upiId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upiId']),
      upiName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upiName']),
      taxProfile: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxProfile']),
      taxType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxType']),
      taxRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}taxRate']),
      taxMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxMode']),
      taxRegNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxRegNo']),
      stateCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}stateCode']),
      fyStartMonth: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fyStartMonth']),
      logoPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}logoPath']),
      countryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}countryCode']),
      currencySymbol: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currencySymbol']),
      bankName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankName']),
      bankAccountName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankAccountName']),
      bankAccountNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankAccountNo']),
      bankCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankCode']),
      bankExtra: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankExtra']),
      paymentLink: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}paymentLink']),
      openingCashBalance: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}openingCashBalance']),
      openingBankBalance: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}openingBankBalance']),
      openingBalanceDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}openingBalanceDate']),
      enableRcm: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}enableRcm']),
      b2clThreshold: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}b2clThreshold']),
    );
  }

  @override
  $BusinessInfosTable createAlias(String alias) {
    return $BusinessInfosTable(attachedDatabase, alias);
  }
}

class BusinessInfo extends DataClass implements Insertable<BusinessInfo> {
  final int id;
  final String? name;
  final String? phone;
  final String? phone2;
  final String? email;
  final String? address;
  final String? upiId;
  final String? upiName;
  final String? taxProfile;
  final String? taxType;
  final double? taxRate;
  final String? taxMode;
  final String? taxRegNo;
  final String? stateCode;
  final int? fyStartMonth;
  final String? logoPath;
  final String? countryCode;
  final String? currencySymbol;
  final String? bankName;
  final String? bankAccountName;
  final String? bankAccountNo;
  final String? bankCode;
  final String? bankExtra;
  final String? paymentLink;
  final double? openingCashBalance;
  final double? openingBankBalance;
  final String? openingBalanceDate;
  final int? enableRcm;
  final double? b2clThreshold;
  const BusinessInfo(
      {required this.id,
      this.name,
      this.phone,
      this.phone2,
      this.email,
      this.address,
      this.upiId,
      this.upiName,
      this.taxProfile,
      this.taxType,
      this.taxRate,
      this.taxMode,
      this.taxRegNo,
      this.stateCode,
      this.fyStartMonth,
      this.logoPath,
      this.countryCode,
      this.currencySymbol,
      this.bankName,
      this.bankAccountName,
      this.bankAccountNo,
      this.bankCode,
      this.bankExtra,
      this.paymentLink,
      this.openingCashBalance,
      this.openingBankBalance,
      this.openingBalanceDate,
      this.enableRcm,
      this.b2clThreshold});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || phone2 != null) {
      map['phone2'] = Variable<String>(phone2);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || upiId != null) {
      map['upiId'] = Variable<String>(upiId);
    }
    if (!nullToAbsent || upiName != null) {
      map['upiName'] = Variable<String>(upiName);
    }
    if (!nullToAbsent || taxProfile != null) {
      map['taxProfile'] = Variable<String>(taxProfile);
    }
    if (!nullToAbsent || taxType != null) {
      map['taxType'] = Variable<String>(taxType);
    }
    if (!nullToAbsent || taxRate != null) {
      map['taxRate'] = Variable<double>(taxRate);
    }
    if (!nullToAbsent || taxMode != null) {
      map['taxMode'] = Variable<String>(taxMode);
    }
    if (!nullToAbsent || taxRegNo != null) {
      map['taxRegNo'] = Variable<String>(taxRegNo);
    }
    if (!nullToAbsent || stateCode != null) {
      map['stateCode'] = Variable<String>(stateCode);
    }
    if (!nullToAbsent || fyStartMonth != null) {
      map['fyStartMonth'] = Variable<int>(fyStartMonth);
    }
    if (!nullToAbsent || logoPath != null) {
      map['logoPath'] = Variable<String>(logoPath);
    }
    if (!nullToAbsent || countryCode != null) {
      map['countryCode'] = Variable<String>(countryCode);
    }
    if (!nullToAbsent || currencySymbol != null) {
      map['currencySymbol'] = Variable<String>(currencySymbol);
    }
    if (!nullToAbsent || bankName != null) {
      map['bankName'] = Variable<String>(bankName);
    }
    if (!nullToAbsent || bankAccountName != null) {
      map['bankAccountName'] = Variable<String>(bankAccountName);
    }
    if (!nullToAbsent || bankAccountNo != null) {
      map['bankAccountNo'] = Variable<String>(bankAccountNo);
    }
    if (!nullToAbsent || bankCode != null) {
      map['bankCode'] = Variable<String>(bankCode);
    }
    if (!nullToAbsent || bankExtra != null) {
      map['bankExtra'] = Variable<String>(bankExtra);
    }
    if (!nullToAbsent || paymentLink != null) {
      map['paymentLink'] = Variable<String>(paymentLink);
    }
    if (!nullToAbsent || openingCashBalance != null) {
      map['openingCashBalance'] = Variable<double>(openingCashBalance);
    }
    if (!nullToAbsent || openingBankBalance != null) {
      map['openingBankBalance'] = Variable<double>(openingBankBalance);
    }
    if (!nullToAbsent || openingBalanceDate != null) {
      map['openingBalanceDate'] = Variable<String>(openingBalanceDate);
    }
    if (!nullToAbsent || enableRcm != null) {
      map['enableRcm'] = Variable<int>(enableRcm);
    }
    if (!nullToAbsent || b2clThreshold != null) {
      map['b2clThreshold'] = Variable<double>(b2clThreshold);
    }
    return map;
  }

  BusinessInfosCompanion toCompanion(bool nullToAbsent) {
    return BusinessInfosCompanion(
      id: Value(id),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      phone2:
          phone2 == null && nullToAbsent ? const Value.absent() : Value(phone2),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      upiId:
          upiId == null && nullToAbsent ? const Value.absent() : Value(upiId),
      upiName: upiName == null && nullToAbsent
          ? const Value.absent()
          : Value(upiName),
      taxProfile: taxProfile == null && nullToAbsent
          ? const Value.absent()
          : Value(taxProfile),
      taxType: taxType == null && nullToAbsent
          ? const Value.absent()
          : Value(taxType),
      taxRate: taxRate == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRate),
      taxMode: taxMode == null && nullToAbsent
          ? const Value.absent()
          : Value(taxMode),
      taxRegNo: taxRegNo == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRegNo),
      stateCode: stateCode == null && nullToAbsent
          ? const Value.absent()
          : Value(stateCode),
      fyStartMonth: fyStartMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(fyStartMonth),
      logoPath: logoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(logoPath),
      countryCode: countryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(countryCode),
      currencySymbol: currencySymbol == null && nullToAbsent
          ? const Value.absent()
          : Value(currencySymbol),
      bankName: bankName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankName),
      bankAccountName: bankAccountName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankAccountName),
      bankAccountNo: bankAccountNo == null && nullToAbsent
          ? const Value.absent()
          : Value(bankAccountNo),
      bankCode: bankCode == null && nullToAbsent
          ? const Value.absent()
          : Value(bankCode),
      bankExtra: bankExtra == null && nullToAbsent
          ? const Value.absent()
          : Value(bankExtra),
      paymentLink: paymentLink == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentLink),
      openingCashBalance: openingCashBalance == null && nullToAbsent
          ? const Value.absent()
          : Value(openingCashBalance),
      openingBankBalance: openingBankBalance == null && nullToAbsent
          ? const Value.absent()
          : Value(openingBankBalance),
      openingBalanceDate: openingBalanceDate == null && nullToAbsent
          ? const Value.absent()
          : Value(openingBalanceDate),
      enableRcm: enableRcm == null && nullToAbsent
          ? const Value.absent()
          : Value(enableRcm),
      b2clThreshold: b2clThreshold == null && nullToAbsent
          ? const Value.absent()
          : Value(b2clThreshold),
    );
  }

  factory BusinessInfo.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessInfo(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String?>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      phone2: serializer.fromJson<String?>(json['phone2']),
      email: serializer.fromJson<String?>(json['email']),
      address: serializer.fromJson<String?>(json['address']),
      upiId: serializer.fromJson<String?>(json['upiId']),
      upiName: serializer.fromJson<String?>(json['upiName']),
      taxProfile: serializer.fromJson<String?>(json['taxProfile']),
      taxType: serializer.fromJson<String?>(json['taxType']),
      taxRate: serializer.fromJson<double?>(json['taxRate']),
      taxMode: serializer.fromJson<String?>(json['taxMode']),
      taxRegNo: serializer.fromJson<String?>(json['taxRegNo']),
      stateCode: serializer.fromJson<String?>(json['stateCode']),
      fyStartMonth: serializer.fromJson<int?>(json['fyStartMonth']),
      logoPath: serializer.fromJson<String?>(json['logoPath']),
      countryCode: serializer.fromJson<String?>(json['countryCode']),
      currencySymbol: serializer.fromJson<String?>(json['currencySymbol']),
      bankName: serializer.fromJson<String?>(json['bankName']),
      bankAccountName: serializer.fromJson<String?>(json['bankAccountName']),
      bankAccountNo: serializer.fromJson<String?>(json['bankAccountNo']),
      bankCode: serializer.fromJson<String?>(json['bankCode']),
      bankExtra: serializer.fromJson<String?>(json['bankExtra']),
      paymentLink: serializer.fromJson<String?>(json['paymentLink']),
      openingCashBalance:
          serializer.fromJson<double?>(json['openingCashBalance']),
      openingBankBalance:
          serializer.fromJson<double?>(json['openingBankBalance']),
      openingBalanceDate:
          serializer.fromJson<String?>(json['openingBalanceDate']),
      enableRcm: serializer.fromJson<int?>(json['enableRcm']),
      b2clThreshold: serializer.fromJson<double?>(json['b2clThreshold']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String?>(name),
      'phone': serializer.toJson<String?>(phone),
      'phone2': serializer.toJson<String?>(phone2),
      'email': serializer.toJson<String?>(email),
      'address': serializer.toJson<String?>(address),
      'upiId': serializer.toJson<String?>(upiId),
      'upiName': serializer.toJson<String?>(upiName),
      'taxProfile': serializer.toJson<String?>(taxProfile),
      'taxType': serializer.toJson<String?>(taxType),
      'taxRate': serializer.toJson<double?>(taxRate),
      'taxMode': serializer.toJson<String?>(taxMode),
      'taxRegNo': serializer.toJson<String?>(taxRegNo),
      'stateCode': serializer.toJson<String?>(stateCode),
      'fyStartMonth': serializer.toJson<int?>(fyStartMonth),
      'logoPath': serializer.toJson<String?>(logoPath),
      'countryCode': serializer.toJson<String?>(countryCode),
      'currencySymbol': serializer.toJson<String?>(currencySymbol),
      'bankName': serializer.toJson<String?>(bankName),
      'bankAccountName': serializer.toJson<String?>(bankAccountName),
      'bankAccountNo': serializer.toJson<String?>(bankAccountNo),
      'bankCode': serializer.toJson<String?>(bankCode),
      'bankExtra': serializer.toJson<String?>(bankExtra),
      'paymentLink': serializer.toJson<String?>(paymentLink),
      'openingCashBalance': serializer.toJson<double?>(openingCashBalance),
      'openingBankBalance': serializer.toJson<double?>(openingBankBalance),
      'openingBalanceDate': serializer.toJson<String?>(openingBalanceDate),
      'enableRcm': serializer.toJson<int?>(enableRcm),
      'b2clThreshold': serializer.toJson<double?>(b2clThreshold),
    };
  }

  BusinessInfo copyWith(
          {int? id,
          Value<String?> name = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          Value<String?> phone2 = const Value.absent(),
          Value<String?> email = const Value.absent(),
          Value<String?> address = const Value.absent(),
          Value<String?> upiId = const Value.absent(),
          Value<String?> upiName = const Value.absent(),
          Value<String?> taxProfile = const Value.absent(),
          Value<String?> taxType = const Value.absent(),
          Value<double?> taxRate = const Value.absent(),
          Value<String?> taxMode = const Value.absent(),
          Value<String?> taxRegNo = const Value.absent(),
          Value<String?> stateCode = const Value.absent(),
          Value<int?> fyStartMonth = const Value.absent(),
          Value<String?> logoPath = const Value.absent(),
          Value<String?> countryCode = const Value.absent(),
          Value<String?> currencySymbol = const Value.absent(),
          Value<String?> bankName = const Value.absent(),
          Value<String?> bankAccountName = const Value.absent(),
          Value<String?> bankAccountNo = const Value.absent(),
          Value<String?> bankCode = const Value.absent(),
          Value<String?> bankExtra = const Value.absent(),
          Value<String?> paymentLink = const Value.absent(),
          Value<double?> openingCashBalance = const Value.absent(),
          Value<double?> openingBankBalance = const Value.absent(),
          Value<String?> openingBalanceDate = const Value.absent(),
          Value<int?> enableRcm = const Value.absent(),
          Value<double?> b2clThreshold = const Value.absent()}) =>
      BusinessInfo(
        id: id ?? this.id,
        name: name.present ? name.value : this.name,
        phone: phone.present ? phone.value : this.phone,
        phone2: phone2.present ? phone2.value : this.phone2,
        email: email.present ? email.value : this.email,
        address: address.present ? address.value : this.address,
        upiId: upiId.present ? upiId.value : this.upiId,
        upiName: upiName.present ? upiName.value : this.upiName,
        taxProfile: taxProfile.present ? taxProfile.value : this.taxProfile,
        taxType: taxType.present ? taxType.value : this.taxType,
        taxRate: taxRate.present ? taxRate.value : this.taxRate,
        taxMode: taxMode.present ? taxMode.value : this.taxMode,
        taxRegNo: taxRegNo.present ? taxRegNo.value : this.taxRegNo,
        stateCode: stateCode.present ? stateCode.value : this.stateCode,
        fyStartMonth:
            fyStartMonth.present ? fyStartMonth.value : this.fyStartMonth,
        logoPath: logoPath.present ? logoPath.value : this.logoPath,
        countryCode: countryCode.present ? countryCode.value : this.countryCode,
        currencySymbol:
            currencySymbol.present ? currencySymbol.value : this.currencySymbol,
        bankName: bankName.present ? bankName.value : this.bankName,
        bankAccountName: bankAccountName.present
            ? bankAccountName.value
            : this.bankAccountName,
        bankAccountNo:
            bankAccountNo.present ? bankAccountNo.value : this.bankAccountNo,
        bankCode: bankCode.present ? bankCode.value : this.bankCode,
        bankExtra: bankExtra.present ? bankExtra.value : this.bankExtra,
        paymentLink: paymentLink.present ? paymentLink.value : this.paymentLink,
        openingCashBalance: openingCashBalance.present
            ? openingCashBalance.value
            : this.openingCashBalance,
        openingBankBalance: openingBankBalance.present
            ? openingBankBalance.value
            : this.openingBankBalance,
        openingBalanceDate: openingBalanceDate.present
            ? openingBalanceDate.value
            : this.openingBalanceDate,
        enableRcm: enableRcm.present ? enableRcm.value : this.enableRcm,
        b2clThreshold:
            b2clThreshold.present ? b2clThreshold.value : this.b2clThreshold,
      );
  BusinessInfo copyWithCompanion(BusinessInfosCompanion data) {
    return BusinessInfo(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      phone2: data.phone2.present ? data.phone2.value : this.phone2,
      email: data.email.present ? data.email.value : this.email,
      address: data.address.present ? data.address.value : this.address,
      upiId: data.upiId.present ? data.upiId.value : this.upiId,
      upiName: data.upiName.present ? data.upiName.value : this.upiName,
      taxProfile:
          data.taxProfile.present ? data.taxProfile.value : this.taxProfile,
      taxType: data.taxType.present ? data.taxType.value : this.taxType,
      taxRate: data.taxRate.present ? data.taxRate.value : this.taxRate,
      taxMode: data.taxMode.present ? data.taxMode.value : this.taxMode,
      taxRegNo: data.taxRegNo.present ? data.taxRegNo.value : this.taxRegNo,
      stateCode: data.stateCode.present ? data.stateCode.value : this.stateCode,
      fyStartMonth: data.fyStartMonth.present
          ? data.fyStartMonth.value
          : this.fyStartMonth,
      logoPath: data.logoPath.present ? data.logoPath.value : this.logoPath,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      currencySymbol: data.currencySymbol.present
          ? data.currencySymbol.value
          : this.currencySymbol,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      bankAccountName: data.bankAccountName.present
          ? data.bankAccountName.value
          : this.bankAccountName,
      bankAccountNo: data.bankAccountNo.present
          ? data.bankAccountNo.value
          : this.bankAccountNo,
      bankCode: data.bankCode.present ? data.bankCode.value : this.bankCode,
      bankExtra: data.bankExtra.present ? data.bankExtra.value : this.bankExtra,
      paymentLink:
          data.paymentLink.present ? data.paymentLink.value : this.paymentLink,
      openingCashBalance: data.openingCashBalance.present
          ? data.openingCashBalance.value
          : this.openingCashBalance,
      openingBankBalance: data.openingBankBalance.present
          ? data.openingBankBalance.value
          : this.openingBankBalance,
      openingBalanceDate: data.openingBalanceDate.present
          ? data.openingBalanceDate.value
          : this.openingBalanceDate,
      enableRcm: data.enableRcm.present ? data.enableRcm.value : this.enableRcm,
      b2clThreshold: data.b2clThreshold.present
          ? data.b2clThreshold.value
          : this.b2clThreshold,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessInfo(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('phone2: $phone2, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('upiId: $upiId, ')
          ..write('upiName: $upiName, ')
          ..write('taxProfile: $taxProfile, ')
          ..write('taxType: $taxType, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxMode: $taxMode, ')
          ..write('taxRegNo: $taxRegNo, ')
          ..write('stateCode: $stateCode, ')
          ..write('fyStartMonth: $fyStartMonth, ')
          ..write('logoPath: $logoPath, ')
          ..write('countryCode: $countryCode, ')
          ..write('currencySymbol: $currencySymbol, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountName: $bankAccountName, ')
          ..write('bankAccountNo: $bankAccountNo, ')
          ..write('bankCode: $bankCode, ')
          ..write('bankExtra: $bankExtra, ')
          ..write('paymentLink: $paymentLink, ')
          ..write('openingCashBalance: $openingCashBalance, ')
          ..write('openingBankBalance: $openingBankBalance, ')
          ..write('openingBalanceDate: $openingBalanceDate, ')
          ..write('enableRcm: $enableRcm, ')
          ..write('b2clThreshold: $b2clThreshold')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        phone,
        phone2,
        email,
        address,
        upiId,
        upiName,
        taxProfile,
        taxType,
        taxRate,
        taxMode,
        taxRegNo,
        stateCode,
        fyStartMonth,
        logoPath,
        countryCode,
        currencySymbol,
        bankName,
        bankAccountName,
        bankAccountNo,
        bankCode,
        bankExtra,
        paymentLink,
        openingCashBalance,
        openingBankBalance,
        openingBalanceDate,
        enableRcm,
        b2clThreshold
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessInfo &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.phone2 == this.phone2 &&
          other.email == this.email &&
          other.address == this.address &&
          other.upiId == this.upiId &&
          other.upiName == this.upiName &&
          other.taxProfile == this.taxProfile &&
          other.taxType == this.taxType &&
          other.taxRate == this.taxRate &&
          other.taxMode == this.taxMode &&
          other.taxRegNo == this.taxRegNo &&
          other.stateCode == this.stateCode &&
          other.fyStartMonth == this.fyStartMonth &&
          other.logoPath == this.logoPath &&
          other.countryCode == this.countryCode &&
          other.currencySymbol == this.currencySymbol &&
          other.bankName == this.bankName &&
          other.bankAccountName == this.bankAccountName &&
          other.bankAccountNo == this.bankAccountNo &&
          other.bankCode == this.bankCode &&
          other.bankExtra == this.bankExtra &&
          other.paymentLink == this.paymentLink &&
          other.openingCashBalance == this.openingCashBalance &&
          other.openingBankBalance == this.openingBankBalance &&
          other.openingBalanceDate == this.openingBalanceDate &&
          other.enableRcm == this.enableRcm &&
          other.b2clThreshold == this.b2clThreshold);
}

class BusinessInfosCompanion extends UpdateCompanion<BusinessInfo> {
  final Value<int> id;
  final Value<String?> name;
  final Value<String?> phone;
  final Value<String?> phone2;
  final Value<String?> email;
  final Value<String?> address;
  final Value<String?> upiId;
  final Value<String?> upiName;
  final Value<String?> taxProfile;
  final Value<String?> taxType;
  final Value<double?> taxRate;
  final Value<String?> taxMode;
  final Value<String?> taxRegNo;
  final Value<String?> stateCode;
  final Value<int?> fyStartMonth;
  final Value<String?> logoPath;
  final Value<String?> countryCode;
  final Value<String?> currencySymbol;
  final Value<String?> bankName;
  final Value<String?> bankAccountName;
  final Value<String?> bankAccountNo;
  final Value<String?> bankCode;
  final Value<String?> bankExtra;
  final Value<String?> paymentLink;
  final Value<double?> openingCashBalance;
  final Value<double?> openingBankBalance;
  final Value<String?> openingBalanceDate;
  final Value<int?> enableRcm;
  final Value<double?> b2clThreshold;
  const BusinessInfosCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.phone2 = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.upiId = const Value.absent(),
    this.upiName = const Value.absent(),
    this.taxProfile = const Value.absent(),
    this.taxType = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxMode = const Value.absent(),
    this.taxRegNo = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.fyStartMonth = const Value.absent(),
    this.logoPath = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.currencySymbol = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountName = const Value.absent(),
    this.bankAccountNo = const Value.absent(),
    this.bankCode = const Value.absent(),
    this.bankExtra = const Value.absent(),
    this.paymentLink = const Value.absent(),
    this.openingCashBalance = const Value.absent(),
    this.openingBankBalance = const Value.absent(),
    this.openingBalanceDate = const Value.absent(),
    this.enableRcm = const Value.absent(),
    this.b2clThreshold = const Value.absent(),
  });
  BusinessInfosCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.phone2 = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.upiId = const Value.absent(),
    this.upiName = const Value.absent(),
    this.taxProfile = const Value.absent(),
    this.taxType = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxMode = const Value.absent(),
    this.taxRegNo = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.fyStartMonth = const Value.absent(),
    this.logoPath = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.currencySymbol = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountName = const Value.absent(),
    this.bankAccountNo = const Value.absent(),
    this.bankCode = const Value.absent(),
    this.bankExtra = const Value.absent(),
    this.paymentLink = const Value.absent(),
    this.openingCashBalance = const Value.absent(),
    this.openingBankBalance = const Value.absent(),
    this.openingBalanceDate = const Value.absent(),
    this.enableRcm = const Value.absent(),
    this.b2clThreshold = const Value.absent(),
  });
  static Insertable<BusinessInfo> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? phone2,
    Expression<String>? email,
    Expression<String>? address,
    Expression<String>? upiId,
    Expression<String>? upiName,
    Expression<String>? taxProfile,
    Expression<String>? taxType,
    Expression<double>? taxRate,
    Expression<String>? taxMode,
    Expression<String>? taxRegNo,
    Expression<String>? stateCode,
    Expression<int>? fyStartMonth,
    Expression<String>? logoPath,
    Expression<String>? countryCode,
    Expression<String>? currencySymbol,
    Expression<String>? bankName,
    Expression<String>? bankAccountName,
    Expression<String>? bankAccountNo,
    Expression<String>? bankCode,
    Expression<String>? bankExtra,
    Expression<String>? paymentLink,
    Expression<double>? openingCashBalance,
    Expression<double>? openingBankBalance,
    Expression<String>? openingBalanceDate,
    Expression<int>? enableRcm,
    Expression<double>? b2clThreshold,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (phone2 != null) 'phone2': phone2,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
      if (upiId != null) 'upiId': upiId,
      if (upiName != null) 'upiName': upiName,
      if (taxProfile != null) 'taxProfile': taxProfile,
      if (taxType != null) 'taxType': taxType,
      if (taxRate != null) 'taxRate': taxRate,
      if (taxMode != null) 'taxMode': taxMode,
      if (taxRegNo != null) 'taxRegNo': taxRegNo,
      if (stateCode != null) 'stateCode': stateCode,
      if (fyStartMonth != null) 'fyStartMonth': fyStartMonth,
      if (logoPath != null) 'logoPath': logoPath,
      if (countryCode != null) 'countryCode': countryCode,
      if (currencySymbol != null) 'currencySymbol': currencySymbol,
      if (bankName != null) 'bankName': bankName,
      if (bankAccountName != null) 'bankAccountName': bankAccountName,
      if (bankAccountNo != null) 'bankAccountNo': bankAccountNo,
      if (bankCode != null) 'bankCode': bankCode,
      if (bankExtra != null) 'bankExtra': bankExtra,
      if (paymentLink != null) 'paymentLink': paymentLink,
      if (openingCashBalance != null) 'openingCashBalance': openingCashBalance,
      if (openingBankBalance != null) 'openingBankBalance': openingBankBalance,
      if (openingBalanceDate != null) 'openingBalanceDate': openingBalanceDate,
      if (enableRcm != null) 'enableRcm': enableRcm,
      if (b2clThreshold != null) 'b2clThreshold': b2clThreshold,
    });
  }

  BusinessInfosCompanion copyWith(
      {Value<int>? id,
      Value<String?>? name,
      Value<String?>? phone,
      Value<String?>? phone2,
      Value<String?>? email,
      Value<String?>? address,
      Value<String?>? upiId,
      Value<String?>? upiName,
      Value<String?>? taxProfile,
      Value<String?>? taxType,
      Value<double?>? taxRate,
      Value<String?>? taxMode,
      Value<String?>? taxRegNo,
      Value<String?>? stateCode,
      Value<int?>? fyStartMonth,
      Value<String?>? logoPath,
      Value<String?>? countryCode,
      Value<String?>? currencySymbol,
      Value<String?>? bankName,
      Value<String?>? bankAccountName,
      Value<String?>? bankAccountNo,
      Value<String?>? bankCode,
      Value<String?>? bankExtra,
      Value<String?>? paymentLink,
      Value<double?>? openingCashBalance,
      Value<double?>? openingBankBalance,
      Value<String?>? openingBalanceDate,
      Value<int?>? enableRcm,
      Value<double?>? b2clThreshold}) {
    return BusinessInfosCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      phone2: phone2 ?? this.phone2,
      email: email ?? this.email,
      address: address ?? this.address,
      upiId: upiId ?? this.upiId,
      upiName: upiName ?? this.upiName,
      taxProfile: taxProfile ?? this.taxProfile,
      taxType: taxType ?? this.taxType,
      taxRate: taxRate ?? this.taxRate,
      taxMode: taxMode ?? this.taxMode,
      taxRegNo: taxRegNo ?? this.taxRegNo,
      stateCode: stateCode ?? this.stateCode,
      fyStartMonth: fyStartMonth ?? this.fyStartMonth,
      logoPath: logoPath ?? this.logoPath,
      countryCode: countryCode ?? this.countryCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      bankName: bankName ?? this.bankName,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      bankAccountNo: bankAccountNo ?? this.bankAccountNo,
      bankCode: bankCode ?? this.bankCode,
      bankExtra: bankExtra ?? this.bankExtra,
      paymentLink: paymentLink ?? this.paymentLink,
      openingCashBalance: openingCashBalance ?? this.openingCashBalance,
      openingBankBalance: openingBankBalance ?? this.openingBankBalance,
      openingBalanceDate: openingBalanceDate ?? this.openingBalanceDate,
      enableRcm: enableRcm ?? this.enableRcm,
      b2clThreshold: b2clThreshold ?? this.b2clThreshold,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (phone2.present) {
      map['phone2'] = Variable<String>(phone2.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (upiId.present) {
      map['upiId'] = Variable<String>(upiId.value);
    }
    if (upiName.present) {
      map['upiName'] = Variable<String>(upiName.value);
    }
    if (taxProfile.present) {
      map['taxProfile'] = Variable<String>(taxProfile.value);
    }
    if (taxType.present) {
      map['taxType'] = Variable<String>(taxType.value);
    }
    if (taxRate.present) {
      map['taxRate'] = Variable<double>(taxRate.value);
    }
    if (taxMode.present) {
      map['taxMode'] = Variable<String>(taxMode.value);
    }
    if (taxRegNo.present) {
      map['taxRegNo'] = Variable<String>(taxRegNo.value);
    }
    if (stateCode.present) {
      map['stateCode'] = Variable<String>(stateCode.value);
    }
    if (fyStartMonth.present) {
      map['fyStartMonth'] = Variable<int>(fyStartMonth.value);
    }
    if (logoPath.present) {
      map['logoPath'] = Variable<String>(logoPath.value);
    }
    if (countryCode.present) {
      map['countryCode'] = Variable<String>(countryCode.value);
    }
    if (currencySymbol.present) {
      map['currencySymbol'] = Variable<String>(currencySymbol.value);
    }
    if (bankName.present) {
      map['bankName'] = Variable<String>(bankName.value);
    }
    if (bankAccountName.present) {
      map['bankAccountName'] = Variable<String>(bankAccountName.value);
    }
    if (bankAccountNo.present) {
      map['bankAccountNo'] = Variable<String>(bankAccountNo.value);
    }
    if (bankCode.present) {
      map['bankCode'] = Variable<String>(bankCode.value);
    }
    if (bankExtra.present) {
      map['bankExtra'] = Variable<String>(bankExtra.value);
    }
    if (paymentLink.present) {
      map['paymentLink'] = Variable<String>(paymentLink.value);
    }
    if (openingCashBalance.present) {
      map['openingCashBalance'] = Variable<double>(openingCashBalance.value);
    }
    if (openingBankBalance.present) {
      map['openingBankBalance'] = Variable<double>(openingBankBalance.value);
    }
    if (openingBalanceDate.present) {
      map['openingBalanceDate'] = Variable<String>(openingBalanceDate.value);
    }
    if (enableRcm.present) {
      map['enableRcm'] = Variable<int>(enableRcm.value);
    }
    if (b2clThreshold.present) {
      map['b2clThreshold'] = Variable<double>(b2clThreshold.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusinessInfosCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('phone2: $phone2, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('upiId: $upiId, ')
          ..write('upiName: $upiName, ')
          ..write('taxProfile: $taxProfile, ')
          ..write('taxType: $taxType, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxMode: $taxMode, ')
          ..write('taxRegNo: $taxRegNo, ')
          ..write('stateCode: $stateCode, ')
          ..write('fyStartMonth: $fyStartMonth, ')
          ..write('logoPath: $logoPath, ')
          ..write('countryCode: $countryCode, ')
          ..write('currencySymbol: $currencySymbol, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountName: $bankAccountName, ')
          ..write('bankAccountNo: $bankAccountNo, ')
          ..write('bankCode: $bankCode, ')
          ..write('bankExtra: $bankExtra, ')
          ..write('paymentLink: $paymentLink, ')
          ..write('openingCashBalance: $openingCashBalance, ')
          ..write('openingBankBalance: $openingBankBalance, ')
          ..write('openingBalanceDate: $openingBalanceDate, ')
          ..write('enableRcm: $enableRcm, ')
          ..write('b2clThreshold: $b2clThreshold')
          ..write(')'))
        .toString();
  }
}

class $SequencesTable extends Sequences
    with TableInfo<$SequencesTable, Sequence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SequencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqKeyMeta = const VerificationMeta('seqKey');
  @override
  late final GeneratedColumn<String> seqKey = GeneratedColumn<String>(
      'seqKey', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _seqValueMeta =
      const VerificationMeta('seqValue');
  @override
  late final GeneratedColumn<int> seqValue = GeneratedColumn<int>(
      'seqValue', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [seqKey, seqValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sequences';
  @override
  VerificationContext validateIntegrity(Insertable<Sequence> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seqKey')) {
      context.handle(_seqKeyMeta,
          seqKey.isAcceptableOrUnknown(data['seqKey']!, _seqKeyMeta));
    } else if (isInserting) {
      context.missing(_seqKeyMeta);
    }
    if (data.containsKey('seqValue')) {
      context.handle(_seqValueMeta,
          seqValue.isAcceptableOrUnknown(data['seqValue']!, _seqValueMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seqKey};
  @override
  Sequence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sequence(
      seqKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}seqKey'])!,
      seqValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seqValue']),
    );
  }

  @override
  $SequencesTable createAlias(String alias) {
    return $SequencesTable(attachedDatabase, alias);
  }
}

class Sequence extends DataClass implements Insertable<Sequence> {
  final String seqKey;
  final int? seqValue;
  const Sequence({required this.seqKey, this.seqValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seqKey'] = Variable<String>(seqKey);
    if (!nullToAbsent || seqValue != null) {
      map['seqValue'] = Variable<int>(seqValue);
    }
    return map;
  }

  SequencesCompanion toCompanion(bool nullToAbsent) {
    return SequencesCompanion(
      seqKey: Value(seqKey),
      seqValue: seqValue == null && nullToAbsent
          ? const Value.absent()
          : Value(seqValue),
    );
  }

  factory Sequence.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sequence(
      seqKey: serializer.fromJson<String>(json['seqKey']),
      seqValue: serializer.fromJson<int?>(json['seqValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seqKey': serializer.toJson<String>(seqKey),
      'seqValue': serializer.toJson<int?>(seqValue),
    };
  }

  Sequence copyWith(
          {String? seqKey, Value<int?> seqValue = const Value.absent()}) =>
      Sequence(
        seqKey: seqKey ?? this.seqKey,
        seqValue: seqValue.present ? seqValue.value : this.seqValue,
      );
  Sequence copyWithCompanion(SequencesCompanion data) {
    return Sequence(
      seqKey: data.seqKey.present ? data.seqKey.value : this.seqKey,
      seqValue: data.seqValue.present ? data.seqValue.value : this.seqValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sequence(')
          ..write('seqKey: $seqKey, ')
          ..write('seqValue: $seqValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seqKey, seqValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sequence &&
          other.seqKey == this.seqKey &&
          other.seqValue == this.seqValue);
}

class SequencesCompanion extends UpdateCompanion<Sequence> {
  final Value<String> seqKey;
  final Value<int?> seqValue;
  final Value<int> rowid;
  const SequencesCompanion({
    this.seqKey = const Value.absent(),
    this.seqValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SequencesCompanion.insert({
    required String seqKey,
    this.seqValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : seqKey = Value(seqKey);
  static Insertable<Sequence> custom({
    Expression<String>? seqKey,
    Expression<int>? seqValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (seqKey != null) 'seqKey': seqKey,
      if (seqValue != null) 'seqValue': seqValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SequencesCompanion copyWith(
      {Value<String>? seqKey, Value<int?>? seqValue, Value<int>? rowid}) {
    return SequencesCompanion(
      seqKey: seqKey ?? this.seqKey,
      seqValue: seqValue ?? this.seqValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seqKey.present) {
      map['seqKey'] = Variable<String>(seqKey.value);
    }
    if (seqValue.present) {
      map['seqValue'] = Variable<int>(seqValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SequencesCompanion(')
          ..write('seqKey: $seqKey, ')
          ..write('seqValue: $seqValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses with TableInfo<$ExpensesTable, Expense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subcategoryMeta =
      const VerificationMeta('subcategory');
  @override
  late final GeneratedColumn<String> subcategory = GeneratedColumn<String>(
      'subcategory', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _paymentMethodMeta =
      const VerificationMeta('paymentMethod');
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
      'paymentMethod', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _vendorMeta = const VerificationMeta('vendor');
  @override
  late final GeneratedColumn<String> vendor = GeneratedColumn<String>(
      'vendor', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _receiptPathMeta =
      const VerificationMeta('receiptPath');
  @override
  late final GeneratedColumn<String> receiptPath = GeneratedColumn<String>(
      'receiptPath', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Expense'));
  static const VerificationMeta _accountTypeMeta =
      const VerificationMeta('accountType');
  @override
  late final GeneratedColumn<String> accountType = GeneratedColumn<String>(
      'accountType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _toAccountTypeMeta =
      const VerificationMeta('toAccountType');
  @override
  late final GeneratedColumn<String> toAccountType = GeneratedColumn<String>(
      'toAccountType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _isReimbursementMeta =
      const VerificationMeta('isReimbursement');
  @override
  late final GeneratedColumn<int> isReimbursement = GeneratedColumn<int>(
      'isReimbursement', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _voucherNoMeta =
      const VerificationMeta('voucherNo');
  @override
  late final GeneratedColumn<String> voucherNo = GeneratedColumn<String>(
      'voucherNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _cashAccountIdMeta =
      const VerificationMeta('cashAccountId');
  @override
  late final GeneratedColumn<int> cashAccountId = GeneratedColumn<int>(
      'cashAccountId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _toCashAccountIdMeta =
      const VerificationMeta('toCashAccountId');
  @override
  late final GeneratedColumn<int> toCashAccountId = GeneratedColumn<int>(
      'toCashAccountId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        date,
        category,
        subcategory,
        amount,
        paymentMethod,
        vendor,
        receiptPath,
        notes,
        type,
        accountType,
        toAccountType,
        isReimbursement,
        voucherNo,
        cashAccountId,
        toCashAccountId
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(Insertable<Expense> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('subcategory')) {
      context.handle(
          _subcategoryMeta,
          subcategory.isAcceptableOrUnknown(
              data['subcategory']!, _subcategoryMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('paymentMethod')) {
      context.handle(
          _paymentMethodMeta,
          paymentMethod.isAcceptableOrUnknown(
              data['paymentMethod']!, _paymentMethodMeta));
    }
    if (data.containsKey('vendor')) {
      context.handle(_vendorMeta,
          vendor.isAcceptableOrUnknown(data['vendor']!, _vendorMeta));
    }
    if (data.containsKey('receiptPath')) {
      context.handle(
          _receiptPathMeta,
          receiptPath.isAcceptableOrUnknown(
              data['receiptPath']!, _receiptPathMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('accountType')) {
      context.handle(
          _accountTypeMeta,
          accountType.isAcceptableOrUnknown(
              data['accountType']!, _accountTypeMeta));
    }
    if (data.containsKey('toAccountType')) {
      context.handle(
          _toAccountTypeMeta,
          toAccountType.isAcceptableOrUnknown(
              data['toAccountType']!, _toAccountTypeMeta));
    }
    if (data.containsKey('isReimbursement')) {
      context.handle(
          _isReimbursementMeta,
          isReimbursement.isAcceptableOrUnknown(
              data['isReimbursement']!, _isReimbursementMeta));
    }
    if (data.containsKey('voucherNo')) {
      context.handle(_voucherNoMeta,
          voucherNo.isAcceptableOrUnknown(data['voucherNo']!, _voucherNoMeta));
    }
    if (data.containsKey('cashAccountId')) {
      context.handle(
          _cashAccountIdMeta,
          cashAccountId.isAcceptableOrUnknown(
              data['cashAccountId']!, _cashAccountIdMeta));
    }
    if (data.containsKey('toCashAccountId')) {
      context.handle(
          _toCashAccountIdMeta,
          toCashAccountId.isAcceptableOrUnknown(
              data['toCashAccountId']!, _toCashAccountIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Expense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Expense(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      subcategory: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}subcategory']),
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      paymentMethod: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}paymentMethod']),
      vendor: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vendor']),
      receiptPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}receiptPath']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type']),
      accountType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}accountType']),
      toAccountType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}toAccountType']),
      isReimbursement: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isReimbursement']),
      voucherNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}voucherNo']),
      cashAccountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cashAccountId']),
      toCashAccountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}toCashAccountId']),
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class Expense extends DataClass implements Insertable<Expense> {
  final int id;
  final String date;
  final String category;
  final String? subcategory;
  final double amount;
  final String? paymentMethod;
  final String? vendor;
  final String? receiptPath;
  final String? notes;
  final String? type;
  final String? accountType;
  final String? toAccountType;
  final int? isReimbursement;
  final String? voucherNo;
  final int? cashAccountId;
  final int? toCashAccountId;
  const Expense(
      {required this.id,
      required this.date,
      required this.category,
      this.subcategory,
      required this.amount,
      this.paymentMethod,
      this.vendor,
      this.receiptPath,
      this.notes,
      this.type,
      this.accountType,
      this.toAccountType,
      this.isReimbursement,
      this.voucherNo,
      this.cashAccountId,
      this.toCashAccountId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<String>(date);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || subcategory != null) {
      map['subcategory'] = Variable<String>(subcategory);
    }
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || paymentMethod != null) {
      map['paymentMethod'] = Variable<String>(paymentMethod);
    }
    if (!nullToAbsent || vendor != null) {
      map['vendor'] = Variable<String>(vendor);
    }
    if (!nullToAbsent || receiptPath != null) {
      map['receiptPath'] = Variable<String>(receiptPath);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    if (!nullToAbsent || accountType != null) {
      map['accountType'] = Variable<String>(accountType);
    }
    if (!nullToAbsent || toAccountType != null) {
      map['toAccountType'] = Variable<String>(toAccountType);
    }
    if (!nullToAbsent || isReimbursement != null) {
      map['isReimbursement'] = Variable<int>(isReimbursement);
    }
    if (!nullToAbsent || voucherNo != null) {
      map['voucherNo'] = Variable<String>(voucherNo);
    }
    if (!nullToAbsent || cashAccountId != null) {
      map['cashAccountId'] = Variable<int>(cashAccountId);
    }
    if (!nullToAbsent || toCashAccountId != null) {
      map['toCashAccountId'] = Variable<int>(toCashAccountId);
    }
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      date: Value(date),
      category: Value(category),
      subcategory: subcategory == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategory),
      amount: Value(amount),
      paymentMethod: paymentMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMethod),
      vendor:
          vendor == null && nullToAbsent ? const Value.absent() : Value(vendor),
      receiptPath: receiptPath == null && nullToAbsent
          ? const Value.absent()
          : Value(receiptPath),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      accountType: accountType == null && nullToAbsent
          ? const Value.absent()
          : Value(accountType),
      toAccountType: toAccountType == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountType),
      isReimbursement: isReimbursement == null && nullToAbsent
          ? const Value.absent()
          : Value(isReimbursement),
      voucherNo: voucherNo == null && nullToAbsent
          ? const Value.absent()
          : Value(voucherNo),
      cashAccountId: cashAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(cashAccountId),
      toCashAccountId: toCashAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toCashAccountId),
    );
  }

  factory Expense.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Expense(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      category: serializer.fromJson<String>(json['category']),
      subcategory: serializer.fromJson<String?>(json['subcategory']),
      amount: serializer.fromJson<double>(json['amount']),
      paymentMethod: serializer.fromJson<String?>(json['paymentMethod']),
      vendor: serializer.fromJson<String?>(json['vendor']),
      receiptPath: serializer.fromJson<String?>(json['receiptPath']),
      notes: serializer.fromJson<String?>(json['notes']),
      type: serializer.fromJson<String?>(json['type']),
      accountType: serializer.fromJson<String?>(json['accountType']),
      toAccountType: serializer.fromJson<String?>(json['toAccountType']),
      isReimbursement: serializer.fromJson<int?>(json['isReimbursement']),
      voucherNo: serializer.fromJson<String?>(json['voucherNo']),
      cashAccountId: serializer.fromJson<int?>(json['cashAccountId']),
      toCashAccountId: serializer.fromJson<int?>(json['toCashAccountId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<String>(date),
      'category': serializer.toJson<String>(category),
      'subcategory': serializer.toJson<String?>(subcategory),
      'amount': serializer.toJson<double>(amount),
      'paymentMethod': serializer.toJson<String?>(paymentMethod),
      'vendor': serializer.toJson<String?>(vendor),
      'receiptPath': serializer.toJson<String?>(receiptPath),
      'notes': serializer.toJson<String?>(notes),
      'type': serializer.toJson<String?>(type),
      'accountType': serializer.toJson<String?>(accountType),
      'toAccountType': serializer.toJson<String?>(toAccountType),
      'isReimbursement': serializer.toJson<int?>(isReimbursement),
      'voucherNo': serializer.toJson<String?>(voucherNo),
      'cashAccountId': serializer.toJson<int?>(cashAccountId),
      'toCashAccountId': serializer.toJson<int?>(toCashAccountId),
    };
  }

  Expense copyWith(
          {int? id,
          String? date,
          String? category,
          Value<String?> subcategory = const Value.absent(),
          double? amount,
          Value<String?> paymentMethod = const Value.absent(),
          Value<String?> vendor = const Value.absent(),
          Value<String?> receiptPath = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<String?> type = const Value.absent(),
          Value<String?> accountType = const Value.absent(),
          Value<String?> toAccountType = const Value.absent(),
          Value<int?> isReimbursement = const Value.absent(),
          Value<String?> voucherNo = const Value.absent(),
          Value<int?> cashAccountId = const Value.absent(),
          Value<int?> toCashAccountId = const Value.absent()}) =>
      Expense(
        id: id ?? this.id,
        date: date ?? this.date,
        category: category ?? this.category,
        subcategory: subcategory.present ? subcategory.value : this.subcategory,
        amount: amount ?? this.amount,
        paymentMethod:
            paymentMethod.present ? paymentMethod.value : this.paymentMethod,
        vendor: vendor.present ? vendor.value : this.vendor,
        receiptPath: receiptPath.present ? receiptPath.value : this.receiptPath,
        notes: notes.present ? notes.value : this.notes,
        type: type.present ? type.value : this.type,
        accountType: accountType.present ? accountType.value : this.accountType,
        toAccountType:
            toAccountType.present ? toAccountType.value : this.toAccountType,
        isReimbursement: isReimbursement.present
            ? isReimbursement.value
            : this.isReimbursement,
        voucherNo: voucherNo.present ? voucherNo.value : this.voucherNo,
        cashAccountId:
            cashAccountId.present ? cashAccountId.value : this.cashAccountId,
        toCashAccountId: toCashAccountId.present
            ? toCashAccountId.value
            : this.toCashAccountId,
      );
  Expense copyWithCompanion(ExpensesCompanion data) {
    return Expense(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      category: data.category.present ? data.category.value : this.category,
      subcategory:
          data.subcategory.present ? data.subcategory.value : this.subcategory,
      amount: data.amount.present ? data.amount.value : this.amount,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      vendor: data.vendor.present ? data.vendor.value : this.vendor,
      receiptPath:
          data.receiptPath.present ? data.receiptPath.value : this.receiptPath,
      notes: data.notes.present ? data.notes.value : this.notes,
      type: data.type.present ? data.type.value : this.type,
      accountType:
          data.accountType.present ? data.accountType.value : this.accountType,
      toAccountType: data.toAccountType.present
          ? data.toAccountType.value
          : this.toAccountType,
      isReimbursement: data.isReimbursement.present
          ? data.isReimbursement.value
          : this.isReimbursement,
      voucherNo: data.voucherNo.present ? data.voucherNo.value : this.voucherNo,
      cashAccountId: data.cashAccountId.present
          ? data.cashAccountId.value
          : this.cashAccountId,
      toCashAccountId: data.toCashAccountId.present
          ? data.toCashAccountId.value
          : this.toCashAccountId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Expense(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('subcategory: $subcategory, ')
          ..write('amount: $amount, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('vendor: $vendor, ')
          ..write('receiptPath: $receiptPath, ')
          ..write('notes: $notes, ')
          ..write('type: $type, ')
          ..write('accountType: $accountType, ')
          ..write('toAccountType: $toAccountType, ')
          ..write('isReimbursement: $isReimbursement, ')
          ..write('voucherNo: $voucherNo, ')
          ..write('cashAccountId: $cashAccountId, ')
          ..write('toCashAccountId: $toCashAccountId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      date,
      category,
      subcategory,
      amount,
      paymentMethod,
      vendor,
      receiptPath,
      notes,
      type,
      accountType,
      toAccountType,
      isReimbursement,
      voucherNo,
      cashAccountId,
      toCashAccountId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Expense &&
          other.id == this.id &&
          other.date == this.date &&
          other.category == this.category &&
          other.subcategory == this.subcategory &&
          other.amount == this.amount &&
          other.paymentMethod == this.paymentMethod &&
          other.vendor == this.vendor &&
          other.receiptPath == this.receiptPath &&
          other.notes == this.notes &&
          other.type == this.type &&
          other.accountType == this.accountType &&
          other.toAccountType == this.toAccountType &&
          other.isReimbursement == this.isReimbursement &&
          other.voucherNo == this.voucherNo &&
          other.cashAccountId == this.cashAccountId &&
          other.toCashAccountId == this.toCashAccountId);
}

class ExpensesCompanion extends UpdateCompanion<Expense> {
  final Value<int> id;
  final Value<String> date;
  final Value<String> category;
  final Value<String?> subcategory;
  final Value<double> amount;
  final Value<String?> paymentMethod;
  final Value<String?> vendor;
  final Value<String?> receiptPath;
  final Value<String?> notes;
  final Value<String?> type;
  final Value<String?> accountType;
  final Value<String?> toAccountType;
  final Value<int?> isReimbursement;
  final Value<String?> voucherNo;
  final Value<int?> cashAccountId;
  final Value<int?> toCashAccountId;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.category = const Value.absent(),
    this.subcategory = const Value.absent(),
    this.amount = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.vendor = const Value.absent(),
    this.receiptPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.type = const Value.absent(),
    this.accountType = const Value.absent(),
    this.toAccountType = const Value.absent(),
    this.isReimbursement = const Value.absent(),
    this.voucherNo = const Value.absent(),
    this.cashAccountId = const Value.absent(),
    this.toCashAccountId = const Value.absent(),
  });
  ExpensesCompanion.insert({
    this.id = const Value.absent(),
    required String date,
    required String category,
    this.subcategory = const Value.absent(),
    required double amount,
    this.paymentMethod = const Value.absent(),
    this.vendor = const Value.absent(),
    this.receiptPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.type = const Value.absent(),
    this.accountType = const Value.absent(),
    this.toAccountType = const Value.absent(),
    this.isReimbursement = const Value.absent(),
    this.voucherNo = const Value.absent(),
    this.cashAccountId = const Value.absent(),
    this.toCashAccountId = const Value.absent(),
  })  : date = Value(date),
        category = Value(category),
        amount = Value(amount);
  static Insertable<Expense> custom({
    Expression<int>? id,
    Expression<String>? date,
    Expression<String>? category,
    Expression<String>? subcategory,
    Expression<double>? amount,
    Expression<String>? paymentMethod,
    Expression<String>? vendor,
    Expression<String>? receiptPath,
    Expression<String>? notes,
    Expression<String>? type,
    Expression<String>? accountType,
    Expression<String>? toAccountType,
    Expression<int>? isReimbursement,
    Expression<String>? voucherNo,
    Expression<int>? cashAccountId,
    Expression<int>? toCashAccountId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (category != null) 'category': category,
      if (subcategory != null) 'subcategory': subcategory,
      if (amount != null) 'amount': amount,
      if (paymentMethod != null) 'paymentMethod': paymentMethod,
      if (vendor != null) 'vendor': vendor,
      if (receiptPath != null) 'receiptPath': receiptPath,
      if (notes != null) 'notes': notes,
      if (type != null) 'type': type,
      if (accountType != null) 'accountType': accountType,
      if (toAccountType != null) 'toAccountType': toAccountType,
      if (isReimbursement != null) 'isReimbursement': isReimbursement,
      if (voucherNo != null) 'voucherNo': voucherNo,
      if (cashAccountId != null) 'cashAccountId': cashAccountId,
      if (toCashAccountId != null) 'toCashAccountId': toCashAccountId,
    });
  }

  ExpensesCompanion copyWith(
      {Value<int>? id,
      Value<String>? date,
      Value<String>? category,
      Value<String?>? subcategory,
      Value<double>? amount,
      Value<String?>? paymentMethod,
      Value<String?>? vendor,
      Value<String?>? receiptPath,
      Value<String?>? notes,
      Value<String?>? type,
      Value<String?>? accountType,
      Value<String?>? toAccountType,
      Value<int?>? isReimbursement,
      Value<String?>? voucherNo,
      Value<int?>? cashAccountId,
      Value<int?>? toCashAccountId}) {
    return ExpensesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      vendor: vendor ?? this.vendor,
      receiptPath: receiptPath ?? this.receiptPath,
      notes: notes ?? this.notes,
      type: type ?? this.type,
      accountType: accountType ?? this.accountType,
      toAccountType: toAccountType ?? this.toAccountType,
      isReimbursement: isReimbursement ?? this.isReimbursement,
      voucherNo: voucherNo ?? this.voucherNo,
      cashAccountId: cashAccountId ?? this.cashAccountId,
      toCashAccountId: toCashAccountId ?? this.toCashAccountId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (subcategory.present) {
      map['subcategory'] = Variable<String>(subcategory.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (paymentMethod.present) {
      map['paymentMethod'] = Variable<String>(paymentMethod.value);
    }
    if (vendor.present) {
      map['vendor'] = Variable<String>(vendor.value);
    }
    if (receiptPath.present) {
      map['receiptPath'] = Variable<String>(receiptPath.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (accountType.present) {
      map['accountType'] = Variable<String>(accountType.value);
    }
    if (toAccountType.present) {
      map['toAccountType'] = Variable<String>(toAccountType.value);
    }
    if (isReimbursement.present) {
      map['isReimbursement'] = Variable<int>(isReimbursement.value);
    }
    if (voucherNo.present) {
      map['voucherNo'] = Variable<String>(voucherNo.value);
    }
    if (cashAccountId.present) {
      map['cashAccountId'] = Variable<int>(cashAccountId.value);
    }
    if (toCashAccountId.present) {
      map['toCashAccountId'] = Variable<int>(toCashAccountId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('subcategory: $subcategory, ')
          ..write('amount: $amount, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('vendor: $vendor, ')
          ..write('receiptPath: $receiptPath, ')
          ..write('notes: $notes, ')
          ..write('type: $type, ')
          ..write('accountType: $accountType, ')
          ..write('toAccountType: $toAccountType, ')
          ..write('isReimbursement: $isReimbursement, ')
          ..write('voucherNo: $voucherNo, ')
          ..write('cashAccountId: $cashAccountId, ')
          ..write('toCashAccountId: $toCashAccountId')
          ..write(')'))
        .toString();
  }
}

class $SuppliersTable extends Suppliers
    with TableInfo<$SuppliersTable, Supplier> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuppliersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _vendorNumberMeta =
      const VerificationMeta('vendorNumber');
  @override
  late final GeneratedColumn<String> vendorNumber = GeneratedColumn<String>(
      'vendorNumber', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _addressMeta =
      const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _taxRegNoMeta =
      const VerificationMeta('taxRegNo');
  @override
  late final GeneratedColumn<String> taxRegNo = GeneratedColumn<String>(
      'taxRegNo', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _joinedDateMeta =
      const VerificationMeta('joinedDate');
  @override
  late final GeneratedColumn<String> joinedDate = GeneratedColumn<String>(
      'joinedDate', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        vendorNumber,
        name,
        phone,
        email,
        address,
        taxRegNo,
        notes,
        joinedDate
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suppliers';
  @override
  VerificationContext validateIntegrity(Insertable<Supplier> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vendorNumber')) {
      context.handle(
          _vendorNumberMeta,
          vendorNumber.isAcceptableOrUnknown(
              data['vendorNumber']!, _vendorNumberMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('taxRegNo')) {
      context.handle(_taxRegNoMeta,
          taxRegNo.isAcceptableOrUnknown(data['taxRegNo']!, _taxRegNoMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('joinedDate')) {
      context.handle(
          _joinedDateMeta,
          joinedDate.isAcceptableOrUnknown(
              data['joinedDate']!, _joinedDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Supplier map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Supplier(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      vendorNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vendorNumber']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address']),
      taxRegNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxRegNo']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      joinedDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}joinedDate']),
    );
  }

  @override
  $SuppliersTable createAlias(String alias) {
    return $SuppliersTable(attachedDatabase, alias);
  }
}

class Supplier extends DataClass implements Insertable<Supplier> {
  final int id;
  final String? vendorNumber;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final String? taxRegNo;
  final String? notes;
  final String? joinedDate;
  const Supplier(
      {required this.id,
      this.vendorNumber,
      required this.name,
      this.phone,
      this.email,
      this.address,
      this.taxRegNo,
      this.notes,
      this.joinedDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || vendorNumber != null) {
      map['vendorNumber'] = Variable<String>(vendorNumber);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || taxRegNo != null) {
      map['taxRegNo'] = Variable<String>(taxRegNo);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || joinedDate != null) {
      map['joinedDate'] = Variable<String>(joinedDate);
    }
    return map;
  }

  SuppliersCompanion toCompanion(bool nullToAbsent) {
    return SuppliersCompanion(
      id: Value(id),
      vendorNumber: vendorNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(vendorNumber),
      name: Value(name),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      taxRegNo: taxRegNo == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRegNo),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      joinedDate: joinedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(joinedDate),
    );
  }

  factory Supplier.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Supplier(
      id: serializer.fromJson<int>(json['id']),
      vendorNumber: serializer.fromJson<String?>(json['vendorNumber']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      address: serializer.fromJson<String?>(json['address']),
      taxRegNo: serializer.fromJson<String?>(json['taxRegNo']),
      notes: serializer.fromJson<String?>(json['notes']),
      joinedDate: serializer.fromJson<String?>(json['joinedDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'vendorNumber': serializer.toJson<String?>(vendorNumber),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'email': serializer.toJson<String?>(email),
      'address': serializer.toJson<String?>(address),
      'taxRegNo': serializer.toJson<String?>(taxRegNo),
      'notes': serializer.toJson<String?>(notes),
      'joinedDate': serializer.toJson<String?>(joinedDate),
    };
  }

  Supplier copyWith(
          {int? id,
          Value<String?> vendorNumber = const Value.absent(),
          String? name,
          Value<String?> phone = const Value.absent(),
          Value<String?> email = const Value.absent(),
          Value<String?> address = const Value.absent(),
          Value<String?> taxRegNo = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<String?> joinedDate = const Value.absent()}) =>
      Supplier(
        id: id ?? this.id,
        vendorNumber:
            vendorNumber.present ? vendorNumber.value : this.vendorNumber,
        name: name ?? this.name,
        phone: phone.present ? phone.value : this.phone,
        email: email.present ? email.value : this.email,
        address: address.present ? address.value : this.address,
        taxRegNo: taxRegNo.present ? taxRegNo.value : this.taxRegNo,
        notes: notes.present ? notes.value : this.notes,
        joinedDate: joinedDate.present ? joinedDate.value : this.joinedDate,
      );
  Supplier copyWithCompanion(SuppliersCompanion data) {
    return Supplier(
      id: data.id.present ? data.id.value : this.id,
      vendorNumber: data.vendorNumber.present
          ? data.vendorNumber.value
          : this.vendorNumber,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      address: data.address.present ? data.address.value : this.address,
      taxRegNo: data.taxRegNo.present ? data.taxRegNo.value : this.taxRegNo,
      notes: data.notes.present ? data.notes.value : this.notes,
      joinedDate:
          data.joinedDate.present ? data.joinedDate.value : this.joinedDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Supplier(')
          ..write('id: $id, ')
          ..write('vendorNumber: $vendorNumber, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('taxRegNo: $taxRegNo, ')
          ..write('notes: $notes, ')
          ..write('joinedDate: $joinedDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, vendorNumber, name, phone, email, address,
      taxRegNo, notes, joinedDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Supplier &&
          other.id == this.id &&
          other.vendorNumber == this.vendorNumber &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.address == this.address &&
          other.taxRegNo == this.taxRegNo &&
          other.notes == this.notes &&
          other.joinedDate == this.joinedDate);
}

class SuppliersCompanion extends UpdateCompanion<Supplier> {
  final Value<int> id;
  final Value<String?> vendorNumber;
  final Value<String> name;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<String?> address;
  final Value<String?> taxRegNo;
  final Value<String?> notes;
  final Value<String?> joinedDate;
  const SuppliersCompanion({
    this.id = const Value.absent(),
    this.vendorNumber = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.taxRegNo = const Value.absent(),
    this.notes = const Value.absent(),
    this.joinedDate = const Value.absent(),
  });
  SuppliersCompanion.insert({
    this.id = const Value.absent(),
    this.vendorNumber = const Value.absent(),
    required String name,
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.taxRegNo = const Value.absent(),
    this.notes = const Value.absent(),
    this.joinedDate = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Supplier> custom({
    Expression<int>? id,
    Expression<String>? vendorNumber,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? address,
    Expression<String>? taxRegNo,
    Expression<String>? notes,
    Expression<String>? joinedDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vendorNumber != null) 'vendorNumber': vendorNumber,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
      if (taxRegNo != null) 'taxRegNo': taxRegNo,
      if (notes != null) 'notes': notes,
      if (joinedDate != null) 'joinedDate': joinedDate,
    });
  }

  SuppliersCompanion copyWith(
      {Value<int>? id,
      Value<String?>? vendorNumber,
      Value<String>? name,
      Value<String?>? phone,
      Value<String?>? email,
      Value<String?>? address,
      Value<String?>? taxRegNo,
      Value<String?>? notes,
      Value<String?>? joinedDate}) {
    return SuppliersCompanion(
      id: id ?? this.id,
      vendorNumber: vendorNumber ?? this.vendorNumber,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      taxRegNo: taxRegNo ?? this.taxRegNo,
      notes: notes ?? this.notes,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (vendorNumber.present) {
      map['vendorNumber'] = Variable<String>(vendorNumber.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (taxRegNo.present) {
      map['taxRegNo'] = Variable<String>(taxRegNo.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (joinedDate.present) {
      map['joinedDate'] = Variable<String>(joinedDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuppliersCompanion(')
          ..write('id: $id, ')
          ..write('vendorNumber: $vendorNumber, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('taxRegNo: $taxRegNo, ')
          ..write('notes: $notes, ')
          ..write('joinedDate: $joinedDate')
          ..write(')'))
        .toString();
  }
}

class $PurchaseOrdersTable extends PurchaseOrders
    with TableInfo<$PurchaseOrdersTable, PurchaseOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseOrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _supplierIdMeta =
      const VerificationMeta('supplierId');
  @override
  late final GeneratedColumn<int> supplierId = GeneratedColumn<int>(
      'supplierId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _poNumberMeta =
      const VerificationMeta('poNumber');
  @override
  late final GeneratedColumn<String> poNumber = GeneratedColumn<String>(
      'poNumber', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _billNumberMeta =
      const VerificationMeta('billNumber');
  @override
  late final GeneratedColumn<String> billNumber = GeneratedColumn<String>(
      'billNumber', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _orderDateMeta =
      const VerificationMeta('orderDate');
  @override
  late final GeneratedColumn<String> orderDate = GeneratedColumn<String>(
      'orderDate', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _receivedDateMeta =
      const VerificationMeta('receivedDate');
  @override
  late final GeneratedColumn<String> receivedDate = GeneratedColumn<String>(
      'receivedDate', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _expectedDeliveryDateMeta =
      const VerificationMeta('expectedDeliveryDate');
  @override
  late final GeneratedColumn<String> expectedDeliveryDate =
      GeneratedColumn<String>('expectedDeliveryDate', aliasedName, true,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant(''));
  static const VerificationMeta _isReceivedMeta =
      const VerificationMeta('isReceived');
  @override
  late final GeneratedColumn<int> isReceived = GeneratedColumn<int>(
      'isReceived', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _subtotalMeta =
      const VerificationMeta('subtotal');
  @override
  late final GeneratedColumn<double> subtotal = GeneratedColumn<double>(
      'subtotal', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxAmountMeta =
      const VerificationMeta('taxAmount');
  @override
  late final GeneratedColumn<double> taxAmount = GeneratedColumn<double>(
      'taxAmount', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _discountMeta =
      const VerificationMeta('discount');
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
      'discount', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _penaltyFeeMeta =
      const VerificationMeta('penaltyFee');
  @override
  late final GeneratedColumn<double> penaltyFee = GeneratedColumn<double>(
      'penaltyFee', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _grandTotalMeta =
      const VerificationMeta('grandTotal');
  @override
  late final GeneratedColumn<double> grandTotal = GeneratedColumn<double>(
      'grandTotal', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _roundOffMeta =
      const VerificationMeta('roundOff');
  @override
  late final GeneratedColumn<double> roundOff = GeneratedColumn<double>(
      'roundOff', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _amountPaidMeta =
      const VerificationMeta('amountPaid');
  @override
  late final GeneratedColumn<double> amountPaid = GeneratedColumn<double>(
      'amountPaid', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isCancelledMeta =
      const VerificationMeta('isCancelled');
  @override
  late final GeneratedColumn<int> isCancelled = GeneratedColumn<int>(
      'isCancelled', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _taxTypeMeta =
      const VerificationMeta('taxType');
  @override
  late final GeneratedColumn<String> taxType = GeneratedColumn<String>(
      'taxType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _taxModeMeta =
      const VerificationMeta('taxMode');
  @override
  late final GeneratedColumn<String> taxMode = GeneratedColumn<String>(
      'taxMode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('exclusive'));
  static const VerificationMeta _paymentTermDaysMeta =
      const VerificationMeta('paymentTermDays');
  @override
  late final GeneratedColumn<int> paymentTermDays = GeneratedColumn<int>(
      'paymentTermDays', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
      'dueDate', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _orderTypeMeta =
      const VerificationMeta('orderType');
  @override
  late final GeneratedColumn<String> orderType = GeneratedColumn<String>(
      'orderType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('purchase'));
  static const VerificationMeta _isReverseChargeMeta =
      const VerificationMeta('isReverseCharge');
  @override
  late final GeneratedColumn<int> isReverseCharge = GeneratedColumn<int>(
      'isReverseCharge', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _vendorOrderRefMeta =
      const VerificationMeta('vendorOrderRef');
  @override
  late final GeneratedColumn<String> vendorOrderRef = GeneratedColumn<String>(
      'vendorOrderRef', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        supplierId,
        poNumber,
        billNumber,
        orderDate,
        receivedDate,
        expectedDeliveryDate,
        isReceived,
        subtotal,
        taxAmount,
        discount,
        penaltyFee,
        grandTotal,
        roundOff,
        amountPaid,
        notes,
        isCancelled,
        taxType,
        taxMode,
        paymentTermDays,
        dueDate,
        orderType,
        isReverseCharge,
        vendorOrderRef
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_orders';
  @override
  VerificationContext validateIntegrity(Insertable<PurchaseOrder> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('supplierId')) {
      context.handle(
          _supplierIdMeta,
          supplierId.isAcceptableOrUnknown(
              data['supplierId']!, _supplierIdMeta));
    }
    if (data.containsKey('poNumber')) {
      context.handle(_poNumberMeta,
          poNumber.isAcceptableOrUnknown(data['poNumber']!, _poNumberMeta));
    }
    if (data.containsKey('billNumber')) {
      context.handle(
          _billNumberMeta,
          billNumber.isAcceptableOrUnknown(
              data['billNumber']!, _billNumberMeta));
    }
    if (data.containsKey('orderDate')) {
      context.handle(_orderDateMeta,
          orderDate.isAcceptableOrUnknown(data['orderDate']!, _orderDateMeta));
    }
    if (data.containsKey('receivedDate')) {
      context.handle(
          _receivedDateMeta,
          receivedDate.isAcceptableOrUnknown(
              data['receivedDate']!, _receivedDateMeta));
    }
    if (data.containsKey('expectedDeliveryDate')) {
      context.handle(
          _expectedDeliveryDateMeta,
          expectedDeliveryDate.isAcceptableOrUnknown(
              data['expectedDeliveryDate']!, _expectedDeliveryDateMeta));
    }
    if (data.containsKey('isReceived')) {
      context.handle(
          _isReceivedMeta,
          isReceived.isAcceptableOrUnknown(
              data['isReceived']!, _isReceivedMeta));
    }
    if (data.containsKey('subtotal')) {
      context.handle(_subtotalMeta,
          subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta));
    }
    if (data.containsKey('taxAmount')) {
      context.handle(_taxAmountMeta,
          taxAmount.isAcceptableOrUnknown(data['taxAmount']!, _taxAmountMeta));
    }
    if (data.containsKey('discount')) {
      context.handle(_discountMeta,
          discount.isAcceptableOrUnknown(data['discount']!, _discountMeta));
    }
    if (data.containsKey('penaltyFee')) {
      context.handle(
          _penaltyFeeMeta,
          penaltyFee.isAcceptableOrUnknown(
              data['penaltyFee']!, _penaltyFeeMeta));
    }
    if (data.containsKey('grandTotal')) {
      context.handle(
          _grandTotalMeta,
          grandTotal.isAcceptableOrUnknown(
              data['grandTotal']!, _grandTotalMeta));
    }
    if (data.containsKey('roundOff')) {
      context.handle(_roundOffMeta,
          roundOff.isAcceptableOrUnknown(data['roundOff']!, _roundOffMeta));
    }
    if (data.containsKey('amountPaid')) {
      context.handle(
          _amountPaidMeta,
          amountPaid.isAcceptableOrUnknown(
              data['amountPaid']!, _amountPaidMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('isCancelled')) {
      context.handle(
          _isCancelledMeta,
          isCancelled.isAcceptableOrUnknown(
              data['isCancelled']!, _isCancelledMeta));
    }
    if (data.containsKey('taxType')) {
      context.handle(_taxTypeMeta,
          taxType.isAcceptableOrUnknown(data['taxType']!, _taxTypeMeta));
    }
    if (data.containsKey('taxMode')) {
      context.handle(_taxModeMeta,
          taxMode.isAcceptableOrUnknown(data['taxMode']!, _taxModeMeta));
    }
    if (data.containsKey('paymentTermDays')) {
      context.handle(
          _paymentTermDaysMeta,
          paymentTermDays.isAcceptableOrUnknown(
              data['paymentTermDays']!, _paymentTermDaysMeta));
    }
    if (data.containsKey('dueDate')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['dueDate']!, _dueDateMeta));
    }
    if (data.containsKey('orderType')) {
      context.handle(_orderTypeMeta,
          orderType.isAcceptableOrUnknown(data['orderType']!, _orderTypeMeta));
    }
    if (data.containsKey('isReverseCharge')) {
      context.handle(
          _isReverseChargeMeta,
          isReverseCharge.isAcceptableOrUnknown(
              data['isReverseCharge']!, _isReverseChargeMeta));
    }
    if (data.containsKey('vendorOrderRef')) {
      context.handle(
          _vendorOrderRefMeta,
          vendorOrderRef.isAcceptableOrUnknown(
              data['vendorOrderRef']!, _vendorOrderRefMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseOrder(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      supplierId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}supplierId']),
      poNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poNumber']),
      billNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}billNumber']),
      orderDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}orderDate']),
      receivedDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}receivedDate']),
      expectedDeliveryDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}expectedDeliveryDate']),
      isReceived: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isReceived']),
      subtotal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}subtotal']),
      taxAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}taxAmount']),
      discount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}discount']),
      penaltyFee: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}penaltyFee']),
      grandTotal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}grandTotal']),
      roundOff: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}roundOff']),
      amountPaid: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amountPaid']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      isCancelled: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isCancelled']),
      taxType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxType']),
      taxMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxMode']),
      paymentTermDays: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}paymentTermDays']),
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dueDate']),
      orderType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}orderType']),
      isReverseCharge: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isReverseCharge']),
      vendorOrderRef: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vendorOrderRef']),
    );
  }

  @override
  $PurchaseOrdersTable createAlias(String alias) {
    return $PurchaseOrdersTable(attachedDatabase, alias);
  }
}

class PurchaseOrder extends DataClass implements Insertable<PurchaseOrder> {
  final int id;
  final int? supplierId;
  final String? poNumber;
  final String? billNumber;
  final String? orderDate;
  final String? receivedDate;
  final String? expectedDeliveryDate;
  final int? isReceived;
  final double? subtotal;
  final double? taxAmount;
  final double? discount;
  final double? penaltyFee;
  final double? grandTotal;
  final double? roundOff;
  final double? amountPaid;
  final String? notes;
  final int? isCancelled;
  final String? taxType;
  final String? taxMode;
  final int? paymentTermDays;
  final String? dueDate;
  final String? orderType;
  final int? isReverseCharge;
  final String? vendorOrderRef;
  const PurchaseOrder(
      {required this.id,
      this.supplierId,
      this.poNumber,
      this.billNumber,
      this.orderDate,
      this.receivedDate,
      this.expectedDeliveryDate,
      this.isReceived,
      this.subtotal,
      this.taxAmount,
      this.discount,
      this.penaltyFee,
      this.grandTotal,
      this.roundOff,
      this.amountPaid,
      this.notes,
      this.isCancelled,
      this.taxType,
      this.taxMode,
      this.paymentTermDays,
      this.dueDate,
      this.orderType,
      this.isReverseCharge,
      this.vendorOrderRef});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || supplierId != null) {
      map['supplierId'] = Variable<int>(supplierId);
    }
    if (!nullToAbsent || poNumber != null) {
      map['poNumber'] = Variable<String>(poNumber);
    }
    if (!nullToAbsent || billNumber != null) {
      map['billNumber'] = Variable<String>(billNumber);
    }
    if (!nullToAbsent || orderDate != null) {
      map['orderDate'] = Variable<String>(orderDate);
    }
    if (!nullToAbsent || receivedDate != null) {
      map['receivedDate'] = Variable<String>(receivedDate);
    }
    if (!nullToAbsent || expectedDeliveryDate != null) {
      map['expectedDeliveryDate'] = Variable<String>(expectedDeliveryDate);
    }
    if (!nullToAbsent || isReceived != null) {
      map['isReceived'] = Variable<int>(isReceived);
    }
    if (!nullToAbsent || subtotal != null) {
      map['subtotal'] = Variable<double>(subtotal);
    }
    if (!nullToAbsent || taxAmount != null) {
      map['taxAmount'] = Variable<double>(taxAmount);
    }
    if (!nullToAbsent || discount != null) {
      map['discount'] = Variable<double>(discount);
    }
    if (!nullToAbsent || penaltyFee != null) {
      map['penaltyFee'] = Variable<double>(penaltyFee);
    }
    if (!nullToAbsent || grandTotal != null) {
      map['grandTotal'] = Variable<double>(grandTotal);
    }
    if (!nullToAbsent || roundOff != null) {
      map['roundOff'] = Variable<double>(roundOff);
    }
    if (!nullToAbsent || amountPaid != null) {
      map['amountPaid'] = Variable<double>(amountPaid);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || isCancelled != null) {
      map['isCancelled'] = Variable<int>(isCancelled);
    }
    if (!nullToAbsent || taxType != null) {
      map['taxType'] = Variable<String>(taxType);
    }
    if (!nullToAbsent || taxMode != null) {
      map['taxMode'] = Variable<String>(taxMode);
    }
    if (!nullToAbsent || paymentTermDays != null) {
      map['paymentTermDays'] = Variable<int>(paymentTermDays);
    }
    if (!nullToAbsent || dueDate != null) {
      map['dueDate'] = Variable<String>(dueDate);
    }
    if (!nullToAbsent || orderType != null) {
      map['orderType'] = Variable<String>(orderType);
    }
    if (!nullToAbsent || isReverseCharge != null) {
      map['isReverseCharge'] = Variable<int>(isReverseCharge);
    }
    if (!nullToAbsent || vendorOrderRef != null) {
      map['vendorOrderRef'] = Variable<String>(vendorOrderRef);
    }
    return map;
  }

  PurchaseOrdersCompanion toCompanion(bool nullToAbsent) {
    return PurchaseOrdersCompanion(
      id: Value(id),
      supplierId: supplierId == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierId),
      poNumber: poNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(poNumber),
      billNumber: billNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(billNumber),
      orderDate: orderDate == null && nullToAbsent
          ? const Value.absent()
          : Value(orderDate),
      receivedDate: receivedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(receivedDate),
      expectedDeliveryDate: expectedDeliveryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedDeliveryDate),
      isReceived: isReceived == null && nullToAbsent
          ? const Value.absent()
          : Value(isReceived),
      subtotal: subtotal == null && nullToAbsent
          ? const Value.absent()
          : Value(subtotal),
      taxAmount: taxAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(taxAmount),
      discount: discount == null && nullToAbsent
          ? const Value.absent()
          : Value(discount),
      penaltyFee: penaltyFee == null && nullToAbsent
          ? const Value.absent()
          : Value(penaltyFee),
      grandTotal: grandTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(grandTotal),
      roundOff: roundOff == null && nullToAbsent
          ? const Value.absent()
          : Value(roundOff),
      amountPaid: amountPaid == null && nullToAbsent
          ? const Value.absent()
          : Value(amountPaid),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      isCancelled: isCancelled == null && nullToAbsent
          ? const Value.absent()
          : Value(isCancelled),
      taxType: taxType == null && nullToAbsent
          ? const Value.absent()
          : Value(taxType),
      taxMode: taxMode == null && nullToAbsent
          ? const Value.absent()
          : Value(taxMode),
      paymentTermDays: paymentTermDays == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentTermDays),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      orderType: orderType == null && nullToAbsent
          ? const Value.absent()
          : Value(orderType),
      isReverseCharge: isReverseCharge == null && nullToAbsent
          ? const Value.absent()
          : Value(isReverseCharge),
      vendorOrderRef: vendorOrderRef == null && nullToAbsent
          ? const Value.absent()
          : Value(vendorOrderRef),
    );
  }

  factory PurchaseOrder.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseOrder(
      id: serializer.fromJson<int>(json['id']),
      supplierId: serializer.fromJson<int?>(json['supplierId']),
      poNumber: serializer.fromJson<String?>(json['poNumber']),
      billNumber: serializer.fromJson<String?>(json['billNumber']),
      orderDate: serializer.fromJson<String?>(json['orderDate']),
      receivedDate: serializer.fromJson<String?>(json['receivedDate']),
      expectedDeliveryDate:
          serializer.fromJson<String?>(json['expectedDeliveryDate']),
      isReceived: serializer.fromJson<int?>(json['isReceived']),
      subtotal: serializer.fromJson<double?>(json['subtotal']),
      taxAmount: serializer.fromJson<double?>(json['taxAmount']),
      discount: serializer.fromJson<double?>(json['discount']),
      penaltyFee: serializer.fromJson<double?>(json['penaltyFee']),
      grandTotal: serializer.fromJson<double?>(json['grandTotal']),
      roundOff: serializer.fromJson<double?>(json['roundOff']),
      amountPaid: serializer.fromJson<double?>(json['amountPaid']),
      notes: serializer.fromJson<String?>(json['notes']),
      isCancelled: serializer.fromJson<int?>(json['isCancelled']),
      taxType: serializer.fromJson<String?>(json['taxType']),
      taxMode: serializer.fromJson<String?>(json['taxMode']),
      paymentTermDays: serializer.fromJson<int?>(json['paymentTermDays']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      orderType: serializer.fromJson<String?>(json['orderType']),
      isReverseCharge: serializer.fromJson<int?>(json['isReverseCharge']),
      vendorOrderRef: serializer.fromJson<String?>(json['vendorOrderRef']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'supplierId': serializer.toJson<int?>(supplierId),
      'poNumber': serializer.toJson<String?>(poNumber),
      'billNumber': serializer.toJson<String?>(billNumber),
      'orderDate': serializer.toJson<String?>(orderDate),
      'receivedDate': serializer.toJson<String?>(receivedDate),
      'expectedDeliveryDate': serializer.toJson<String?>(expectedDeliveryDate),
      'isReceived': serializer.toJson<int?>(isReceived),
      'subtotal': serializer.toJson<double?>(subtotal),
      'taxAmount': serializer.toJson<double?>(taxAmount),
      'discount': serializer.toJson<double?>(discount),
      'penaltyFee': serializer.toJson<double?>(penaltyFee),
      'grandTotal': serializer.toJson<double?>(grandTotal),
      'roundOff': serializer.toJson<double?>(roundOff),
      'amountPaid': serializer.toJson<double?>(amountPaid),
      'notes': serializer.toJson<String?>(notes),
      'isCancelled': serializer.toJson<int?>(isCancelled),
      'taxType': serializer.toJson<String?>(taxType),
      'taxMode': serializer.toJson<String?>(taxMode),
      'paymentTermDays': serializer.toJson<int?>(paymentTermDays),
      'dueDate': serializer.toJson<String?>(dueDate),
      'orderType': serializer.toJson<String?>(orderType),
      'isReverseCharge': serializer.toJson<int?>(isReverseCharge),
      'vendorOrderRef': serializer.toJson<String?>(vendorOrderRef),
    };
  }

  PurchaseOrder copyWith(
          {int? id,
          Value<int?> supplierId = const Value.absent(),
          Value<String?> poNumber = const Value.absent(),
          Value<String?> billNumber = const Value.absent(),
          Value<String?> orderDate = const Value.absent(),
          Value<String?> receivedDate = const Value.absent(),
          Value<String?> expectedDeliveryDate = const Value.absent(),
          Value<int?> isReceived = const Value.absent(),
          Value<double?> subtotal = const Value.absent(),
          Value<double?> taxAmount = const Value.absent(),
          Value<double?> discount = const Value.absent(),
          Value<double?> penaltyFee = const Value.absent(),
          Value<double?> grandTotal = const Value.absent(),
          Value<double?> roundOff = const Value.absent(),
          Value<double?> amountPaid = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<int?> isCancelled = const Value.absent(),
          Value<String?> taxType = const Value.absent(),
          Value<String?> taxMode = const Value.absent(),
          Value<int?> paymentTermDays = const Value.absent(),
          Value<String?> dueDate = const Value.absent(),
          Value<String?> orderType = const Value.absent(),
          Value<int?> isReverseCharge = const Value.absent(),
          Value<String?> vendorOrderRef = const Value.absent()}) =>
      PurchaseOrder(
        id: id ?? this.id,
        supplierId: supplierId.present ? supplierId.value : this.supplierId,
        poNumber: poNumber.present ? poNumber.value : this.poNumber,
        billNumber: billNumber.present ? billNumber.value : this.billNumber,
        orderDate: orderDate.present ? orderDate.value : this.orderDate,
        receivedDate:
            receivedDate.present ? receivedDate.value : this.receivedDate,
        expectedDeliveryDate: expectedDeliveryDate.present
            ? expectedDeliveryDate.value
            : this.expectedDeliveryDate,
        isReceived: isReceived.present ? isReceived.value : this.isReceived,
        subtotal: subtotal.present ? subtotal.value : this.subtotal,
        taxAmount: taxAmount.present ? taxAmount.value : this.taxAmount,
        discount: discount.present ? discount.value : this.discount,
        penaltyFee: penaltyFee.present ? penaltyFee.value : this.penaltyFee,
        grandTotal: grandTotal.present ? grandTotal.value : this.grandTotal,
        roundOff: roundOff.present ? roundOff.value : this.roundOff,
        amountPaid: amountPaid.present ? amountPaid.value : this.amountPaid,
        notes: notes.present ? notes.value : this.notes,
        isCancelled: isCancelled.present ? isCancelled.value : this.isCancelled,
        taxType: taxType.present ? taxType.value : this.taxType,
        taxMode: taxMode.present ? taxMode.value : this.taxMode,
        paymentTermDays: paymentTermDays.present
            ? paymentTermDays.value
            : this.paymentTermDays,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        orderType: orderType.present ? orderType.value : this.orderType,
        isReverseCharge: isReverseCharge.present
            ? isReverseCharge.value
            : this.isReverseCharge,
        vendorOrderRef:
            vendorOrderRef.present ? vendorOrderRef.value : this.vendorOrderRef,
      );
  PurchaseOrder copyWithCompanion(PurchaseOrdersCompanion data) {
    return PurchaseOrder(
      id: data.id.present ? data.id.value : this.id,
      supplierId:
          data.supplierId.present ? data.supplierId.value : this.supplierId,
      poNumber: data.poNumber.present ? data.poNumber.value : this.poNumber,
      billNumber:
          data.billNumber.present ? data.billNumber.value : this.billNumber,
      orderDate: data.orderDate.present ? data.orderDate.value : this.orderDate,
      receivedDate: data.receivedDate.present
          ? data.receivedDate.value
          : this.receivedDate,
      expectedDeliveryDate: data.expectedDeliveryDate.present
          ? data.expectedDeliveryDate.value
          : this.expectedDeliveryDate,
      isReceived:
          data.isReceived.present ? data.isReceived.value : this.isReceived,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      taxAmount: data.taxAmount.present ? data.taxAmount.value : this.taxAmount,
      discount: data.discount.present ? data.discount.value : this.discount,
      penaltyFee:
          data.penaltyFee.present ? data.penaltyFee.value : this.penaltyFee,
      grandTotal:
          data.grandTotal.present ? data.grandTotal.value : this.grandTotal,
      roundOff: data.roundOff.present ? data.roundOff.value : this.roundOff,
      amountPaid:
          data.amountPaid.present ? data.amountPaid.value : this.amountPaid,
      notes: data.notes.present ? data.notes.value : this.notes,
      isCancelled:
          data.isCancelled.present ? data.isCancelled.value : this.isCancelled,
      taxType: data.taxType.present ? data.taxType.value : this.taxType,
      taxMode: data.taxMode.present ? data.taxMode.value : this.taxMode,
      paymentTermDays: data.paymentTermDays.present
          ? data.paymentTermDays.value
          : this.paymentTermDays,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      orderType: data.orderType.present ? data.orderType.value : this.orderType,
      isReverseCharge: data.isReverseCharge.present
          ? data.isReverseCharge.value
          : this.isReverseCharge,
      vendorOrderRef: data.vendorOrderRef.present
          ? data.vendorOrderRef.value
          : this.vendorOrderRef,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseOrder(')
          ..write('id: $id, ')
          ..write('supplierId: $supplierId, ')
          ..write('poNumber: $poNumber, ')
          ..write('billNumber: $billNumber, ')
          ..write('orderDate: $orderDate, ')
          ..write('receivedDate: $receivedDate, ')
          ..write('expectedDeliveryDate: $expectedDeliveryDate, ')
          ..write('isReceived: $isReceived, ')
          ..write('subtotal: $subtotal, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('discount: $discount, ')
          ..write('penaltyFee: $penaltyFee, ')
          ..write('grandTotal: $grandTotal, ')
          ..write('roundOff: $roundOff, ')
          ..write('amountPaid: $amountPaid, ')
          ..write('notes: $notes, ')
          ..write('isCancelled: $isCancelled, ')
          ..write('taxType: $taxType, ')
          ..write('taxMode: $taxMode, ')
          ..write('paymentTermDays: $paymentTermDays, ')
          ..write('dueDate: $dueDate, ')
          ..write('orderType: $orderType, ')
          ..write('isReverseCharge: $isReverseCharge, ')
          ..write('vendorOrderRef: $vendorOrderRef')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        supplierId,
        poNumber,
        billNumber,
        orderDate,
        receivedDate,
        expectedDeliveryDate,
        isReceived,
        subtotal,
        taxAmount,
        discount,
        penaltyFee,
        grandTotal,
        roundOff,
        amountPaid,
        notes,
        isCancelled,
        taxType,
        taxMode,
        paymentTermDays,
        dueDate,
        orderType,
        isReverseCharge,
        vendorOrderRef
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseOrder &&
          other.id == this.id &&
          other.supplierId == this.supplierId &&
          other.poNumber == this.poNumber &&
          other.billNumber == this.billNumber &&
          other.orderDate == this.orderDate &&
          other.receivedDate == this.receivedDate &&
          other.expectedDeliveryDate == this.expectedDeliveryDate &&
          other.isReceived == this.isReceived &&
          other.subtotal == this.subtotal &&
          other.taxAmount == this.taxAmount &&
          other.discount == this.discount &&
          other.penaltyFee == this.penaltyFee &&
          other.grandTotal == this.grandTotal &&
          other.roundOff == this.roundOff &&
          other.amountPaid == this.amountPaid &&
          other.notes == this.notes &&
          other.isCancelled == this.isCancelled &&
          other.taxType == this.taxType &&
          other.taxMode == this.taxMode &&
          other.paymentTermDays == this.paymentTermDays &&
          other.dueDate == this.dueDate &&
          other.orderType == this.orderType &&
          other.isReverseCharge == this.isReverseCharge &&
          other.vendorOrderRef == this.vendorOrderRef);
}

class PurchaseOrdersCompanion extends UpdateCompanion<PurchaseOrder> {
  final Value<int> id;
  final Value<int?> supplierId;
  final Value<String?> poNumber;
  final Value<String?> billNumber;
  final Value<String?> orderDate;
  final Value<String?> receivedDate;
  final Value<String?> expectedDeliveryDate;
  final Value<int?> isReceived;
  final Value<double?> subtotal;
  final Value<double?> taxAmount;
  final Value<double?> discount;
  final Value<double?> penaltyFee;
  final Value<double?> grandTotal;
  final Value<double?> roundOff;
  final Value<double?> amountPaid;
  final Value<String?> notes;
  final Value<int?> isCancelled;
  final Value<String?> taxType;
  final Value<String?> taxMode;
  final Value<int?> paymentTermDays;
  final Value<String?> dueDate;
  final Value<String?> orderType;
  final Value<int?> isReverseCharge;
  final Value<String?> vendorOrderRef;
  const PurchaseOrdersCompanion({
    this.id = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.poNumber = const Value.absent(),
    this.billNumber = const Value.absent(),
    this.orderDate = const Value.absent(),
    this.receivedDate = const Value.absent(),
    this.expectedDeliveryDate = const Value.absent(),
    this.isReceived = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.discount = const Value.absent(),
    this.penaltyFee = const Value.absent(),
    this.grandTotal = const Value.absent(),
    this.roundOff = const Value.absent(),
    this.amountPaid = const Value.absent(),
    this.notes = const Value.absent(),
    this.isCancelled = const Value.absent(),
    this.taxType = const Value.absent(),
    this.taxMode = const Value.absent(),
    this.paymentTermDays = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.orderType = const Value.absent(),
    this.isReverseCharge = const Value.absent(),
    this.vendorOrderRef = const Value.absent(),
  });
  PurchaseOrdersCompanion.insert({
    this.id = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.poNumber = const Value.absent(),
    this.billNumber = const Value.absent(),
    this.orderDate = const Value.absent(),
    this.receivedDate = const Value.absent(),
    this.expectedDeliveryDate = const Value.absent(),
    this.isReceived = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.discount = const Value.absent(),
    this.penaltyFee = const Value.absent(),
    this.grandTotal = const Value.absent(),
    this.roundOff = const Value.absent(),
    this.amountPaid = const Value.absent(),
    this.notes = const Value.absent(),
    this.isCancelled = const Value.absent(),
    this.taxType = const Value.absent(),
    this.taxMode = const Value.absent(),
    this.paymentTermDays = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.orderType = const Value.absent(),
    this.isReverseCharge = const Value.absent(),
    this.vendorOrderRef = const Value.absent(),
  });
  static Insertable<PurchaseOrder> custom({
    Expression<int>? id,
    Expression<int>? supplierId,
    Expression<String>? poNumber,
    Expression<String>? billNumber,
    Expression<String>? orderDate,
    Expression<String>? receivedDate,
    Expression<String>? expectedDeliveryDate,
    Expression<int>? isReceived,
    Expression<double>? subtotal,
    Expression<double>? taxAmount,
    Expression<double>? discount,
    Expression<double>? penaltyFee,
    Expression<double>? grandTotal,
    Expression<double>? roundOff,
    Expression<double>? amountPaid,
    Expression<String>? notes,
    Expression<int>? isCancelled,
    Expression<String>? taxType,
    Expression<String>? taxMode,
    Expression<int>? paymentTermDays,
    Expression<String>? dueDate,
    Expression<String>? orderType,
    Expression<int>? isReverseCharge,
    Expression<String>? vendorOrderRef,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (supplierId != null) 'supplierId': supplierId,
      if (poNumber != null) 'poNumber': poNumber,
      if (billNumber != null) 'billNumber': billNumber,
      if (orderDate != null) 'orderDate': orderDate,
      if (receivedDate != null) 'receivedDate': receivedDate,
      if (expectedDeliveryDate != null)
        'expectedDeliveryDate': expectedDeliveryDate,
      if (isReceived != null) 'isReceived': isReceived,
      if (subtotal != null) 'subtotal': subtotal,
      if (taxAmount != null) 'taxAmount': taxAmount,
      if (discount != null) 'discount': discount,
      if (penaltyFee != null) 'penaltyFee': penaltyFee,
      if (grandTotal != null) 'grandTotal': grandTotal,
      if (roundOff != null) 'roundOff': roundOff,
      if (amountPaid != null) 'amountPaid': amountPaid,
      if (notes != null) 'notes': notes,
      if (isCancelled != null) 'isCancelled': isCancelled,
      if (taxType != null) 'taxType': taxType,
      if (taxMode != null) 'taxMode': taxMode,
      if (paymentTermDays != null) 'paymentTermDays': paymentTermDays,
      if (dueDate != null) 'dueDate': dueDate,
      if (orderType != null) 'orderType': orderType,
      if (isReverseCharge != null) 'isReverseCharge': isReverseCharge,
      if (vendorOrderRef != null) 'vendorOrderRef': vendorOrderRef,
    });
  }

  PurchaseOrdersCompanion copyWith(
      {Value<int>? id,
      Value<int?>? supplierId,
      Value<String?>? poNumber,
      Value<String?>? billNumber,
      Value<String?>? orderDate,
      Value<String?>? receivedDate,
      Value<String?>? expectedDeliveryDate,
      Value<int?>? isReceived,
      Value<double?>? subtotal,
      Value<double?>? taxAmount,
      Value<double?>? discount,
      Value<double?>? penaltyFee,
      Value<double?>? grandTotal,
      Value<double?>? roundOff,
      Value<double?>? amountPaid,
      Value<String?>? notes,
      Value<int?>? isCancelled,
      Value<String?>? taxType,
      Value<String?>? taxMode,
      Value<int?>? paymentTermDays,
      Value<String?>? dueDate,
      Value<String?>? orderType,
      Value<int?>? isReverseCharge,
      Value<String?>? vendorOrderRef}) {
    return PurchaseOrdersCompanion(
      id: id ?? this.id,
      supplierId: supplierId ?? this.supplierId,
      poNumber: poNumber ?? this.poNumber,
      billNumber: billNumber ?? this.billNumber,
      orderDate: orderDate ?? this.orderDate,
      receivedDate: receivedDate ?? this.receivedDate,
      expectedDeliveryDate: expectedDeliveryDate ?? this.expectedDeliveryDate,
      isReceived: isReceived ?? this.isReceived,
      subtotal: subtotal ?? this.subtotal,
      taxAmount: taxAmount ?? this.taxAmount,
      discount: discount ?? this.discount,
      penaltyFee: penaltyFee ?? this.penaltyFee,
      grandTotal: grandTotal ?? this.grandTotal,
      roundOff: roundOff ?? this.roundOff,
      amountPaid: amountPaid ?? this.amountPaid,
      notes: notes ?? this.notes,
      isCancelled: isCancelled ?? this.isCancelled,
      taxType: taxType ?? this.taxType,
      taxMode: taxMode ?? this.taxMode,
      paymentTermDays: paymentTermDays ?? this.paymentTermDays,
      dueDate: dueDate ?? this.dueDate,
      orderType: orderType ?? this.orderType,
      isReverseCharge: isReverseCharge ?? this.isReverseCharge,
      vendorOrderRef: vendorOrderRef ?? this.vendorOrderRef,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (supplierId.present) {
      map['supplierId'] = Variable<int>(supplierId.value);
    }
    if (poNumber.present) {
      map['poNumber'] = Variable<String>(poNumber.value);
    }
    if (billNumber.present) {
      map['billNumber'] = Variable<String>(billNumber.value);
    }
    if (orderDate.present) {
      map['orderDate'] = Variable<String>(orderDate.value);
    }
    if (receivedDate.present) {
      map['receivedDate'] = Variable<String>(receivedDate.value);
    }
    if (expectedDeliveryDate.present) {
      map['expectedDeliveryDate'] =
          Variable<String>(expectedDeliveryDate.value);
    }
    if (isReceived.present) {
      map['isReceived'] = Variable<int>(isReceived.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<double>(subtotal.value);
    }
    if (taxAmount.present) {
      map['taxAmount'] = Variable<double>(taxAmount.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (penaltyFee.present) {
      map['penaltyFee'] = Variable<double>(penaltyFee.value);
    }
    if (grandTotal.present) {
      map['grandTotal'] = Variable<double>(grandTotal.value);
    }
    if (roundOff.present) {
      map['roundOff'] = Variable<double>(roundOff.value);
    }
    if (amountPaid.present) {
      map['amountPaid'] = Variable<double>(amountPaid.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isCancelled.present) {
      map['isCancelled'] = Variable<int>(isCancelled.value);
    }
    if (taxType.present) {
      map['taxType'] = Variable<String>(taxType.value);
    }
    if (taxMode.present) {
      map['taxMode'] = Variable<String>(taxMode.value);
    }
    if (paymentTermDays.present) {
      map['paymentTermDays'] = Variable<int>(paymentTermDays.value);
    }
    if (dueDate.present) {
      map['dueDate'] = Variable<String>(dueDate.value);
    }
    if (orderType.present) {
      map['orderType'] = Variable<String>(orderType.value);
    }
    if (isReverseCharge.present) {
      map['isReverseCharge'] = Variable<int>(isReverseCharge.value);
    }
    if (vendorOrderRef.present) {
      map['vendorOrderRef'] = Variable<String>(vendorOrderRef.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseOrdersCompanion(')
          ..write('id: $id, ')
          ..write('supplierId: $supplierId, ')
          ..write('poNumber: $poNumber, ')
          ..write('billNumber: $billNumber, ')
          ..write('orderDate: $orderDate, ')
          ..write('receivedDate: $receivedDate, ')
          ..write('expectedDeliveryDate: $expectedDeliveryDate, ')
          ..write('isReceived: $isReceived, ')
          ..write('subtotal: $subtotal, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('discount: $discount, ')
          ..write('penaltyFee: $penaltyFee, ')
          ..write('grandTotal: $grandTotal, ')
          ..write('roundOff: $roundOff, ')
          ..write('amountPaid: $amountPaid, ')
          ..write('notes: $notes, ')
          ..write('isCancelled: $isCancelled, ')
          ..write('taxType: $taxType, ')
          ..write('taxMode: $taxMode, ')
          ..write('paymentTermDays: $paymentTermDays, ')
          ..write('dueDate: $dueDate, ')
          ..write('orderType: $orderType, ')
          ..write('isReverseCharge: $isReverseCharge, ')
          ..write('vendorOrderRef: $vendorOrderRef')
          ..write(')'))
        .toString();
  }
}

class $PurchaseOrderItemsTable extends PurchaseOrderItems
    with TableInfo<$PurchaseOrderItemsTable, PurchaseOrderItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseOrderItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _poIdMeta = const VerificationMeta('poId');
  @override
  late final GeneratedColumn<int> poId = GeneratedColumn<int>(
      'poId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
      'itemId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<int> qty = GeneratedColumn<int>(
      'qty', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _receivedQtyMeta =
      const VerificationMeta('receivedQty');
  @override
  late final GeneratedColumn<int> receivedQty = GeneratedColumn<int>(
      'receivedQty', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _damagedQtyMeta =
      const VerificationMeta('damagedQty');
  @override
  late final GeneratedColumn<int> damagedQty = GeneratedColumn<int>(
      'damagedQty', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _unitCostMeta =
      const VerificationMeta('unitCost');
  @override
  late final GeneratedColumn<double> unitCost = GeneratedColumn<double>(
      'unitCost', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _lineTotalMeta =
      const VerificationMeta('lineTotal');
  @override
  late final GeneratedColumn<double> lineTotal = GeneratedColumn<double>(
      'lineTotal', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _taxRateMeta =
      const VerificationMeta('taxRate');
  @override
  late final GeneratedColumn<double> taxRate = GeneratedColumn<double>(
      'taxRate', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxAmountMeta =
      const VerificationMeta('taxAmount');
  @override
  late final GeneratedColumn<double> taxAmount = GeneratedColumn<double>(
      'taxAmount', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxCodeMeta =
      const VerificationMeta('taxCode');
  @override
  late final GeneratedColumn<String> taxCode = GeneratedColumn<String>(
      'taxCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _receivedDateMeta =
      const VerificationMeta('receivedDate');
  @override
  late final GeneratedColumn<String> receivedDate = GeneratedColumn<String>(
      'receivedDate', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _billingUnitMeta =
      const VerificationMeta('billingUnit');
  @override
  late final GeneratedColumn<String> billingUnit = GeneratedColumn<String>(
      'billingUnit', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('day'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        poId,
        itemId,
        qty,
        receivedQty,
        damagedQty,
        unitCost,
        lineTotal,
        taxRate,
        taxAmount,
        taxCode,
        receivedDate,
        billingUnit
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_order_items';
  @override
  VerificationContext validateIntegrity(Insertable<PurchaseOrderItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('poId')) {
      context.handle(
          _poIdMeta, poId.isAcceptableOrUnknown(data['poId']!, _poIdMeta));
    }
    if (data.containsKey('itemId')) {
      context.handle(_itemIdMeta,
          itemId.isAcceptableOrUnknown(data['itemId']!, _itemIdMeta));
    }
    if (data.containsKey('qty')) {
      context.handle(
          _qtyMeta, qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta));
    }
    if (data.containsKey('receivedQty')) {
      context.handle(
          _receivedQtyMeta,
          receivedQty.isAcceptableOrUnknown(
              data['receivedQty']!, _receivedQtyMeta));
    }
    if (data.containsKey('damagedQty')) {
      context.handle(
          _damagedQtyMeta,
          damagedQty.isAcceptableOrUnknown(
              data['damagedQty']!, _damagedQtyMeta));
    }
    if (data.containsKey('unitCost')) {
      context.handle(_unitCostMeta,
          unitCost.isAcceptableOrUnknown(data['unitCost']!, _unitCostMeta));
    }
    if (data.containsKey('lineTotal')) {
      context.handle(_lineTotalMeta,
          lineTotal.isAcceptableOrUnknown(data['lineTotal']!, _lineTotalMeta));
    }
    if (data.containsKey('taxRate')) {
      context.handle(_taxRateMeta,
          taxRate.isAcceptableOrUnknown(data['taxRate']!, _taxRateMeta));
    }
    if (data.containsKey('taxAmount')) {
      context.handle(_taxAmountMeta,
          taxAmount.isAcceptableOrUnknown(data['taxAmount']!, _taxAmountMeta));
    }
    if (data.containsKey('taxCode')) {
      context.handle(_taxCodeMeta,
          taxCode.isAcceptableOrUnknown(data['taxCode']!, _taxCodeMeta));
    }
    if (data.containsKey('receivedDate')) {
      context.handle(
          _receivedDateMeta,
          receivedDate.isAcceptableOrUnknown(
              data['receivedDate']!, _receivedDateMeta));
    }
    if (data.containsKey('billingUnit')) {
      context.handle(
          _billingUnitMeta,
          billingUnit.isAcceptableOrUnknown(
              data['billingUnit']!, _billingUnitMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseOrderItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseOrderItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      poId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}poId']),
      itemId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}itemId']),
      qty: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}qty']),
      receivedQty: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}receivedQty']),
      damagedQty: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}damagedQty']),
      unitCost: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}unitCost']),
      lineTotal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lineTotal']),
      taxRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}taxRate']),
      taxAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}taxAmount']),
      taxCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxCode']),
      receivedDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}receivedDate']),
      billingUnit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}billingUnit']),
    );
  }

  @override
  $PurchaseOrderItemsTable createAlias(String alias) {
    return $PurchaseOrderItemsTable(attachedDatabase, alias);
  }
}

class PurchaseOrderItem extends DataClass
    implements Insertable<PurchaseOrderItem> {
  final int id;
  final int? poId;
  final int? itemId;
  final int? qty;
  final int? receivedQty;
  final int? damagedQty;
  final double? unitCost;
  final double? lineTotal;
  final double? taxRate;
  final double? taxAmount;
  final String? taxCode;
  final String? receivedDate;
  final String? billingUnit;
  const PurchaseOrderItem(
      {required this.id,
      this.poId,
      this.itemId,
      this.qty,
      this.receivedQty,
      this.damagedQty,
      this.unitCost,
      this.lineTotal,
      this.taxRate,
      this.taxAmount,
      this.taxCode,
      this.receivedDate,
      this.billingUnit});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || poId != null) {
      map['poId'] = Variable<int>(poId);
    }
    if (!nullToAbsent || itemId != null) {
      map['itemId'] = Variable<int>(itemId);
    }
    if (!nullToAbsent || qty != null) {
      map['qty'] = Variable<int>(qty);
    }
    if (!nullToAbsent || receivedQty != null) {
      map['receivedQty'] = Variable<int>(receivedQty);
    }
    if (!nullToAbsent || damagedQty != null) {
      map['damagedQty'] = Variable<int>(damagedQty);
    }
    if (!nullToAbsent || unitCost != null) {
      map['unitCost'] = Variable<double>(unitCost);
    }
    if (!nullToAbsent || lineTotal != null) {
      map['lineTotal'] = Variable<double>(lineTotal);
    }
    if (!nullToAbsent || taxRate != null) {
      map['taxRate'] = Variable<double>(taxRate);
    }
    if (!nullToAbsent || taxAmount != null) {
      map['taxAmount'] = Variable<double>(taxAmount);
    }
    if (!nullToAbsent || taxCode != null) {
      map['taxCode'] = Variable<String>(taxCode);
    }
    if (!nullToAbsent || receivedDate != null) {
      map['receivedDate'] = Variable<String>(receivedDate);
    }
    if (!nullToAbsent || billingUnit != null) {
      map['billingUnit'] = Variable<String>(billingUnit);
    }
    return map;
  }

  PurchaseOrderItemsCompanion toCompanion(bool nullToAbsent) {
    return PurchaseOrderItemsCompanion(
      id: Value(id),
      poId: poId == null && nullToAbsent ? const Value.absent() : Value(poId),
      itemId:
          itemId == null && nullToAbsent ? const Value.absent() : Value(itemId),
      qty: qty == null && nullToAbsent ? const Value.absent() : Value(qty),
      receivedQty: receivedQty == null && nullToAbsent
          ? const Value.absent()
          : Value(receivedQty),
      damagedQty: damagedQty == null && nullToAbsent
          ? const Value.absent()
          : Value(damagedQty),
      unitCost: unitCost == null && nullToAbsent
          ? const Value.absent()
          : Value(unitCost),
      lineTotal: lineTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(lineTotal),
      taxRate: taxRate == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRate),
      taxAmount: taxAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(taxAmount),
      taxCode: taxCode == null && nullToAbsent
          ? const Value.absent()
          : Value(taxCode),
      receivedDate: receivedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(receivedDate),
      billingUnit: billingUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(billingUnit),
    );
  }

  factory PurchaseOrderItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseOrderItem(
      id: serializer.fromJson<int>(json['id']),
      poId: serializer.fromJson<int?>(json['poId']),
      itemId: serializer.fromJson<int?>(json['itemId']),
      qty: serializer.fromJson<int?>(json['qty']),
      receivedQty: serializer.fromJson<int?>(json['receivedQty']),
      damagedQty: serializer.fromJson<int?>(json['damagedQty']),
      unitCost: serializer.fromJson<double?>(json['unitCost']),
      lineTotal: serializer.fromJson<double?>(json['lineTotal']),
      taxRate: serializer.fromJson<double?>(json['taxRate']),
      taxAmount: serializer.fromJson<double?>(json['taxAmount']),
      taxCode: serializer.fromJson<String?>(json['taxCode']),
      receivedDate: serializer.fromJson<String?>(json['receivedDate']),
      billingUnit: serializer.fromJson<String?>(json['billingUnit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'poId': serializer.toJson<int?>(poId),
      'itemId': serializer.toJson<int?>(itemId),
      'qty': serializer.toJson<int?>(qty),
      'receivedQty': serializer.toJson<int?>(receivedQty),
      'damagedQty': serializer.toJson<int?>(damagedQty),
      'unitCost': serializer.toJson<double?>(unitCost),
      'lineTotal': serializer.toJson<double?>(lineTotal),
      'taxRate': serializer.toJson<double?>(taxRate),
      'taxAmount': serializer.toJson<double?>(taxAmount),
      'taxCode': serializer.toJson<String?>(taxCode),
      'receivedDate': serializer.toJson<String?>(receivedDate),
      'billingUnit': serializer.toJson<String?>(billingUnit),
    };
  }

  PurchaseOrderItem copyWith(
          {int? id,
          Value<int?> poId = const Value.absent(),
          Value<int?> itemId = const Value.absent(),
          Value<int?> qty = const Value.absent(),
          Value<int?> receivedQty = const Value.absent(),
          Value<int?> damagedQty = const Value.absent(),
          Value<double?> unitCost = const Value.absent(),
          Value<double?> lineTotal = const Value.absent(),
          Value<double?> taxRate = const Value.absent(),
          Value<double?> taxAmount = const Value.absent(),
          Value<String?> taxCode = const Value.absent(),
          Value<String?> receivedDate = const Value.absent(),
          Value<String?> billingUnit = const Value.absent()}) =>
      PurchaseOrderItem(
        id: id ?? this.id,
        poId: poId.present ? poId.value : this.poId,
        itemId: itemId.present ? itemId.value : this.itemId,
        qty: qty.present ? qty.value : this.qty,
        receivedQty: receivedQty.present ? receivedQty.value : this.receivedQty,
        damagedQty: damagedQty.present ? damagedQty.value : this.damagedQty,
        unitCost: unitCost.present ? unitCost.value : this.unitCost,
        lineTotal: lineTotal.present ? lineTotal.value : this.lineTotal,
        taxRate: taxRate.present ? taxRate.value : this.taxRate,
        taxAmount: taxAmount.present ? taxAmount.value : this.taxAmount,
        taxCode: taxCode.present ? taxCode.value : this.taxCode,
        receivedDate:
            receivedDate.present ? receivedDate.value : this.receivedDate,
        billingUnit: billingUnit.present ? billingUnit.value : this.billingUnit,
      );
  PurchaseOrderItem copyWithCompanion(PurchaseOrderItemsCompanion data) {
    return PurchaseOrderItem(
      id: data.id.present ? data.id.value : this.id,
      poId: data.poId.present ? data.poId.value : this.poId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      qty: data.qty.present ? data.qty.value : this.qty,
      receivedQty:
          data.receivedQty.present ? data.receivedQty.value : this.receivedQty,
      damagedQty:
          data.damagedQty.present ? data.damagedQty.value : this.damagedQty,
      unitCost: data.unitCost.present ? data.unitCost.value : this.unitCost,
      lineTotal: data.lineTotal.present ? data.lineTotal.value : this.lineTotal,
      taxRate: data.taxRate.present ? data.taxRate.value : this.taxRate,
      taxAmount: data.taxAmount.present ? data.taxAmount.value : this.taxAmount,
      taxCode: data.taxCode.present ? data.taxCode.value : this.taxCode,
      receivedDate: data.receivedDate.present
          ? data.receivedDate.value
          : this.receivedDate,
      billingUnit:
          data.billingUnit.present ? data.billingUnit.value : this.billingUnit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseOrderItem(')
          ..write('id: $id, ')
          ..write('poId: $poId, ')
          ..write('itemId: $itemId, ')
          ..write('qty: $qty, ')
          ..write('receivedQty: $receivedQty, ')
          ..write('damagedQty: $damagedQty, ')
          ..write('unitCost: $unitCost, ')
          ..write('lineTotal: $lineTotal, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('taxCode: $taxCode, ')
          ..write('receivedDate: $receivedDate, ')
          ..write('billingUnit: $billingUnit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      poId,
      itemId,
      qty,
      receivedQty,
      damagedQty,
      unitCost,
      lineTotal,
      taxRate,
      taxAmount,
      taxCode,
      receivedDate,
      billingUnit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseOrderItem &&
          other.id == this.id &&
          other.poId == this.poId &&
          other.itemId == this.itemId &&
          other.qty == this.qty &&
          other.receivedQty == this.receivedQty &&
          other.damagedQty == this.damagedQty &&
          other.unitCost == this.unitCost &&
          other.lineTotal == this.lineTotal &&
          other.taxRate == this.taxRate &&
          other.taxAmount == this.taxAmount &&
          other.taxCode == this.taxCode &&
          other.receivedDate == this.receivedDate &&
          other.billingUnit == this.billingUnit);
}

class PurchaseOrderItemsCompanion extends UpdateCompanion<PurchaseOrderItem> {
  final Value<int> id;
  final Value<int?> poId;
  final Value<int?> itemId;
  final Value<int?> qty;
  final Value<int?> receivedQty;
  final Value<int?> damagedQty;
  final Value<double?> unitCost;
  final Value<double?> lineTotal;
  final Value<double?> taxRate;
  final Value<double?> taxAmount;
  final Value<String?> taxCode;
  final Value<String?> receivedDate;
  final Value<String?> billingUnit;
  const PurchaseOrderItemsCompanion({
    this.id = const Value.absent(),
    this.poId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.qty = const Value.absent(),
    this.receivedQty = const Value.absent(),
    this.damagedQty = const Value.absent(),
    this.unitCost = const Value.absent(),
    this.lineTotal = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.taxCode = const Value.absent(),
    this.receivedDate = const Value.absent(),
    this.billingUnit = const Value.absent(),
  });
  PurchaseOrderItemsCompanion.insert({
    this.id = const Value.absent(),
    this.poId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.qty = const Value.absent(),
    this.receivedQty = const Value.absent(),
    this.damagedQty = const Value.absent(),
    this.unitCost = const Value.absent(),
    this.lineTotal = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.taxCode = const Value.absent(),
    this.receivedDate = const Value.absent(),
    this.billingUnit = const Value.absent(),
  });
  static Insertable<PurchaseOrderItem> custom({
    Expression<int>? id,
    Expression<int>? poId,
    Expression<int>? itemId,
    Expression<int>? qty,
    Expression<int>? receivedQty,
    Expression<int>? damagedQty,
    Expression<double>? unitCost,
    Expression<double>? lineTotal,
    Expression<double>? taxRate,
    Expression<double>? taxAmount,
    Expression<String>? taxCode,
    Expression<String>? receivedDate,
    Expression<String>? billingUnit,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (poId != null) 'poId': poId,
      if (itemId != null) 'itemId': itemId,
      if (qty != null) 'qty': qty,
      if (receivedQty != null) 'receivedQty': receivedQty,
      if (damagedQty != null) 'damagedQty': damagedQty,
      if (unitCost != null) 'unitCost': unitCost,
      if (lineTotal != null) 'lineTotal': lineTotal,
      if (taxRate != null) 'taxRate': taxRate,
      if (taxAmount != null) 'taxAmount': taxAmount,
      if (taxCode != null) 'taxCode': taxCode,
      if (receivedDate != null) 'receivedDate': receivedDate,
      if (billingUnit != null) 'billingUnit': billingUnit,
    });
  }

  PurchaseOrderItemsCompanion copyWith(
      {Value<int>? id,
      Value<int?>? poId,
      Value<int?>? itemId,
      Value<int?>? qty,
      Value<int?>? receivedQty,
      Value<int?>? damagedQty,
      Value<double?>? unitCost,
      Value<double?>? lineTotal,
      Value<double?>? taxRate,
      Value<double?>? taxAmount,
      Value<String?>? taxCode,
      Value<String?>? receivedDate,
      Value<String?>? billingUnit}) {
    return PurchaseOrderItemsCompanion(
      id: id ?? this.id,
      poId: poId ?? this.poId,
      itemId: itemId ?? this.itemId,
      qty: qty ?? this.qty,
      receivedQty: receivedQty ?? this.receivedQty,
      damagedQty: damagedQty ?? this.damagedQty,
      unitCost: unitCost ?? this.unitCost,
      lineTotal: lineTotal ?? this.lineTotal,
      taxRate: taxRate ?? this.taxRate,
      taxAmount: taxAmount ?? this.taxAmount,
      taxCode: taxCode ?? this.taxCode,
      receivedDate: receivedDate ?? this.receivedDate,
      billingUnit: billingUnit ?? this.billingUnit,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (poId.present) {
      map['poId'] = Variable<int>(poId.value);
    }
    if (itemId.present) {
      map['itemId'] = Variable<int>(itemId.value);
    }
    if (qty.present) {
      map['qty'] = Variable<int>(qty.value);
    }
    if (receivedQty.present) {
      map['receivedQty'] = Variable<int>(receivedQty.value);
    }
    if (damagedQty.present) {
      map['damagedQty'] = Variable<int>(damagedQty.value);
    }
    if (unitCost.present) {
      map['unitCost'] = Variable<double>(unitCost.value);
    }
    if (lineTotal.present) {
      map['lineTotal'] = Variable<double>(lineTotal.value);
    }
    if (taxRate.present) {
      map['taxRate'] = Variable<double>(taxRate.value);
    }
    if (taxAmount.present) {
      map['taxAmount'] = Variable<double>(taxAmount.value);
    }
    if (taxCode.present) {
      map['taxCode'] = Variable<String>(taxCode.value);
    }
    if (receivedDate.present) {
      map['receivedDate'] = Variable<String>(receivedDate.value);
    }
    if (billingUnit.present) {
      map['billingUnit'] = Variable<String>(billingUnit.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseOrderItemsCompanion(')
          ..write('id: $id, ')
          ..write('poId: $poId, ')
          ..write('itemId: $itemId, ')
          ..write('qty: $qty, ')
          ..write('receivedQty: $receivedQty, ')
          ..write('damagedQty: $damagedQty, ')
          ..write('unitCost: $unitCost, ')
          ..write('lineTotal: $lineTotal, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('taxCode: $taxCode, ')
          ..write('receivedDate: $receivedDate, ')
          ..write('billingUnit: $billingUnit')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entityType', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<int> entityId = GeneratedColumn<int>(
      'entityId', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _attachmentUuidMeta =
      const VerificationMeta('attachmentUuid');
  @override
  late final GeneratedColumn<String> attachmentUuid = GeneratedColumn<String>(
      'attachmentUuid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _storedRelPathMeta =
      const VerificationMeta('storedRelPath');
  @override
  late final GeneratedColumn<String> storedRelPath = GeneratedColumn<String>(
      'storedRelPath', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _originalNameMeta =
      const VerificationMeta('originalName');
  @override
  late final GeneratedColumn<String> originalName = GeneratedColumn<String>(
      'originalName', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _mimeTypeMeta =
      const VerificationMeta('mimeType');
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
      'mimeType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _byteSizeMeta =
      const VerificationMeta('byteSize');
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
      'byteSize', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
      'sha256', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'createdAt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entityType,
        entityId,
        attachmentUuid,
        storedRelPath,
        originalName,
        mimeType,
        byteSize,
        sha256,
        notes,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(Insertable<Attachment> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entityType')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entityType']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entityId')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entityId']!, _entityIdMeta));
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('attachmentUuid')) {
      context.handle(
          _attachmentUuidMeta,
          attachmentUuid.isAcceptableOrUnknown(
              data['attachmentUuid']!, _attachmentUuidMeta));
    } else if (isInserting) {
      context.missing(_attachmentUuidMeta);
    }
    if (data.containsKey('storedRelPath')) {
      context.handle(
          _storedRelPathMeta,
          storedRelPath.isAcceptableOrUnknown(
              data['storedRelPath']!, _storedRelPathMeta));
    } else if (isInserting) {
      context.missing(_storedRelPathMeta);
    }
    if (data.containsKey('originalName')) {
      context.handle(
          _originalNameMeta,
          originalName.isAcceptableOrUnknown(
              data['originalName']!, _originalNameMeta));
    } else if (isInserting) {
      context.missing(_originalNameMeta);
    }
    if (data.containsKey('mimeType')) {
      context.handle(_mimeTypeMeta,
          mimeType.isAcceptableOrUnknown(data['mimeType']!, _mimeTypeMeta));
    }
    if (data.containsKey('byteSize')) {
      context.handle(_byteSizeMeta,
          byteSize.isAcceptableOrUnknown(data['byteSize']!, _byteSizeMeta));
    }
    if (data.containsKey('sha256')) {
      context.handle(_sha256Meta,
          sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('createdAt')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entityType'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}entityId'])!,
      attachmentUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}attachmentUuid'])!,
      storedRelPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}storedRelPath'])!,
      originalName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}originalName'])!,
      mimeType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mimeType']),
      byteSize: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}byteSize']),
      sha256: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sha256']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}createdAt'])!,
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final int id;
  final String entityType;
  final int entityId;
  final String attachmentUuid;
  final String storedRelPath;
  final String originalName;
  final String? mimeType;
  final int? byteSize;
  final String? sha256;
  final String? notes;
  final String createdAt;
  const Attachment(
      {required this.id,
      required this.entityType,
      required this.entityId,
      required this.attachmentUuid,
      required this.storedRelPath,
      required this.originalName,
      this.mimeType,
      this.byteSize,
      this.sha256,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entityType'] = Variable<String>(entityType);
    map['entityId'] = Variable<int>(entityId);
    map['attachmentUuid'] = Variable<String>(attachmentUuid);
    map['storedRelPath'] = Variable<String>(storedRelPath);
    map['originalName'] = Variable<String>(originalName);
    if (!nullToAbsent || mimeType != null) {
      map['mimeType'] = Variable<String>(mimeType);
    }
    if (!nullToAbsent || byteSize != null) {
      map['byteSize'] = Variable<int>(byteSize);
    }
    if (!nullToAbsent || sha256 != null) {
      map['sha256'] = Variable<String>(sha256);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['createdAt'] = Variable<String>(createdAt);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: Value(entityId),
      attachmentUuid: Value(attachmentUuid),
      storedRelPath: Value(storedRelPath),
      originalName: Value(originalName),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      byteSize: byteSize == null && nullToAbsent
          ? const Value.absent()
          : Value(byteSize),
      sha256:
          sha256 == null && nullToAbsent ? const Value.absent() : Value(sha256),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory Attachment.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<int>(json['entityId']),
      attachmentUuid: serializer.fromJson<String>(json['attachmentUuid']),
      storedRelPath: serializer.fromJson<String>(json['storedRelPath']),
      originalName: serializer.fromJson<String>(json['originalName']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      byteSize: serializer.fromJson<int?>(json['byteSize']),
      sha256: serializer.fromJson<String?>(json['sha256']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<int>(entityId),
      'attachmentUuid': serializer.toJson<String>(attachmentUuid),
      'storedRelPath': serializer.toJson<String>(storedRelPath),
      'originalName': serializer.toJson<String>(originalName),
      'mimeType': serializer.toJson<String?>(mimeType),
      'byteSize': serializer.toJson<int?>(byteSize),
      'sha256': serializer.toJson<String?>(sha256),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  Attachment copyWith(
          {int? id,
          String? entityType,
          int? entityId,
          String? attachmentUuid,
          String? storedRelPath,
          String? originalName,
          Value<String?> mimeType = const Value.absent(),
          Value<int?> byteSize = const Value.absent(),
          Value<String?> sha256 = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          String? createdAt}) =>
      Attachment(
        id: id ?? this.id,
        entityType: entityType ?? this.entityType,
        entityId: entityId ?? this.entityId,
        attachmentUuid: attachmentUuid ?? this.attachmentUuid,
        storedRelPath: storedRelPath ?? this.storedRelPath,
        originalName: originalName ?? this.originalName,
        mimeType: mimeType.present ? mimeType.value : this.mimeType,
        byteSize: byteSize.present ? byteSize.value : this.byteSize,
        sha256: sha256.present ? sha256.value : this.sha256,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      attachmentUuid: data.attachmentUuid.present
          ? data.attachmentUuid.value
          : this.attachmentUuid,
      storedRelPath: data.storedRelPath.present
          ? data.storedRelPath.value
          : this.storedRelPath,
      originalName: data.originalName.present
          ? data.originalName.value
          : this.originalName,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('attachmentUuid: $attachmentUuid, ')
          ..write('storedRelPath: $storedRelPath, ')
          ..write('originalName: $originalName, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('sha256: $sha256, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      entityType,
      entityId,
      attachmentUuid,
      storedRelPath,
      originalName,
      mimeType,
      byteSize,
      sha256,
      notes,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.attachmentUuid == this.attachmentUuid &&
          other.storedRelPath == this.storedRelPath &&
          other.originalName == this.originalName &&
          other.mimeType == this.mimeType &&
          other.byteSize == this.byteSize &&
          other.sha256 == this.sha256 &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<int> id;
  final Value<String> entityType;
  final Value<int> entityId;
  final Value<String> attachmentUuid;
  final Value<String> storedRelPath;
  final Value<String> originalName;
  final Value<String?> mimeType;
  final Value<int?> byteSize;
  final Value<String?> sha256;
  final Value<String?> notes;
  final Value<String> createdAt;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.attachmentUuid = const Value.absent(),
    this.storedRelPath = const Value.absent(),
    this.originalName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    this.id = const Value.absent(),
    required String entityType,
    required int entityId,
    required String attachmentUuid,
    required String storedRelPath,
    required String originalName,
    this.mimeType = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
  })  : entityType = Value(entityType),
        entityId = Value(entityId),
        attachmentUuid = Value(attachmentUuid),
        storedRelPath = Value(storedRelPath),
        originalName = Value(originalName),
        createdAt = Value(createdAt);
  static Insertable<Attachment> custom({
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<int>? entityId,
    Expression<String>? attachmentUuid,
    Expression<String>? storedRelPath,
    Expression<String>? originalName,
    Expression<String>? mimeType,
    Expression<int>? byteSize,
    Expression<String>? sha256,
    Expression<String>? notes,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entityType': entityType,
      if (entityId != null) 'entityId': entityId,
      if (attachmentUuid != null) 'attachmentUuid': attachmentUuid,
      if (storedRelPath != null) 'storedRelPath': storedRelPath,
      if (originalName != null) 'originalName': originalName,
      if (mimeType != null) 'mimeType': mimeType,
      if (byteSize != null) 'byteSize': byteSize,
      if (sha256 != null) 'sha256': sha256,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'createdAt': createdAt,
    });
  }

  AttachmentsCompanion copyWith(
      {Value<int>? id,
      Value<String>? entityType,
      Value<int>? entityId,
      Value<String>? attachmentUuid,
      Value<String>? storedRelPath,
      Value<String>? originalName,
      Value<String?>? mimeType,
      Value<int?>? byteSize,
      Value<String?>? sha256,
      Value<String?>? notes,
      Value<String>? createdAt}) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      attachmentUuid: attachmentUuid ?? this.attachmentUuid,
      storedRelPath: storedRelPath ?? this.storedRelPath,
      originalName: originalName ?? this.originalName,
      mimeType: mimeType ?? this.mimeType,
      byteSize: byteSize ?? this.byteSize,
      sha256: sha256 ?? this.sha256,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityType.present) {
      map['entityType'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entityId'] = Variable<int>(entityId.value);
    }
    if (attachmentUuid.present) {
      map['attachmentUuid'] = Variable<String>(attachmentUuid.value);
    }
    if (storedRelPath.present) {
      map['storedRelPath'] = Variable<String>(storedRelPath.value);
    }
    if (originalName.present) {
      map['originalName'] = Variable<String>(originalName.value);
    }
    if (mimeType.present) {
      map['mimeType'] = Variable<String>(mimeType.value);
    }
    if (byteSize.present) {
      map['byteSize'] = Variable<int>(byteSize.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('attachmentUuid: $attachmentUuid, ')
          ..write('storedRelPath: $storedRelPath, ')
          ..write('originalName: $originalName, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('sha256: $sha256, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceLogsTable extends MaintenanceLogs
    with TableInfo<$MaintenanceLogsTable, MaintenanceLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
      'itemId', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES items (id) ON DELETE CASCADE'));
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<double> cost = GeneratedColumn<double>(
      'cost', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _logDateMeta =
      const VerificationMeta('logDate');
  @override
  late final GeneratedColumn<String> logDate = GeneratedColumn<String>(
      'logDate', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, itemId, description, cost, logDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_logs';
  @override
  VerificationContext validateIntegrity(Insertable<MaintenanceLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('itemId')) {
      context.handle(_itemIdMeta,
          itemId.isAcceptableOrUnknown(data['itemId']!, _itemIdMeta));
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
          _costMeta, cost.isAcceptableOrUnknown(data['cost']!, _costMeta));
    } else if (isInserting) {
      context.missing(_costMeta);
    }
    if (data.containsKey('logDate')) {
      context.handle(_logDateMeta,
          logDate.isAcceptableOrUnknown(data['logDate']!, _logDateMeta));
    } else if (isInserting) {
      context.missing(_logDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenanceLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      itemId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}itemId'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      cost: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}cost'])!,
      logDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}logDate'])!,
    );
  }

  @override
  $MaintenanceLogsTable createAlias(String alias) {
    return $MaintenanceLogsTable(attachedDatabase, alias);
  }
}

class MaintenanceLog extends DataClass implements Insertable<MaintenanceLog> {
  final int id;
  final int itemId;
  final String description;
  final double cost;
  final String logDate;
  const MaintenanceLog(
      {required this.id,
      required this.itemId,
      required this.description,
      required this.cost,
      required this.logDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['itemId'] = Variable<int>(itemId);
    map['description'] = Variable<String>(description);
    map['cost'] = Variable<double>(cost);
    map['logDate'] = Variable<String>(logDate);
    return map;
  }

  MaintenanceLogsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceLogsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      description: Value(description),
      cost: Value(cost),
      logDate: Value(logDate),
    );
  }

  factory MaintenanceLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceLog(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<int>(json['itemId']),
      description: serializer.fromJson<String>(json['description']),
      cost: serializer.fromJson<double>(json['cost']),
      logDate: serializer.fromJson<String>(json['logDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<int>(itemId),
      'description': serializer.toJson<String>(description),
      'cost': serializer.toJson<double>(cost),
      'logDate': serializer.toJson<String>(logDate),
    };
  }

  MaintenanceLog copyWith(
          {int? id,
          int? itemId,
          String? description,
          double? cost,
          String? logDate}) =>
      MaintenanceLog(
        id: id ?? this.id,
        itemId: itemId ?? this.itemId,
        description: description ?? this.description,
        cost: cost ?? this.cost,
        logDate: logDate ?? this.logDate,
      );
  MaintenanceLog copyWithCompanion(MaintenanceLogsCompanion data) {
    return MaintenanceLog(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      description:
          data.description.present ? data.description.value : this.description,
      cost: data.cost.present ? data.cost.value : this.cost,
      logDate: data.logDate.present ? data.logDate.value : this.logDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceLog(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('description: $description, ')
          ..write('cost: $cost, ')
          ..write('logDate: $logDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, itemId, description, cost, logDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceLog &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.description == this.description &&
          other.cost == this.cost &&
          other.logDate == this.logDate);
}

class MaintenanceLogsCompanion extends UpdateCompanion<MaintenanceLog> {
  final Value<int> id;
  final Value<int> itemId;
  final Value<String> description;
  final Value<double> cost;
  final Value<String> logDate;
  const MaintenanceLogsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.description = const Value.absent(),
    this.cost = const Value.absent(),
    this.logDate = const Value.absent(),
  });
  MaintenanceLogsCompanion.insert({
    this.id = const Value.absent(),
    required int itemId,
    required String description,
    required double cost,
    required String logDate,
  })  : itemId = Value(itemId),
        description = Value(description),
        cost = Value(cost),
        logDate = Value(logDate);
  static Insertable<MaintenanceLog> custom({
    Expression<int>? id,
    Expression<int>? itemId,
    Expression<String>? description,
    Expression<double>? cost,
    Expression<String>? logDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'itemId': itemId,
      if (description != null) 'description': description,
      if (cost != null) 'cost': cost,
      if (logDate != null) 'logDate': logDate,
    });
  }

  MaintenanceLogsCompanion copyWith(
      {Value<int>? id,
      Value<int>? itemId,
      Value<String>? description,
      Value<double>? cost,
      Value<String>? logDate}) {
    return MaintenanceLogsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      description: description ?? this.description,
      cost: cost ?? this.cost,
      logDate: logDate ?? this.logDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['itemId'] = Variable<int>(itemId.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (cost.present) {
      map['cost'] = Variable<double>(cost.value);
    }
    if (logDate.present) {
      map['logDate'] = Variable<String>(logDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceLogsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('description: $description, ')
          ..write('cost: $cost, ')
          ..write('logDate: $logDate')
          ..write(')'))
        .toString();
  }
}

class $CreditDebitNotesTable extends CreditDebitNotes
    with TableInfo<$CreditDebitNotesTable, CreditDebitNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditDebitNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _noteNumberMeta =
      const VerificationMeta('noteNumber');
  @override
  late final GeneratedColumn<String> noteNumber = GeneratedColumn<String>(
      'noteNumber', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _sideMeta = const VerificationMeta('side');
  @override
  late final GeneratedColumn<String> side = GeneratedColumn<String>(
      'side', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('AR'));
  static const VerificationMeta _sourceDocTypeMeta =
      const VerificationMeta('sourceDocType');
  @override
  late final GeneratedColumn<String> sourceDocType = GeneratedColumn<String>(
      'sourceDocType', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('order'));
  static const VerificationMeta _sourceDocIdMeta =
      const VerificationMeta('sourceDocId');
  @override
  late final GeneratedColumn<int> sourceDocId = GeneratedColumn<int>(
      'sourceDocId', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _partyIdMeta =
      const VerificationMeta('partyId');
  @override
  late final GeneratedColumn<int> partyId = GeneratedColumn<int>(
      'partyId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _partyNameMeta =
      const VerificationMeta('partyName');
  @override
  late final GeneratedColumn<String> partyName = GeneratedColumn<String>(
      'partyName', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _issueDateMeta =
      const VerificationMeta('issueDate');
  @override
  late final GeneratedColumn<String> issueDate = GeneratedColumn<String>(
      'issueDate', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('issued'));
  static const VerificationMeta _externalRefNoMeta =
      const VerificationMeta('externalRefNo');
  @override
  late final GeneratedColumn<String> externalRefNo = GeneratedColumn<String>(
      'externalRefNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _reasonCodeMeta =
      const VerificationMeta('reasonCode');
  @override
  late final GeneratedColumn<String> reasonCode = GeneratedColumn<String>(
      'reasonCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Other'));
  static const VerificationMeta _affectsTaxMeta =
      const VerificationMeta('affectsTax');
  @override
  late final GeneratedColumn<int> affectsTax = GeneratedColumn<int>(
      'affectsTax', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _subtotalMeta =
      const VerificationMeta('subtotal');
  @override
  late final GeneratedColumn<double> subtotal = GeneratedColumn<double>(
      'subtotal', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxRateMeta =
      const VerificationMeta('taxRate');
  @override
  late final GeneratedColumn<double> taxRate = GeneratedColumn<double>(
      'taxRate', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxAmountMeta =
      const VerificationMeta('taxAmount');
  @override
  late final GeneratedColumn<double> taxAmount = GeneratedColumn<double>(
      'taxAmount', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _grandTotalMeta =
      const VerificationMeta('grandTotal');
  @override
  late final GeneratedColumn<double> grandTotal = GeneratedColumn<double>(
      'grandTotal', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _refundedAmountMeta =
      const VerificationMeta('refundedAmount');
  @override
  late final GeneratedColumn<double> refundedAmount = GeneratedColumn<double>(
      'refundedAmount', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _voidedAtMeta =
      const VerificationMeta('voidedAt');
  @override
  late final GeneratedColumn<String> voidedAt = GeneratedColumn<String>(
      'voidedAt', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        noteNumber,
        side,
        sourceDocType,
        sourceDocId,
        partyId,
        partyName,
        issueDate,
        status,
        externalRefNo,
        reasonCode,
        affectsTax,
        subtotal,
        taxRate,
        taxAmount,
        grandTotal,
        refundedAmount,
        notes,
        voidedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit_debit_notes';
  @override
  VerificationContext validateIntegrity(Insertable<CreditDebitNote> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('noteNumber')) {
      context.handle(
          _noteNumberMeta,
          noteNumber.isAcceptableOrUnknown(
              data['noteNumber']!, _noteNumberMeta));
    }
    if (data.containsKey('side')) {
      context.handle(
          _sideMeta, side.isAcceptableOrUnknown(data['side']!, _sideMeta));
    }
    if (data.containsKey('sourceDocType')) {
      context.handle(
          _sourceDocTypeMeta,
          sourceDocType.isAcceptableOrUnknown(
              data['sourceDocType']!, _sourceDocTypeMeta));
    }
    if (data.containsKey('sourceDocId')) {
      context.handle(
          _sourceDocIdMeta,
          sourceDocId.isAcceptableOrUnknown(
              data['sourceDocId']!, _sourceDocIdMeta));
    } else if (isInserting) {
      context.missing(_sourceDocIdMeta);
    }
    if (data.containsKey('partyId')) {
      context.handle(_partyIdMeta,
          partyId.isAcceptableOrUnknown(data['partyId']!, _partyIdMeta));
    }
    if (data.containsKey('partyName')) {
      context.handle(_partyNameMeta,
          partyName.isAcceptableOrUnknown(data['partyName']!, _partyNameMeta));
    }
    if (data.containsKey('issueDate')) {
      context.handle(_issueDateMeta,
          issueDate.isAcceptableOrUnknown(data['issueDate']!, _issueDateMeta));
    } else if (isInserting) {
      context.missing(_issueDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('externalRefNo')) {
      context.handle(
          _externalRefNoMeta,
          externalRefNo.isAcceptableOrUnknown(
              data['externalRefNo']!, _externalRefNoMeta));
    }
    if (data.containsKey('reasonCode')) {
      context.handle(
          _reasonCodeMeta,
          reasonCode.isAcceptableOrUnknown(
              data['reasonCode']!, _reasonCodeMeta));
    }
    if (data.containsKey('affectsTax')) {
      context.handle(
          _affectsTaxMeta,
          affectsTax.isAcceptableOrUnknown(
              data['affectsTax']!, _affectsTaxMeta));
    }
    if (data.containsKey('subtotal')) {
      context.handle(_subtotalMeta,
          subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta));
    }
    if (data.containsKey('taxRate')) {
      context.handle(_taxRateMeta,
          taxRate.isAcceptableOrUnknown(data['taxRate']!, _taxRateMeta));
    }
    if (data.containsKey('taxAmount')) {
      context.handle(_taxAmountMeta,
          taxAmount.isAcceptableOrUnknown(data['taxAmount']!, _taxAmountMeta));
    }
    if (data.containsKey('grandTotal')) {
      context.handle(
          _grandTotalMeta,
          grandTotal.isAcceptableOrUnknown(
              data['grandTotal']!, _grandTotalMeta));
    }
    if (data.containsKey('refundedAmount')) {
      context.handle(
          _refundedAmountMeta,
          refundedAmount.isAcceptableOrUnknown(
              data['refundedAmount']!, _refundedAmountMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('voidedAt')) {
      context.handle(_voidedAtMeta,
          voidedAt.isAcceptableOrUnknown(data['voidedAt']!, _voidedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CreditDebitNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditDebitNote(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      noteNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}noteNumber']),
      side: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}side'])!,
      sourceDocType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sourceDocType'])!,
      sourceDocId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sourceDocId'])!,
      partyId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}partyId']),
      partyName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}partyName']),
      issueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}issueDate'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      externalRefNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}externalRefNo']),
      reasonCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reasonCode']),
      affectsTax: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}affectsTax']),
      subtotal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}subtotal'])!,
      taxRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}taxRate']),
      taxAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}taxAmount']),
      grandTotal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}grandTotal'])!,
      refundedAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}refundedAmount']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      voidedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}voidedAt']),
    );
  }

  @override
  $CreditDebitNotesTable createAlias(String alias) {
    return $CreditDebitNotesTable(attachedDatabase, alias);
  }
}

class CreditDebitNote extends DataClass implements Insertable<CreditDebitNote> {
  final int id;
  final String? noteNumber;
  final String side;
  final String sourceDocType;
  final int sourceDocId;
  final int? partyId;
  final String? partyName;
  final String issueDate;
  final String status;
  final String? externalRefNo;
  final String? reasonCode;
  final int? affectsTax;
  final double subtotal;
  final double? taxRate;
  final double? taxAmount;
  final double grandTotal;
  final double? refundedAmount;
  final String? notes;
  final String? voidedAt;
  const CreditDebitNote(
      {required this.id,
      this.noteNumber,
      required this.side,
      required this.sourceDocType,
      required this.sourceDocId,
      this.partyId,
      this.partyName,
      required this.issueDate,
      required this.status,
      this.externalRefNo,
      this.reasonCode,
      this.affectsTax,
      required this.subtotal,
      this.taxRate,
      this.taxAmount,
      required this.grandTotal,
      this.refundedAmount,
      this.notes,
      this.voidedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || noteNumber != null) {
      map['noteNumber'] = Variable<String>(noteNumber);
    }
    map['side'] = Variable<String>(side);
    map['sourceDocType'] = Variable<String>(sourceDocType);
    map['sourceDocId'] = Variable<int>(sourceDocId);
    if (!nullToAbsent || partyId != null) {
      map['partyId'] = Variable<int>(partyId);
    }
    if (!nullToAbsent || partyName != null) {
      map['partyName'] = Variable<String>(partyName);
    }
    map['issueDate'] = Variable<String>(issueDate);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || externalRefNo != null) {
      map['externalRefNo'] = Variable<String>(externalRefNo);
    }
    if (!nullToAbsent || reasonCode != null) {
      map['reasonCode'] = Variable<String>(reasonCode);
    }
    if (!nullToAbsent || affectsTax != null) {
      map['affectsTax'] = Variable<int>(affectsTax);
    }
    map['subtotal'] = Variable<double>(subtotal);
    if (!nullToAbsent || taxRate != null) {
      map['taxRate'] = Variable<double>(taxRate);
    }
    if (!nullToAbsent || taxAmount != null) {
      map['taxAmount'] = Variable<double>(taxAmount);
    }
    map['grandTotal'] = Variable<double>(grandTotal);
    if (!nullToAbsent || refundedAmount != null) {
      map['refundedAmount'] = Variable<double>(refundedAmount);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || voidedAt != null) {
      map['voidedAt'] = Variable<String>(voidedAt);
    }
    return map;
  }

  CreditDebitNotesCompanion toCompanion(bool nullToAbsent) {
    return CreditDebitNotesCompanion(
      id: Value(id),
      noteNumber: noteNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(noteNumber),
      side: Value(side),
      sourceDocType: Value(sourceDocType),
      sourceDocId: Value(sourceDocId),
      partyId: partyId == null && nullToAbsent
          ? const Value.absent()
          : Value(partyId),
      partyName: partyName == null && nullToAbsent
          ? const Value.absent()
          : Value(partyName),
      issueDate: Value(issueDate),
      status: Value(status),
      externalRefNo: externalRefNo == null && nullToAbsent
          ? const Value.absent()
          : Value(externalRefNo),
      reasonCode: reasonCode == null && nullToAbsent
          ? const Value.absent()
          : Value(reasonCode),
      affectsTax: affectsTax == null && nullToAbsent
          ? const Value.absent()
          : Value(affectsTax),
      subtotal: Value(subtotal),
      taxRate: taxRate == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRate),
      taxAmount: taxAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(taxAmount),
      grandTotal: Value(grandTotal),
      refundedAmount: refundedAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(refundedAmount),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      voidedAt: voidedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(voidedAt),
    );
  }

  factory CreditDebitNote.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditDebitNote(
      id: serializer.fromJson<int>(json['id']),
      noteNumber: serializer.fromJson<String?>(json['noteNumber']),
      side: serializer.fromJson<String>(json['side']),
      sourceDocType: serializer.fromJson<String>(json['sourceDocType']),
      sourceDocId: serializer.fromJson<int>(json['sourceDocId']),
      partyId: serializer.fromJson<int?>(json['partyId']),
      partyName: serializer.fromJson<String?>(json['partyName']),
      issueDate: serializer.fromJson<String>(json['issueDate']),
      status: serializer.fromJson<String>(json['status']),
      externalRefNo: serializer.fromJson<String?>(json['externalRefNo']),
      reasonCode: serializer.fromJson<String?>(json['reasonCode']),
      affectsTax: serializer.fromJson<int?>(json['affectsTax']),
      subtotal: serializer.fromJson<double>(json['subtotal']),
      taxRate: serializer.fromJson<double?>(json['taxRate']),
      taxAmount: serializer.fromJson<double?>(json['taxAmount']),
      grandTotal: serializer.fromJson<double>(json['grandTotal']),
      refundedAmount: serializer.fromJson<double?>(json['refundedAmount']),
      notes: serializer.fromJson<String?>(json['notes']),
      voidedAt: serializer.fromJson<String?>(json['voidedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'noteNumber': serializer.toJson<String?>(noteNumber),
      'side': serializer.toJson<String>(side),
      'sourceDocType': serializer.toJson<String>(sourceDocType),
      'sourceDocId': serializer.toJson<int>(sourceDocId),
      'partyId': serializer.toJson<int?>(partyId),
      'partyName': serializer.toJson<String?>(partyName),
      'issueDate': serializer.toJson<String>(issueDate),
      'status': serializer.toJson<String>(status),
      'externalRefNo': serializer.toJson<String?>(externalRefNo),
      'reasonCode': serializer.toJson<String?>(reasonCode),
      'affectsTax': serializer.toJson<int?>(affectsTax),
      'subtotal': serializer.toJson<double>(subtotal),
      'taxRate': serializer.toJson<double?>(taxRate),
      'taxAmount': serializer.toJson<double?>(taxAmount),
      'grandTotal': serializer.toJson<double>(grandTotal),
      'refundedAmount': serializer.toJson<double?>(refundedAmount),
      'notes': serializer.toJson<String?>(notes),
      'voidedAt': serializer.toJson<String?>(voidedAt),
    };
  }

  CreditDebitNote copyWith(
          {int? id,
          Value<String?> noteNumber = const Value.absent(),
          String? side,
          String? sourceDocType,
          int? sourceDocId,
          Value<int?> partyId = const Value.absent(),
          Value<String?> partyName = const Value.absent(),
          String? issueDate,
          String? status,
          Value<String?> externalRefNo = const Value.absent(),
          Value<String?> reasonCode = const Value.absent(),
          Value<int?> affectsTax = const Value.absent(),
          double? subtotal,
          Value<double?> taxRate = const Value.absent(),
          Value<double?> taxAmount = const Value.absent(),
          double? grandTotal,
          Value<double?> refundedAmount = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<String?> voidedAt = const Value.absent()}) =>
      CreditDebitNote(
        id: id ?? this.id,
        noteNumber: noteNumber.present ? noteNumber.value : this.noteNumber,
        side: side ?? this.side,
        sourceDocType: sourceDocType ?? this.sourceDocType,
        sourceDocId: sourceDocId ?? this.sourceDocId,
        partyId: partyId.present ? partyId.value : this.partyId,
        partyName: partyName.present ? partyName.value : this.partyName,
        issueDate: issueDate ?? this.issueDate,
        status: status ?? this.status,
        externalRefNo:
            externalRefNo.present ? externalRefNo.value : this.externalRefNo,
        reasonCode: reasonCode.present ? reasonCode.value : this.reasonCode,
        affectsTax: affectsTax.present ? affectsTax.value : this.affectsTax,
        subtotal: subtotal ?? this.subtotal,
        taxRate: taxRate.present ? taxRate.value : this.taxRate,
        taxAmount: taxAmount.present ? taxAmount.value : this.taxAmount,
        grandTotal: grandTotal ?? this.grandTotal,
        refundedAmount:
            refundedAmount.present ? refundedAmount.value : this.refundedAmount,
        notes: notes.present ? notes.value : this.notes,
        voidedAt: voidedAt.present ? voidedAt.value : this.voidedAt,
      );
  CreditDebitNote copyWithCompanion(CreditDebitNotesCompanion data) {
    return CreditDebitNote(
      id: data.id.present ? data.id.value : this.id,
      noteNumber:
          data.noteNumber.present ? data.noteNumber.value : this.noteNumber,
      side: data.side.present ? data.side.value : this.side,
      sourceDocType: data.sourceDocType.present
          ? data.sourceDocType.value
          : this.sourceDocType,
      sourceDocId:
          data.sourceDocId.present ? data.sourceDocId.value : this.sourceDocId,
      partyId: data.partyId.present ? data.partyId.value : this.partyId,
      partyName: data.partyName.present ? data.partyName.value : this.partyName,
      issueDate: data.issueDate.present ? data.issueDate.value : this.issueDate,
      status: data.status.present ? data.status.value : this.status,
      externalRefNo: data.externalRefNo.present
          ? data.externalRefNo.value
          : this.externalRefNo,
      reasonCode:
          data.reasonCode.present ? data.reasonCode.value : this.reasonCode,
      affectsTax:
          data.affectsTax.present ? data.affectsTax.value : this.affectsTax,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      taxRate: data.taxRate.present ? data.taxRate.value : this.taxRate,
      taxAmount: data.taxAmount.present ? data.taxAmount.value : this.taxAmount,
      grandTotal:
          data.grandTotal.present ? data.grandTotal.value : this.grandTotal,
      refundedAmount: data.refundedAmount.present
          ? data.refundedAmount.value
          : this.refundedAmount,
      notes: data.notes.present ? data.notes.value : this.notes,
      voidedAt: data.voidedAt.present ? data.voidedAt.value : this.voidedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditDebitNote(')
          ..write('id: $id, ')
          ..write('noteNumber: $noteNumber, ')
          ..write('side: $side, ')
          ..write('sourceDocType: $sourceDocType, ')
          ..write('sourceDocId: $sourceDocId, ')
          ..write('partyId: $partyId, ')
          ..write('partyName: $partyName, ')
          ..write('issueDate: $issueDate, ')
          ..write('status: $status, ')
          ..write('externalRefNo: $externalRefNo, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('affectsTax: $affectsTax, ')
          ..write('subtotal: $subtotal, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('grandTotal: $grandTotal, ')
          ..write('refundedAmount: $refundedAmount, ')
          ..write('notes: $notes, ')
          ..write('voidedAt: $voidedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      noteNumber,
      side,
      sourceDocType,
      sourceDocId,
      partyId,
      partyName,
      issueDate,
      status,
      externalRefNo,
      reasonCode,
      affectsTax,
      subtotal,
      taxRate,
      taxAmount,
      grandTotal,
      refundedAmount,
      notes,
      voidedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditDebitNote &&
          other.id == this.id &&
          other.noteNumber == this.noteNumber &&
          other.side == this.side &&
          other.sourceDocType == this.sourceDocType &&
          other.sourceDocId == this.sourceDocId &&
          other.partyId == this.partyId &&
          other.partyName == this.partyName &&
          other.issueDate == this.issueDate &&
          other.status == this.status &&
          other.externalRefNo == this.externalRefNo &&
          other.reasonCode == this.reasonCode &&
          other.affectsTax == this.affectsTax &&
          other.subtotal == this.subtotal &&
          other.taxRate == this.taxRate &&
          other.taxAmount == this.taxAmount &&
          other.grandTotal == this.grandTotal &&
          other.refundedAmount == this.refundedAmount &&
          other.notes == this.notes &&
          other.voidedAt == this.voidedAt);
}

class CreditDebitNotesCompanion extends UpdateCompanion<CreditDebitNote> {
  final Value<int> id;
  final Value<String?> noteNumber;
  final Value<String> side;
  final Value<String> sourceDocType;
  final Value<int> sourceDocId;
  final Value<int?> partyId;
  final Value<String?> partyName;
  final Value<String> issueDate;
  final Value<String> status;
  final Value<String?> externalRefNo;
  final Value<String?> reasonCode;
  final Value<int?> affectsTax;
  final Value<double> subtotal;
  final Value<double?> taxRate;
  final Value<double?> taxAmount;
  final Value<double> grandTotal;
  final Value<double?> refundedAmount;
  final Value<String?> notes;
  final Value<String?> voidedAt;
  const CreditDebitNotesCompanion({
    this.id = const Value.absent(),
    this.noteNumber = const Value.absent(),
    this.side = const Value.absent(),
    this.sourceDocType = const Value.absent(),
    this.sourceDocId = const Value.absent(),
    this.partyId = const Value.absent(),
    this.partyName = const Value.absent(),
    this.issueDate = const Value.absent(),
    this.status = const Value.absent(),
    this.externalRefNo = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.affectsTax = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.grandTotal = const Value.absent(),
    this.refundedAmount = const Value.absent(),
    this.notes = const Value.absent(),
    this.voidedAt = const Value.absent(),
  });
  CreditDebitNotesCompanion.insert({
    this.id = const Value.absent(),
    this.noteNumber = const Value.absent(),
    this.side = const Value.absent(),
    this.sourceDocType = const Value.absent(),
    required int sourceDocId,
    this.partyId = const Value.absent(),
    this.partyName = const Value.absent(),
    required String issueDate,
    this.status = const Value.absent(),
    this.externalRefNo = const Value.absent(),
    this.reasonCode = const Value.absent(),
    this.affectsTax = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.grandTotal = const Value.absent(),
    this.refundedAmount = const Value.absent(),
    this.notes = const Value.absent(),
    this.voidedAt = const Value.absent(),
  })  : sourceDocId = Value(sourceDocId),
        issueDate = Value(issueDate);
  static Insertable<CreditDebitNote> custom({
    Expression<int>? id,
    Expression<String>? noteNumber,
    Expression<String>? side,
    Expression<String>? sourceDocType,
    Expression<int>? sourceDocId,
    Expression<int>? partyId,
    Expression<String>? partyName,
    Expression<String>? issueDate,
    Expression<String>? status,
    Expression<String>? externalRefNo,
    Expression<String>? reasonCode,
    Expression<int>? affectsTax,
    Expression<double>? subtotal,
    Expression<double>? taxRate,
    Expression<double>? taxAmount,
    Expression<double>? grandTotal,
    Expression<double>? refundedAmount,
    Expression<String>? notes,
    Expression<String>? voidedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteNumber != null) 'noteNumber': noteNumber,
      if (side != null) 'side': side,
      if (sourceDocType != null) 'sourceDocType': sourceDocType,
      if (sourceDocId != null) 'sourceDocId': sourceDocId,
      if (partyId != null) 'partyId': partyId,
      if (partyName != null) 'partyName': partyName,
      if (issueDate != null) 'issueDate': issueDate,
      if (status != null) 'status': status,
      if (externalRefNo != null) 'externalRefNo': externalRefNo,
      if (reasonCode != null) 'reasonCode': reasonCode,
      if (affectsTax != null) 'affectsTax': affectsTax,
      if (subtotal != null) 'subtotal': subtotal,
      if (taxRate != null) 'taxRate': taxRate,
      if (taxAmount != null) 'taxAmount': taxAmount,
      if (grandTotal != null) 'grandTotal': grandTotal,
      if (refundedAmount != null) 'refundedAmount': refundedAmount,
      if (notes != null) 'notes': notes,
      if (voidedAt != null) 'voidedAt': voidedAt,
    });
  }

  CreditDebitNotesCompanion copyWith(
      {Value<int>? id,
      Value<String?>? noteNumber,
      Value<String>? side,
      Value<String>? sourceDocType,
      Value<int>? sourceDocId,
      Value<int?>? partyId,
      Value<String?>? partyName,
      Value<String>? issueDate,
      Value<String>? status,
      Value<String?>? externalRefNo,
      Value<String?>? reasonCode,
      Value<int?>? affectsTax,
      Value<double>? subtotal,
      Value<double?>? taxRate,
      Value<double?>? taxAmount,
      Value<double>? grandTotal,
      Value<double?>? refundedAmount,
      Value<String?>? notes,
      Value<String?>? voidedAt}) {
    return CreditDebitNotesCompanion(
      id: id ?? this.id,
      noteNumber: noteNumber ?? this.noteNumber,
      side: side ?? this.side,
      sourceDocType: sourceDocType ?? this.sourceDocType,
      sourceDocId: sourceDocId ?? this.sourceDocId,
      partyId: partyId ?? this.partyId,
      partyName: partyName ?? this.partyName,
      issueDate: issueDate ?? this.issueDate,
      status: status ?? this.status,
      externalRefNo: externalRefNo ?? this.externalRefNo,
      reasonCode: reasonCode ?? this.reasonCode,
      affectsTax: affectsTax ?? this.affectsTax,
      subtotal: subtotal ?? this.subtotal,
      taxRate: taxRate ?? this.taxRate,
      taxAmount: taxAmount ?? this.taxAmount,
      grandTotal: grandTotal ?? this.grandTotal,
      refundedAmount: refundedAmount ?? this.refundedAmount,
      notes: notes ?? this.notes,
      voidedAt: voidedAt ?? this.voidedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (noteNumber.present) {
      map['noteNumber'] = Variable<String>(noteNumber.value);
    }
    if (side.present) {
      map['side'] = Variable<String>(side.value);
    }
    if (sourceDocType.present) {
      map['sourceDocType'] = Variable<String>(sourceDocType.value);
    }
    if (sourceDocId.present) {
      map['sourceDocId'] = Variable<int>(sourceDocId.value);
    }
    if (partyId.present) {
      map['partyId'] = Variable<int>(partyId.value);
    }
    if (partyName.present) {
      map['partyName'] = Variable<String>(partyName.value);
    }
    if (issueDate.present) {
      map['issueDate'] = Variable<String>(issueDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (externalRefNo.present) {
      map['externalRefNo'] = Variable<String>(externalRefNo.value);
    }
    if (reasonCode.present) {
      map['reasonCode'] = Variable<String>(reasonCode.value);
    }
    if (affectsTax.present) {
      map['affectsTax'] = Variable<int>(affectsTax.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<double>(subtotal.value);
    }
    if (taxRate.present) {
      map['taxRate'] = Variable<double>(taxRate.value);
    }
    if (taxAmount.present) {
      map['taxAmount'] = Variable<double>(taxAmount.value);
    }
    if (grandTotal.present) {
      map['grandTotal'] = Variable<double>(grandTotal.value);
    }
    if (refundedAmount.present) {
      map['refundedAmount'] = Variable<double>(refundedAmount.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (voidedAt.present) {
      map['voidedAt'] = Variable<String>(voidedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditDebitNotesCompanion(')
          ..write('id: $id, ')
          ..write('noteNumber: $noteNumber, ')
          ..write('side: $side, ')
          ..write('sourceDocType: $sourceDocType, ')
          ..write('sourceDocId: $sourceDocId, ')
          ..write('partyId: $partyId, ')
          ..write('partyName: $partyName, ')
          ..write('issueDate: $issueDate, ')
          ..write('status: $status, ')
          ..write('externalRefNo: $externalRefNo, ')
          ..write('reasonCode: $reasonCode, ')
          ..write('affectsTax: $affectsTax, ')
          ..write('subtotal: $subtotal, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('grandTotal: $grandTotal, ')
          ..write('refundedAmount: $refundedAmount, ')
          ..write('notes: $notes, ')
          ..write('voidedAt: $voidedAt')
          ..write(')'))
        .toString();
  }
}

class $NoteAllocationsTable extends NoteAllocations
    with TableInfo<$NoteAllocationsTable, NoteAllocation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteAllocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
      'noteId', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _targetDocTypeMeta =
      const VerificationMeta('targetDocType');
  @override
  late final GeneratedColumn<String> targetDocType = GeneratedColumn<String>(
      'targetDocType', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('order'));
  static const VerificationMeta _targetDocIdMeta =
      const VerificationMeta('targetDocId');
  @override
  late final GeneratedColumn<int> targetDocId = GeneratedColumn<int>(
      'targetDocId', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _allocatedAtMeta =
      const VerificationMeta('allocatedAt');
  @override
  late final GeneratedColumn<String> allocatedAt = GeneratedColumn<String>(
      'allocatedAt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, noteId, targetDocType, targetDocId, amount, allocatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_allocations';
  @override
  VerificationContext validateIntegrity(Insertable<NoteAllocation> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('noteId')) {
      context.handle(_noteIdMeta,
          noteId.isAcceptableOrUnknown(data['noteId']!, _noteIdMeta));
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('targetDocType')) {
      context.handle(
          _targetDocTypeMeta,
          targetDocType.isAcceptableOrUnknown(
              data['targetDocType']!, _targetDocTypeMeta));
    }
    if (data.containsKey('targetDocId')) {
      context.handle(
          _targetDocIdMeta,
          targetDocId.isAcceptableOrUnknown(
              data['targetDocId']!, _targetDocIdMeta));
    } else if (isInserting) {
      context.missing(_targetDocIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('allocatedAt')) {
      context.handle(
          _allocatedAtMeta,
          allocatedAt.isAcceptableOrUnknown(
              data['allocatedAt']!, _allocatedAtMeta));
    } else if (isInserting) {
      context.missing(_allocatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteAllocation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteAllocation(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      noteId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}noteId'])!,
      targetDocType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}targetDocType'])!,
      targetDocId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}targetDocId'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      allocatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}allocatedAt'])!,
    );
  }

  @override
  $NoteAllocationsTable createAlias(String alias) {
    return $NoteAllocationsTable(attachedDatabase, alias);
  }
}

class NoteAllocation extends DataClass implements Insertable<NoteAllocation> {
  final int id;
  final int noteId;
  final String targetDocType;
  final int targetDocId;
  final double amount;
  final String allocatedAt;
  const NoteAllocation(
      {required this.id,
      required this.noteId,
      required this.targetDocType,
      required this.targetDocId,
      required this.amount,
      required this.allocatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['noteId'] = Variable<int>(noteId);
    map['targetDocType'] = Variable<String>(targetDocType);
    map['targetDocId'] = Variable<int>(targetDocId);
    map['amount'] = Variable<double>(amount);
    map['allocatedAt'] = Variable<String>(allocatedAt);
    return map;
  }

  NoteAllocationsCompanion toCompanion(bool nullToAbsent) {
    return NoteAllocationsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      targetDocType: Value(targetDocType),
      targetDocId: Value(targetDocId),
      amount: Value(amount),
      allocatedAt: Value(allocatedAt),
    );
  }

  factory NoteAllocation.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteAllocation(
      id: serializer.fromJson<int>(json['id']),
      noteId: serializer.fromJson<int>(json['noteId']),
      targetDocType: serializer.fromJson<String>(json['targetDocType']),
      targetDocId: serializer.fromJson<int>(json['targetDocId']),
      amount: serializer.fromJson<double>(json['amount']),
      allocatedAt: serializer.fromJson<String>(json['allocatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'noteId': serializer.toJson<int>(noteId),
      'targetDocType': serializer.toJson<String>(targetDocType),
      'targetDocId': serializer.toJson<int>(targetDocId),
      'amount': serializer.toJson<double>(amount),
      'allocatedAt': serializer.toJson<String>(allocatedAt),
    };
  }

  NoteAllocation copyWith(
          {int? id,
          int? noteId,
          String? targetDocType,
          int? targetDocId,
          double? amount,
          String? allocatedAt}) =>
      NoteAllocation(
        id: id ?? this.id,
        noteId: noteId ?? this.noteId,
        targetDocType: targetDocType ?? this.targetDocType,
        targetDocId: targetDocId ?? this.targetDocId,
        amount: amount ?? this.amount,
        allocatedAt: allocatedAt ?? this.allocatedAt,
      );
  NoteAllocation copyWithCompanion(NoteAllocationsCompanion data) {
    return NoteAllocation(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      targetDocType: data.targetDocType.present
          ? data.targetDocType.value
          : this.targetDocType,
      targetDocId:
          data.targetDocId.present ? data.targetDocId.value : this.targetDocId,
      amount: data.amount.present ? data.amount.value : this.amount,
      allocatedAt:
          data.allocatedAt.present ? data.allocatedAt.value : this.allocatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteAllocation(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('targetDocType: $targetDocType, ')
          ..write('targetDocId: $targetDocId, ')
          ..write('amount: $amount, ')
          ..write('allocatedAt: $allocatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, noteId, targetDocType, targetDocId, amount, allocatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteAllocation &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.targetDocType == this.targetDocType &&
          other.targetDocId == this.targetDocId &&
          other.amount == this.amount &&
          other.allocatedAt == this.allocatedAt);
}

class NoteAllocationsCompanion extends UpdateCompanion<NoteAllocation> {
  final Value<int> id;
  final Value<int> noteId;
  final Value<String> targetDocType;
  final Value<int> targetDocId;
  final Value<double> amount;
  final Value<String> allocatedAt;
  const NoteAllocationsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.targetDocType = const Value.absent(),
    this.targetDocId = const Value.absent(),
    this.amount = const Value.absent(),
    this.allocatedAt = const Value.absent(),
  });
  NoteAllocationsCompanion.insert({
    this.id = const Value.absent(),
    required int noteId,
    this.targetDocType = const Value.absent(),
    required int targetDocId,
    required double amount,
    required String allocatedAt,
  })  : noteId = Value(noteId),
        targetDocId = Value(targetDocId),
        amount = Value(amount),
        allocatedAt = Value(allocatedAt);
  static Insertable<NoteAllocation> custom({
    Expression<int>? id,
    Expression<int>? noteId,
    Expression<String>? targetDocType,
    Expression<int>? targetDocId,
    Expression<double>? amount,
    Expression<String>? allocatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'noteId': noteId,
      if (targetDocType != null) 'targetDocType': targetDocType,
      if (targetDocId != null) 'targetDocId': targetDocId,
      if (amount != null) 'amount': amount,
      if (allocatedAt != null) 'allocatedAt': allocatedAt,
    });
  }

  NoteAllocationsCompanion copyWith(
      {Value<int>? id,
      Value<int>? noteId,
      Value<String>? targetDocType,
      Value<int>? targetDocId,
      Value<double>? amount,
      Value<String>? allocatedAt}) {
    return NoteAllocationsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      targetDocType: targetDocType ?? this.targetDocType,
      targetDocId: targetDocId ?? this.targetDocId,
      amount: amount ?? this.amount,
      allocatedAt: allocatedAt ?? this.allocatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (noteId.present) {
      map['noteId'] = Variable<int>(noteId.value);
    }
    if (targetDocType.present) {
      map['targetDocType'] = Variable<String>(targetDocType.value);
    }
    if (targetDocId.present) {
      map['targetDocId'] = Variable<int>(targetDocId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (allocatedAt.present) {
      map['allocatedAt'] = Variable<String>(allocatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteAllocationsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('targetDocType: $targetDocType, ')
          ..write('targetDocId: $targetDocId, ')
          ..write('amount: $amount, ')
          ..write('allocatedAt: $allocatedAt')
          ..write(')'))
        .toString();
  }
}

class $CreditDebitNoteItemsTable extends CreditDebitNoteItems
    with TableInfo<$CreditDebitNoteItemsTable, CreditDebitNoteItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditDebitNoteItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
      'noteId', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
      'itemId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _itemNameMeta =
      const VerificationMeta('itemName');
  @override
  late final GeneratedColumn<String> itemName = GeneratedColumn<String>(
      'itemName', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
      'qty', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _unitRateMeta =
      const VerificationMeta('unitRate');
  @override
  late final GeneratedColumn<double> unitRate = GeneratedColumn<double>(
      'unitRate', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxRateMeta =
      const VerificationMeta('taxRate');
  @override
  late final GeneratedColumn<double> taxRate = GeneratedColumn<double>(
      'taxRate', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxAmountMeta =
      const VerificationMeta('taxAmount');
  @override
  late final GeneratedColumn<double> taxAmount = GeneratedColumn<double>(
      'taxAmount', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxCodeMeta =
      const VerificationMeta('taxCode');
  @override
  late final GeneratedColumn<String> taxCode = GeneratedColumn<String>(
      'taxCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _lineTotalMeta =
      const VerificationMeta('lineTotal');
  @override
  late final GeneratedColumn<double> lineTotal = GeneratedColumn<double>(
      'lineTotal', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        noteId,
        itemId,
        itemName,
        qty,
        unitRate,
        taxRate,
        taxAmount,
        taxCode,
        lineTotal
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit_debit_note_items';
  @override
  VerificationContext validateIntegrity(
      Insertable<CreditDebitNoteItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('noteId')) {
      context.handle(_noteIdMeta,
          noteId.isAcceptableOrUnknown(data['noteId']!, _noteIdMeta));
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('itemId')) {
      context.handle(_itemIdMeta,
          itemId.isAcceptableOrUnknown(data['itemId']!, _itemIdMeta));
    }
    if (data.containsKey('itemName')) {
      context.handle(_itemNameMeta,
          itemName.isAcceptableOrUnknown(data['itemName']!, _itemNameMeta));
    } else if (isInserting) {
      context.missing(_itemNameMeta);
    }
    if (data.containsKey('qty')) {
      context.handle(
          _qtyMeta, qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta));
    }
    if (data.containsKey('unitRate')) {
      context.handle(_unitRateMeta,
          unitRate.isAcceptableOrUnknown(data['unitRate']!, _unitRateMeta));
    }
    if (data.containsKey('taxRate')) {
      context.handle(_taxRateMeta,
          taxRate.isAcceptableOrUnknown(data['taxRate']!, _taxRateMeta));
    }
    if (data.containsKey('taxAmount')) {
      context.handle(_taxAmountMeta,
          taxAmount.isAcceptableOrUnknown(data['taxAmount']!, _taxAmountMeta));
    }
    if (data.containsKey('taxCode')) {
      context.handle(_taxCodeMeta,
          taxCode.isAcceptableOrUnknown(data['taxCode']!, _taxCodeMeta));
    }
    if (data.containsKey('lineTotal')) {
      context.handle(_lineTotalMeta,
          lineTotal.isAcceptableOrUnknown(data['lineTotal']!, _lineTotalMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CreditDebitNoteItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditDebitNoteItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      noteId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}noteId'])!,
      itemId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}itemId']),
      itemName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}itemName'])!,
      qty: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}qty'])!,
      unitRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}unitRate'])!,
      taxRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}taxRate']),
      taxAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}taxAmount']),
      taxCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxCode']),
      lineTotal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}lineTotal'])!,
    );
  }

  @override
  $CreditDebitNoteItemsTable createAlias(String alias) {
    return $CreditDebitNoteItemsTable(attachedDatabase, alias);
  }
}

class CreditDebitNoteItem extends DataClass
    implements Insertable<CreditDebitNoteItem> {
  final int id;
  final int noteId;
  final int? itemId;
  final String itemName;
  final double qty;
  final double unitRate;
  final double? taxRate;
  final double? taxAmount;
  final String? taxCode;
  final double lineTotal;
  const CreditDebitNoteItem(
      {required this.id,
      required this.noteId,
      this.itemId,
      required this.itemName,
      required this.qty,
      required this.unitRate,
      this.taxRate,
      this.taxAmount,
      this.taxCode,
      required this.lineTotal});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['noteId'] = Variable<int>(noteId);
    if (!nullToAbsent || itemId != null) {
      map['itemId'] = Variable<int>(itemId);
    }
    map['itemName'] = Variable<String>(itemName);
    map['qty'] = Variable<double>(qty);
    map['unitRate'] = Variable<double>(unitRate);
    if (!nullToAbsent || taxRate != null) {
      map['taxRate'] = Variable<double>(taxRate);
    }
    if (!nullToAbsent || taxAmount != null) {
      map['taxAmount'] = Variable<double>(taxAmount);
    }
    if (!nullToAbsent || taxCode != null) {
      map['taxCode'] = Variable<String>(taxCode);
    }
    map['lineTotal'] = Variable<double>(lineTotal);
    return map;
  }

  CreditDebitNoteItemsCompanion toCompanion(bool nullToAbsent) {
    return CreditDebitNoteItemsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      itemId:
          itemId == null && nullToAbsent ? const Value.absent() : Value(itemId),
      itemName: Value(itemName),
      qty: Value(qty),
      unitRate: Value(unitRate),
      taxRate: taxRate == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRate),
      taxAmount: taxAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(taxAmount),
      taxCode: taxCode == null && nullToAbsent
          ? const Value.absent()
          : Value(taxCode),
      lineTotal: Value(lineTotal),
    );
  }

  factory CreditDebitNoteItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditDebitNoteItem(
      id: serializer.fromJson<int>(json['id']),
      noteId: serializer.fromJson<int>(json['noteId']),
      itemId: serializer.fromJson<int?>(json['itemId']),
      itemName: serializer.fromJson<String>(json['itemName']),
      qty: serializer.fromJson<double>(json['qty']),
      unitRate: serializer.fromJson<double>(json['unitRate']),
      taxRate: serializer.fromJson<double?>(json['taxRate']),
      taxAmount: serializer.fromJson<double?>(json['taxAmount']),
      taxCode: serializer.fromJson<String?>(json['taxCode']),
      lineTotal: serializer.fromJson<double>(json['lineTotal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'noteId': serializer.toJson<int>(noteId),
      'itemId': serializer.toJson<int?>(itemId),
      'itemName': serializer.toJson<String>(itemName),
      'qty': serializer.toJson<double>(qty),
      'unitRate': serializer.toJson<double>(unitRate),
      'taxRate': serializer.toJson<double?>(taxRate),
      'taxAmount': serializer.toJson<double?>(taxAmount),
      'taxCode': serializer.toJson<String?>(taxCode),
      'lineTotal': serializer.toJson<double>(lineTotal),
    };
  }

  CreditDebitNoteItem copyWith(
          {int? id,
          int? noteId,
          Value<int?> itemId = const Value.absent(),
          String? itemName,
          double? qty,
          double? unitRate,
          Value<double?> taxRate = const Value.absent(),
          Value<double?> taxAmount = const Value.absent(),
          Value<String?> taxCode = const Value.absent(),
          double? lineTotal}) =>
      CreditDebitNoteItem(
        id: id ?? this.id,
        noteId: noteId ?? this.noteId,
        itemId: itemId.present ? itemId.value : this.itemId,
        itemName: itemName ?? this.itemName,
        qty: qty ?? this.qty,
        unitRate: unitRate ?? this.unitRate,
        taxRate: taxRate.present ? taxRate.value : this.taxRate,
        taxAmount: taxAmount.present ? taxAmount.value : this.taxAmount,
        taxCode: taxCode.present ? taxCode.value : this.taxCode,
        lineTotal: lineTotal ?? this.lineTotal,
      );
  CreditDebitNoteItem copyWithCompanion(CreditDebitNoteItemsCompanion data) {
    return CreditDebitNoteItem(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      itemName: data.itemName.present ? data.itemName.value : this.itemName,
      qty: data.qty.present ? data.qty.value : this.qty,
      unitRate: data.unitRate.present ? data.unitRate.value : this.unitRate,
      taxRate: data.taxRate.present ? data.taxRate.value : this.taxRate,
      taxAmount: data.taxAmount.present ? data.taxAmount.value : this.taxAmount,
      taxCode: data.taxCode.present ? data.taxCode.value : this.taxCode,
      lineTotal: data.lineTotal.present ? data.lineTotal.value : this.lineTotal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditDebitNoteItem(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('itemId: $itemId, ')
          ..write('itemName: $itemName, ')
          ..write('qty: $qty, ')
          ..write('unitRate: $unitRate, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('taxCode: $taxCode, ')
          ..write('lineTotal: $lineTotal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, noteId, itemId, itemName, qty, unitRate,
      taxRate, taxAmount, taxCode, lineTotal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditDebitNoteItem &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.itemId == this.itemId &&
          other.itemName == this.itemName &&
          other.qty == this.qty &&
          other.unitRate == this.unitRate &&
          other.taxRate == this.taxRate &&
          other.taxAmount == this.taxAmount &&
          other.taxCode == this.taxCode &&
          other.lineTotal == this.lineTotal);
}

class CreditDebitNoteItemsCompanion
    extends UpdateCompanion<CreditDebitNoteItem> {
  final Value<int> id;
  final Value<int> noteId;
  final Value<int?> itemId;
  final Value<String> itemName;
  final Value<double> qty;
  final Value<double> unitRate;
  final Value<double?> taxRate;
  final Value<double?> taxAmount;
  final Value<String?> taxCode;
  final Value<double> lineTotal;
  const CreditDebitNoteItemsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.itemName = const Value.absent(),
    this.qty = const Value.absent(),
    this.unitRate = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.taxCode = const Value.absent(),
    this.lineTotal = const Value.absent(),
  });
  CreditDebitNoteItemsCompanion.insert({
    this.id = const Value.absent(),
    required int noteId,
    this.itemId = const Value.absent(),
    required String itemName,
    this.qty = const Value.absent(),
    this.unitRate = const Value.absent(),
    this.taxRate = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.taxCode = const Value.absent(),
    this.lineTotal = const Value.absent(),
  })  : noteId = Value(noteId),
        itemName = Value(itemName);
  static Insertable<CreditDebitNoteItem> custom({
    Expression<int>? id,
    Expression<int>? noteId,
    Expression<int>? itemId,
    Expression<String>? itemName,
    Expression<double>? qty,
    Expression<double>? unitRate,
    Expression<double>? taxRate,
    Expression<double>? taxAmount,
    Expression<String>? taxCode,
    Expression<double>? lineTotal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'noteId': noteId,
      if (itemId != null) 'itemId': itemId,
      if (itemName != null) 'itemName': itemName,
      if (qty != null) 'qty': qty,
      if (unitRate != null) 'unitRate': unitRate,
      if (taxRate != null) 'taxRate': taxRate,
      if (taxAmount != null) 'taxAmount': taxAmount,
      if (taxCode != null) 'taxCode': taxCode,
      if (lineTotal != null) 'lineTotal': lineTotal,
    });
  }

  CreditDebitNoteItemsCompanion copyWith(
      {Value<int>? id,
      Value<int>? noteId,
      Value<int?>? itemId,
      Value<String>? itemName,
      Value<double>? qty,
      Value<double>? unitRate,
      Value<double?>? taxRate,
      Value<double?>? taxAmount,
      Value<String?>? taxCode,
      Value<double>? lineTotal}) {
    return CreditDebitNoteItemsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      qty: qty ?? this.qty,
      unitRate: unitRate ?? this.unitRate,
      taxRate: taxRate ?? this.taxRate,
      taxAmount: taxAmount ?? this.taxAmount,
      taxCode: taxCode ?? this.taxCode,
      lineTotal: lineTotal ?? this.lineTotal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (noteId.present) {
      map['noteId'] = Variable<int>(noteId.value);
    }
    if (itemId.present) {
      map['itemId'] = Variable<int>(itemId.value);
    }
    if (itemName.present) {
      map['itemName'] = Variable<String>(itemName.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (unitRate.present) {
      map['unitRate'] = Variable<double>(unitRate.value);
    }
    if (taxRate.present) {
      map['taxRate'] = Variable<double>(taxRate.value);
    }
    if (taxAmount.present) {
      map['taxAmount'] = Variable<double>(taxAmount.value);
    }
    if (taxCode.present) {
      map['taxCode'] = Variable<String>(taxCode.value);
    }
    if (lineTotal.present) {
      map['lineTotal'] = Variable<double>(lineTotal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditDebitNoteItemsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('itemId: $itemId, ')
          ..write('itemName: $itemName, ')
          ..write('qty: $qty, ')
          ..write('unitRate: $unitRate, ')
          ..write('taxRate: $taxRate, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('taxCode: $taxCode, ')
          ..write('lineTotal: $lineTotal')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoriesTable extends ExpenseCategories
    with TableInfo<$ExpenseCategoriesTable, ExpenseCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _parentIdMeta =
      const VerificationMeta('parentId');
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
      'parentId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _iconKeyMeta =
      const VerificationMeta('iconKey');
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
      'iconKey', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('category'));
  static const VerificationMeta _isSystemMeta =
      const VerificationMeta('isSystem');
  @override
  late final GeneratedColumn<int> isSystem = GeneratedColumn<int>(
      'isSystem', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sortOrder', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, type, name, parentId, iconKey, isSystem, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(Insertable<ExpenseCategory> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('parentId')) {
      context.handle(_parentIdMeta,
          parentId.isAcceptableOrUnknown(data['parentId']!, _parentIdMeta));
    }
    if (data.containsKey('iconKey')) {
      context.handle(_iconKeyMeta,
          iconKey.isAcceptableOrUnknown(data['iconKey']!, _iconKeyMeta));
    }
    if (data.containsKey('isSystem')) {
      context.handle(_isSystemMeta,
          isSystem.isAcceptableOrUnknown(data['isSystem']!, _isSystemMeta));
    }
    if (data.containsKey('sortOrder')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sortOrder']!, _sortOrderMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategory(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      parentId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}parentId']),
      iconKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}iconKey'])!,
      isSystem: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isSystem'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sortOrder'])!,
    );
  }

  @override
  $ExpenseCategoriesTable createAlias(String alias) {
    return $ExpenseCategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseCategory extends DataClass implements Insertable<ExpenseCategory> {
  final int id;
  final String type;
  final String name;
  final int? parentId;
  final String iconKey;
  final int isSystem;
  final int sortOrder;
  const ExpenseCategory(
      {required this.id,
      required this.type,
      required this.name,
      this.parentId,
      required this.iconKey,
      required this.isSystem,
      required this.sortOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || parentId != null) {
      map['parentId'] = Variable<int>(parentId);
    }
    map['iconKey'] = Variable<String>(iconKey);
    map['isSystem'] = Variable<int>(isSystem);
    map['sortOrder'] = Variable<int>(sortOrder);
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(
      id: Value(id),
      type: Value(type),
      name: Value(name),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      iconKey: Value(iconKey),
      isSystem: Value(isSystem),
      sortOrder: Value(sortOrder),
    );
  }

  factory ExpenseCategory.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategory(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      name: serializer.fromJson<String>(json['name']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      isSystem: serializer.fromJson<int>(json['isSystem']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'name': serializer.toJson<String>(name),
      'parentId': serializer.toJson<int?>(parentId),
      'iconKey': serializer.toJson<String>(iconKey),
      'isSystem': serializer.toJson<int>(isSystem),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ExpenseCategory copyWith(
          {int? id,
          String? type,
          String? name,
          Value<int?> parentId = const Value.absent(),
          String? iconKey,
          int? isSystem,
          int? sortOrder}) =>
      ExpenseCategory(
        id: id ?? this.id,
        type: type ?? this.type,
        name: name ?? this.name,
        parentId: parentId.present ? parentId.value : this.parentId,
        iconKey: iconKey ?? this.iconKey,
        isSystem: isSystem ?? this.isSystem,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  ExpenseCategory copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategory(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategory(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('parentId: $parentId, ')
          ..write('iconKey: $iconKey, ')
          ..write('isSystem: $isSystem, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, name, parentId, iconKey, isSystem, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategory &&
          other.id == this.id &&
          other.type == this.type &&
          other.name == this.name &&
          other.parentId == this.parentId &&
          other.iconKey == this.iconKey &&
          other.isSystem == this.isSystem &&
          other.sortOrder == this.sortOrder);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategory> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> name;
  final Value<int?> parentId;
  final Value<String> iconKey;
  final Value<int> isSystem;
  final Value<int> sortOrder;
  const ExpenseCategoriesCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.parentId = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String name,
    this.parentId = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.sortOrder = const Value.absent(),
  })  : type = Value(type),
        name = Value(name);
  static Insertable<ExpenseCategory> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? name,
    Expression<int>? parentId,
    Expression<String>? iconKey,
    Expression<int>? isSystem,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (parentId != null) 'parentId': parentId,
      if (iconKey != null) 'iconKey': iconKey,
      if (isSystem != null) 'isSystem': isSystem,
      if (sortOrder != null) 'sortOrder': sortOrder,
    });
  }

  ExpenseCategoriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? type,
      Value<String>? name,
      Value<int?>? parentId,
      Value<String>? iconKey,
      Value<int>? isSystem,
      Value<int>? sortOrder}) {
    return ExpenseCategoriesCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      iconKey: iconKey ?? this.iconKey,
      isSystem: isSystem ?? this.isSystem,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (parentId.present) {
      map['parentId'] = Variable<int>(parentId.value);
    }
    if (iconKey.present) {
      map['iconKey'] = Variable<String>(iconKey.value);
    }
    if (isSystem.present) {
      map['isSystem'] = Variable<int>(isSystem.value);
    }
    if (sortOrder.present) {
      map['sortOrder'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('parentId: $parentId, ')
          ..write('iconKey: $iconKey, ')
          ..write('isSystem: $isSystem, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $AssetUnitsTable extends AssetUnits
    with TableInfo<$AssetUnitsTable, AssetUnit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetUnitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
      'itemId', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES items (id) ON DELETE CASCADE'));
  static const VerificationMeta _serialNoMeta =
      const VerificationMeta('serialNo');
  @override
  late final GeneratedColumn<String> serialNo = GeneratedColumn<String>(
      'serialNo', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('available'));
  static const VerificationMeta _purchaseDateMeta =
      const VerificationMeta('purchaseDate');
  @override
  late final GeneratedColumn<String> purchaseDate = GeneratedColumn<String>(
      'purchaseDate', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _purchaseCostMeta =
      const VerificationMeta('purchaseCost');
  @override
  late final GeneratedColumn<double> purchaseCost = GeneratedColumn<double>(
      'purchaseCost', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _currentOrderIdMeta =
      const VerificationMeta('currentOrderId');
  @override
  late final GeneratedColumn<int> currentOrderId = GeneratedColumn<int>(
      'currentOrderId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        itemId,
        serialNo,
        status,
        purchaseDate,
        purchaseCost,
        currentOrderId,
        notes
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asset_units';
  @override
  VerificationContext validateIntegrity(Insertable<AssetUnit> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('itemId')) {
      context.handle(_itemIdMeta,
          itemId.isAcceptableOrUnknown(data['itemId']!, _itemIdMeta));
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('serialNo')) {
      context.handle(_serialNoMeta,
          serialNo.isAcceptableOrUnknown(data['serialNo']!, _serialNoMeta));
    } else if (isInserting) {
      context.missing(_serialNoMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('purchaseDate')) {
      context.handle(
          _purchaseDateMeta,
          purchaseDate.isAcceptableOrUnknown(
              data['purchaseDate']!, _purchaseDateMeta));
    }
    if (data.containsKey('purchaseCost')) {
      context.handle(
          _purchaseCostMeta,
          purchaseCost.isAcceptableOrUnknown(
              data['purchaseCost']!, _purchaseCostMeta));
    }
    if (data.containsKey('currentOrderId')) {
      context.handle(
          _currentOrderIdMeta,
          currentOrderId.isAcceptableOrUnknown(
              data['currentOrderId']!, _currentOrderIdMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssetUnit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetUnit(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      itemId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}itemId'])!,
      serialNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}serialNo'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      purchaseDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}purchaseDate']),
      purchaseCost: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}purchaseCost']),
      currentOrderId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}currentOrderId']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
    );
  }

  @override
  $AssetUnitsTable createAlias(String alias) {
    return $AssetUnitsTable(attachedDatabase, alias);
  }
}

class AssetUnit extends DataClass implements Insertable<AssetUnit> {
  final int id;
  final int itemId;
  final String serialNo;
  final String status;
  final String? purchaseDate;
  final double? purchaseCost;
  final int? currentOrderId;
  final String? notes;
  const AssetUnit(
      {required this.id,
      required this.itemId,
      required this.serialNo,
      required this.status,
      this.purchaseDate,
      this.purchaseCost,
      this.currentOrderId,
      this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['itemId'] = Variable<int>(itemId);
    map['serialNo'] = Variable<String>(serialNo);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || purchaseDate != null) {
      map['purchaseDate'] = Variable<String>(purchaseDate);
    }
    if (!nullToAbsent || purchaseCost != null) {
      map['purchaseCost'] = Variable<double>(purchaseCost);
    }
    if (!nullToAbsent || currentOrderId != null) {
      map['currentOrderId'] = Variable<int>(currentOrderId);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  AssetUnitsCompanion toCompanion(bool nullToAbsent) {
    return AssetUnitsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      serialNo: Value(serialNo),
      status: Value(status),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      purchaseCost: purchaseCost == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseCost),
      currentOrderId: currentOrderId == null && nullToAbsent
          ? const Value.absent()
          : Value(currentOrderId),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory AssetUnit.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetUnit(
      id: serializer.fromJson<int>(json['id']),
      itemId: serializer.fromJson<int>(json['itemId']),
      serialNo: serializer.fromJson<String>(json['serialNo']),
      status: serializer.fromJson<String>(json['status']),
      purchaseDate: serializer.fromJson<String?>(json['purchaseDate']),
      purchaseCost: serializer.fromJson<double?>(json['purchaseCost']),
      currentOrderId: serializer.fromJson<int?>(json['currentOrderId']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'itemId': serializer.toJson<int>(itemId),
      'serialNo': serializer.toJson<String>(serialNo),
      'status': serializer.toJson<String>(status),
      'purchaseDate': serializer.toJson<String?>(purchaseDate),
      'purchaseCost': serializer.toJson<double?>(purchaseCost),
      'currentOrderId': serializer.toJson<int?>(currentOrderId),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  AssetUnit copyWith(
          {int? id,
          int? itemId,
          String? serialNo,
          String? status,
          Value<String?> purchaseDate = const Value.absent(),
          Value<double?> purchaseCost = const Value.absent(),
          Value<int?> currentOrderId = const Value.absent(),
          Value<String?> notes = const Value.absent()}) =>
      AssetUnit(
        id: id ?? this.id,
        itemId: itemId ?? this.itemId,
        serialNo: serialNo ?? this.serialNo,
        status: status ?? this.status,
        purchaseDate:
            purchaseDate.present ? purchaseDate.value : this.purchaseDate,
        purchaseCost:
            purchaseCost.present ? purchaseCost.value : this.purchaseCost,
        currentOrderId:
            currentOrderId.present ? currentOrderId.value : this.currentOrderId,
        notes: notes.present ? notes.value : this.notes,
      );
  AssetUnit copyWithCompanion(AssetUnitsCompanion data) {
    return AssetUnit(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      serialNo: data.serialNo.present ? data.serialNo.value : this.serialNo,
      status: data.status.present ? data.status.value : this.status,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      purchaseCost: data.purchaseCost.present
          ? data.purchaseCost.value
          : this.purchaseCost,
      currentOrderId: data.currentOrderId.present
          ? data.currentOrderId.value
          : this.currentOrderId,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetUnit(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('serialNo: $serialNo, ')
          ..write('status: $status, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchaseCost: $purchaseCost, ')
          ..write('currentOrderId: $currentOrderId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, itemId, serialNo, status, purchaseDate,
      purchaseCost, currentOrderId, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetUnit &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.serialNo == this.serialNo &&
          other.status == this.status &&
          other.purchaseDate == this.purchaseDate &&
          other.purchaseCost == this.purchaseCost &&
          other.currentOrderId == this.currentOrderId &&
          other.notes == this.notes);
}

class AssetUnitsCompanion extends UpdateCompanion<AssetUnit> {
  final Value<int> id;
  final Value<int> itemId;
  final Value<String> serialNo;
  final Value<String> status;
  final Value<String?> purchaseDate;
  final Value<double?> purchaseCost;
  final Value<int?> currentOrderId;
  final Value<String?> notes;
  const AssetUnitsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.serialNo = const Value.absent(),
    this.status = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchaseCost = const Value.absent(),
    this.currentOrderId = const Value.absent(),
    this.notes = const Value.absent(),
  });
  AssetUnitsCompanion.insert({
    this.id = const Value.absent(),
    required int itemId,
    required String serialNo,
    this.status = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.purchaseCost = const Value.absent(),
    this.currentOrderId = const Value.absent(),
    this.notes = const Value.absent(),
  })  : itemId = Value(itemId),
        serialNo = Value(serialNo);
  static Insertable<AssetUnit> custom({
    Expression<int>? id,
    Expression<int>? itemId,
    Expression<String>? serialNo,
    Expression<String>? status,
    Expression<String>? purchaseDate,
    Expression<double>? purchaseCost,
    Expression<int>? currentOrderId,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'itemId': itemId,
      if (serialNo != null) 'serialNo': serialNo,
      if (status != null) 'status': status,
      if (purchaseDate != null) 'purchaseDate': purchaseDate,
      if (purchaseCost != null) 'purchaseCost': purchaseCost,
      if (currentOrderId != null) 'currentOrderId': currentOrderId,
      if (notes != null) 'notes': notes,
    });
  }

  AssetUnitsCompanion copyWith(
      {Value<int>? id,
      Value<int>? itemId,
      Value<String>? serialNo,
      Value<String>? status,
      Value<String?>? purchaseDate,
      Value<double?>? purchaseCost,
      Value<int?>? currentOrderId,
      Value<String?>? notes}) {
    return AssetUnitsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      serialNo: serialNo ?? this.serialNo,
      status: status ?? this.status,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      purchaseCost: purchaseCost ?? this.purchaseCost,
      currentOrderId: currentOrderId ?? this.currentOrderId,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (itemId.present) {
      map['itemId'] = Variable<int>(itemId.value);
    }
    if (serialNo.present) {
      map['serialNo'] = Variable<String>(serialNo.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (purchaseDate.present) {
      map['purchaseDate'] = Variable<String>(purchaseDate.value);
    }
    if (purchaseCost.present) {
      map['purchaseCost'] = Variable<double>(purchaseCost.value);
    }
    if (currentOrderId.present) {
      map['currentOrderId'] = Variable<int>(currentOrderId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetUnitsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('serialNo: $serialNo, ')
          ..write('status: $status, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('purchaseCost: $purchaseCost, ')
          ..write('currentOrderId: $currentOrderId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $CashAccountsTable extends CashAccounts
    with TableInfo<$CashAccountsTable, CashAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseTypeMeta =
      const VerificationMeta('baseType');
  @override
  late final GeneratedColumn<String> baseType = GeneratedColumn<String>(
      'baseType', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('bank'));
  static const VerificationMeta _accountSubtypeMeta =
      const VerificationMeta('accountSubtype');
  @override
  late final GeneratedColumn<String> accountSubtype = GeneratedColumn<String>(
      'accountSubtype', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('bank'));
  static const VerificationMeta _openingBalanceMeta =
      const VerificationMeta('openingBalance');
  @override
  late final GeneratedColumn<double> openingBalance = GeneratedColumn<double>(
      'openingBalance', aliasedName, true,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _openingBalanceDateMeta =
      const VerificationMeta('openingBalanceDate');
  @override
  late final GeneratedColumn<String> openingBalanceDate =
      GeneratedColumn<String>('openingBalanceDate', aliasedName, true,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant(''));
  static const VerificationMeta _bankNameMeta =
      const VerificationMeta('bankName');
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
      'bankName', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankAccountNameMeta =
      const VerificationMeta('bankAccountName');
  @override
  late final GeneratedColumn<String> bankAccountName = GeneratedColumn<String>(
      'bankAccountName', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankAccountNoMeta =
      const VerificationMeta('bankAccountNo');
  @override
  late final GeneratedColumn<String> bankAccountNo = GeneratedColumn<String>(
      'bankAccountNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankCodeMeta =
      const VerificationMeta('bankCode');
  @override
  late final GeneratedColumn<String> bankCode = GeneratedColumn<String>(
      'bankCode', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _bankExtraMeta =
      const VerificationMeta('bankExtra');
  @override
  late final GeneratedColumn<String> bankExtra = GeneratedColumn<String>(
      'bankExtra', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _upiIdMeta = const VerificationMeta('upiId');
  @override
  late final GeneratedColumn<String> upiId = GeneratedColumn<String>(
      'upiId', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _upiNameMeta =
      const VerificationMeta('upiName');
  @override
  late final GeneratedColumn<String> upiName = GeneratedColumn<String>(
      'upiName', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _paymentLinkMeta =
      const VerificationMeta('paymentLink');
  @override
  late final GeneratedColumn<String> paymentLink = GeneratedColumn<String>(
      'paymentLink', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _showOnPdfMeta =
      const VerificationMeta('showOnPdf');
  @override
  late final GeneratedColumn<int> showOnPdf = GeneratedColumn<int>(
      'showOnPdf', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<int> isActive = GeneratedColumn<int>(
      'isActive', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        baseType,
        accountSubtype,
        openingBalance,
        openingBalanceDate,
        bankName,
        bankAccountName,
        bankAccountNo,
        bankCode,
        bankExtra,
        upiId,
        upiName,
        paymentLink,
        showOnPdf,
        isActive,
        notes
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_accounts';
  @override
  VerificationContext validateIntegrity(Insertable<CashAccount> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('baseType')) {
      context.handle(_baseTypeMeta,
          baseType.isAcceptableOrUnknown(data['baseType']!, _baseTypeMeta));
    }
    if (data.containsKey('accountSubtype')) {
      context.handle(
          _accountSubtypeMeta,
          accountSubtype.isAcceptableOrUnknown(
              data['accountSubtype']!, _accountSubtypeMeta));
    }
    if (data.containsKey('openingBalance')) {
      context.handle(
          _openingBalanceMeta,
          openingBalance.isAcceptableOrUnknown(
              data['openingBalance']!, _openingBalanceMeta));
    }
    if (data.containsKey('openingBalanceDate')) {
      context.handle(
          _openingBalanceDateMeta,
          openingBalanceDate.isAcceptableOrUnknown(
              data['openingBalanceDate']!, _openingBalanceDateMeta));
    }
    if (data.containsKey('bankName')) {
      context.handle(_bankNameMeta,
          bankName.isAcceptableOrUnknown(data['bankName']!, _bankNameMeta));
    }
    if (data.containsKey('bankAccountName')) {
      context.handle(
          _bankAccountNameMeta,
          bankAccountName.isAcceptableOrUnknown(
              data['bankAccountName']!, _bankAccountNameMeta));
    }
    if (data.containsKey('bankAccountNo')) {
      context.handle(
          _bankAccountNoMeta,
          bankAccountNo.isAcceptableOrUnknown(
              data['bankAccountNo']!, _bankAccountNoMeta));
    }
    if (data.containsKey('bankCode')) {
      context.handle(_bankCodeMeta,
          bankCode.isAcceptableOrUnknown(data['bankCode']!, _bankCodeMeta));
    }
    if (data.containsKey('bankExtra')) {
      context.handle(_bankExtraMeta,
          bankExtra.isAcceptableOrUnknown(data['bankExtra']!, _bankExtraMeta));
    }
    if (data.containsKey('upiId')) {
      context.handle(
          _upiIdMeta, upiId.isAcceptableOrUnknown(data['upiId']!, _upiIdMeta));
    }
    if (data.containsKey('upiName')) {
      context.handle(_upiNameMeta,
          upiName.isAcceptableOrUnknown(data['upiName']!, _upiNameMeta));
    }
    if (data.containsKey('paymentLink')) {
      context.handle(
          _paymentLinkMeta,
          paymentLink.isAcceptableOrUnknown(
              data['paymentLink']!, _paymentLinkMeta));
    }
    if (data.containsKey('showOnPdf')) {
      context.handle(_showOnPdfMeta,
          showOnPdf.isAcceptableOrUnknown(data['showOnPdf']!, _showOnPdfMeta));
    }
    if (data.containsKey('isActive')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['isActive']!, _isActiveMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashAccount(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      baseType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}baseType'])!,
      accountSubtype: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}accountSubtype']),
      openingBalance: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}openingBalance']),
      openingBalanceDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}openingBalanceDate']),
      bankName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankName']),
      bankAccountName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankAccountName']),
      bankAccountNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankAccountNo']),
      bankCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankCode']),
      bankExtra: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bankExtra']),
      upiId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upiId']),
      upiName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}upiName']),
      paymentLink: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}paymentLink']),
      showOnPdf: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}showOnPdf']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isActive']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
    );
  }

  @override
  $CashAccountsTable createAlias(String alias) {
    return $CashAccountsTable(attachedDatabase, alias);
  }
}

class CashAccount extends DataClass implements Insertable<CashAccount> {
  final int id;
  final String name;
  final String baseType;
  final String? accountSubtype;
  final double? openingBalance;
  final String? openingBalanceDate;
  final String? bankName;
  final String? bankAccountName;
  final String? bankAccountNo;
  final String? bankCode;
  final String? bankExtra;
  final String? upiId;
  final String? upiName;
  final String? paymentLink;
  final int? showOnPdf;
  final int? isActive;
  final String? notes;
  const CashAccount(
      {required this.id,
      required this.name,
      required this.baseType,
      this.accountSubtype,
      this.openingBalance,
      this.openingBalanceDate,
      this.bankName,
      this.bankAccountName,
      this.bankAccountNo,
      this.bankCode,
      this.bankExtra,
      this.upiId,
      this.upiName,
      this.paymentLink,
      this.showOnPdf,
      this.isActive,
      this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['baseType'] = Variable<String>(baseType);
    if (!nullToAbsent || accountSubtype != null) {
      map['accountSubtype'] = Variable<String>(accountSubtype);
    }
    if (!nullToAbsent || openingBalance != null) {
      map['openingBalance'] = Variable<double>(openingBalance);
    }
    if (!nullToAbsent || openingBalanceDate != null) {
      map['openingBalanceDate'] = Variable<String>(openingBalanceDate);
    }
    if (!nullToAbsent || bankName != null) {
      map['bankName'] = Variable<String>(bankName);
    }
    if (!nullToAbsent || bankAccountName != null) {
      map['bankAccountName'] = Variable<String>(bankAccountName);
    }
    if (!nullToAbsent || bankAccountNo != null) {
      map['bankAccountNo'] = Variable<String>(bankAccountNo);
    }
    if (!nullToAbsent || bankCode != null) {
      map['bankCode'] = Variable<String>(bankCode);
    }
    if (!nullToAbsent || bankExtra != null) {
      map['bankExtra'] = Variable<String>(bankExtra);
    }
    if (!nullToAbsent || upiId != null) {
      map['upiId'] = Variable<String>(upiId);
    }
    if (!nullToAbsent || upiName != null) {
      map['upiName'] = Variable<String>(upiName);
    }
    if (!nullToAbsent || paymentLink != null) {
      map['paymentLink'] = Variable<String>(paymentLink);
    }
    if (!nullToAbsent || showOnPdf != null) {
      map['showOnPdf'] = Variable<int>(showOnPdf);
    }
    if (!nullToAbsent || isActive != null) {
      map['isActive'] = Variable<int>(isActive);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  CashAccountsCompanion toCompanion(bool nullToAbsent) {
    return CashAccountsCompanion(
      id: Value(id),
      name: Value(name),
      baseType: Value(baseType),
      accountSubtype: accountSubtype == null && nullToAbsent
          ? const Value.absent()
          : Value(accountSubtype),
      openingBalance: openingBalance == null && nullToAbsent
          ? const Value.absent()
          : Value(openingBalance),
      openingBalanceDate: openingBalanceDate == null && nullToAbsent
          ? const Value.absent()
          : Value(openingBalanceDate),
      bankName: bankName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankName),
      bankAccountName: bankAccountName == null && nullToAbsent
          ? const Value.absent()
          : Value(bankAccountName),
      bankAccountNo: bankAccountNo == null && nullToAbsent
          ? const Value.absent()
          : Value(bankAccountNo),
      bankCode: bankCode == null && nullToAbsent
          ? const Value.absent()
          : Value(bankCode),
      bankExtra: bankExtra == null && nullToAbsent
          ? const Value.absent()
          : Value(bankExtra),
      upiId:
          upiId == null && nullToAbsent ? const Value.absent() : Value(upiId),
      upiName: upiName == null && nullToAbsent
          ? const Value.absent()
          : Value(upiName),
      paymentLink: paymentLink == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentLink),
      showOnPdf: showOnPdf == null && nullToAbsent
          ? const Value.absent()
          : Value(showOnPdf),
      isActive: isActive == null && nullToAbsent
          ? const Value.absent()
          : Value(isActive),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory CashAccount.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashAccount(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      baseType: serializer.fromJson<String>(json['baseType']),
      accountSubtype: serializer.fromJson<String?>(json['accountSubtype']),
      openingBalance: serializer.fromJson<double?>(json['openingBalance']),
      openingBalanceDate:
          serializer.fromJson<String?>(json['openingBalanceDate']),
      bankName: serializer.fromJson<String?>(json['bankName']),
      bankAccountName: serializer.fromJson<String?>(json['bankAccountName']),
      bankAccountNo: serializer.fromJson<String?>(json['bankAccountNo']),
      bankCode: serializer.fromJson<String?>(json['bankCode']),
      bankExtra: serializer.fromJson<String?>(json['bankExtra']),
      upiId: serializer.fromJson<String?>(json['upiId']),
      upiName: serializer.fromJson<String?>(json['upiName']),
      paymentLink: serializer.fromJson<String?>(json['paymentLink']),
      showOnPdf: serializer.fromJson<int?>(json['showOnPdf']),
      isActive: serializer.fromJson<int?>(json['isActive']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'baseType': serializer.toJson<String>(baseType),
      'accountSubtype': serializer.toJson<String?>(accountSubtype),
      'openingBalance': serializer.toJson<double?>(openingBalance),
      'openingBalanceDate': serializer.toJson<String?>(openingBalanceDate),
      'bankName': serializer.toJson<String?>(bankName),
      'bankAccountName': serializer.toJson<String?>(bankAccountName),
      'bankAccountNo': serializer.toJson<String?>(bankAccountNo),
      'bankCode': serializer.toJson<String?>(bankCode),
      'bankExtra': serializer.toJson<String?>(bankExtra),
      'upiId': serializer.toJson<String?>(upiId),
      'upiName': serializer.toJson<String?>(upiName),
      'paymentLink': serializer.toJson<String?>(paymentLink),
      'showOnPdf': serializer.toJson<int?>(showOnPdf),
      'isActive': serializer.toJson<int?>(isActive),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  CashAccount copyWith(
          {int? id,
          String? name,
          String? baseType,
          Value<String?> accountSubtype = const Value.absent(),
          Value<double?> openingBalance = const Value.absent(),
          Value<String?> openingBalanceDate = const Value.absent(),
          Value<String?> bankName = const Value.absent(),
          Value<String?> bankAccountName = const Value.absent(),
          Value<String?> bankAccountNo = const Value.absent(),
          Value<String?> bankCode = const Value.absent(),
          Value<String?> bankExtra = const Value.absent(),
          Value<String?> upiId = const Value.absent(),
          Value<String?> upiName = const Value.absent(),
          Value<String?> paymentLink = const Value.absent(),
          Value<int?> showOnPdf = const Value.absent(),
          Value<int?> isActive = const Value.absent(),
          Value<String?> notes = const Value.absent()}) =>
      CashAccount(
        id: id ?? this.id,
        name: name ?? this.name,
        baseType: baseType ?? this.baseType,
        accountSubtype:
            accountSubtype.present ? accountSubtype.value : this.accountSubtype,
        openingBalance:
            openingBalance.present ? openingBalance.value : this.openingBalance,
        openingBalanceDate: openingBalanceDate.present
            ? openingBalanceDate.value
            : this.openingBalanceDate,
        bankName: bankName.present ? bankName.value : this.bankName,
        bankAccountName: bankAccountName.present
            ? bankAccountName.value
            : this.bankAccountName,
        bankAccountNo:
            bankAccountNo.present ? bankAccountNo.value : this.bankAccountNo,
        bankCode: bankCode.present ? bankCode.value : this.bankCode,
        bankExtra: bankExtra.present ? bankExtra.value : this.bankExtra,
        upiId: upiId.present ? upiId.value : this.upiId,
        upiName: upiName.present ? upiName.value : this.upiName,
        paymentLink: paymentLink.present ? paymentLink.value : this.paymentLink,
        showOnPdf: showOnPdf.present ? showOnPdf.value : this.showOnPdf,
        isActive: isActive.present ? isActive.value : this.isActive,
        notes: notes.present ? notes.value : this.notes,
      );
  CashAccount copyWithCompanion(CashAccountsCompanion data) {
    return CashAccount(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      baseType: data.baseType.present ? data.baseType.value : this.baseType,
      accountSubtype: data.accountSubtype.present
          ? data.accountSubtype.value
          : this.accountSubtype,
      openingBalance: data.openingBalance.present
          ? data.openingBalance.value
          : this.openingBalance,
      openingBalanceDate: data.openingBalanceDate.present
          ? data.openingBalanceDate.value
          : this.openingBalanceDate,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      bankAccountName: data.bankAccountName.present
          ? data.bankAccountName.value
          : this.bankAccountName,
      bankAccountNo: data.bankAccountNo.present
          ? data.bankAccountNo.value
          : this.bankAccountNo,
      bankCode: data.bankCode.present ? data.bankCode.value : this.bankCode,
      bankExtra: data.bankExtra.present ? data.bankExtra.value : this.bankExtra,
      upiId: data.upiId.present ? data.upiId.value : this.upiId,
      upiName: data.upiName.present ? data.upiName.value : this.upiName,
      paymentLink:
          data.paymentLink.present ? data.paymentLink.value : this.paymentLink,
      showOnPdf: data.showOnPdf.present ? data.showOnPdf.value : this.showOnPdf,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashAccount(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('baseType: $baseType, ')
          ..write('accountSubtype: $accountSubtype, ')
          ..write('openingBalance: $openingBalance, ')
          ..write('openingBalanceDate: $openingBalanceDate, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountName: $bankAccountName, ')
          ..write('bankAccountNo: $bankAccountNo, ')
          ..write('bankCode: $bankCode, ')
          ..write('bankExtra: $bankExtra, ')
          ..write('upiId: $upiId, ')
          ..write('upiName: $upiName, ')
          ..write('paymentLink: $paymentLink, ')
          ..write('showOnPdf: $showOnPdf, ')
          ..write('isActive: $isActive, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      baseType,
      accountSubtype,
      openingBalance,
      openingBalanceDate,
      bankName,
      bankAccountName,
      bankAccountNo,
      bankCode,
      bankExtra,
      upiId,
      upiName,
      paymentLink,
      showOnPdf,
      isActive,
      notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashAccount &&
          other.id == this.id &&
          other.name == this.name &&
          other.baseType == this.baseType &&
          other.accountSubtype == this.accountSubtype &&
          other.openingBalance == this.openingBalance &&
          other.openingBalanceDate == this.openingBalanceDate &&
          other.bankName == this.bankName &&
          other.bankAccountName == this.bankAccountName &&
          other.bankAccountNo == this.bankAccountNo &&
          other.bankCode == this.bankCode &&
          other.bankExtra == this.bankExtra &&
          other.upiId == this.upiId &&
          other.upiName == this.upiName &&
          other.paymentLink == this.paymentLink &&
          other.showOnPdf == this.showOnPdf &&
          other.isActive == this.isActive &&
          other.notes == this.notes);
}

class CashAccountsCompanion extends UpdateCompanion<CashAccount> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> baseType;
  final Value<String?> accountSubtype;
  final Value<double?> openingBalance;
  final Value<String?> openingBalanceDate;
  final Value<String?> bankName;
  final Value<String?> bankAccountName;
  final Value<String?> bankAccountNo;
  final Value<String?> bankCode;
  final Value<String?> bankExtra;
  final Value<String?> upiId;
  final Value<String?> upiName;
  final Value<String?> paymentLink;
  final Value<int?> showOnPdf;
  final Value<int?> isActive;
  final Value<String?> notes;
  const CashAccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.baseType = const Value.absent(),
    this.accountSubtype = const Value.absent(),
    this.openingBalance = const Value.absent(),
    this.openingBalanceDate = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountName = const Value.absent(),
    this.bankAccountNo = const Value.absent(),
    this.bankCode = const Value.absent(),
    this.bankExtra = const Value.absent(),
    this.upiId = const Value.absent(),
    this.upiName = const Value.absent(),
    this.paymentLink = const Value.absent(),
    this.showOnPdf = const Value.absent(),
    this.isActive = const Value.absent(),
    this.notes = const Value.absent(),
  });
  CashAccountsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.baseType = const Value.absent(),
    this.accountSubtype = const Value.absent(),
    this.openingBalance = const Value.absent(),
    this.openingBalanceDate = const Value.absent(),
    this.bankName = const Value.absent(),
    this.bankAccountName = const Value.absent(),
    this.bankAccountNo = const Value.absent(),
    this.bankCode = const Value.absent(),
    this.bankExtra = const Value.absent(),
    this.upiId = const Value.absent(),
    this.upiName = const Value.absent(),
    this.paymentLink = const Value.absent(),
    this.showOnPdf = const Value.absent(),
    this.isActive = const Value.absent(),
    this.notes = const Value.absent(),
  }) : name = Value(name);
  static Insertable<CashAccount> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? baseType,
    Expression<String>? accountSubtype,
    Expression<double>? openingBalance,
    Expression<String>? openingBalanceDate,
    Expression<String>? bankName,
    Expression<String>? bankAccountName,
    Expression<String>? bankAccountNo,
    Expression<String>? bankCode,
    Expression<String>? bankExtra,
    Expression<String>? upiId,
    Expression<String>? upiName,
    Expression<String>? paymentLink,
    Expression<int>? showOnPdf,
    Expression<int>? isActive,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (baseType != null) 'baseType': baseType,
      if (accountSubtype != null) 'accountSubtype': accountSubtype,
      if (openingBalance != null) 'openingBalance': openingBalance,
      if (openingBalanceDate != null) 'openingBalanceDate': openingBalanceDate,
      if (bankName != null) 'bankName': bankName,
      if (bankAccountName != null) 'bankAccountName': bankAccountName,
      if (bankAccountNo != null) 'bankAccountNo': bankAccountNo,
      if (bankCode != null) 'bankCode': bankCode,
      if (bankExtra != null) 'bankExtra': bankExtra,
      if (upiId != null) 'upiId': upiId,
      if (upiName != null) 'upiName': upiName,
      if (paymentLink != null) 'paymentLink': paymentLink,
      if (showOnPdf != null) 'showOnPdf': showOnPdf,
      if (isActive != null) 'isActive': isActive,
      if (notes != null) 'notes': notes,
    });
  }

  CashAccountsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? baseType,
      Value<String?>? accountSubtype,
      Value<double?>? openingBalance,
      Value<String?>? openingBalanceDate,
      Value<String?>? bankName,
      Value<String?>? bankAccountName,
      Value<String?>? bankAccountNo,
      Value<String?>? bankCode,
      Value<String?>? bankExtra,
      Value<String?>? upiId,
      Value<String?>? upiName,
      Value<String?>? paymentLink,
      Value<int?>? showOnPdf,
      Value<int?>? isActive,
      Value<String?>? notes}) {
    return CashAccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      baseType: baseType ?? this.baseType,
      accountSubtype: accountSubtype ?? this.accountSubtype,
      openingBalance: openingBalance ?? this.openingBalance,
      openingBalanceDate: openingBalanceDate ?? this.openingBalanceDate,
      bankName: bankName ?? this.bankName,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      bankAccountNo: bankAccountNo ?? this.bankAccountNo,
      bankCode: bankCode ?? this.bankCode,
      bankExtra: bankExtra ?? this.bankExtra,
      upiId: upiId ?? this.upiId,
      upiName: upiName ?? this.upiName,
      paymentLink: paymentLink ?? this.paymentLink,
      showOnPdf: showOnPdf ?? this.showOnPdf,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (baseType.present) {
      map['baseType'] = Variable<String>(baseType.value);
    }
    if (accountSubtype.present) {
      map['accountSubtype'] = Variable<String>(accountSubtype.value);
    }
    if (openingBalance.present) {
      map['openingBalance'] = Variable<double>(openingBalance.value);
    }
    if (openingBalanceDate.present) {
      map['openingBalanceDate'] = Variable<String>(openingBalanceDate.value);
    }
    if (bankName.present) {
      map['bankName'] = Variable<String>(bankName.value);
    }
    if (bankAccountName.present) {
      map['bankAccountName'] = Variable<String>(bankAccountName.value);
    }
    if (bankAccountNo.present) {
      map['bankAccountNo'] = Variable<String>(bankAccountNo.value);
    }
    if (bankCode.present) {
      map['bankCode'] = Variable<String>(bankCode.value);
    }
    if (bankExtra.present) {
      map['bankExtra'] = Variable<String>(bankExtra.value);
    }
    if (upiId.present) {
      map['upiId'] = Variable<String>(upiId.value);
    }
    if (upiName.present) {
      map['upiName'] = Variable<String>(upiName.value);
    }
    if (paymentLink.present) {
      map['paymentLink'] = Variable<String>(paymentLink.value);
    }
    if (showOnPdf.present) {
      map['showOnPdf'] = Variable<int>(showOnPdf.value);
    }
    if (isActive.present) {
      map['isActive'] = Variable<int>(isActive.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashAccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('baseType: $baseType, ')
          ..write('accountSubtype: $accountSubtype, ')
          ..write('openingBalance: $openingBalance, ')
          ..write('openingBalanceDate: $openingBalanceDate, ')
          ..write('bankName: $bankName, ')
          ..write('bankAccountName: $bankAccountName, ')
          ..write('bankAccountNo: $bankAccountNo, ')
          ..write('bankCode: $bankCode, ')
          ..write('bankExtra: $bankExtra, ')
          ..write('upiId: $upiId, ')
          ..write('upiName: $upiName, ')
          ..write('paymentLink: $paymentLink, ')
          ..write('showOnPdf: $showOnPdf, ')
          ..write('isActive: $isActive, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $AuditLogsTable extends AuditLogs
    with TableInfo<$AuditLogsTable, AuditLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entityType', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityIdMeta =
      const VerificationMeta('entityId');
  @override
  late final GeneratedColumn<int> entityId = GeneratedColumn<int>(
      'entityId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
      'action', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _summaryMeta =
      const VerificationMeta('summary');
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
      'summary', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _beforeJsonMeta =
      const VerificationMeta('beforeJson');
  @override
  late final GeneratedColumn<String> beforeJson = GeneratedColumn<String>(
      'beforeJson', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _afterJsonMeta =
      const VerificationMeta('afterJson');
  @override
  late final GeneratedColumn<String> afterJson = GeneratedColumn<String>(
      'afterJson', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'createdAt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entityType,
        entityId,
        action,
        summary,
        beforeJson,
        afterJson,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_logs';
  @override
  VerificationContext validateIntegrity(Insertable<AuditLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entityType')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entityType']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entityId')) {
      context.handle(_entityIdMeta,
          entityId.isAcceptableOrUnknown(data['entityId']!, _entityIdMeta));
    }
    if (data.containsKey('action')) {
      context.handle(_actionMeta,
          action.isAcceptableOrUnknown(data['action']!, _actionMeta));
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(_summaryMeta,
          summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta));
    }
    if (data.containsKey('beforeJson')) {
      context.handle(
          _beforeJsonMeta,
          beforeJson.isAcceptableOrUnknown(
              data['beforeJson']!, _beforeJsonMeta));
    }
    if (data.containsKey('afterJson')) {
      context.handle(_afterJsonMeta,
          afterJson.isAcceptableOrUnknown(data['afterJson']!, _afterJsonMeta));
    }
    if (data.containsKey('createdAt')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entityType'])!,
      entityId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}entityId']),
      action: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action'])!,
      summary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary']),
      beforeJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}beforeJson']),
      afterJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}afterJson']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}createdAt'])!,
    );
  }

  @override
  $AuditLogsTable createAlias(String alias) {
    return $AuditLogsTable(attachedDatabase, alias);
  }
}

class AuditLog extends DataClass implements Insertable<AuditLog> {
  final int id;
  final String entityType;
  final int? entityId;
  final String action;
  final String? summary;
  final String? beforeJson;
  final String? afterJson;
  final String createdAt;
  const AuditLog(
      {required this.id,
      required this.entityType,
      this.entityId,
      required this.action,
      this.summary,
      this.beforeJson,
      this.afterJson,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entityType'] = Variable<String>(entityType);
    if (!nullToAbsent || entityId != null) {
      map['entityId'] = Variable<int>(entityId);
    }
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    if (!nullToAbsent || beforeJson != null) {
      map['beforeJson'] = Variable<String>(beforeJson);
    }
    if (!nullToAbsent || afterJson != null) {
      map['afterJson'] = Variable<String>(afterJson);
    }
    map['createdAt'] = Variable<String>(createdAt);
    return map;
  }

  AuditLogsCompanion toCompanion(bool nullToAbsent) {
    return AuditLogsCompanion(
      id: Value(id),
      entityType: Value(entityType),
      entityId: entityId == null && nullToAbsent
          ? const Value.absent()
          : Value(entityId),
      action: Value(action),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
      beforeJson: beforeJson == null && nullToAbsent
          ? const Value.absent()
          : Value(beforeJson),
      afterJson: afterJson == null && nullToAbsent
          ? const Value.absent()
          : Value(afterJson),
      createdAt: Value(createdAt),
    );
  }

  factory AuditLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditLog(
      id: serializer.fromJson<int>(json['id']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<int?>(json['entityId']),
      action: serializer.fromJson<String>(json['action']),
      summary: serializer.fromJson<String?>(json['summary']),
      beforeJson: serializer.fromJson<String?>(json['beforeJson']),
      afterJson: serializer.fromJson<String?>(json['afterJson']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<int?>(entityId),
      'action': serializer.toJson<String>(action),
      'summary': serializer.toJson<String?>(summary),
      'beforeJson': serializer.toJson<String?>(beforeJson),
      'afterJson': serializer.toJson<String?>(afterJson),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  AuditLog copyWith(
          {int? id,
          String? entityType,
          Value<int?> entityId = const Value.absent(),
          String? action,
          Value<String?> summary = const Value.absent(),
          Value<String?> beforeJson = const Value.absent(),
          Value<String?> afterJson = const Value.absent(),
          String? createdAt}) =>
      AuditLog(
        id: id ?? this.id,
        entityType: entityType ?? this.entityType,
        entityId: entityId.present ? entityId.value : this.entityId,
        action: action ?? this.action,
        summary: summary.present ? summary.value : this.summary,
        beforeJson: beforeJson.present ? beforeJson.value : this.beforeJson,
        afterJson: afterJson.present ? afterJson.value : this.afterJson,
        createdAt: createdAt ?? this.createdAt,
      );
  AuditLog copyWithCompanion(AuditLogsCompanion data) {
    return AuditLog(
      id: data.id.present ? data.id.value : this.id,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      action: data.action.present ? data.action.value : this.action,
      summary: data.summary.present ? data.summary.value : this.summary,
      beforeJson:
          data.beforeJson.present ? data.beforeJson.value : this.beforeJson,
      afterJson: data.afterJson.present ? data.afterJson.value : this.afterJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditLog(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('summary: $summary, ')
          ..write('beforeJson: $beforeJson, ')
          ..write('afterJson: $afterJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entityType, entityId, action, summary,
      beforeJson, afterJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditLog &&
          other.id == this.id &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.action == this.action &&
          other.summary == this.summary &&
          other.beforeJson == this.beforeJson &&
          other.afterJson == this.afterJson &&
          other.createdAt == this.createdAt);
}

class AuditLogsCompanion extends UpdateCompanion<AuditLog> {
  final Value<int> id;
  final Value<String> entityType;
  final Value<int?> entityId;
  final Value<String> action;
  final Value<String?> summary;
  final Value<String?> beforeJson;
  final Value<String?> afterJson;
  final Value<String> createdAt;
  const AuditLogsCompanion({
    this.id = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.action = const Value.absent(),
    this.summary = const Value.absent(),
    this.beforeJson = const Value.absent(),
    this.afterJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AuditLogsCompanion.insert({
    this.id = const Value.absent(),
    required String entityType,
    this.entityId = const Value.absent(),
    required String action,
    this.summary = const Value.absent(),
    this.beforeJson = const Value.absent(),
    this.afterJson = const Value.absent(),
    required String createdAt,
  })  : entityType = Value(entityType),
        action = Value(action),
        createdAt = Value(createdAt);
  static Insertable<AuditLog> custom({
    Expression<int>? id,
    Expression<String>? entityType,
    Expression<int>? entityId,
    Expression<String>? action,
    Expression<String>? summary,
    Expression<String>? beforeJson,
    Expression<String>? afterJson,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entityType != null) 'entityType': entityType,
      if (entityId != null) 'entityId': entityId,
      if (action != null) 'action': action,
      if (summary != null) 'summary': summary,
      if (beforeJson != null) 'beforeJson': beforeJson,
      if (afterJson != null) 'afterJson': afterJson,
      if (createdAt != null) 'createdAt': createdAt,
    });
  }

  AuditLogsCompanion copyWith(
      {Value<int>? id,
      Value<String>? entityType,
      Value<int?>? entityId,
      Value<String>? action,
      Value<String?>? summary,
      Value<String?>? beforeJson,
      Value<String?>? afterJson,
      Value<String>? createdAt}) {
    return AuditLogsCompanion(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      action: action ?? this.action,
      summary: summary ?? this.summary,
      beforeJson: beforeJson ?? this.beforeJson,
      afterJson: afterJson ?? this.afterJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entityType.present) {
      map['entityType'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entityId'] = Variable<int>(entityId.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (beforeJson.present) {
      map['beforeJson'] = Variable<String>(beforeJson.value);
    }
    if (afterJson.present) {
      map['afterJson'] = Variable<String>(afterJson.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogsCompanion(')
          ..write('id: $id, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('action: $action, ')
          ..write('summary: $summary, ')
          ..write('beforeJson: $beforeJson, ')
          ..write('afterJson: $afterJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ChartOfAccountsTable extends ChartOfAccounts
    with TableInfo<$ChartOfAccountsTable, ChartOfAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChartOfAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
      'code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isSystemMeta =
      const VerificationMeta('isSystem');
  @override
  late final GeneratedColumn<int> isSystem = GeneratedColumn<int>(
      'isSystem', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  @override
  List<GeneratedColumn> get $columns => [code, name, type, isSystem];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chart_of_accounts';
  @override
  VerificationContext validateIntegrity(Insertable<ChartOfAccount> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
          _codeMeta, code.isAcceptableOrUnknown(data['code']!, _codeMeta));
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('isSystem')) {
      context.handle(_isSystemMeta,
          isSystem.isAcceptableOrUnknown(data['isSystem']!, _isSystemMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  ChartOfAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChartOfAccount(
      code: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}code'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      isSystem: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}isSystem']),
    );
  }

  @override
  $ChartOfAccountsTable createAlias(String alias) {
    return $ChartOfAccountsTable(attachedDatabase, alias);
  }
}

class ChartOfAccount extends DataClass implements Insertable<ChartOfAccount> {
  final String code;
  final String name;
  final String type;
  final int? isSystem;
  const ChartOfAccount(
      {required this.code,
      required this.name,
      required this.type,
      this.isSystem});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || isSystem != null) {
      map['isSystem'] = Variable<int>(isSystem);
    }
    return map;
  }

  ChartOfAccountsCompanion toCompanion(bool nullToAbsent) {
    return ChartOfAccountsCompanion(
      code: Value(code),
      name: Value(name),
      type: Value(type),
      isSystem: isSystem == null && nullToAbsent
          ? const Value.absent()
          : Value(isSystem),
    );
  }

  factory ChartOfAccount.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChartOfAccount(
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      isSystem: serializer.fromJson<int?>(json['isSystem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'isSystem': serializer.toJson<int?>(isSystem),
    };
  }

  ChartOfAccount copyWith(
          {String? code,
          String? name,
          String? type,
          Value<int?> isSystem = const Value.absent()}) =>
      ChartOfAccount(
        code: code ?? this.code,
        name: name ?? this.name,
        type: type ?? this.type,
        isSystem: isSystem.present ? isSystem.value : this.isSystem,
      );
  ChartOfAccount copyWithCompanion(ChartOfAccountsCompanion data) {
    return ChartOfAccount(
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      isSystem: data.isSystem.present ? data.isSystem.value : this.isSystem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChartOfAccount(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('isSystem: $isSystem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(code, name, type, isSystem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChartOfAccount &&
          other.code == this.code &&
          other.name == this.name &&
          other.type == this.type &&
          other.isSystem == this.isSystem);
}

class ChartOfAccountsCompanion extends UpdateCompanion<ChartOfAccount> {
  final Value<String> code;
  final Value<String> name;
  final Value<String> type;
  final Value<int?> isSystem;
  final Value<int> rowid;
  const ChartOfAccountsCompanion({
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChartOfAccountsCompanion.insert({
    required String code,
    required String name,
    required String type,
    this.isSystem = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : code = Value(code),
        name = Value(name),
        type = Value(type);
  static Insertable<ChartOfAccount> custom({
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? isSystem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (isSystem != null) 'isSystem': isSystem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChartOfAccountsCompanion copyWith(
      {Value<String>? code,
      Value<String>? name,
      Value<String>? type,
      Value<int?>? isSystem,
      Value<int>? rowid}) {
    return ChartOfAccountsCompanion(
      code: code ?? this.code,
      name: name ?? this.name,
      type: type ?? this.type,
      isSystem: isSystem ?? this.isSystem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (isSystem.present) {
      map['isSystem'] = Variable<int>(isSystem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChartOfAccountsCompanion(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('isSystem: $isSystem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalEntriesTable extends JournalEntries
    with TableInfo<$JournalEntriesTable, JournalEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _entryNoMeta =
      const VerificationMeta('entryNo');
  @override
  late final GeneratedColumn<String> entryNo = GeneratedColumn<String>(
      'entryNo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _entryDateMeta =
      const VerificationMeta('entryDate');
  @override
  late final GeneratedColumn<String> entryDate = GeneratedColumn<String>(
      'entryDate', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceTypeMeta =
      const VerificationMeta('sourceType');
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
      'sourceType', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _sourceIdMeta =
      const VerificationMeta('sourceId');
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
      'sourceId', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
      'memo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
      'createdAt', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, entryNo, entryDate, sourceType, sourceId, memo, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_entries';
  @override
  VerificationContext validateIntegrity(Insertable<JournalEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entryNo')) {
      context.handle(_entryNoMeta,
          entryNo.isAcceptableOrUnknown(data['entryNo']!, _entryNoMeta));
    }
    if (data.containsKey('entryDate')) {
      context.handle(_entryDateMeta,
          entryDate.isAcceptableOrUnknown(data['entryDate']!, _entryDateMeta));
    } else if (isInserting) {
      context.missing(_entryDateMeta);
    }
    if (data.containsKey('sourceType')) {
      context.handle(
          _sourceTypeMeta,
          sourceType.isAcceptableOrUnknown(
              data['sourceType']!, _sourceTypeMeta));
    }
    if (data.containsKey('sourceId')) {
      context.handle(_sourceIdMeta,
          sourceId.isAcceptableOrUnknown(data['sourceId']!, _sourceIdMeta));
    }
    if (data.containsKey('memo')) {
      context.handle(
          _memoMeta, memo.isAcceptableOrUnknown(data['memo']!, _memoMeta));
    }
    if (data.containsKey('createdAt')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JournalEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      entryNo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entryNo']),
      entryDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entryDate'])!,
      sourceType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sourceType']),
      sourceId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sourceId']),
      memo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}memo']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}createdAt'])!,
    );
  }

  @override
  $JournalEntriesTable createAlias(String alias) {
    return $JournalEntriesTable(attachedDatabase, alias);
  }
}

class JournalEntry extends DataClass implements Insertable<JournalEntry> {
  final int id;
  final String? entryNo;
  final String entryDate;
  final String? sourceType;
  final int? sourceId;
  final String? memo;
  final String createdAt;
  const JournalEntry(
      {required this.id,
      this.entryNo,
      required this.entryDate,
      this.sourceType,
      this.sourceId,
      this.memo,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || entryNo != null) {
      map['entryNo'] = Variable<String>(entryNo);
    }
    map['entryDate'] = Variable<String>(entryDate);
    if (!nullToAbsent || sourceType != null) {
      map['sourceType'] = Variable<String>(sourceType);
    }
    if (!nullToAbsent || sourceId != null) {
      map['sourceId'] = Variable<int>(sourceId);
    }
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    map['createdAt'] = Variable<String>(createdAt);
    return map;
  }

  JournalEntriesCompanion toCompanion(bool nullToAbsent) {
    return JournalEntriesCompanion(
      id: Value(id),
      entryNo: entryNo == null && nullToAbsent
          ? const Value.absent()
          : Value(entryNo),
      entryDate: Value(entryDate),
      sourceType: sourceType == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceType),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      createdAt: Value(createdAt),
    );
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalEntry(
      id: serializer.fromJson<int>(json['id']),
      entryNo: serializer.fromJson<String?>(json['entryNo']),
      entryDate: serializer.fromJson<String>(json['entryDate']),
      sourceType: serializer.fromJson<String?>(json['sourceType']),
      sourceId: serializer.fromJson<int?>(json['sourceId']),
      memo: serializer.fromJson<String?>(json['memo']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entryNo': serializer.toJson<String?>(entryNo),
      'entryDate': serializer.toJson<String>(entryDate),
      'sourceType': serializer.toJson<String?>(sourceType),
      'sourceId': serializer.toJson<int?>(sourceId),
      'memo': serializer.toJson<String?>(memo),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  JournalEntry copyWith(
          {int? id,
          Value<String?> entryNo = const Value.absent(),
          String? entryDate,
          Value<String?> sourceType = const Value.absent(),
          Value<int?> sourceId = const Value.absent(),
          Value<String?> memo = const Value.absent(),
          String? createdAt}) =>
      JournalEntry(
        id: id ?? this.id,
        entryNo: entryNo.present ? entryNo.value : this.entryNo,
        entryDate: entryDate ?? this.entryDate,
        sourceType: sourceType.present ? sourceType.value : this.sourceType,
        sourceId: sourceId.present ? sourceId.value : this.sourceId,
        memo: memo.present ? memo.value : this.memo,
        createdAt: createdAt ?? this.createdAt,
      );
  JournalEntry copyWithCompanion(JournalEntriesCompanion data) {
    return JournalEntry(
      id: data.id.present ? data.id.value : this.id,
      entryNo: data.entryNo.present ? data.entryNo.value : this.entryNo,
      entryDate: data.entryDate.present ? data.entryDate.value : this.entryDate,
      sourceType:
          data.sourceType.present ? data.sourceType.value : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      memo: data.memo.present ? data.memo.value : this.memo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntry(')
          ..write('id: $id, ')
          ..write('entryNo: $entryNo, ')
          ..write('entryDate: $entryDate, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('memo: $memo, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, entryNo, entryDate, sourceType, sourceId, memo, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalEntry &&
          other.id == this.id &&
          other.entryNo == this.entryNo &&
          other.entryDate == this.entryDate &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.memo == this.memo &&
          other.createdAt == this.createdAt);
}

class JournalEntriesCompanion extends UpdateCompanion<JournalEntry> {
  final Value<int> id;
  final Value<String?> entryNo;
  final Value<String> entryDate;
  final Value<String?> sourceType;
  final Value<int?> sourceId;
  final Value<String?> memo;
  final Value<String> createdAt;
  const JournalEntriesCompanion({
    this.id = const Value.absent(),
    this.entryNo = const Value.absent(),
    this.entryDate = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.memo = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  JournalEntriesCompanion.insert({
    this.id = const Value.absent(),
    this.entryNo = const Value.absent(),
    required String entryDate,
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.memo = const Value.absent(),
    required String createdAt,
  })  : entryDate = Value(entryDate),
        createdAt = Value(createdAt);
  static Insertable<JournalEntry> custom({
    Expression<int>? id,
    Expression<String>? entryNo,
    Expression<String>? entryDate,
    Expression<String>? sourceType,
    Expression<int>? sourceId,
    Expression<String>? memo,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entryNo != null) 'entryNo': entryNo,
      if (entryDate != null) 'entryDate': entryDate,
      if (sourceType != null) 'sourceType': sourceType,
      if (sourceId != null) 'sourceId': sourceId,
      if (memo != null) 'memo': memo,
      if (createdAt != null) 'createdAt': createdAt,
    });
  }

  JournalEntriesCompanion copyWith(
      {Value<int>? id,
      Value<String?>? entryNo,
      Value<String>? entryDate,
      Value<String?>? sourceType,
      Value<int?>? sourceId,
      Value<String?>? memo,
      Value<String>? createdAt}) {
    return JournalEntriesCompanion(
      id: id ?? this.id,
      entryNo: entryNo ?? this.entryNo,
      entryDate: entryDate ?? this.entryDate,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      memo: memo ?? this.memo,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entryNo.present) {
      map['entryNo'] = Variable<String>(entryNo.value);
    }
    if (entryDate.present) {
      map['entryDate'] = Variable<String>(entryDate.value);
    }
    if (sourceType.present) {
      map['sourceType'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['sourceId'] = Variable<int>(sourceId.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalEntriesCompanion(')
          ..write('id: $id, ')
          ..write('entryNo: $entryNo, ')
          ..write('entryDate: $entryDate, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('memo: $memo, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $JournalLinesTable extends JournalLines
    with TableInfo<$JournalLinesTable, JournalLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _journalEntryIdMeta =
      const VerificationMeta('journalEntryId');
  @override
  late final GeneratedColumn<int> journalEntryId = GeneratedColumn<int>(
      'journalEntryId', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES journal_entries (id) ON DELETE CASCADE'));
  static const VerificationMeta _accountCodeMeta =
      const VerificationMeta('accountCode');
  @override
  late final GeneratedColumn<String> accountCode = GeneratedColumn<String>(
      'accountCode', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _debitMeta = const VerificationMeta('debit');
  @override
  late final GeneratedColumn<double> debit = GeneratedColumn<double>(
      'debit', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _creditMeta = const VerificationMeta('credit');
  @override
  late final GeneratedColumn<double> credit = GeneratedColumn<double>(
      'credit', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
      'memo', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, journalEntryId, accountCode, debit, credit, memo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_lines';
  @override
  VerificationContext validateIntegrity(Insertable<JournalLine> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('journalEntryId')) {
      context.handle(
          _journalEntryIdMeta,
          journalEntryId.isAcceptableOrUnknown(
              data['journalEntryId']!, _journalEntryIdMeta));
    } else if (isInserting) {
      context.missing(_journalEntryIdMeta);
    }
    if (data.containsKey('accountCode')) {
      context.handle(
          _accountCodeMeta,
          accountCode.isAcceptableOrUnknown(
              data['accountCode']!, _accountCodeMeta));
    } else if (isInserting) {
      context.missing(_accountCodeMeta);
    }
    if (data.containsKey('debit')) {
      context.handle(
          _debitMeta, debit.isAcceptableOrUnknown(data['debit']!, _debitMeta));
    }
    if (data.containsKey('credit')) {
      context.handle(_creditMeta,
          credit.isAcceptableOrUnknown(data['credit']!, _creditMeta));
    }
    if (data.containsKey('memo')) {
      context.handle(
          _memoMeta, memo.isAcceptableOrUnknown(data['memo']!, _memoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JournalLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalLine(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      journalEntryId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}journalEntryId'])!,
      accountCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}accountCode'])!,
      debit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}debit'])!,
      credit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}credit'])!,
      memo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}memo']),
    );
  }

  @override
  $JournalLinesTable createAlias(String alias) {
    return $JournalLinesTable(attachedDatabase, alias);
  }
}

class JournalLine extends DataClass implements Insertable<JournalLine> {
  final int id;
  final int journalEntryId;
  final String accountCode;
  final double debit;
  final double credit;
  final String? memo;
  const JournalLine(
      {required this.id,
      required this.journalEntryId,
      required this.accountCode,
      required this.debit,
      required this.credit,
      this.memo});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['journalEntryId'] = Variable<int>(journalEntryId);
    map['accountCode'] = Variable<String>(accountCode);
    map['debit'] = Variable<double>(debit);
    map['credit'] = Variable<double>(credit);
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    return map;
  }

  JournalLinesCompanion toCompanion(bool nullToAbsent) {
    return JournalLinesCompanion(
      id: Value(id),
      journalEntryId: Value(journalEntryId),
      accountCode: Value(accountCode),
      debit: Value(debit),
      credit: Value(credit),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
    );
  }

  factory JournalLine.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalLine(
      id: serializer.fromJson<int>(json['id']),
      journalEntryId: serializer.fromJson<int>(json['journalEntryId']),
      accountCode: serializer.fromJson<String>(json['accountCode']),
      debit: serializer.fromJson<double>(json['debit']),
      credit: serializer.fromJson<double>(json['credit']),
      memo: serializer.fromJson<String?>(json['memo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'journalEntryId': serializer.toJson<int>(journalEntryId),
      'accountCode': serializer.toJson<String>(accountCode),
      'debit': serializer.toJson<double>(debit),
      'credit': serializer.toJson<double>(credit),
      'memo': serializer.toJson<String?>(memo),
    };
  }

  JournalLine copyWith(
          {int? id,
          int? journalEntryId,
          String? accountCode,
          double? debit,
          double? credit,
          Value<String?> memo = const Value.absent()}) =>
      JournalLine(
        id: id ?? this.id,
        journalEntryId: journalEntryId ?? this.journalEntryId,
        accountCode: accountCode ?? this.accountCode,
        debit: debit ?? this.debit,
        credit: credit ?? this.credit,
        memo: memo.present ? memo.value : this.memo,
      );
  JournalLine copyWithCompanion(JournalLinesCompanion data) {
    return JournalLine(
      id: data.id.present ? data.id.value : this.id,
      journalEntryId: data.journalEntryId.present
          ? data.journalEntryId.value
          : this.journalEntryId,
      accountCode:
          data.accountCode.present ? data.accountCode.value : this.accountCode,
      debit: data.debit.present ? data.debit.value : this.debit,
      credit: data.credit.present ? data.credit.value : this.credit,
      memo: data.memo.present ? data.memo.value : this.memo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalLine(')
          ..write('id: $id, ')
          ..write('journalEntryId: $journalEntryId, ')
          ..write('accountCode: $accountCode, ')
          ..write('debit: $debit, ')
          ..write('credit: $credit, ')
          ..write('memo: $memo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, journalEntryId, accountCode, debit, credit, memo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalLine &&
          other.id == this.id &&
          other.journalEntryId == this.journalEntryId &&
          other.accountCode == this.accountCode &&
          other.debit == this.debit &&
          other.credit == this.credit &&
          other.memo == this.memo);
}

class JournalLinesCompanion extends UpdateCompanion<JournalLine> {
  final Value<int> id;
  final Value<int> journalEntryId;
  final Value<String> accountCode;
  final Value<double> debit;
  final Value<double> credit;
  final Value<String?> memo;
  const JournalLinesCompanion({
    this.id = const Value.absent(),
    this.journalEntryId = const Value.absent(),
    this.accountCode = const Value.absent(),
    this.debit = const Value.absent(),
    this.credit = const Value.absent(),
    this.memo = const Value.absent(),
  });
  JournalLinesCompanion.insert({
    this.id = const Value.absent(),
    required int journalEntryId,
    required String accountCode,
    this.debit = const Value.absent(),
    this.credit = const Value.absent(),
    this.memo = const Value.absent(),
  })  : journalEntryId = Value(journalEntryId),
        accountCode = Value(accountCode);
  static Insertable<JournalLine> custom({
    Expression<int>? id,
    Expression<int>? journalEntryId,
    Expression<String>? accountCode,
    Expression<double>? debit,
    Expression<double>? credit,
    Expression<String>? memo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (journalEntryId != null) 'journalEntryId': journalEntryId,
      if (accountCode != null) 'accountCode': accountCode,
      if (debit != null) 'debit': debit,
      if (credit != null) 'credit': credit,
      if (memo != null) 'memo': memo,
    });
  }

  JournalLinesCompanion copyWith(
      {Value<int>? id,
      Value<int>? journalEntryId,
      Value<String>? accountCode,
      Value<double>? debit,
      Value<double>? credit,
      Value<String?>? memo}) {
    return JournalLinesCompanion(
      id: id ?? this.id,
      journalEntryId: journalEntryId ?? this.journalEntryId,
      accountCode: accountCode ?? this.accountCode,
      debit: debit ?? this.debit,
      credit: credit ?? this.credit,
      memo: memo ?? this.memo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (journalEntryId.present) {
      map['journalEntryId'] = Variable<int>(journalEntryId.value);
    }
    if (accountCode.present) {
      map['accountCode'] = Variable<String>(accountCode.value);
    }
    if (debit.present) {
      map['debit'] = Variable<double>(debit.value);
    }
    if (credit.present) {
      map['credit'] = Variable<double>(credit.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalLinesCompanion(')
          ..write('id: $id, ')
          ..write('journalEntryId: $journalEntryId, ')
          ..write('accountCode: $accountCode, ')
          ..write('debit: $debit, ')
          ..write('credit: $credit, ')
          ..write('memo: $memo')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $RentalsTable rentals = $RentalsTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $OrdersTable orders = $OrdersTable(this);
  late final $PaymentLogsTable paymentLogs = $PaymentLogsTable(this);
  late final $VendorPaymentLogsTable vendorPaymentLogs =
      $VendorPaymentLogsTable(this);
  late final $BusinessInfosTable businessInfos = $BusinessInfosTable(this);
  late final $SequencesTable sequences = $SequencesTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $SuppliersTable suppliers = $SuppliersTable(this);
  late final $PurchaseOrdersTable purchaseOrders = $PurchaseOrdersTable(this);
  late final $PurchaseOrderItemsTable purchaseOrderItems =
      $PurchaseOrderItemsTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $MaintenanceLogsTable maintenanceLogs =
      $MaintenanceLogsTable(this);
  late final $CreditDebitNotesTable creditDebitNotes =
      $CreditDebitNotesTable(this);
  late final $NoteAllocationsTable noteAllocations =
      $NoteAllocationsTable(this);
  late final $CreditDebitNoteItemsTable creditDebitNoteItems =
      $CreditDebitNoteItemsTable(this);
  late final $ExpenseCategoriesTable expenseCategories =
      $ExpenseCategoriesTable(this);
  late final $AssetUnitsTable assetUnits = $AssetUnitsTable(this);
  late final $CashAccountsTable cashAccounts = $CashAccountsTable(this);
  late final $AuditLogsTable auditLogs = $AuditLogsTable(this);
  late final $ChartOfAccountsTable chartOfAccounts =
      $ChartOfAccountsTable(this);
  late final $JournalEntriesTable journalEntries = $JournalEntriesTable(this);
  late final $JournalLinesTable journalLines = $JournalLinesTable(this);
  late final ItemsDao itemsDao = ItemsDao(this as AppDatabase);
  late final PartiesDao partiesDao = PartiesDao(this as AppDatabase);
  late final OrdersDao ordersDao = OrdersDao(this as AppDatabase);
  late final PurchaseOrdersDao purchaseOrdersDao =
      PurchaseOrdersDao(this as AppDatabase);
  late final FinanceDao financeDao = FinanceDao(this as AppDatabase);
  late final ReportsDao reportsDao = ReportsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        items,
        rentals,
        customers,
        orders,
        paymentLogs,
        vendorPaymentLogs,
        businessInfos,
        sequences,
        expenses,
        suppliers,
        purchaseOrders,
        purchaseOrderItems,
        attachments,
        maintenanceLogs,
        creditDebitNotes,
        noteAllocations,
        creditDebitNoteItems,
        expenseCategories,
        assetUnits,
        cashAccounts,
        auditLogs,
        chartOfAccounts,
        journalEntries,
        journalLines
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('items',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('maintenance_logs', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('items',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('asset_units', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('journal_entries',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('journal_lines', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> category,
  Value<int> total,
  Value<int?> rented,
  Value<int?> lostQty,
  Value<String?> notes,
  Value<double?> purchasePrice,
  Value<String?> purchaseDate,
  Value<int?> expectedLifeMonths,
  Value<int?> supplierId,
  Value<double?> defaultTaxRate,
  Value<String?> taxCode,
  Value<String?> billingUnit,
  Value<String?> unit,
  Value<double?> defaultRentalRate,
  Value<double?> defaultSalePrice,
  Value<int?> underRepairQty,
  Value<int?> trackSerials,
  Value<String?> itemType,
  Value<String?> rentalTaxCode,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> category,
  Value<int> total,
  Value<int?> rented,
  Value<int?> lostQty,
  Value<String?> notes,
  Value<double?> purchasePrice,
  Value<String?> purchaseDate,
  Value<int?> expectedLifeMonths,
  Value<int?> supplierId,
  Value<double?> defaultTaxRate,
  Value<String?> taxCode,
  Value<String?> billingUnit,
  Value<String?> unit,
  Value<double?> defaultRentalRate,
  Value<double?> defaultSalePrice,
  Value<int?> underRepairQty,
  Value<int?> trackSerials,
  Value<String?> itemType,
  Value<String?> rentalTaxCode,
});

final class $$ItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ItemsTable, Item> {
  $$ItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MaintenanceLogsTable, List<MaintenanceLog>>
      _maintenanceLogsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.maintenanceLogs,
              aliasName: 'items__id__maintenance_logs__itemId');

  $$MaintenanceLogsTableProcessedTableManager get maintenanceLogsRefs {
    final manager =
        $$MaintenanceLogsTableTableManager($_db, $_db.maintenanceLogs)
            .filter((f) => f.itemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_maintenanceLogsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AssetUnitsTable, List<AssetUnit>>
      _assetUnitsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.assetUnits,
              aliasName: 'items__id__asset_units__itemId');

  $$AssetUnitsTableProcessedTableManager get assetUnitsRefs {
    final manager = $$AssetUnitsTableTableManager($_db, $_db.assetUnits)
        .filter((f) => f.itemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_assetUnitsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get total => $composableBuilder(
      column: $table.total, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rented => $composableBuilder(
      column: $table.rented, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lostQty => $composableBuilder(
      column: $table.lostQty, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get purchasePrice => $composableBuilder(
      column: $table.purchasePrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expectedLifeMonths => $composableBuilder(
      column: $table.expectedLifeMonths,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get supplierId => $composableBuilder(
      column: $table.supplierId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get defaultTaxRate => $composableBuilder(
      column: $table.defaultTaxRate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxCode => $composableBuilder(
      column: $table.taxCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get billingUnit => $composableBuilder(
      column: $table.billingUnit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get defaultRentalRate => $composableBuilder(
      column: $table.defaultRentalRate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get defaultSalePrice => $composableBuilder(
      column: $table.defaultSalePrice,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get underRepairQty => $composableBuilder(
      column: $table.underRepairQty,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get trackSerials => $composableBuilder(
      column: $table.trackSerials, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemType => $composableBuilder(
      column: $table.itemType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rentalTaxCode => $composableBuilder(
      column: $table.rentalTaxCode, builder: (column) => ColumnFilters(column));

  Expression<bool> maintenanceLogsRefs(
      Expression<bool> Function($$MaintenanceLogsTableFilterComposer f) f) {
    final $$MaintenanceLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.maintenanceLogs,
        getReferencedColumn: (t) => t.itemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MaintenanceLogsTableFilterComposer(
              $db: $db,
              $table: $db.maintenanceLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> assetUnitsRefs(
      Expression<bool> Function($$AssetUnitsTableFilterComposer f) f) {
    final $$AssetUnitsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.assetUnits,
        getReferencedColumn: (t) => t.itemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AssetUnitsTableFilterComposer(
              $db: $db,
              $table: $db.assetUnits,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get total => $composableBuilder(
      column: $table.total, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rented => $composableBuilder(
      column: $table.rented, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lostQty => $composableBuilder(
      column: $table.lostQty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get purchasePrice => $composableBuilder(
      column: $table.purchasePrice,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expectedLifeMonths => $composableBuilder(
      column: $table.expectedLifeMonths,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get supplierId => $composableBuilder(
      column: $table.supplierId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get defaultTaxRate => $composableBuilder(
      column: $table.defaultTaxRate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxCode => $composableBuilder(
      column: $table.taxCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get billingUnit => $composableBuilder(
      column: $table.billingUnit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get defaultRentalRate => $composableBuilder(
      column: $table.defaultRentalRate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get defaultSalePrice => $composableBuilder(
      column: $table.defaultSalePrice,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get underRepairQty => $composableBuilder(
      column: $table.underRepairQty,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get trackSerials => $composableBuilder(
      column: $table.trackSerials,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemType => $composableBuilder(
      column: $table.itemType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rentalTaxCode => $composableBuilder(
      column: $table.rentalTaxCode,
      builder: (column) => ColumnOrderings(column));
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get rented =>
      $composableBuilder(column: $table.rented, builder: (column) => column);

  GeneratedColumn<int> get lostQty =>
      $composableBuilder(column: $table.lostQty, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get purchasePrice => $composableBuilder(
      column: $table.purchasePrice, builder: (column) => column);

  GeneratedColumn<String> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => column);

  GeneratedColumn<int> get expectedLifeMonths => $composableBuilder(
      column: $table.expectedLifeMonths, builder: (column) => column);

  GeneratedColumn<int> get supplierId => $composableBuilder(
      column: $table.supplierId, builder: (column) => column);

  GeneratedColumn<double> get defaultTaxRate => $composableBuilder(
      column: $table.defaultTaxRate, builder: (column) => column);

  GeneratedColumn<String> get taxCode =>
      $composableBuilder(column: $table.taxCode, builder: (column) => column);

  GeneratedColumn<String> get billingUnit => $composableBuilder(
      column: $table.billingUnit, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get defaultRentalRate => $composableBuilder(
      column: $table.defaultRentalRate, builder: (column) => column);

  GeneratedColumn<double> get defaultSalePrice => $composableBuilder(
      column: $table.defaultSalePrice, builder: (column) => column);

  GeneratedColumn<int> get underRepairQty => $composableBuilder(
      column: $table.underRepairQty, builder: (column) => column);

  GeneratedColumn<int> get trackSerials => $composableBuilder(
      column: $table.trackSerials, builder: (column) => column);

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<String> get rentalTaxCode => $composableBuilder(
      column: $table.rentalTaxCode, builder: (column) => column);

  Expression<T> maintenanceLogsRefs<T extends Object>(
      Expression<T> Function($$MaintenanceLogsTableAnnotationComposer a) f) {
    final $$MaintenanceLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.maintenanceLogs,
        getReferencedColumn: (t) => t.itemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MaintenanceLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.maintenanceLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> assetUnitsRefs<T extends Object>(
      Expression<T> Function($$AssetUnitsTableAnnotationComposer a) f) {
    final $$AssetUnitsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.assetUnits,
        getReferencedColumn: (t) => t.itemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AssetUnitsTableAnnotationComposer(
              $db: $db,
              $table: $db.assetUnits,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ItemsTable,
    Item,
    $$ItemsTableFilterComposer,
    $$ItemsTableOrderingComposer,
    $$ItemsTableAnnotationComposer,
    $$ItemsTableCreateCompanionBuilder,
    $$ItemsTableUpdateCompanionBuilder,
    (Item, $$ItemsTableReferences),
    Item,
    PrefetchHooks Function({bool maintenanceLogsRefs, bool assetUnitsRefs})> {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> category = const Value.absent(),
            Value<int> total = const Value.absent(),
            Value<int?> rented = const Value.absent(),
            Value<int?> lostQty = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<double?> purchasePrice = const Value.absent(),
            Value<String?> purchaseDate = const Value.absent(),
            Value<int?> expectedLifeMonths = const Value.absent(),
            Value<int?> supplierId = const Value.absent(),
            Value<double?> defaultTaxRate = const Value.absent(),
            Value<String?> taxCode = const Value.absent(),
            Value<String?> billingUnit = const Value.absent(),
            Value<String?> unit = const Value.absent(),
            Value<double?> defaultRentalRate = const Value.absent(),
            Value<double?> defaultSalePrice = const Value.absent(),
            Value<int?> underRepairQty = const Value.absent(),
            Value<int?> trackSerials = const Value.absent(),
            Value<String?> itemType = const Value.absent(),
            Value<String?> rentalTaxCode = const Value.absent(),
          }) =>
              ItemsCompanion(
            id: id,
            name: name,
            category: category,
            total: total,
            rented: rented,
            lostQty: lostQty,
            notes: notes,
            purchasePrice: purchasePrice,
            purchaseDate: purchaseDate,
            expectedLifeMonths: expectedLifeMonths,
            supplierId: supplierId,
            defaultTaxRate: defaultTaxRate,
            taxCode: taxCode,
            billingUnit: billingUnit,
            unit: unit,
            defaultRentalRate: defaultRentalRate,
            defaultSalePrice: defaultSalePrice,
            underRepairQty: underRepairQty,
            trackSerials: trackSerials,
            itemType: itemType,
            rentalTaxCode: rentalTaxCode,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String?> category = const Value.absent(),
            Value<int> total = const Value.absent(),
            Value<int?> rented = const Value.absent(),
            Value<int?> lostQty = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<double?> purchasePrice = const Value.absent(),
            Value<String?> purchaseDate = const Value.absent(),
            Value<int?> expectedLifeMonths = const Value.absent(),
            Value<int?> supplierId = const Value.absent(),
            Value<double?> defaultTaxRate = const Value.absent(),
            Value<String?> taxCode = const Value.absent(),
            Value<String?> billingUnit = const Value.absent(),
            Value<String?> unit = const Value.absent(),
            Value<double?> defaultRentalRate = const Value.absent(),
            Value<double?> defaultSalePrice = const Value.absent(),
            Value<int?> underRepairQty = const Value.absent(),
            Value<int?> trackSerials = const Value.absent(),
            Value<String?> itemType = const Value.absent(),
            Value<String?> rentalTaxCode = const Value.absent(),
          }) =>
              ItemsCompanion.insert(
            id: id,
            name: name,
            category: category,
            total: total,
            rented: rented,
            lostQty: lostQty,
            notes: notes,
            purchasePrice: purchasePrice,
            purchaseDate: purchaseDate,
            expectedLifeMonths: expectedLifeMonths,
            supplierId: supplierId,
            defaultTaxRate: defaultTaxRate,
            taxCode: taxCode,
            billingUnit: billingUnit,
            unit: unit,
            defaultRentalRate: defaultRentalRate,
            defaultSalePrice: defaultSalePrice,
            underRepairQty: underRepairQty,
            trackSerials: trackSerials,
            itemType: itemType,
            rentalTaxCode: rentalTaxCode,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$ItemsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {maintenanceLogsRefs = false, assetUnitsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (maintenanceLogsRefs) db.maintenanceLogs,
                if (assetUnitsRefs) db.assetUnits
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (maintenanceLogsRefs)
                    await $_getPrefetchedData<Item, $ItemsTable,
                            MaintenanceLog>(
                        currentTable: table,
                        referencedTable: $$ItemsTableReferences
                            ._maintenanceLogsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ItemsTableReferences(db, table, p0)
                                .maintenanceLogsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.itemId == item.id),
                        typedResults: items),
                  if (assetUnitsRefs)
                    await $_getPrefetchedData<Item, $ItemsTable, AssetUnit>(
                        currentTable: table,
                        referencedTable:
                            $$ItemsTableReferences._assetUnitsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ItemsTableReferences(db, table, p0)
                                .assetUnitsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.itemId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ItemsTable,
    Item,
    $$ItemsTableFilterComposer,
    $$ItemsTableOrderingComposer,
    $$ItemsTableAnnotationComposer,
    $$ItemsTableCreateCompanionBuilder,
    $$ItemsTableUpdateCompanionBuilder,
    (Item, $$ItemsTableReferences),
    Item,
    PrefetchHooks Function({bool maintenanceLogsRefs, bool assetUnitsRefs})>;
typedef $$RentalsTableCreateCompanionBuilder = RentalsCompanion Function({
  Value<int> id,
  Value<int?> itemId,
  Value<int?> orderId,
  Value<int?> customerId,
  Value<String?> contractor,
  Value<String?> phone,
  Value<String?> phone2,
  Value<String?> address,
  Value<double?> advanceDeposit,
  Value<double?> discount,
  Value<double?> roundOff,
  Value<double?> badDebt,
  Value<int?> qty,
  Value<String?> checkoutDate,
  Value<double?> rentalRate,
  Value<int?> returned,
  Value<String?> returnDate,
  Value<String?> notes,
  Value<int?> isSettled,
  Value<String?> paymentMethod,
  Value<double?> penaltyFee,
  Value<int?> damagedQty,
  Value<double?> deduction,
  Value<int?> isCancelled,
  Value<String?> invoiceNumber,
  Value<String?> voidedAt,
  Value<double?> taxRate,
  Value<String?> taxType,
  Value<String?> taxMode,
  Value<String?> taxCode,
  Value<String?> billingUnit,
  Value<String?> expectedReturnDate,
  Value<String?> orderType,
  Value<double?> costBasis,
});
typedef $$RentalsTableUpdateCompanionBuilder = RentalsCompanion Function({
  Value<int> id,
  Value<int?> itemId,
  Value<int?> orderId,
  Value<int?> customerId,
  Value<String?> contractor,
  Value<String?> phone,
  Value<String?> phone2,
  Value<String?> address,
  Value<double?> advanceDeposit,
  Value<double?> discount,
  Value<double?> roundOff,
  Value<double?> badDebt,
  Value<int?> qty,
  Value<String?> checkoutDate,
  Value<double?> rentalRate,
  Value<int?> returned,
  Value<String?> returnDate,
  Value<String?> notes,
  Value<int?> isSettled,
  Value<String?> paymentMethod,
  Value<double?> penaltyFee,
  Value<int?> damagedQty,
  Value<double?> deduction,
  Value<int?> isCancelled,
  Value<String?> invoiceNumber,
  Value<String?> voidedAt,
  Value<double?> taxRate,
  Value<String?> taxType,
  Value<String?> taxMode,
  Value<String?> taxCode,
  Value<String?> billingUnit,
  Value<String?> expectedReturnDate,
  Value<String?> orderType,
  Value<double?> costBasis,
});

class $$RentalsTableFilterComposer
    extends Composer<_$AppDatabase, $RentalsTable> {
  $$RentalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orderId => $composableBuilder(
      column: $table.orderId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contractor => $composableBuilder(
      column: $table.contractor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone2 => $composableBuilder(
      column: $table.phone2, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get advanceDeposit => $composableBuilder(
      column: $table.advanceDeposit,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get discount => $composableBuilder(
      column: $table.discount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get roundOff => $composableBuilder(
      column: $table.roundOff, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get badDebt => $composableBuilder(
      column: $table.badDebt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get qty => $composableBuilder(
      column: $table.qty, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get checkoutDate => $composableBuilder(
      column: $table.checkoutDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rentalRate => $composableBuilder(
      column: $table.rentalRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get returned => $composableBuilder(
      column: $table.returned, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get returnDate => $composableBuilder(
      column: $table.returnDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isSettled => $composableBuilder(
      column: $table.isSettled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get penaltyFee => $composableBuilder(
      column: $table.penaltyFee, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get damagedQty => $composableBuilder(
      column: $table.damagedQty, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get deduction => $composableBuilder(
      column: $table.deduction, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get voidedAt => $composableBuilder(
      column: $table.voidedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxType => $composableBuilder(
      column: $table.taxType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxMode => $composableBuilder(
      column: $table.taxMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxCode => $composableBuilder(
      column: $table.taxCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get billingUnit => $composableBuilder(
      column: $table.billingUnit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get expectedReturnDate => $composableBuilder(
      column: $table.expectedReturnDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get orderType => $composableBuilder(
      column: $table.orderType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get costBasis => $composableBuilder(
      column: $table.costBasis, builder: (column) => ColumnFilters(column));
}

class $$RentalsTableOrderingComposer
    extends Composer<_$AppDatabase, $RentalsTable> {
  $$RentalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orderId => $composableBuilder(
      column: $table.orderId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contractor => $composableBuilder(
      column: $table.contractor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone2 => $composableBuilder(
      column: $table.phone2, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get advanceDeposit => $composableBuilder(
      column: $table.advanceDeposit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get discount => $composableBuilder(
      column: $table.discount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get roundOff => $composableBuilder(
      column: $table.roundOff, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get badDebt => $composableBuilder(
      column: $table.badDebt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get qty => $composableBuilder(
      column: $table.qty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get checkoutDate => $composableBuilder(
      column: $table.checkoutDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rentalRate => $composableBuilder(
      column: $table.rentalRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get returned => $composableBuilder(
      column: $table.returned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get returnDate => $composableBuilder(
      column: $table.returnDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isSettled => $composableBuilder(
      column: $table.isSettled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get penaltyFee => $composableBuilder(
      column: $table.penaltyFee, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get damagedQty => $composableBuilder(
      column: $table.damagedQty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get deduction => $composableBuilder(
      column: $table.deduction, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get voidedAt => $composableBuilder(
      column: $table.voidedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxType => $composableBuilder(
      column: $table.taxType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxMode => $composableBuilder(
      column: $table.taxMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxCode => $composableBuilder(
      column: $table.taxCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get billingUnit => $composableBuilder(
      column: $table.billingUnit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expectedReturnDate => $composableBuilder(
      column: $table.expectedReturnDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get orderType => $composableBuilder(
      column: $table.orderType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get costBasis => $composableBuilder(
      column: $table.costBasis, builder: (column) => ColumnOrderings(column));
}

class $$RentalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RentalsTable> {
  $$RentalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<int> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => column);

  GeneratedColumn<String> get contractor => $composableBuilder(
      column: $table.contractor, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get phone2 =>
      $composableBuilder(column: $table.phone2, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<double> get advanceDeposit => $composableBuilder(
      column: $table.advanceDeposit, builder: (column) => column);

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<double> get roundOff =>
      $composableBuilder(column: $table.roundOff, builder: (column) => column);

  GeneratedColumn<double> get badDebt =>
      $composableBuilder(column: $table.badDebt, builder: (column) => column);

  GeneratedColumn<int> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<String> get checkoutDate => $composableBuilder(
      column: $table.checkoutDate, builder: (column) => column);

  GeneratedColumn<double> get rentalRate => $composableBuilder(
      column: $table.rentalRate, builder: (column) => column);

  GeneratedColumn<int> get returned =>
      $composableBuilder(column: $table.returned, builder: (column) => column);

  GeneratedColumn<String> get returnDate => $composableBuilder(
      column: $table.returnDate, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get isSettled =>
      $composableBuilder(column: $table.isSettled, builder: (column) => column);

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod, builder: (column) => column);

  GeneratedColumn<double> get penaltyFee => $composableBuilder(
      column: $table.penaltyFee, builder: (column) => column);

  GeneratedColumn<int> get damagedQty => $composableBuilder(
      column: $table.damagedQty, builder: (column) => column);

  GeneratedColumn<double> get deduction =>
      $composableBuilder(column: $table.deduction, builder: (column) => column);

  GeneratedColumn<int> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => column);

  GeneratedColumn<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber, builder: (column) => column);

  GeneratedColumn<String> get voidedAt =>
      $composableBuilder(column: $table.voidedAt, builder: (column) => column);

  GeneratedColumn<double> get taxRate =>
      $composableBuilder(column: $table.taxRate, builder: (column) => column);

  GeneratedColumn<String> get taxType =>
      $composableBuilder(column: $table.taxType, builder: (column) => column);

  GeneratedColumn<String> get taxMode =>
      $composableBuilder(column: $table.taxMode, builder: (column) => column);

  GeneratedColumn<String> get taxCode =>
      $composableBuilder(column: $table.taxCode, builder: (column) => column);

  GeneratedColumn<String> get billingUnit => $composableBuilder(
      column: $table.billingUnit, builder: (column) => column);

  GeneratedColumn<String> get expectedReturnDate => $composableBuilder(
      column: $table.expectedReturnDate, builder: (column) => column);

  GeneratedColumn<String> get orderType =>
      $composableBuilder(column: $table.orderType, builder: (column) => column);

  GeneratedColumn<double> get costBasis =>
      $composableBuilder(column: $table.costBasis, builder: (column) => column);
}

class $$RentalsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RentalsTable,
    Rental,
    $$RentalsTableFilterComposer,
    $$RentalsTableOrderingComposer,
    $$RentalsTableAnnotationComposer,
    $$RentalsTableCreateCompanionBuilder,
    $$RentalsTableUpdateCompanionBuilder,
    (Rental, BaseReferences<_$AppDatabase, $RentalsTable, Rental>),
    Rental,
    PrefetchHooks Function()> {
  $$RentalsTableTableManager(_$AppDatabase db, $RentalsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RentalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RentalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RentalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> itemId = const Value.absent(),
            Value<int?> orderId = const Value.absent(),
            Value<int?> customerId = const Value.absent(),
            Value<String?> contractor = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> phone2 = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<double?> advanceDeposit = const Value.absent(),
            Value<double?> discount = const Value.absent(),
            Value<double?> roundOff = const Value.absent(),
            Value<double?> badDebt = const Value.absent(),
            Value<int?> qty = const Value.absent(),
            Value<String?> checkoutDate = const Value.absent(),
            Value<double?> rentalRate = const Value.absent(),
            Value<int?> returned = const Value.absent(),
            Value<String?> returnDate = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int?> isSettled = const Value.absent(),
            Value<String?> paymentMethod = const Value.absent(),
            Value<double?> penaltyFee = const Value.absent(),
            Value<int?> damagedQty = const Value.absent(),
            Value<double?> deduction = const Value.absent(),
            Value<int?> isCancelled = const Value.absent(),
            Value<String?> invoiceNumber = const Value.absent(),
            Value<String?> voidedAt = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<String?> taxType = const Value.absent(),
            Value<String?> taxMode = const Value.absent(),
            Value<String?> taxCode = const Value.absent(),
            Value<String?> billingUnit = const Value.absent(),
            Value<String?> expectedReturnDate = const Value.absent(),
            Value<String?> orderType = const Value.absent(),
            Value<double?> costBasis = const Value.absent(),
          }) =>
              RentalsCompanion(
            id: id,
            itemId: itemId,
            orderId: orderId,
            customerId: customerId,
            contractor: contractor,
            phone: phone,
            phone2: phone2,
            address: address,
            advanceDeposit: advanceDeposit,
            discount: discount,
            roundOff: roundOff,
            badDebt: badDebt,
            qty: qty,
            checkoutDate: checkoutDate,
            rentalRate: rentalRate,
            returned: returned,
            returnDate: returnDate,
            notes: notes,
            isSettled: isSettled,
            paymentMethod: paymentMethod,
            penaltyFee: penaltyFee,
            damagedQty: damagedQty,
            deduction: deduction,
            isCancelled: isCancelled,
            invoiceNumber: invoiceNumber,
            voidedAt: voidedAt,
            taxRate: taxRate,
            taxType: taxType,
            taxMode: taxMode,
            taxCode: taxCode,
            billingUnit: billingUnit,
            expectedReturnDate: expectedReturnDate,
            orderType: orderType,
            costBasis: costBasis,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> itemId = const Value.absent(),
            Value<int?> orderId = const Value.absent(),
            Value<int?> customerId = const Value.absent(),
            Value<String?> contractor = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> phone2 = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<double?> advanceDeposit = const Value.absent(),
            Value<double?> discount = const Value.absent(),
            Value<double?> roundOff = const Value.absent(),
            Value<double?> badDebt = const Value.absent(),
            Value<int?> qty = const Value.absent(),
            Value<String?> checkoutDate = const Value.absent(),
            Value<double?> rentalRate = const Value.absent(),
            Value<int?> returned = const Value.absent(),
            Value<String?> returnDate = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int?> isSettled = const Value.absent(),
            Value<String?> paymentMethod = const Value.absent(),
            Value<double?> penaltyFee = const Value.absent(),
            Value<int?> damagedQty = const Value.absent(),
            Value<double?> deduction = const Value.absent(),
            Value<int?> isCancelled = const Value.absent(),
            Value<String?> invoiceNumber = const Value.absent(),
            Value<String?> voidedAt = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<String?> taxType = const Value.absent(),
            Value<String?> taxMode = const Value.absent(),
            Value<String?> taxCode = const Value.absent(),
            Value<String?> billingUnit = const Value.absent(),
            Value<String?> expectedReturnDate = const Value.absent(),
            Value<String?> orderType = const Value.absent(),
            Value<double?> costBasis = const Value.absent(),
          }) =>
              RentalsCompanion.insert(
            id: id,
            itemId: itemId,
            orderId: orderId,
            customerId: customerId,
            contractor: contractor,
            phone: phone,
            phone2: phone2,
            address: address,
            advanceDeposit: advanceDeposit,
            discount: discount,
            roundOff: roundOff,
            badDebt: badDebt,
            qty: qty,
            checkoutDate: checkoutDate,
            rentalRate: rentalRate,
            returned: returned,
            returnDate: returnDate,
            notes: notes,
            isSettled: isSettled,
            paymentMethod: paymentMethod,
            penaltyFee: penaltyFee,
            damagedQty: damagedQty,
            deduction: deduction,
            isCancelled: isCancelled,
            invoiceNumber: invoiceNumber,
            voidedAt: voidedAt,
            taxRate: taxRate,
            taxType: taxType,
            taxMode: taxMode,
            taxCode: taxCode,
            billingUnit: billingUnit,
            expectedReturnDate: expectedReturnDate,
            orderType: orderType,
            costBasis: costBasis,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RentalsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RentalsTable,
    Rental,
    $$RentalsTableFilterComposer,
    $$RentalsTableOrderingComposer,
    $$RentalsTableAnnotationComposer,
    $$RentalsTableCreateCompanionBuilder,
    $$RentalsTableUpdateCompanionBuilder,
    (Rental, BaseReferences<_$AppDatabase, $RentalsTable, Rental>),
    Rental,
    PrefetchHooks Function()>;
typedef $$CustomersTableCreateCompanionBuilder = CustomersCompanion Function({
  Value<int> id,
  Value<String?> customerNumber,
  Value<String?> name,
  Value<String?> phone,
  Value<String?> phone2,
  Value<String?> email,
  Value<String?> address,
  Value<String?> notes,
  Value<String?> joinedDate,
  Value<int?> isBlacklisted,
  Value<String?> partyType,
  Value<String?> taxRegNo,
  Value<String?> stateCode,
  Value<String?> bankName,
  Value<String?> bankAccountName,
  Value<String?> bankAccountNo,
  Value<String?> bankCode,
  Value<String?> bankExtra,
  Value<String?> upiId,
  Value<String?> upiName,
  Value<String?> paymentLink,
  Value<int?> paymentTermDays,
  Value<int?> taxExempt,
  Value<String?> exemptionCertNo,
});
typedef $$CustomersTableUpdateCompanionBuilder = CustomersCompanion Function({
  Value<int> id,
  Value<String?> customerNumber,
  Value<String?> name,
  Value<String?> phone,
  Value<String?> phone2,
  Value<String?> email,
  Value<String?> address,
  Value<String?> notes,
  Value<String?> joinedDate,
  Value<int?> isBlacklisted,
  Value<String?> partyType,
  Value<String?> taxRegNo,
  Value<String?> stateCode,
  Value<String?> bankName,
  Value<String?> bankAccountName,
  Value<String?> bankAccountNo,
  Value<String?> bankCode,
  Value<String?> bankExtra,
  Value<String?> upiId,
  Value<String?> upiName,
  Value<String?> paymentLink,
  Value<int?> paymentTermDays,
  Value<int?> taxExempt,
  Value<String?> exemptionCertNo,
});

class $$CustomersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerNumber => $composableBuilder(
      column: $table.customerNumber,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone2 => $composableBuilder(
      column: $table.phone2, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get joinedDate => $composableBuilder(
      column: $table.joinedDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isBlacklisted => $composableBuilder(
      column: $table.isBlacklisted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get partyType => $composableBuilder(
      column: $table.partyType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxRegNo => $composableBuilder(
      column: $table.taxRegNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateCode => $composableBuilder(
      column: $table.stateCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankAccountName => $composableBuilder(
      column: $table.bankAccountName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankAccountNo => $composableBuilder(
      column: $table.bankAccountNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankCode => $composableBuilder(
      column: $table.bankCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankExtra => $composableBuilder(
      column: $table.bankExtra, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get upiId => $composableBuilder(
      column: $table.upiId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get upiName => $composableBuilder(
      column: $table.upiName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentLink => $composableBuilder(
      column: $table.paymentLink, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paymentTermDays => $composableBuilder(
      column: $table.paymentTermDays,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get taxExempt => $composableBuilder(
      column: $table.taxExempt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exemptionCertNo => $composableBuilder(
      column: $table.exemptionCertNo,
      builder: (column) => ColumnFilters(column));
}

class $$CustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerNumber => $composableBuilder(
      column: $table.customerNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone2 => $composableBuilder(
      column: $table.phone2, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get joinedDate => $composableBuilder(
      column: $table.joinedDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isBlacklisted => $composableBuilder(
      column: $table.isBlacklisted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get partyType => $composableBuilder(
      column: $table.partyType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxRegNo => $composableBuilder(
      column: $table.taxRegNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateCode => $composableBuilder(
      column: $table.stateCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankAccountName => $composableBuilder(
      column: $table.bankAccountName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankAccountNo => $composableBuilder(
      column: $table.bankAccountNo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankCode => $composableBuilder(
      column: $table.bankCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankExtra => $composableBuilder(
      column: $table.bankExtra, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get upiId => $composableBuilder(
      column: $table.upiId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get upiName => $composableBuilder(
      column: $table.upiName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentLink => $composableBuilder(
      column: $table.paymentLink, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paymentTermDays => $composableBuilder(
      column: $table.paymentTermDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get taxExempt => $composableBuilder(
      column: $table.taxExempt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exemptionCertNo => $composableBuilder(
      column: $table.exemptionCertNo,
      builder: (column) => ColumnOrderings(column));
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerNumber => $composableBuilder(
      column: $table.customerNumber, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get phone2 =>
      $composableBuilder(column: $table.phone2, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get joinedDate => $composableBuilder(
      column: $table.joinedDate, builder: (column) => column);

  GeneratedColumn<int> get isBlacklisted => $composableBuilder(
      column: $table.isBlacklisted, builder: (column) => column);

  GeneratedColumn<String> get partyType =>
      $composableBuilder(column: $table.partyType, builder: (column) => column);

  GeneratedColumn<String> get taxRegNo =>
      $composableBuilder(column: $table.taxRegNo, builder: (column) => column);

  GeneratedColumn<String> get stateCode =>
      $composableBuilder(column: $table.stateCode, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get bankAccountName => $composableBuilder(
      column: $table.bankAccountName, builder: (column) => column);

  GeneratedColumn<String> get bankAccountNo => $composableBuilder(
      column: $table.bankAccountNo, builder: (column) => column);

  GeneratedColumn<String> get bankCode =>
      $composableBuilder(column: $table.bankCode, builder: (column) => column);

  GeneratedColumn<String> get bankExtra =>
      $composableBuilder(column: $table.bankExtra, builder: (column) => column);

  GeneratedColumn<String> get upiId =>
      $composableBuilder(column: $table.upiId, builder: (column) => column);

  GeneratedColumn<String> get upiName =>
      $composableBuilder(column: $table.upiName, builder: (column) => column);

  GeneratedColumn<String> get paymentLink => $composableBuilder(
      column: $table.paymentLink, builder: (column) => column);

  GeneratedColumn<int> get paymentTermDays => $composableBuilder(
      column: $table.paymentTermDays, builder: (column) => column);

  GeneratedColumn<int> get taxExempt =>
      $composableBuilder(column: $table.taxExempt, builder: (column) => column);

  GeneratedColumn<String> get exemptionCertNo => $composableBuilder(
      column: $table.exemptionCertNo, builder: (column) => column);
}

class $$CustomersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CustomersTable,
    Customer,
    $$CustomersTableFilterComposer,
    $$CustomersTableOrderingComposer,
    $$CustomersTableAnnotationComposer,
    $$CustomersTableCreateCompanionBuilder,
    $$CustomersTableUpdateCompanionBuilder,
    (Customer, BaseReferences<_$AppDatabase, $CustomersTable, Customer>),
    Customer,
    PrefetchHooks Function()> {
  $$CustomersTableTableManager(_$AppDatabase db, $CustomersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> customerNumber = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> phone2 = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> joinedDate = const Value.absent(),
            Value<int?> isBlacklisted = const Value.absent(),
            Value<String?> partyType = const Value.absent(),
            Value<String?> taxRegNo = const Value.absent(),
            Value<String?> stateCode = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> bankAccountName = const Value.absent(),
            Value<String?> bankAccountNo = const Value.absent(),
            Value<String?> bankCode = const Value.absent(),
            Value<String?> bankExtra = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> upiName = const Value.absent(),
            Value<String?> paymentLink = const Value.absent(),
            Value<int?> paymentTermDays = const Value.absent(),
            Value<int?> taxExempt = const Value.absent(),
            Value<String?> exemptionCertNo = const Value.absent(),
          }) =>
              CustomersCompanion(
            id: id,
            customerNumber: customerNumber,
            name: name,
            phone: phone,
            phone2: phone2,
            email: email,
            address: address,
            notes: notes,
            joinedDate: joinedDate,
            isBlacklisted: isBlacklisted,
            partyType: partyType,
            taxRegNo: taxRegNo,
            stateCode: stateCode,
            bankName: bankName,
            bankAccountName: bankAccountName,
            bankAccountNo: bankAccountNo,
            bankCode: bankCode,
            bankExtra: bankExtra,
            upiId: upiId,
            upiName: upiName,
            paymentLink: paymentLink,
            paymentTermDays: paymentTermDays,
            taxExempt: taxExempt,
            exemptionCertNo: exemptionCertNo,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> customerNumber = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> phone2 = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> joinedDate = const Value.absent(),
            Value<int?> isBlacklisted = const Value.absent(),
            Value<String?> partyType = const Value.absent(),
            Value<String?> taxRegNo = const Value.absent(),
            Value<String?> stateCode = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> bankAccountName = const Value.absent(),
            Value<String?> bankAccountNo = const Value.absent(),
            Value<String?> bankCode = const Value.absent(),
            Value<String?> bankExtra = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> upiName = const Value.absent(),
            Value<String?> paymentLink = const Value.absent(),
            Value<int?> paymentTermDays = const Value.absent(),
            Value<int?> taxExempt = const Value.absent(),
            Value<String?> exemptionCertNo = const Value.absent(),
          }) =>
              CustomersCompanion.insert(
            id: id,
            customerNumber: customerNumber,
            name: name,
            phone: phone,
            phone2: phone2,
            email: email,
            address: address,
            notes: notes,
            joinedDate: joinedDate,
            isBlacklisted: isBlacklisted,
            partyType: partyType,
            taxRegNo: taxRegNo,
            stateCode: stateCode,
            bankName: bankName,
            bankAccountName: bankAccountName,
            bankAccountNo: bankAccountNo,
            bankCode: bankCode,
            bankExtra: bankExtra,
            upiId: upiId,
            upiName: upiName,
            paymentLink: paymentLink,
            paymentTermDays: paymentTermDays,
            taxExempt: taxExempt,
            exemptionCertNo: exemptionCertNo,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CustomersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CustomersTable,
    Customer,
    $$CustomersTableFilterComposer,
    $$CustomersTableOrderingComposer,
    $$CustomersTableAnnotationComposer,
    $$CustomersTableCreateCompanionBuilder,
    $$CustomersTableUpdateCompanionBuilder,
    (Customer, BaseReferences<_$AppDatabase, $CustomersTable, Customer>),
    Customer,
    PrefetchHooks Function()>;
typedef $$OrdersTableCreateCompanionBuilder = OrdersCompanion Function({
  Value<int> id,
  Value<int?> customerId,
  Value<String?> customerName,
  Value<String?> createdDate,
  Value<String?> proformaNumber,
  Value<String?> invoiceNumber,
  Value<String?> customerRefNo,
  Value<String?> voidedAt,
  Value<String?> taxType,
  Value<double?> taxRate,
  Value<String?> taxMode,
  Value<String?> taxRegNo,
  Value<int?> paymentTermDays,
  Value<String?> dueDate,
  Value<String?> orderType,
  Value<int?> isReverseCharge,
  Value<String?> vendorOrderRef,
});
typedef $$OrdersTableUpdateCompanionBuilder = OrdersCompanion Function({
  Value<int> id,
  Value<int?> customerId,
  Value<String?> customerName,
  Value<String?> createdDate,
  Value<String?> proformaNumber,
  Value<String?> invoiceNumber,
  Value<String?> customerRefNo,
  Value<String?> voidedAt,
  Value<String?> taxType,
  Value<double?> taxRate,
  Value<String?> taxMode,
  Value<String?> taxRegNo,
  Value<int?> paymentTermDays,
  Value<String?> dueDate,
  Value<String?> orderType,
  Value<int?> isReverseCharge,
  Value<String?> vendorOrderRef,
});

class $$OrdersTableFilterComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerName => $composableBuilder(
      column: $table.customerName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdDate => $composableBuilder(
      column: $table.createdDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get proformaNumber => $composableBuilder(
      column: $table.proformaNumber,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerRefNo => $composableBuilder(
      column: $table.customerRefNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get voidedAt => $composableBuilder(
      column: $table.voidedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxType => $composableBuilder(
      column: $table.taxType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxMode => $composableBuilder(
      column: $table.taxMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxRegNo => $composableBuilder(
      column: $table.taxRegNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paymentTermDays => $composableBuilder(
      column: $table.paymentTermDays,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get orderType => $composableBuilder(
      column: $table.orderType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isReverseCharge => $composableBuilder(
      column: $table.isReverseCharge,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vendorOrderRef => $composableBuilder(
      column: $table.vendorOrderRef,
      builder: (column) => ColumnFilters(column));
}

class $$OrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerName => $composableBuilder(
      column: $table.customerName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdDate => $composableBuilder(
      column: $table.createdDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get proformaNumber => $composableBuilder(
      column: $table.proformaNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerRefNo => $composableBuilder(
      column: $table.customerRefNo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get voidedAt => $composableBuilder(
      column: $table.voidedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxType => $composableBuilder(
      column: $table.taxType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxMode => $composableBuilder(
      column: $table.taxMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxRegNo => $composableBuilder(
      column: $table.taxRegNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paymentTermDays => $composableBuilder(
      column: $table.paymentTermDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get orderType => $composableBuilder(
      column: $table.orderType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isReverseCharge => $composableBuilder(
      column: $table.isReverseCharge,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vendorOrderRef => $composableBuilder(
      column: $table.vendorOrderRef,
      builder: (column) => ColumnOrderings(column));
}

class $$OrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => column);

  GeneratedColumn<String> get customerName => $composableBuilder(
      column: $table.customerName, builder: (column) => column);

  GeneratedColumn<String> get createdDate => $composableBuilder(
      column: $table.createdDate, builder: (column) => column);

  GeneratedColumn<String> get proformaNumber => $composableBuilder(
      column: $table.proformaNumber, builder: (column) => column);

  GeneratedColumn<String> get invoiceNumber => $composableBuilder(
      column: $table.invoiceNumber, builder: (column) => column);

  GeneratedColumn<String> get customerRefNo => $composableBuilder(
      column: $table.customerRefNo, builder: (column) => column);

  GeneratedColumn<String> get voidedAt =>
      $composableBuilder(column: $table.voidedAt, builder: (column) => column);

  GeneratedColumn<String> get taxType =>
      $composableBuilder(column: $table.taxType, builder: (column) => column);

  GeneratedColumn<double> get taxRate =>
      $composableBuilder(column: $table.taxRate, builder: (column) => column);

  GeneratedColumn<String> get taxMode =>
      $composableBuilder(column: $table.taxMode, builder: (column) => column);

  GeneratedColumn<String> get taxRegNo =>
      $composableBuilder(column: $table.taxRegNo, builder: (column) => column);

  GeneratedColumn<int> get paymentTermDays => $composableBuilder(
      column: $table.paymentTermDays, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get orderType =>
      $composableBuilder(column: $table.orderType, builder: (column) => column);

  GeneratedColumn<int> get isReverseCharge => $composableBuilder(
      column: $table.isReverseCharge, builder: (column) => column);

  GeneratedColumn<String> get vendorOrderRef => $composableBuilder(
      column: $table.vendorOrderRef, builder: (column) => column);
}

class $$OrdersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OrdersTable,
    Order,
    $$OrdersTableFilterComposer,
    $$OrdersTableOrderingComposer,
    $$OrdersTableAnnotationComposer,
    $$OrdersTableCreateCompanionBuilder,
    $$OrdersTableUpdateCompanionBuilder,
    (Order, BaseReferences<_$AppDatabase, $OrdersTable, Order>),
    Order,
    PrefetchHooks Function()> {
  $$OrdersTableTableManager(_$AppDatabase db, $OrdersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> customerId = const Value.absent(),
            Value<String?> customerName = const Value.absent(),
            Value<String?> createdDate = const Value.absent(),
            Value<String?> proformaNumber = const Value.absent(),
            Value<String?> invoiceNumber = const Value.absent(),
            Value<String?> customerRefNo = const Value.absent(),
            Value<String?> voidedAt = const Value.absent(),
            Value<String?> taxType = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<String?> taxMode = const Value.absent(),
            Value<String?> taxRegNo = const Value.absent(),
            Value<int?> paymentTermDays = const Value.absent(),
            Value<String?> dueDate = const Value.absent(),
            Value<String?> orderType = const Value.absent(),
            Value<int?> isReverseCharge = const Value.absent(),
            Value<String?> vendorOrderRef = const Value.absent(),
          }) =>
              OrdersCompanion(
            id: id,
            customerId: customerId,
            customerName: customerName,
            createdDate: createdDate,
            proformaNumber: proformaNumber,
            invoiceNumber: invoiceNumber,
            customerRefNo: customerRefNo,
            voidedAt: voidedAt,
            taxType: taxType,
            taxRate: taxRate,
            taxMode: taxMode,
            taxRegNo: taxRegNo,
            paymentTermDays: paymentTermDays,
            dueDate: dueDate,
            orderType: orderType,
            isReverseCharge: isReverseCharge,
            vendorOrderRef: vendorOrderRef,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> customerId = const Value.absent(),
            Value<String?> customerName = const Value.absent(),
            Value<String?> createdDate = const Value.absent(),
            Value<String?> proformaNumber = const Value.absent(),
            Value<String?> invoiceNumber = const Value.absent(),
            Value<String?> customerRefNo = const Value.absent(),
            Value<String?> voidedAt = const Value.absent(),
            Value<String?> taxType = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<String?> taxMode = const Value.absent(),
            Value<String?> taxRegNo = const Value.absent(),
            Value<int?> paymentTermDays = const Value.absent(),
            Value<String?> dueDate = const Value.absent(),
            Value<String?> orderType = const Value.absent(),
            Value<int?> isReverseCharge = const Value.absent(),
            Value<String?> vendorOrderRef = const Value.absent(),
          }) =>
              OrdersCompanion.insert(
            id: id,
            customerId: customerId,
            customerName: customerName,
            createdDate: createdDate,
            proformaNumber: proformaNumber,
            invoiceNumber: invoiceNumber,
            customerRefNo: customerRefNo,
            voidedAt: voidedAt,
            taxType: taxType,
            taxRate: taxRate,
            taxMode: taxMode,
            taxRegNo: taxRegNo,
            paymentTermDays: paymentTermDays,
            dueDate: dueDate,
            orderType: orderType,
            isReverseCharge: isReverseCharge,
            vendorOrderRef: vendorOrderRef,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OrdersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OrdersTable,
    Order,
    $$OrdersTableFilterComposer,
    $$OrdersTableOrderingComposer,
    $$OrdersTableAnnotationComposer,
    $$OrdersTableCreateCompanionBuilder,
    $$OrdersTableUpdateCompanionBuilder,
    (Order, BaseReferences<_$AppDatabase, $OrdersTable, Order>),
    Order,
    PrefetchHooks Function()>;
typedef $$PaymentLogsTableCreateCompanionBuilder = PaymentLogsCompanion
    Function({
  Value<int> id,
  Value<int?> orderId,
  Value<int?> fallbackRentalId,
  required double amount,
  Value<String?> method,
  Value<String?> paidAt,
  Value<int?> isCleared,
  Value<String?> batchId,
  Value<String?> referenceNo,
  Value<double?> discount,
  Value<double?> roundOff,
  Value<int?> isRecovery,
  Value<String?> kind,
  Value<int?> cashAccountId,
  Value<String?> notes,
});
typedef $$PaymentLogsTableUpdateCompanionBuilder = PaymentLogsCompanion
    Function({
  Value<int> id,
  Value<int?> orderId,
  Value<int?> fallbackRentalId,
  Value<double> amount,
  Value<String?> method,
  Value<String?> paidAt,
  Value<int?> isCleared,
  Value<String?> batchId,
  Value<String?> referenceNo,
  Value<double?> discount,
  Value<double?> roundOff,
  Value<int?> isRecovery,
  Value<String?> kind,
  Value<int?> cashAccountId,
  Value<String?> notes,
});

class $$PaymentLogsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentLogsTable> {
  $$PaymentLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orderId => $composableBuilder(
      column: $table.orderId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fallbackRentalId => $composableBuilder(
      column: $table.fallbackRentalId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paidAt => $composableBuilder(
      column: $table.paidAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isCleared => $composableBuilder(
      column: $table.isCleared, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get batchId => $composableBuilder(
      column: $table.batchId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get discount => $composableBuilder(
      column: $table.discount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get roundOff => $composableBuilder(
      column: $table.roundOff, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isRecovery => $composableBuilder(
      column: $table.isRecovery, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cashAccountId => $composableBuilder(
      column: $table.cashAccountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));
}

class $$PaymentLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentLogsTable> {
  $$PaymentLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orderId => $composableBuilder(
      column: $table.orderId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fallbackRentalId => $composableBuilder(
      column: $table.fallbackRentalId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paidAt => $composableBuilder(
      column: $table.paidAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isCleared => $composableBuilder(
      column: $table.isCleared, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get batchId => $composableBuilder(
      column: $table.batchId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get discount => $composableBuilder(
      column: $table.discount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get roundOff => $composableBuilder(
      column: $table.roundOff, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isRecovery => $composableBuilder(
      column: $table.isRecovery, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cashAccountId => $composableBuilder(
      column: $table.cashAccountId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));
}

class $$PaymentLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentLogsTable> {
  $$PaymentLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<int> get fallbackRentalId => $composableBuilder(
      column: $table.fallbackRentalId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<int> get isCleared =>
      $composableBuilder(column: $table.isCleared, builder: (column) => column);

  GeneratedColumn<String> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  GeneratedColumn<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => column);

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<double> get roundOff =>
      $composableBuilder(column: $table.roundOff, builder: (column) => column);

  GeneratedColumn<int> get isRecovery => $composableBuilder(
      column: $table.isRecovery, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get cashAccountId => $composableBuilder(
      column: $table.cashAccountId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$PaymentLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PaymentLogsTable,
    PaymentLog,
    $$PaymentLogsTableFilterComposer,
    $$PaymentLogsTableOrderingComposer,
    $$PaymentLogsTableAnnotationComposer,
    $$PaymentLogsTableCreateCompanionBuilder,
    $$PaymentLogsTableUpdateCompanionBuilder,
    (PaymentLog, BaseReferences<_$AppDatabase, $PaymentLogsTable, PaymentLog>),
    PaymentLog,
    PrefetchHooks Function()> {
  $$PaymentLogsTableTableManager(_$AppDatabase db, $PaymentLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> orderId = const Value.absent(),
            Value<int?> fallbackRentalId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String?> method = const Value.absent(),
            Value<String?> paidAt = const Value.absent(),
            Value<int?> isCleared = const Value.absent(),
            Value<String?> batchId = const Value.absent(),
            Value<String?> referenceNo = const Value.absent(),
            Value<double?> discount = const Value.absent(),
            Value<double?> roundOff = const Value.absent(),
            Value<int?> isRecovery = const Value.absent(),
            Value<String?> kind = const Value.absent(),
            Value<int?> cashAccountId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              PaymentLogsCompanion(
            id: id,
            orderId: orderId,
            fallbackRentalId: fallbackRentalId,
            amount: amount,
            method: method,
            paidAt: paidAt,
            isCleared: isCleared,
            batchId: batchId,
            referenceNo: referenceNo,
            discount: discount,
            roundOff: roundOff,
            isRecovery: isRecovery,
            kind: kind,
            cashAccountId: cashAccountId,
            notes: notes,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> orderId = const Value.absent(),
            Value<int?> fallbackRentalId = const Value.absent(),
            required double amount,
            Value<String?> method = const Value.absent(),
            Value<String?> paidAt = const Value.absent(),
            Value<int?> isCleared = const Value.absent(),
            Value<String?> batchId = const Value.absent(),
            Value<String?> referenceNo = const Value.absent(),
            Value<double?> discount = const Value.absent(),
            Value<double?> roundOff = const Value.absent(),
            Value<int?> isRecovery = const Value.absent(),
            Value<String?> kind = const Value.absent(),
            Value<int?> cashAccountId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              PaymentLogsCompanion.insert(
            id: id,
            orderId: orderId,
            fallbackRentalId: fallbackRentalId,
            amount: amount,
            method: method,
            paidAt: paidAt,
            isCleared: isCleared,
            batchId: batchId,
            referenceNo: referenceNo,
            discount: discount,
            roundOff: roundOff,
            isRecovery: isRecovery,
            kind: kind,
            cashAccountId: cashAccountId,
            notes: notes,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PaymentLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PaymentLogsTable,
    PaymentLog,
    $$PaymentLogsTableFilterComposer,
    $$PaymentLogsTableOrderingComposer,
    $$PaymentLogsTableAnnotationComposer,
    $$PaymentLogsTableCreateCompanionBuilder,
    $$PaymentLogsTableUpdateCompanionBuilder,
    (PaymentLog, BaseReferences<_$AppDatabase, $PaymentLogsTable, PaymentLog>),
    PaymentLog,
    PrefetchHooks Function()>;
typedef $$VendorPaymentLogsTableCreateCompanionBuilder
    = VendorPaymentLogsCompanion Function({
  Value<int> id,
  required int poId,
  required double amount,
  required String method,
  required String paidAt,
  Value<String?> batchId,
  Value<String?> referenceNo,
  Value<double?> discount,
  Value<double?> roundOff,
  Value<String?> kind,
  Value<int?> isCleared,
  Value<int?> cashAccountId,
  Value<String?> notes,
});
typedef $$VendorPaymentLogsTableUpdateCompanionBuilder
    = VendorPaymentLogsCompanion Function({
  Value<int> id,
  Value<int> poId,
  Value<double> amount,
  Value<String> method,
  Value<String> paidAt,
  Value<String?> batchId,
  Value<String?> referenceNo,
  Value<double?> discount,
  Value<double?> roundOff,
  Value<String?> kind,
  Value<int?> isCleared,
  Value<int?> cashAccountId,
  Value<String?> notes,
});

class $$VendorPaymentLogsTableFilterComposer
    extends Composer<_$AppDatabase, $VendorPaymentLogsTable> {
  $$VendorPaymentLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get poId => $composableBuilder(
      column: $table.poId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paidAt => $composableBuilder(
      column: $table.paidAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get batchId => $composableBuilder(
      column: $table.batchId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get discount => $composableBuilder(
      column: $table.discount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get roundOff => $composableBuilder(
      column: $table.roundOff, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isCleared => $composableBuilder(
      column: $table.isCleared, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cashAccountId => $composableBuilder(
      column: $table.cashAccountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));
}

class $$VendorPaymentLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $VendorPaymentLogsTable> {
  $$VendorPaymentLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get poId => $composableBuilder(
      column: $table.poId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paidAt => $composableBuilder(
      column: $table.paidAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get batchId => $composableBuilder(
      column: $table.batchId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get discount => $composableBuilder(
      column: $table.discount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get roundOff => $composableBuilder(
      column: $table.roundOff, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isCleared => $composableBuilder(
      column: $table.isCleared, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cashAccountId => $composableBuilder(
      column: $table.cashAccountId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));
}

class $$VendorPaymentLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VendorPaymentLogsTable> {
  $$VendorPaymentLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get poId =>
      $composableBuilder(column: $table.poId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<String> get batchId =>
      $composableBuilder(column: $table.batchId, builder: (column) => column);

  GeneratedColumn<String> get referenceNo => $composableBuilder(
      column: $table.referenceNo, builder: (column) => column);

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<double> get roundOff =>
      $composableBuilder(column: $table.roundOff, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get isCleared =>
      $composableBuilder(column: $table.isCleared, builder: (column) => column);

  GeneratedColumn<int> get cashAccountId => $composableBuilder(
      column: $table.cashAccountId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$VendorPaymentLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $VendorPaymentLogsTable,
    VendorPaymentLog,
    $$VendorPaymentLogsTableFilterComposer,
    $$VendorPaymentLogsTableOrderingComposer,
    $$VendorPaymentLogsTableAnnotationComposer,
    $$VendorPaymentLogsTableCreateCompanionBuilder,
    $$VendorPaymentLogsTableUpdateCompanionBuilder,
    (
      VendorPaymentLog,
      BaseReferences<_$AppDatabase, $VendorPaymentLogsTable, VendorPaymentLog>
    ),
    VendorPaymentLog,
    PrefetchHooks Function()> {
  $$VendorPaymentLogsTableTableManager(
      _$AppDatabase db, $VendorPaymentLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VendorPaymentLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VendorPaymentLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VendorPaymentLogsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> poId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> method = const Value.absent(),
            Value<String> paidAt = const Value.absent(),
            Value<String?> batchId = const Value.absent(),
            Value<String?> referenceNo = const Value.absent(),
            Value<double?> discount = const Value.absent(),
            Value<double?> roundOff = const Value.absent(),
            Value<String?> kind = const Value.absent(),
            Value<int?> isCleared = const Value.absent(),
            Value<int?> cashAccountId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              VendorPaymentLogsCompanion(
            id: id,
            poId: poId,
            amount: amount,
            method: method,
            paidAt: paidAt,
            batchId: batchId,
            referenceNo: referenceNo,
            discount: discount,
            roundOff: roundOff,
            kind: kind,
            isCleared: isCleared,
            cashAccountId: cashAccountId,
            notes: notes,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int poId,
            required double amount,
            required String method,
            required String paidAt,
            Value<String?> batchId = const Value.absent(),
            Value<String?> referenceNo = const Value.absent(),
            Value<double?> discount = const Value.absent(),
            Value<double?> roundOff = const Value.absent(),
            Value<String?> kind = const Value.absent(),
            Value<int?> isCleared = const Value.absent(),
            Value<int?> cashAccountId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              VendorPaymentLogsCompanion.insert(
            id: id,
            poId: poId,
            amount: amount,
            method: method,
            paidAt: paidAt,
            batchId: batchId,
            referenceNo: referenceNo,
            discount: discount,
            roundOff: roundOff,
            kind: kind,
            isCleared: isCleared,
            cashAccountId: cashAccountId,
            notes: notes,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$VendorPaymentLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $VendorPaymentLogsTable,
    VendorPaymentLog,
    $$VendorPaymentLogsTableFilterComposer,
    $$VendorPaymentLogsTableOrderingComposer,
    $$VendorPaymentLogsTableAnnotationComposer,
    $$VendorPaymentLogsTableCreateCompanionBuilder,
    $$VendorPaymentLogsTableUpdateCompanionBuilder,
    (
      VendorPaymentLog,
      BaseReferences<_$AppDatabase, $VendorPaymentLogsTable, VendorPaymentLog>
    ),
    VendorPaymentLog,
    PrefetchHooks Function()>;
typedef $$BusinessInfosTableCreateCompanionBuilder = BusinessInfosCompanion
    Function({
  Value<int> id,
  Value<String?> name,
  Value<String?> phone,
  Value<String?> phone2,
  Value<String?> email,
  Value<String?> address,
  Value<String?> upiId,
  Value<String?> upiName,
  Value<String?> taxProfile,
  Value<String?> taxType,
  Value<double?> taxRate,
  Value<String?> taxMode,
  Value<String?> taxRegNo,
  Value<String?> stateCode,
  Value<int?> fyStartMonth,
  Value<String?> logoPath,
  Value<String?> countryCode,
  Value<String?> currencySymbol,
  Value<String?> bankName,
  Value<String?> bankAccountName,
  Value<String?> bankAccountNo,
  Value<String?> bankCode,
  Value<String?> bankExtra,
  Value<String?> paymentLink,
  Value<double?> openingCashBalance,
  Value<double?> openingBankBalance,
  Value<String?> openingBalanceDate,
  Value<int?> enableRcm,
  Value<double?> b2clThreshold,
});
typedef $$BusinessInfosTableUpdateCompanionBuilder = BusinessInfosCompanion
    Function({
  Value<int> id,
  Value<String?> name,
  Value<String?> phone,
  Value<String?> phone2,
  Value<String?> email,
  Value<String?> address,
  Value<String?> upiId,
  Value<String?> upiName,
  Value<String?> taxProfile,
  Value<String?> taxType,
  Value<double?> taxRate,
  Value<String?> taxMode,
  Value<String?> taxRegNo,
  Value<String?> stateCode,
  Value<int?> fyStartMonth,
  Value<String?> logoPath,
  Value<String?> countryCode,
  Value<String?> currencySymbol,
  Value<String?> bankName,
  Value<String?> bankAccountName,
  Value<String?> bankAccountNo,
  Value<String?> bankCode,
  Value<String?> bankExtra,
  Value<String?> paymentLink,
  Value<double?> openingCashBalance,
  Value<double?> openingBankBalance,
  Value<String?> openingBalanceDate,
  Value<int?> enableRcm,
  Value<double?> b2clThreshold,
});

class $$BusinessInfosTableFilterComposer
    extends Composer<_$AppDatabase, $BusinessInfosTable> {
  $$BusinessInfosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone2 => $composableBuilder(
      column: $table.phone2, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get upiId => $composableBuilder(
      column: $table.upiId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get upiName => $composableBuilder(
      column: $table.upiName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxProfile => $composableBuilder(
      column: $table.taxProfile, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxType => $composableBuilder(
      column: $table.taxType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxMode => $composableBuilder(
      column: $table.taxMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxRegNo => $composableBuilder(
      column: $table.taxRegNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateCode => $composableBuilder(
      column: $table.stateCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fyStartMonth => $composableBuilder(
      column: $table.fyStartMonth, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logoPath => $composableBuilder(
      column: $table.logoPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencySymbol => $composableBuilder(
      column: $table.currencySymbol,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankAccountName => $composableBuilder(
      column: $table.bankAccountName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankAccountNo => $composableBuilder(
      column: $table.bankAccountNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankCode => $composableBuilder(
      column: $table.bankCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankExtra => $composableBuilder(
      column: $table.bankExtra, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentLink => $composableBuilder(
      column: $table.paymentLink, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get openingCashBalance => $composableBuilder(
      column: $table.openingCashBalance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get openingBankBalance => $composableBuilder(
      column: $table.openingBankBalance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get openingBalanceDate => $composableBuilder(
      column: $table.openingBalanceDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get enableRcm => $composableBuilder(
      column: $table.enableRcm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get b2clThreshold => $composableBuilder(
      column: $table.b2clThreshold, builder: (column) => ColumnFilters(column));
}

class $$BusinessInfosTableOrderingComposer
    extends Composer<_$AppDatabase, $BusinessInfosTable> {
  $$BusinessInfosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone2 => $composableBuilder(
      column: $table.phone2, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get upiId => $composableBuilder(
      column: $table.upiId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get upiName => $composableBuilder(
      column: $table.upiName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxProfile => $composableBuilder(
      column: $table.taxProfile, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxType => $composableBuilder(
      column: $table.taxType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxMode => $composableBuilder(
      column: $table.taxMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxRegNo => $composableBuilder(
      column: $table.taxRegNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateCode => $composableBuilder(
      column: $table.stateCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fyStartMonth => $composableBuilder(
      column: $table.fyStartMonth,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logoPath => $composableBuilder(
      column: $table.logoPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencySymbol => $composableBuilder(
      column: $table.currencySymbol,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankAccountName => $composableBuilder(
      column: $table.bankAccountName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankAccountNo => $composableBuilder(
      column: $table.bankAccountNo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankCode => $composableBuilder(
      column: $table.bankCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankExtra => $composableBuilder(
      column: $table.bankExtra, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentLink => $composableBuilder(
      column: $table.paymentLink, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get openingCashBalance => $composableBuilder(
      column: $table.openingCashBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get openingBankBalance => $composableBuilder(
      column: $table.openingBankBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get openingBalanceDate => $composableBuilder(
      column: $table.openingBalanceDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get enableRcm => $composableBuilder(
      column: $table.enableRcm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get b2clThreshold => $composableBuilder(
      column: $table.b2clThreshold,
      builder: (column) => ColumnOrderings(column));
}

class $$BusinessInfosTableAnnotationComposer
    extends Composer<_$AppDatabase, $BusinessInfosTable> {
  $$BusinessInfosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get phone2 =>
      $composableBuilder(column: $table.phone2, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get upiId =>
      $composableBuilder(column: $table.upiId, builder: (column) => column);

  GeneratedColumn<String> get upiName =>
      $composableBuilder(column: $table.upiName, builder: (column) => column);

  GeneratedColumn<String> get taxProfile => $composableBuilder(
      column: $table.taxProfile, builder: (column) => column);

  GeneratedColumn<String> get taxType =>
      $composableBuilder(column: $table.taxType, builder: (column) => column);

  GeneratedColumn<double> get taxRate =>
      $composableBuilder(column: $table.taxRate, builder: (column) => column);

  GeneratedColumn<String> get taxMode =>
      $composableBuilder(column: $table.taxMode, builder: (column) => column);

  GeneratedColumn<String> get taxRegNo =>
      $composableBuilder(column: $table.taxRegNo, builder: (column) => column);

  GeneratedColumn<String> get stateCode =>
      $composableBuilder(column: $table.stateCode, builder: (column) => column);

  GeneratedColumn<int> get fyStartMonth => $composableBuilder(
      column: $table.fyStartMonth, builder: (column) => column);

  GeneratedColumn<String> get logoPath =>
      $composableBuilder(column: $table.logoPath, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => column);

  GeneratedColumn<String> get currencySymbol => $composableBuilder(
      column: $table.currencySymbol, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get bankAccountName => $composableBuilder(
      column: $table.bankAccountName, builder: (column) => column);

  GeneratedColumn<String> get bankAccountNo => $composableBuilder(
      column: $table.bankAccountNo, builder: (column) => column);

  GeneratedColumn<String> get bankCode =>
      $composableBuilder(column: $table.bankCode, builder: (column) => column);

  GeneratedColumn<String> get bankExtra =>
      $composableBuilder(column: $table.bankExtra, builder: (column) => column);

  GeneratedColumn<String> get paymentLink => $composableBuilder(
      column: $table.paymentLink, builder: (column) => column);

  GeneratedColumn<double> get openingCashBalance => $composableBuilder(
      column: $table.openingCashBalance, builder: (column) => column);

  GeneratedColumn<double> get openingBankBalance => $composableBuilder(
      column: $table.openingBankBalance, builder: (column) => column);

  GeneratedColumn<String> get openingBalanceDate => $composableBuilder(
      column: $table.openingBalanceDate, builder: (column) => column);

  GeneratedColumn<int> get enableRcm =>
      $composableBuilder(column: $table.enableRcm, builder: (column) => column);

  GeneratedColumn<double> get b2clThreshold => $composableBuilder(
      column: $table.b2clThreshold, builder: (column) => column);
}

class $$BusinessInfosTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BusinessInfosTable,
    BusinessInfo,
    $$BusinessInfosTableFilterComposer,
    $$BusinessInfosTableOrderingComposer,
    $$BusinessInfosTableAnnotationComposer,
    $$BusinessInfosTableCreateCompanionBuilder,
    $$BusinessInfosTableUpdateCompanionBuilder,
    (
      BusinessInfo,
      BaseReferences<_$AppDatabase, $BusinessInfosTable, BusinessInfo>
    ),
    BusinessInfo,
    PrefetchHooks Function()> {
  $$BusinessInfosTableTableManager(_$AppDatabase db, $BusinessInfosTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusinessInfosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BusinessInfosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BusinessInfosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> phone2 = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> upiName = const Value.absent(),
            Value<String?> taxProfile = const Value.absent(),
            Value<String?> taxType = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<String?> taxMode = const Value.absent(),
            Value<String?> taxRegNo = const Value.absent(),
            Value<String?> stateCode = const Value.absent(),
            Value<int?> fyStartMonth = const Value.absent(),
            Value<String?> logoPath = const Value.absent(),
            Value<String?> countryCode = const Value.absent(),
            Value<String?> currencySymbol = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> bankAccountName = const Value.absent(),
            Value<String?> bankAccountNo = const Value.absent(),
            Value<String?> bankCode = const Value.absent(),
            Value<String?> bankExtra = const Value.absent(),
            Value<String?> paymentLink = const Value.absent(),
            Value<double?> openingCashBalance = const Value.absent(),
            Value<double?> openingBankBalance = const Value.absent(),
            Value<String?> openingBalanceDate = const Value.absent(),
            Value<int?> enableRcm = const Value.absent(),
            Value<double?> b2clThreshold = const Value.absent(),
          }) =>
              BusinessInfosCompanion(
            id: id,
            name: name,
            phone: phone,
            phone2: phone2,
            email: email,
            address: address,
            upiId: upiId,
            upiName: upiName,
            taxProfile: taxProfile,
            taxType: taxType,
            taxRate: taxRate,
            taxMode: taxMode,
            taxRegNo: taxRegNo,
            stateCode: stateCode,
            fyStartMonth: fyStartMonth,
            logoPath: logoPath,
            countryCode: countryCode,
            currencySymbol: currencySymbol,
            bankName: bankName,
            bankAccountName: bankAccountName,
            bankAccountNo: bankAccountNo,
            bankCode: bankCode,
            bankExtra: bankExtra,
            paymentLink: paymentLink,
            openingCashBalance: openingCashBalance,
            openingBankBalance: openingBankBalance,
            openingBalanceDate: openingBalanceDate,
            enableRcm: enableRcm,
            b2clThreshold: b2clThreshold,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> name = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> phone2 = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> upiName = const Value.absent(),
            Value<String?> taxProfile = const Value.absent(),
            Value<String?> taxType = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<String?> taxMode = const Value.absent(),
            Value<String?> taxRegNo = const Value.absent(),
            Value<String?> stateCode = const Value.absent(),
            Value<int?> fyStartMonth = const Value.absent(),
            Value<String?> logoPath = const Value.absent(),
            Value<String?> countryCode = const Value.absent(),
            Value<String?> currencySymbol = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> bankAccountName = const Value.absent(),
            Value<String?> bankAccountNo = const Value.absent(),
            Value<String?> bankCode = const Value.absent(),
            Value<String?> bankExtra = const Value.absent(),
            Value<String?> paymentLink = const Value.absent(),
            Value<double?> openingCashBalance = const Value.absent(),
            Value<double?> openingBankBalance = const Value.absent(),
            Value<String?> openingBalanceDate = const Value.absent(),
            Value<int?> enableRcm = const Value.absent(),
            Value<double?> b2clThreshold = const Value.absent(),
          }) =>
              BusinessInfosCompanion.insert(
            id: id,
            name: name,
            phone: phone,
            phone2: phone2,
            email: email,
            address: address,
            upiId: upiId,
            upiName: upiName,
            taxProfile: taxProfile,
            taxType: taxType,
            taxRate: taxRate,
            taxMode: taxMode,
            taxRegNo: taxRegNo,
            stateCode: stateCode,
            fyStartMonth: fyStartMonth,
            logoPath: logoPath,
            countryCode: countryCode,
            currencySymbol: currencySymbol,
            bankName: bankName,
            bankAccountName: bankAccountName,
            bankAccountNo: bankAccountNo,
            bankCode: bankCode,
            bankExtra: bankExtra,
            paymentLink: paymentLink,
            openingCashBalance: openingCashBalance,
            openingBankBalance: openingBankBalance,
            openingBalanceDate: openingBalanceDate,
            enableRcm: enableRcm,
            b2clThreshold: b2clThreshold,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BusinessInfosTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BusinessInfosTable,
    BusinessInfo,
    $$BusinessInfosTableFilterComposer,
    $$BusinessInfosTableOrderingComposer,
    $$BusinessInfosTableAnnotationComposer,
    $$BusinessInfosTableCreateCompanionBuilder,
    $$BusinessInfosTableUpdateCompanionBuilder,
    (
      BusinessInfo,
      BaseReferences<_$AppDatabase, $BusinessInfosTable, BusinessInfo>
    ),
    BusinessInfo,
    PrefetchHooks Function()>;
typedef $$SequencesTableCreateCompanionBuilder = SequencesCompanion Function({
  required String seqKey,
  Value<int?> seqValue,
  Value<int> rowid,
});
typedef $$SequencesTableUpdateCompanionBuilder = SequencesCompanion Function({
  Value<String> seqKey,
  Value<int?> seqValue,
  Value<int> rowid,
});

class $$SequencesTableFilterComposer
    extends Composer<_$AppDatabase, $SequencesTable> {
  $$SequencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get seqKey => $composableBuilder(
      column: $table.seqKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get seqValue => $composableBuilder(
      column: $table.seqValue, builder: (column) => ColumnFilters(column));
}

class $$SequencesTableOrderingComposer
    extends Composer<_$AppDatabase, $SequencesTable> {
  $$SequencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get seqKey => $composableBuilder(
      column: $table.seqKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seqValue => $composableBuilder(
      column: $table.seqValue, builder: (column) => ColumnOrderings(column));
}

class $$SequencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SequencesTable> {
  $$SequencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get seqKey =>
      $composableBuilder(column: $table.seqKey, builder: (column) => column);

  GeneratedColumn<int> get seqValue =>
      $composableBuilder(column: $table.seqValue, builder: (column) => column);
}

class $$SequencesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SequencesTable,
    Sequence,
    $$SequencesTableFilterComposer,
    $$SequencesTableOrderingComposer,
    $$SequencesTableAnnotationComposer,
    $$SequencesTableCreateCompanionBuilder,
    $$SequencesTableUpdateCompanionBuilder,
    (Sequence, BaseReferences<_$AppDatabase, $SequencesTable, Sequence>),
    Sequence,
    PrefetchHooks Function()> {
  $$SequencesTableTableManager(_$AppDatabase db, $SequencesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SequencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SequencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SequencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> seqKey = const Value.absent(),
            Value<int?> seqValue = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SequencesCompanion(
            seqKey: seqKey,
            seqValue: seqValue,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String seqKey,
            Value<int?> seqValue = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SequencesCompanion.insert(
            seqKey: seqKey,
            seqValue: seqValue,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SequencesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SequencesTable,
    Sequence,
    $$SequencesTableFilterComposer,
    $$SequencesTableOrderingComposer,
    $$SequencesTableAnnotationComposer,
    $$SequencesTableCreateCompanionBuilder,
    $$SequencesTableUpdateCompanionBuilder,
    (Sequence, BaseReferences<_$AppDatabase, $SequencesTable, Sequence>),
    Sequence,
    PrefetchHooks Function()>;
typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({
  Value<int> id,
  required String date,
  required String category,
  Value<String?> subcategory,
  required double amount,
  Value<String?> paymentMethod,
  Value<String?> vendor,
  Value<String?> receiptPath,
  Value<String?> notes,
  Value<String?> type,
  Value<String?> accountType,
  Value<String?> toAccountType,
  Value<int?> isReimbursement,
  Value<String?> voucherNo,
  Value<int?> cashAccountId,
  Value<int?> toCashAccountId,
});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<int> id,
  Value<String> date,
  Value<String> category,
  Value<String?> subcategory,
  Value<double> amount,
  Value<String?> paymentMethod,
  Value<String?> vendor,
  Value<String?> receiptPath,
  Value<String?> notes,
  Value<String?> type,
  Value<String?> accountType,
  Value<String?> toAccountType,
  Value<int?> isReimbursement,
  Value<String?> voucherNo,
  Value<int?> cashAccountId,
  Value<int?> toCashAccountId,
});

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subcategory => $composableBuilder(
      column: $table.subcategory, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vendor => $composableBuilder(
      column: $table.vendor, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get receiptPath => $composableBuilder(
      column: $table.receiptPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountType => $composableBuilder(
      column: $table.accountType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toAccountType => $composableBuilder(
      column: $table.toAccountType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isReimbursement => $composableBuilder(
      column: $table.isReimbursement,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get voucherNo => $composableBuilder(
      column: $table.voucherNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cashAccountId => $composableBuilder(
      column: $table.cashAccountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get toCashAccountId => $composableBuilder(
      column: $table.toCashAccountId,
      builder: (column) => ColumnFilters(column));
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subcategory => $composableBuilder(
      column: $table.subcategory, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vendor => $composableBuilder(
      column: $table.vendor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get receiptPath => $composableBuilder(
      column: $table.receiptPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountType => $composableBuilder(
      column: $table.accountType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toAccountType => $composableBuilder(
      column: $table.toAccountType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isReimbursement => $composableBuilder(
      column: $table.isReimbursement,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get voucherNo => $composableBuilder(
      column: $table.voucherNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cashAccountId => $composableBuilder(
      column: $table.cashAccountId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get toCashAccountId => $composableBuilder(
      column: $table.toCashAccountId,
      builder: (column) => ColumnOrderings(column));
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get subcategory => $composableBuilder(
      column: $table.subcategory, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
      column: $table.paymentMethod, builder: (column) => column);

  GeneratedColumn<String> get vendor =>
      $composableBuilder(column: $table.vendor, builder: (column) => column);

  GeneratedColumn<String> get receiptPath => $composableBuilder(
      column: $table.receiptPath, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get accountType => $composableBuilder(
      column: $table.accountType, builder: (column) => column);

  GeneratedColumn<String> get toAccountType => $composableBuilder(
      column: $table.toAccountType, builder: (column) => column);

  GeneratedColumn<int> get isReimbursement => $composableBuilder(
      column: $table.isReimbursement, builder: (column) => column);

  GeneratedColumn<String> get voucherNo =>
      $composableBuilder(column: $table.voucherNo, builder: (column) => column);

  GeneratedColumn<int> get cashAccountId => $composableBuilder(
      column: $table.cashAccountId, builder: (column) => column);

  GeneratedColumn<int> get toCashAccountId => $composableBuilder(
      column: $table.toCashAccountId, builder: (column) => column);
}

class $$ExpensesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExpensesTable,
    Expense,
    $$ExpensesTableFilterComposer,
    $$ExpensesTableOrderingComposer,
    $$ExpensesTableAnnotationComposer,
    $$ExpensesTableCreateCompanionBuilder,
    $$ExpensesTableUpdateCompanionBuilder,
    (Expense, BaseReferences<_$AppDatabase, $ExpensesTable, Expense>),
    Expense,
    PrefetchHooks Function()> {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String?> subcategory = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String?> paymentMethod = const Value.absent(),
            Value<String?> vendor = const Value.absent(),
            Value<String?> receiptPath = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> type = const Value.absent(),
            Value<String?> accountType = const Value.absent(),
            Value<String?> toAccountType = const Value.absent(),
            Value<int?> isReimbursement = const Value.absent(),
            Value<String?> voucherNo = const Value.absent(),
            Value<int?> cashAccountId = const Value.absent(),
            Value<int?> toCashAccountId = const Value.absent(),
          }) =>
              ExpensesCompanion(
            id: id,
            date: date,
            category: category,
            subcategory: subcategory,
            amount: amount,
            paymentMethod: paymentMethod,
            vendor: vendor,
            receiptPath: receiptPath,
            notes: notes,
            type: type,
            accountType: accountType,
            toAccountType: toAccountType,
            isReimbursement: isReimbursement,
            voucherNo: voucherNo,
            cashAccountId: cashAccountId,
            toCashAccountId: toCashAccountId,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String date,
            required String category,
            Value<String?> subcategory = const Value.absent(),
            required double amount,
            Value<String?> paymentMethod = const Value.absent(),
            Value<String?> vendor = const Value.absent(),
            Value<String?> receiptPath = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> type = const Value.absent(),
            Value<String?> accountType = const Value.absent(),
            Value<String?> toAccountType = const Value.absent(),
            Value<int?> isReimbursement = const Value.absent(),
            Value<String?> voucherNo = const Value.absent(),
            Value<int?> cashAccountId = const Value.absent(),
            Value<int?> toCashAccountId = const Value.absent(),
          }) =>
              ExpensesCompanion.insert(
            id: id,
            date: date,
            category: category,
            subcategory: subcategory,
            amount: amount,
            paymentMethod: paymentMethod,
            vendor: vendor,
            receiptPath: receiptPath,
            notes: notes,
            type: type,
            accountType: accountType,
            toAccountType: toAccountType,
            isReimbursement: isReimbursement,
            voucherNo: voucherNo,
            cashAccountId: cashAccountId,
            toCashAccountId: toCashAccountId,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExpensesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExpensesTable,
    Expense,
    $$ExpensesTableFilterComposer,
    $$ExpensesTableOrderingComposer,
    $$ExpensesTableAnnotationComposer,
    $$ExpensesTableCreateCompanionBuilder,
    $$ExpensesTableUpdateCompanionBuilder,
    (Expense, BaseReferences<_$AppDatabase, $ExpensesTable, Expense>),
    Expense,
    PrefetchHooks Function()>;
typedef $$SuppliersTableCreateCompanionBuilder = SuppliersCompanion Function({
  Value<int> id,
  Value<String?> vendorNumber,
  required String name,
  Value<String?> phone,
  Value<String?> email,
  Value<String?> address,
  Value<String?> taxRegNo,
  Value<String?> notes,
  Value<String?> joinedDate,
});
typedef $$SuppliersTableUpdateCompanionBuilder = SuppliersCompanion Function({
  Value<int> id,
  Value<String?> vendorNumber,
  Value<String> name,
  Value<String?> phone,
  Value<String?> email,
  Value<String?> address,
  Value<String?> taxRegNo,
  Value<String?> notes,
  Value<String?> joinedDate,
});

class $$SuppliersTableFilterComposer
    extends Composer<_$AppDatabase, $SuppliersTable> {
  $$SuppliersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vendorNumber => $composableBuilder(
      column: $table.vendorNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxRegNo => $composableBuilder(
      column: $table.taxRegNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get joinedDate => $composableBuilder(
      column: $table.joinedDate, builder: (column) => ColumnFilters(column));
}

class $$SuppliersTableOrderingComposer
    extends Composer<_$AppDatabase, $SuppliersTable> {
  $$SuppliersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vendorNumber => $composableBuilder(
      column: $table.vendorNumber,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxRegNo => $composableBuilder(
      column: $table.taxRegNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get joinedDate => $composableBuilder(
      column: $table.joinedDate, builder: (column) => ColumnOrderings(column));
}

class $$SuppliersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SuppliersTable> {
  $$SuppliersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get vendorNumber => $composableBuilder(
      column: $table.vendorNumber, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get taxRegNo =>
      $composableBuilder(column: $table.taxRegNo, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get joinedDate => $composableBuilder(
      column: $table.joinedDate, builder: (column) => column);
}

class $$SuppliersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SuppliersTable,
    Supplier,
    $$SuppliersTableFilterComposer,
    $$SuppliersTableOrderingComposer,
    $$SuppliersTableAnnotationComposer,
    $$SuppliersTableCreateCompanionBuilder,
    $$SuppliersTableUpdateCompanionBuilder,
    (Supplier, BaseReferences<_$AppDatabase, $SuppliersTable, Supplier>),
    Supplier,
    PrefetchHooks Function()> {
  $$SuppliersTableTableManager(_$AppDatabase db, $SuppliersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuppliersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuppliersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SuppliersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> vendorNumber = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<String?> taxRegNo = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> joinedDate = const Value.absent(),
          }) =>
              SuppliersCompanion(
            id: id,
            vendorNumber: vendorNumber,
            name: name,
            phone: phone,
            email: email,
            address: address,
            taxRegNo: taxRegNo,
            notes: notes,
            joinedDate: joinedDate,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> vendorNumber = const Value.absent(),
            required String name,
            Value<String?> phone = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<String?> taxRegNo = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> joinedDate = const Value.absent(),
          }) =>
              SuppliersCompanion.insert(
            id: id,
            vendorNumber: vendorNumber,
            name: name,
            phone: phone,
            email: email,
            address: address,
            taxRegNo: taxRegNo,
            notes: notes,
            joinedDate: joinedDate,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SuppliersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SuppliersTable,
    Supplier,
    $$SuppliersTableFilterComposer,
    $$SuppliersTableOrderingComposer,
    $$SuppliersTableAnnotationComposer,
    $$SuppliersTableCreateCompanionBuilder,
    $$SuppliersTableUpdateCompanionBuilder,
    (Supplier, BaseReferences<_$AppDatabase, $SuppliersTable, Supplier>),
    Supplier,
    PrefetchHooks Function()>;
typedef $$PurchaseOrdersTableCreateCompanionBuilder = PurchaseOrdersCompanion
    Function({
  Value<int> id,
  Value<int?> supplierId,
  Value<String?> poNumber,
  Value<String?> billNumber,
  Value<String?> orderDate,
  Value<String?> receivedDate,
  Value<String?> expectedDeliveryDate,
  Value<int?> isReceived,
  Value<double?> subtotal,
  Value<double?> taxAmount,
  Value<double?> discount,
  Value<double?> penaltyFee,
  Value<double?> grandTotal,
  Value<double?> roundOff,
  Value<double?> amountPaid,
  Value<String?> notes,
  Value<int?> isCancelled,
  Value<String?> taxType,
  Value<String?> taxMode,
  Value<int?> paymentTermDays,
  Value<String?> dueDate,
  Value<String?> orderType,
  Value<int?> isReverseCharge,
  Value<String?> vendorOrderRef,
});
typedef $$PurchaseOrdersTableUpdateCompanionBuilder = PurchaseOrdersCompanion
    Function({
  Value<int> id,
  Value<int?> supplierId,
  Value<String?> poNumber,
  Value<String?> billNumber,
  Value<String?> orderDate,
  Value<String?> receivedDate,
  Value<String?> expectedDeliveryDate,
  Value<int?> isReceived,
  Value<double?> subtotal,
  Value<double?> taxAmount,
  Value<double?> discount,
  Value<double?> penaltyFee,
  Value<double?> grandTotal,
  Value<double?> roundOff,
  Value<double?> amountPaid,
  Value<String?> notes,
  Value<int?> isCancelled,
  Value<String?> taxType,
  Value<String?> taxMode,
  Value<int?> paymentTermDays,
  Value<String?> dueDate,
  Value<String?> orderType,
  Value<int?> isReverseCharge,
  Value<String?> vendorOrderRef,
});

class $$PurchaseOrdersTableFilterComposer
    extends Composer<_$AppDatabase, $PurchaseOrdersTable> {
  $$PurchaseOrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get supplierId => $composableBuilder(
      column: $table.supplierId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get poNumber => $composableBuilder(
      column: $table.poNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get billNumber => $composableBuilder(
      column: $table.billNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get orderDate => $composableBuilder(
      column: $table.orderDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get receivedDate => $composableBuilder(
      column: $table.receivedDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get expectedDeliveryDate => $composableBuilder(
      column: $table.expectedDeliveryDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isReceived => $composableBuilder(
      column: $table.isReceived, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get subtotal => $composableBuilder(
      column: $table.subtotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxAmount => $composableBuilder(
      column: $table.taxAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get discount => $composableBuilder(
      column: $table.discount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get penaltyFee => $composableBuilder(
      column: $table.penaltyFee, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get grandTotal => $composableBuilder(
      column: $table.grandTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get roundOff => $composableBuilder(
      column: $table.roundOff, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amountPaid => $composableBuilder(
      column: $table.amountPaid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxType => $composableBuilder(
      column: $table.taxType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxMode => $composableBuilder(
      column: $table.taxMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get paymentTermDays => $composableBuilder(
      column: $table.paymentTermDays,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get orderType => $composableBuilder(
      column: $table.orderType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isReverseCharge => $composableBuilder(
      column: $table.isReverseCharge,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vendorOrderRef => $composableBuilder(
      column: $table.vendorOrderRef,
      builder: (column) => ColumnFilters(column));
}

class $$PurchaseOrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchaseOrdersTable> {
  $$PurchaseOrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get supplierId => $composableBuilder(
      column: $table.supplierId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get poNumber => $composableBuilder(
      column: $table.poNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get billNumber => $composableBuilder(
      column: $table.billNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get orderDate => $composableBuilder(
      column: $table.orderDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get receivedDate => $composableBuilder(
      column: $table.receivedDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expectedDeliveryDate => $composableBuilder(
      column: $table.expectedDeliveryDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isReceived => $composableBuilder(
      column: $table.isReceived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get subtotal => $composableBuilder(
      column: $table.subtotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxAmount => $composableBuilder(
      column: $table.taxAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get discount => $composableBuilder(
      column: $table.discount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get penaltyFee => $composableBuilder(
      column: $table.penaltyFee, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get grandTotal => $composableBuilder(
      column: $table.grandTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get roundOff => $composableBuilder(
      column: $table.roundOff, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amountPaid => $composableBuilder(
      column: $table.amountPaid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxType => $composableBuilder(
      column: $table.taxType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxMode => $composableBuilder(
      column: $table.taxMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get paymentTermDays => $composableBuilder(
      column: $table.paymentTermDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get orderType => $composableBuilder(
      column: $table.orderType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isReverseCharge => $composableBuilder(
      column: $table.isReverseCharge,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vendorOrderRef => $composableBuilder(
      column: $table.vendorOrderRef,
      builder: (column) => ColumnOrderings(column));
}

class $$PurchaseOrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchaseOrdersTable> {
  $$PurchaseOrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get supplierId => $composableBuilder(
      column: $table.supplierId, builder: (column) => column);

  GeneratedColumn<String> get poNumber =>
      $composableBuilder(column: $table.poNumber, builder: (column) => column);

  GeneratedColumn<String> get billNumber => $composableBuilder(
      column: $table.billNumber, builder: (column) => column);

  GeneratedColumn<String> get orderDate =>
      $composableBuilder(column: $table.orderDate, builder: (column) => column);

  GeneratedColumn<String> get receivedDate => $composableBuilder(
      column: $table.receivedDate, builder: (column) => column);

  GeneratedColumn<String> get expectedDeliveryDate => $composableBuilder(
      column: $table.expectedDeliveryDate, builder: (column) => column);

  GeneratedColumn<int> get isReceived => $composableBuilder(
      column: $table.isReceived, builder: (column) => column);

  GeneratedColumn<double> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<double> get taxAmount =>
      $composableBuilder(column: $table.taxAmount, builder: (column) => column);

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<double> get penaltyFee => $composableBuilder(
      column: $table.penaltyFee, builder: (column) => column);

  GeneratedColumn<double> get grandTotal => $composableBuilder(
      column: $table.grandTotal, builder: (column) => column);

  GeneratedColumn<double> get roundOff =>
      $composableBuilder(column: $table.roundOff, builder: (column) => column);

  GeneratedColumn<double> get amountPaid => $composableBuilder(
      column: $table.amountPaid, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get isCancelled => $composableBuilder(
      column: $table.isCancelled, builder: (column) => column);

  GeneratedColumn<String> get taxType =>
      $composableBuilder(column: $table.taxType, builder: (column) => column);

  GeneratedColumn<String> get taxMode =>
      $composableBuilder(column: $table.taxMode, builder: (column) => column);

  GeneratedColumn<int> get paymentTermDays => $composableBuilder(
      column: $table.paymentTermDays, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get orderType =>
      $composableBuilder(column: $table.orderType, builder: (column) => column);

  GeneratedColumn<int> get isReverseCharge => $composableBuilder(
      column: $table.isReverseCharge, builder: (column) => column);

  GeneratedColumn<String> get vendorOrderRef => $composableBuilder(
      column: $table.vendorOrderRef, builder: (column) => column);
}

class $$PurchaseOrdersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PurchaseOrdersTable,
    PurchaseOrder,
    $$PurchaseOrdersTableFilterComposer,
    $$PurchaseOrdersTableOrderingComposer,
    $$PurchaseOrdersTableAnnotationComposer,
    $$PurchaseOrdersTableCreateCompanionBuilder,
    $$PurchaseOrdersTableUpdateCompanionBuilder,
    (
      PurchaseOrder,
      BaseReferences<_$AppDatabase, $PurchaseOrdersTable, PurchaseOrder>
    ),
    PurchaseOrder,
    PrefetchHooks Function()> {
  $$PurchaseOrdersTableTableManager(
      _$AppDatabase db, $PurchaseOrdersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchaseOrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> supplierId = const Value.absent(),
            Value<String?> poNumber = const Value.absent(),
            Value<String?> billNumber = const Value.absent(),
            Value<String?> orderDate = const Value.absent(),
            Value<String?> receivedDate = const Value.absent(),
            Value<String?> expectedDeliveryDate = const Value.absent(),
            Value<int?> isReceived = const Value.absent(),
            Value<double?> subtotal = const Value.absent(),
            Value<double?> taxAmount = const Value.absent(),
            Value<double?> discount = const Value.absent(),
            Value<double?> penaltyFee = const Value.absent(),
            Value<double?> grandTotal = const Value.absent(),
            Value<double?> roundOff = const Value.absent(),
            Value<double?> amountPaid = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int?> isCancelled = const Value.absent(),
            Value<String?> taxType = const Value.absent(),
            Value<String?> taxMode = const Value.absent(),
            Value<int?> paymentTermDays = const Value.absent(),
            Value<String?> dueDate = const Value.absent(),
            Value<String?> orderType = const Value.absent(),
            Value<int?> isReverseCharge = const Value.absent(),
            Value<String?> vendorOrderRef = const Value.absent(),
          }) =>
              PurchaseOrdersCompanion(
            id: id,
            supplierId: supplierId,
            poNumber: poNumber,
            billNumber: billNumber,
            orderDate: orderDate,
            receivedDate: receivedDate,
            expectedDeliveryDate: expectedDeliveryDate,
            isReceived: isReceived,
            subtotal: subtotal,
            taxAmount: taxAmount,
            discount: discount,
            penaltyFee: penaltyFee,
            grandTotal: grandTotal,
            roundOff: roundOff,
            amountPaid: amountPaid,
            notes: notes,
            isCancelled: isCancelled,
            taxType: taxType,
            taxMode: taxMode,
            paymentTermDays: paymentTermDays,
            dueDate: dueDate,
            orderType: orderType,
            isReverseCharge: isReverseCharge,
            vendorOrderRef: vendorOrderRef,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> supplierId = const Value.absent(),
            Value<String?> poNumber = const Value.absent(),
            Value<String?> billNumber = const Value.absent(),
            Value<String?> orderDate = const Value.absent(),
            Value<String?> receivedDate = const Value.absent(),
            Value<String?> expectedDeliveryDate = const Value.absent(),
            Value<int?> isReceived = const Value.absent(),
            Value<double?> subtotal = const Value.absent(),
            Value<double?> taxAmount = const Value.absent(),
            Value<double?> discount = const Value.absent(),
            Value<double?> penaltyFee = const Value.absent(),
            Value<double?> grandTotal = const Value.absent(),
            Value<double?> roundOff = const Value.absent(),
            Value<double?> amountPaid = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<int?> isCancelled = const Value.absent(),
            Value<String?> taxType = const Value.absent(),
            Value<String?> taxMode = const Value.absent(),
            Value<int?> paymentTermDays = const Value.absent(),
            Value<String?> dueDate = const Value.absent(),
            Value<String?> orderType = const Value.absent(),
            Value<int?> isReverseCharge = const Value.absent(),
            Value<String?> vendorOrderRef = const Value.absent(),
          }) =>
              PurchaseOrdersCompanion.insert(
            id: id,
            supplierId: supplierId,
            poNumber: poNumber,
            billNumber: billNumber,
            orderDate: orderDate,
            receivedDate: receivedDate,
            expectedDeliveryDate: expectedDeliveryDate,
            isReceived: isReceived,
            subtotal: subtotal,
            taxAmount: taxAmount,
            discount: discount,
            penaltyFee: penaltyFee,
            grandTotal: grandTotal,
            roundOff: roundOff,
            amountPaid: amountPaid,
            notes: notes,
            isCancelled: isCancelled,
            taxType: taxType,
            taxMode: taxMode,
            paymentTermDays: paymentTermDays,
            dueDate: dueDate,
            orderType: orderType,
            isReverseCharge: isReverseCharge,
            vendorOrderRef: vendorOrderRef,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PurchaseOrdersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PurchaseOrdersTable,
    PurchaseOrder,
    $$PurchaseOrdersTableFilterComposer,
    $$PurchaseOrdersTableOrderingComposer,
    $$PurchaseOrdersTableAnnotationComposer,
    $$PurchaseOrdersTableCreateCompanionBuilder,
    $$PurchaseOrdersTableUpdateCompanionBuilder,
    (
      PurchaseOrder,
      BaseReferences<_$AppDatabase, $PurchaseOrdersTable, PurchaseOrder>
    ),
    PurchaseOrder,
    PrefetchHooks Function()>;
typedef $$PurchaseOrderItemsTableCreateCompanionBuilder
    = PurchaseOrderItemsCompanion Function({
  Value<int> id,
  Value<int?> poId,
  Value<int?> itemId,
  Value<int?> qty,
  Value<int?> receivedQty,
  Value<int?> damagedQty,
  Value<double?> unitCost,
  Value<double?> lineTotal,
  Value<double?> taxRate,
  Value<double?> taxAmount,
  Value<String?> taxCode,
  Value<String?> receivedDate,
  Value<String?> billingUnit,
});
typedef $$PurchaseOrderItemsTableUpdateCompanionBuilder
    = PurchaseOrderItemsCompanion Function({
  Value<int> id,
  Value<int?> poId,
  Value<int?> itemId,
  Value<int?> qty,
  Value<int?> receivedQty,
  Value<int?> damagedQty,
  Value<double?> unitCost,
  Value<double?> lineTotal,
  Value<double?> taxRate,
  Value<double?> taxAmount,
  Value<String?> taxCode,
  Value<String?> receivedDate,
  Value<String?> billingUnit,
});

class $$PurchaseOrderItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PurchaseOrderItemsTable> {
  $$PurchaseOrderItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get poId => $composableBuilder(
      column: $table.poId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get qty => $composableBuilder(
      column: $table.qty, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get receivedQty => $composableBuilder(
      column: $table.receivedQty, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get damagedQty => $composableBuilder(
      column: $table.damagedQty, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get unitCost => $composableBuilder(
      column: $table.unitCost, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lineTotal => $composableBuilder(
      column: $table.lineTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxAmount => $composableBuilder(
      column: $table.taxAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxCode => $composableBuilder(
      column: $table.taxCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get receivedDate => $composableBuilder(
      column: $table.receivedDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get billingUnit => $composableBuilder(
      column: $table.billingUnit, builder: (column) => ColumnFilters(column));
}

class $$PurchaseOrderItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchaseOrderItemsTable> {
  $$PurchaseOrderItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get poId => $composableBuilder(
      column: $table.poId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get qty => $composableBuilder(
      column: $table.qty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get receivedQty => $composableBuilder(
      column: $table.receivedQty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get damagedQty => $composableBuilder(
      column: $table.damagedQty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get unitCost => $composableBuilder(
      column: $table.unitCost, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lineTotal => $composableBuilder(
      column: $table.lineTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxAmount => $composableBuilder(
      column: $table.taxAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxCode => $composableBuilder(
      column: $table.taxCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get receivedDate => $composableBuilder(
      column: $table.receivedDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get billingUnit => $composableBuilder(
      column: $table.billingUnit, builder: (column) => ColumnOrderings(column));
}

class $$PurchaseOrderItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchaseOrderItemsTable> {
  $$PurchaseOrderItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get poId =>
      $composableBuilder(column: $table.poId, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<int> get receivedQty => $composableBuilder(
      column: $table.receivedQty, builder: (column) => column);

  GeneratedColumn<int> get damagedQty => $composableBuilder(
      column: $table.damagedQty, builder: (column) => column);

  GeneratedColumn<double> get unitCost =>
      $composableBuilder(column: $table.unitCost, builder: (column) => column);

  GeneratedColumn<double> get lineTotal =>
      $composableBuilder(column: $table.lineTotal, builder: (column) => column);

  GeneratedColumn<double> get taxRate =>
      $composableBuilder(column: $table.taxRate, builder: (column) => column);

  GeneratedColumn<double> get taxAmount =>
      $composableBuilder(column: $table.taxAmount, builder: (column) => column);

  GeneratedColumn<String> get taxCode =>
      $composableBuilder(column: $table.taxCode, builder: (column) => column);

  GeneratedColumn<String> get receivedDate => $composableBuilder(
      column: $table.receivedDate, builder: (column) => column);

  GeneratedColumn<String> get billingUnit => $composableBuilder(
      column: $table.billingUnit, builder: (column) => column);
}

class $$PurchaseOrderItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PurchaseOrderItemsTable,
    PurchaseOrderItem,
    $$PurchaseOrderItemsTableFilterComposer,
    $$PurchaseOrderItemsTableOrderingComposer,
    $$PurchaseOrderItemsTableAnnotationComposer,
    $$PurchaseOrderItemsTableCreateCompanionBuilder,
    $$PurchaseOrderItemsTableUpdateCompanionBuilder,
    (
      PurchaseOrderItem,
      BaseReferences<_$AppDatabase, $PurchaseOrderItemsTable, PurchaseOrderItem>
    ),
    PurchaseOrderItem,
    PrefetchHooks Function()> {
  $$PurchaseOrderItemsTableTableManager(
      _$AppDatabase db, $PurchaseOrderItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseOrderItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseOrderItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchaseOrderItemsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> poId = const Value.absent(),
            Value<int?> itemId = const Value.absent(),
            Value<int?> qty = const Value.absent(),
            Value<int?> receivedQty = const Value.absent(),
            Value<int?> damagedQty = const Value.absent(),
            Value<double?> unitCost = const Value.absent(),
            Value<double?> lineTotal = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<double?> taxAmount = const Value.absent(),
            Value<String?> taxCode = const Value.absent(),
            Value<String?> receivedDate = const Value.absent(),
            Value<String?> billingUnit = const Value.absent(),
          }) =>
              PurchaseOrderItemsCompanion(
            id: id,
            poId: poId,
            itemId: itemId,
            qty: qty,
            receivedQty: receivedQty,
            damagedQty: damagedQty,
            unitCost: unitCost,
            lineTotal: lineTotal,
            taxRate: taxRate,
            taxAmount: taxAmount,
            taxCode: taxCode,
            receivedDate: receivedDate,
            billingUnit: billingUnit,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> poId = const Value.absent(),
            Value<int?> itemId = const Value.absent(),
            Value<int?> qty = const Value.absent(),
            Value<int?> receivedQty = const Value.absent(),
            Value<int?> damagedQty = const Value.absent(),
            Value<double?> unitCost = const Value.absent(),
            Value<double?> lineTotal = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<double?> taxAmount = const Value.absent(),
            Value<String?> taxCode = const Value.absent(),
            Value<String?> receivedDate = const Value.absent(),
            Value<String?> billingUnit = const Value.absent(),
          }) =>
              PurchaseOrderItemsCompanion.insert(
            id: id,
            poId: poId,
            itemId: itemId,
            qty: qty,
            receivedQty: receivedQty,
            damagedQty: damagedQty,
            unitCost: unitCost,
            lineTotal: lineTotal,
            taxRate: taxRate,
            taxAmount: taxAmount,
            taxCode: taxCode,
            receivedDate: receivedDate,
            billingUnit: billingUnit,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PurchaseOrderItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PurchaseOrderItemsTable,
    PurchaseOrderItem,
    $$PurchaseOrderItemsTableFilterComposer,
    $$PurchaseOrderItemsTableOrderingComposer,
    $$PurchaseOrderItemsTableAnnotationComposer,
    $$PurchaseOrderItemsTableCreateCompanionBuilder,
    $$PurchaseOrderItemsTableUpdateCompanionBuilder,
    (
      PurchaseOrderItem,
      BaseReferences<_$AppDatabase, $PurchaseOrderItemsTable, PurchaseOrderItem>
    ),
    PurchaseOrderItem,
    PrefetchHooks Function()>;
typedef $$AttachmentsTableCreateCompanionBuilder = AttachmentsCompanion
    Function({
  Value<int> id,
  required String entityType,
  required int entityId,
  required String attachmentUuid,
  required String storedRelPath,
  required String originalName,
  Value<String?> mimeType,
  Value<int?> byteSize,
  Value<String?> sha256,
  Value<String?> notes,
  required String createdAt,
});
typedef $$AttachmentsTableUpdateCompanionBuilder = AttachmentsCompanion
    Function({
  Value<int> id,
  Value<String> entityType,
  Value<int> entityId,
  Value<String> attachmentUuid,
  Value<String> storedRelPath,
  Value<String> originalName,
  Value<String?> mimeType,
  Value<int?> byteSize,
  Value<String?> sha256,
  Value<String?> notes,
  Value<String> createdAt,
});

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get attachmentUuid => $composableBuilder(
      column: $table.attachmentUuid,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get storedRelPath => $composableBuilder(
      column: $table.storedRelPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get originalName => $composableBuilder(
      column: $table.originalName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mimeType => $composableBuilder(
      column: $table.mimeType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get byteSize => $composableBuilder(
      column: $table.byteSize, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sha256 => $composableBuilder(
      column: $table.sha256, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get attachmentUuid => $composableBuilder(
      column: $table.attachmentUuid,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get storedRelPath => $composableBuilder(
      column: $table.storedRelPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get originalName => $composableBuilder(
      column: $table.originalName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mimeType => $composableBuilder(
      column: $table.mimeType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get byteSize => $composableBuilder(
      column: $table.byteSize, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sha256 => $composableBuilder(
      column: $table.sha256, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<int> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get attachmentUuid => $composableBuilder(
      column: $table.attachmentUuid, builder: (column) => column);

  GeneratedColumn<String> get storedRelPath => $composableBuilder(
      column: $table.storedRelPath, builder: (column) => column);

  GeneratedColumn<String> get originalName => $composableBuilder(
      column: $table.originalName, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AttachmentsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AttachmentsTable,
    Attachment,
    $$AttachmentsTableFilterComposer,
    $$AttachmentsTableOrderingComposer,
    $$AttachmentsTableAnnotationComposer,
    $$AttachmentsTableCreateCompanionBuilder,
    $$AttachmentsTableUpdateCompanionBuilder,
    (Attachment, BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment>),
    Attachment,
    PrefetchHooks Function()> {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<int> entityId = const Value.absent(),
            Value<String> attachmentUuid = const Value.absent(),
            Value<String> storedRelPath = const Value.absent(),
            Value<String> originalName = const Value.absent(),
            Value<String?> mimeType = const Value.absent(),
            Value<int?> byteSize = const Value.absent(),
            Value<String?> sha256 = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
          }) =>
              AttachmentsCompanion(
            id: id,
            entityType: entityType,
            entityId: entityId,
            attachmentUuid: attachmentUuid,
            storedRelPath: storedRelPath,
            originalName: originalName,
            mimeType: mimeType,
            byteSize: byteSize,
            sha256: sha256,
            notes: notes,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String entityType,
            required int entityId,
            required String attachmentUuid,
            required String storedRelPath,
            required String originalName,
            Value<String?> mimeType = const Value.absent(),
            Value<int?> byteSize = const Value.absent(),
            Value<String?> sha256 = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required String createdAt,
          }) =>
              AttachmentsCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            attachmentUuid: attachmentUuid,
            storedRelPath: storedRelPath,
            originalName: originalName,
            mimeType: mimeType,
            byteSize: byteSize,
            sha256: sha256,
            notes: notes,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AttachmentsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AttachmentsTable,
    Attachment,
    $$AttachmentsTableFilterComposer,
    $$AttachmentsTableOrderingComposer,
    $$AttachmentsTableAnnotationComposer,
    $$AttachmentsTableCreateCompanionBuilder,
    $$AttachmentsTableUpdateCompanionBuilder,
    (Attachment, BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment>),
    Attachment,
    PrefetchHooks Function()>;
typedef $$MaintenanceLogsTableCreateCompanionBuilder = MaintenanceLogsCompanion
    Function({
  Value<int> id,
  required int itemId,
  required String description,
  required double cost,
  required String logDate,
});
typedef $$MaintenanceLogsTableUpdateCompanionBuilder = MaintenanceLogsCompanion
    Function({
  Value<int> id,
  Value<int> itemId,
  Value<String> description,
  Value<double> cost,
  Value<String> logDate,
});

final class $$MaintenanceLogsTableReferences extends BaseReferences<
    _$AppDatabase, $MaintenanceLogsTable, MaintenanceLog> {
  $$MaintenanceLogsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ItemsTable _itemIdTable(_$AppDatabase db) =>
      db.items.createAlias('maintenance_logs__itemId__items__id');

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<int>('itemId')!;

    final manager = $$ItemsTableTableManager($_db, $_db.items)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MaintenanceLogsTableFilterComposer
    extends Composer<_$AppDatabase, $MaintenanceLogsTable> {
  $$MaintenanceLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get cost => $composableBuilder(
      column: $table.cost, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get logDate => $composableBuilder(
      column: $table.logDate, builder: (column) => ColumnFilters(column));

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableFilterComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MaintenanceLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $MaintenanceLogsTable> {
  $$MaintenanceLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get cost => $composableBuilder(
      column: $table.cost, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get logDate => $composableBuilder(
      column: $table.logDate, builder: (column) => ColumnOrderings(column));

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableOrderingComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MaintenanceLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MaintenanceLogsTable> {
  $$MaintenanceLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<double> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<String> get logDate =>
      $composableBuilder(column: $table.logDate, builder: (column) => column);

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MaintenanceLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MaintenanceLogsTable,
    MaintenanceLog,
    $$MaintenanceLogsTableFilterComposer,
    $$MaintenanceLogsTableOrderingComposer,
    $$MaintenanceLogsTableAnnotationComposer,
    $$MaintenanceLogsTableCreateCompanionBuilder,
    $$MaintenanceLogsTableUpdateCompanionBuilder,
    (MaintenanceLog, $$MaintenanceLogsTableReferences),
    MaintenanceLog,
    PrefetchHooks Function({bool itemId})> {
  $$MaintenanceLogsTableTableManager(
      _$AppDatabase db, $MaintenanceLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenanceLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> itemId = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<double> cost = const Value.absent(),
            Value<String> logDate = const Value.absent(),
          }) =>
              MaintenanceLogsCompanion(
            id: id,
            itemId: itemId,
            description: description,
            cost: cost,
            logDate: logDate,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int itemId,
            required String description,
            required double cost,
            required String logDate,
          }) =>
              MaintenanceLogsCompanion.insert(
            id: id,
            itemId: itemId,
            description: description,
            cost: cost,
            logDate: logDate,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MaintenanceLogsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({itemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (itemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.itemId,
                    referencedTable:
                        $$MaintenanceLogsTableReferences._itemIdTable(db),
                    referencedColumn:
                        $$MaintenanceLogsTableReferences._itemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$MaintenanceLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MaintenanceLogsTable,
    MaintenanceLog,
    $$MaintenanceLogsTableFilterComposer,
    $$MaintenanceLogsTableOrderingComposer,
    $$MaintenanceLogsTableAnnotationComposer,
    $$MaintenanceLogsTableCreateCompanionBuilder,
    $$MaintenanceLogsTableUpdateCompanionBuilder,
    (MaintenanceLog, $$MaintenanceLogsTableReferences),
    MaintenanceLog,
    PrefetchHooks Function({bool itemId})>;
typedef $$CreditDebitNotesTableCreateCompanionBuilder
    = CreditDebitNotesCompanion Function({
  Value<int> id,
  Value<String?> noteNumber,
  Value<String> side,
  Value<String> sourceDocType,
  required int sourceDocId,
  Value<int?> partyId,
  Value<String?> partyName,
  required String issueDate,
  Value<String> status,
  Value<String?> externalRefNo,
  Value<String?> reasonCode,
  Value<int?> affectsTax,
  Value<double> subtotal,
  Value<double?> taxRate,
  Value<double?> taxAmount,
  Value<double> grandTotal,
  Value<double?> refundedAmount,
  Value<String?> notes,
  Value<String?> voidedAt,
});
typedef $$CreditDebitNotesTableUpdateCompanionBuilder
    = CreditDebitNotesCompanion Function({
  Value<int> id,
  Value<String?> noteNumber,
  Value<String> side,
  Value<String> sourceDocType,
  Value<int> sourceDocId,
  Value<int?> partyId,
  Value<String?> partyName,
  Value<String> issueDate,
  Value<String> status,
  Value<String?> externalRefNo,
  Value<String?> reasonCode,
  Value<int?> affectsTax,
  Value<double> subtotal,
  Value<double?> taxRate,
  Value<double?> taxAmount,
  Value<double> grandTotal,
  Value<double?> refundedAmount,
  Value<String?> notes,
  Value<String?> voidedAt,
});

class $$CreditDebitNotesTableFilterComposer
    extends Composer<_$AppDatabase, $CreditDebitNotesTable> {
  $$CreditDebitNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get noteNumber => $composableBuilder(
      column: $table.noteNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get side => $composableBuilder(
      column: $table.side, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceDocType => $composableBuilder(
      column: $table.sourceDocType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sourceDocId => $composableBuilder(
      column: $table.sourceDocId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get partyId => $composableBuilder(
      column: $table.partyId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get partyName => $composableBuilder(
      column: $table.partyName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get issueDate => $composableBuilder(
      column: $table.issueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get externalRefNo => $composableBuilder(
      column: $table.externalRefNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reasonCode => $composableBuilder(
      column: $table.reasonCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get affectsTax => $composableBuilder(
      column: $table.affectsTax, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get subtotal => $composableBuilder(
      column: $table.subtotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxAmount => $composableBuilder(
      column: $table.taxAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get grandTotal => $composableBuilder(
      column: $table.grandTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get refundedAmount => $composableBuilder(
      column: $table.refundedAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get voidedAt => $composableBuilder(
      column: $table.voidedAt, builder: (column) => ColumnFilters(column));
}

class $$CreditDebitNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $CreditDebitNotesTable> {
  $$CreditDebitNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get noteNumber => $composableBuilder(
      column: $table.noteNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get side => $composableBuilder(
      column: $table.side, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceDocType => $composableBuilder(
      column: $table.sourceDocType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sourceDocId => $composableBuilder(
      column: $table.sourceDocId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get partyId => $composableBuilder(
      column: $table.partyId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get partyName => $composableBuilder(
      column: $table.partyName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get issueDate => $composableBuilder(
      column: $table.issueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalRefNo => $composableBuilder(
      column: $table.externalRefNo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reasonCode => $composableBuilder(
      column: $table.reasonCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get affectsTax => $composableBuilder(
      column: $table.affectsTax, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get subtotal => $composableBuilder(
      column: $table.subtotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxAmount => $composableBuilder(
      column: $table.taxAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get grandTotal => $composableBuilder(
      column: $table.grandTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get refundedAmount => $composableBuilder(
      column: $table.refundedAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get voidedAt => $composableBuilder(
      column: $table.voidedAt, builder: (column) => ColumnOrderings(column));
}

class $$CreditDebitNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CreditDebitNotesTable> {
  $$CreditDebitNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get noteNumber => $composableBuilder(
      column: $table.noteNumber, builder: (column) => column);

  GeneratedColumn<String> get side =>
      $composableBuilder(column: $table.side, builder: (column) => column);

  GeneratedColumn<String> get sourceDocType => $composableBuilder(
      column: $table.sourceDocType, builder: (column) => column);

  GeneratedColumn<int> get sourceDocId => $composableBuilder(
      column: $table.sourceDocId, builder: (column) => column);

  GeneratedColumn<int> get partyId =>
      $composableBuilder(column: $table.partyId, builder: (column) => column);

  GeneratedColumn<String> get partyName =>
      $composableBuilder(column: $table.partyName, builder: (column) => column);

  GeneratedColumn<String> get issueDate =>
      $composableBuilder(column: $table.issueDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get externalRefNo => $composableBuilder(
      column: $table.externalRefNo, builder: (column) => column);

  GeneratedColumn<String> get reasonCode => $composableBuilder(
      column: $table.reasonCode, builder: (column) => column);

  GeneratedColumn<int> get affectsTax => $composableBuilder(
      column: $table.affectsTax, builder: (column) => column);

  GeneratedColumn<double> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<double> get taxRate =>
      $composableBuilder(column: $table.taxRate, builder: (column) => column);

  GeneratedColumn<double> get taxAmount =>
      $composableBuilder(column: $table.taxAmount, builder: (column) => column);

  GeneratedColumn<double> get grandTotal => $composableBuilder(
      column: $table.grandTotal, builder: (column) => column);

  GeneratedColumn<double> get refundedAmount => $composableBuilder(
      column: $table.refundedAmount, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get voidedAt =>
      $composableBuilder(column: $table.voidedAt, builder: (column) => column);
}

class $$CreditDebitNotesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CreditDebitNotesTable,
    CreditDebitNote,
    $$CreditDebitNotesTableFilterComposer,
    $$CreditDebitNotesTableOrderingComposer,
    $$CreditDebitNotesTableAnnotationComposer,
    $$CreditDebitNotesTableCreateCompanionBuilder,
    $$CreditDebitNotesTableUpdateCompanionBuilder,
    (
      CreditDebitNote,
      BaseReferences<_$AppDatabase, $CreditDebitNotesTable, CreditDebitNote>
    ),
    CreditDebitNote,
    PrefetchHooks Function()> {
  $$CreditDebitNotesTableTableManager(
      _$AppDatabase db, $CreditDebitNotesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditDebitNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditDebitNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditDebitNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> noteNumber = const Value.absent(),
            Value<String> side = const Value.absent(),
            Value<String> sourceDocType = const Value.absent(),
            Value<int> sourceDocId = const Value.absent(),
            Value<int?> partyId = const Value.absent(),
            Value<String?> partyName = const Value.absent(),
            Value<String> issueDate = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> externalRefNo = const Value.absent(),
            Value<String?> reasonCode = const Value.absent(),
            Value<int?> affectsTax = const Value.absent(),
            Value<double> subtotal = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<double?> taxAmount = const Value.absent(),
            Value<double> grandTotal = const Value.absent(),
            Value<double?> refundedAmount = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> voidedAt = const Value.absent(),
          }) =>
              CreditDebitNotesCompanion(
            id: id,
            noteNumber: noteNumber,
            side: side,
            sourceDocType: sourceDocType,
            sourceDocId: sourceDocId,
            partyId: partyId,
            partyName: partyName,
            issueDate: issueDate,
            status: status,
            externalRefNo: externalRefNo,
            reasonCode: reasonCode,
            affectsTax: affectsTax,
            subtotal: subtotal,
            taxRate: taxRate,
            taxAmount: taxAmount,
            grandTotal: grandTotal,
            refundedAmount: refundedAmount,
            notes: notes,
            voidedAt: voidedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> noteNumber = const Value.absent(),
            Value<String> side = const Value.absent(),
            Value<String> sourceDocType = const Value.absent(),
            required int sourceDocId,
            Value<int?> partyId = const Value.absent(),
            Value<String?> partyName = const Value.absent(),
            required String issueDate,
            Value<String> status = const Value.absent(),
            Value<String?> externalRefNo = const Value.absent(),
            Value<String?> reasonCode = const Value.absent(),
            Value<int?> affectsTax = const Value.absent(),
            Value<double> subtotal = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<double?> taxAmount = const Value.absent(),
            Value<double> grandTotal = const Value.absent(),
            Value<double?> refundedAmount = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> voidedAt = const Value.absent(),
          }) =>
              CreditDebitNotesCompanion.insert(
            id: id,
            noteNumber: noteNumber,
            side: side,
            sourceDocType: sourceDocType,
            sourceDocId: sourceDocId,
            partyId: partyId,
            partyName: partyName,
            issueDate: issueDate,
            status: status,
            externalRefNo: externalRefNo,
            reasonCode: reasonCode,
            affectsTax: affectsTax,
            subtotal: subtotal,
            taxRate: taxRate,
            taxAmount: taxAmount,
            grandTotal: grandTotal,
            refundedAmount: refundedAmount,
            notes: notes,
            voidedAt: voidedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CreditDebitNotesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CreditDebitNotesTable,
    CreditDebitNote,
    $$CreditDebitNotesTableFilterComposer,
    $$CreditDebitNotesTableOrderingComposer,
    $$CreditDebitNotesTableAnnotationComposer,
    $$CreditDebitNotesTableCreateCompanionBuilder,
    $$CreditDebitNotesTableUpdateCompanionBuilder,
    (
      CreditDebitNote,
      BaseReferences<_$AppDatabase, $CreditDebitNotesTable, CreditDebitNote>
    ),
    CreditDebitNote,
    PrefetchHooks Function()>;
typedef $$NoteAllocationsTableCreateCompanionBuilder = NoteAllocationsCompanion
    Function({
  Value<int> id,
  required int noteId,
  Value<String> targetDocType,
  required int targetDocId,
  required double amount,
  required String allocatedAt,
});
typedef $$NoteAllocationsTableUpdateCompanionBuilder = NoteAllocationsCompanion
    Function({
  Value<int> id,
  Value<int> noteId,
  Value<String> targetDocType,
  Value<int> targetDocId,
  Value<double> amount,
  Value<String> allocatedAt,
});

class $$NoteAllocationsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteAllocationsTable> {
  $$NoteAllocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get noteId => $composableBuilder(
      column: $table.noteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetDocType => $composableBuilder(
      column: $table.targetDocType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get targetDocId => $composableBuilder(
      column: $table.targetDocId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get allocatedAt => $composableBuilder(
      column: $table.allocatedAt, builder: (column) => ColumnFilters(column));
}

class $$NoteAllocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteAllocationsTable> {
  $$NoteAllocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get noteId => $composableBuilder(
      column: $table.noteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetDocType => $composableBuilder(
      column: $table.targetDocType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetDocId => $composableBuilder(
      column: $table.targetDocId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get allocatedAt => $composableBuilder(
      column: $table.allocatedAt, builder: (column) => ColumnOrderings(column));
}

class $$NoteAllocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteAllocationsTable> {
  $$NoteAllocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get targetDocType => $composableBuilder(
      column: $table.targetDocType, builder: (column) => column);

  GeneratedColumn<int> get targetDocId => $composableBuilder(
      column: $table.targetDocId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get allocatedAt => $composableBuilder(
      column: $table.allocatedAt, builder: (column) => column);
}

class $$NoteAllocationsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $NoteAllocationsTable,
    NoteAllocation,
    $$NoteAllocationsTableFilterComposer,
    $$NoteAllocationsTableOrderingComposer,
    $$NoteAllocationsTableAnnotationComposer,
    $$NoteAllocationsTableCreateCompanionBuilder,
    $$NoteAllocationsTableUpdateCompanionBuilder,
    (
      NoteAllocation,
      BaseReferences<_$AppDatabase, $NoteAllocationsTable, NoteAllocation>
    ),
    NoteAllocation,
    PrefetchHooks Function()> {
  $$NoteAllocationsTableTableManager(
      _$AppDatabase db, $NoteAllocationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteAllocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteAllocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteAllocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> noteId = const Value.absent(),
            Value<String> targetDocType = const Value.absent(),
            Value<int> targetDocId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> allocatedAt = const Value.absent(),
          }) =>
              NoteAllocationsCompanion(
            id: id,
            noteId: noteId,
            targetDocType: targetDocType,
            targetDocId: targetDocId,
            amount: amount,
            allocatedAt: allocatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int noteId,
            Value<String> targetDocType = const Value.absent(),
            required int targetDocId,
            required double amount,
            required String allocatedAt,
          }) =>
              NoteAllocationsCompanion.insert(
            id: id,
            noteId: noteId,
            targetDocType: targetDocType,
            targetDocId: targetDocId,
            amount: amount,
            allocatedAt: allocatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NoteAllocationsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $NoteAllocationsTable,
    NoteAllocation,
    $$NoteAllocationsTableFilterComposer,
    $$NoteAllocationsTableOrderingComposer,
    $$NoteAllocationsTableAnnotationComposer,
    $$NoteAllocationsTableCreateCompanionBuilder,
    $$NoteAllocationsTableUpdateCompanionBuilder,
    (
      NoteAllocation,
      BaseReferences<_$AppDatabase, $NoteAllocationsTable, NoteAllocation>
    ),
    NoteAllocation,
    PrefetchHooks Function()>;
typedef $$CreditDebitNoteItemsTableCreateCompanionBuilder
    = CreditDebitNoteItemsCompanion Function({
  Value<int> id,
  required int noteId,
  Value<int?> itemId,
  required String itemName,
  Value<double> qty,
  Value<double> unitRate,
  Value<double?> taxRate,
  Value<double?> taxAmount,
  Value<String?> taxCode,
  Value<double> lineTotal,
});
typedef $$CreditDebitNoteItemsTableUpdateCompanionBuilder
    = CreditDebitNoteItemsCompanion Function({
  Value<int> id,
  Value<int> noteId,
  Value<int?> itemId,
  Value<String> itemName,
  Value<double> qty,
  Value<double> unitRate,
  Value<double?> taxRate,
  Value<double?> taxAmount,
  Value<String?> taxCode,
  Value<double> lineTotal,
});

class $$CreditDebitNoteItemsTableFilterComposer
    extends Composer<_$AppDatabase, $CreditDebitNoteItemsTable> {
  $$CreditDebitNoteItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get noteId => $composableBuilder(
      column: $table.noteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemName => $composableBuilder(
      column: $table.itemName, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get qty => $composableBuilder(
      column: $table.qty, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get unitRate => $composableBuilder(
      column: $table.unitRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxAmount => $composableBuilder(
      column: $table.taxAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxCode => $composableBuilder(
      column: $table.taxCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lineTotal => $composableBuilder(
      column: $table.lineTotal, builder: (column) => ColumnFilters(column));
}

class $$CreditDebitNoteItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $CreditDebitNoteItemsTable> {
  $$CreditDebitNoteItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get noteId => $composableBuilder(
      column: $table.noteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemName => $composableBuilder(
      column: $table.itemName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get qty => $composableBuilder(
      column: $table.qty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get unitRate => $composableBuilder(
      column: $table.unitRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxRate => $composableBuilder(
      column: $table.taxRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxAmount => $composableBuilder(
      column: $table.taxAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxCode => $composableBuilder(
      column: $table.taxCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lineTotal => $composableBuilder(
      column: $table.lineTotal, builder: (column) => ColumnOrderings(column));
}

class $$CreditDebitNoteItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CreditDebitNoteItemsTable> {
  $$CreditDebitNoteItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get itemName =>
      $composableBuilder(column: $table.itemName, builder: (column) => column);

  GeneratedColumn<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<double> get unitRate =>
      $composableBuilder(column: $table.unitRate, builder: (column) => column);

  GeneratedColumn<double> get taxRate =>
      $composableBuilder(column: $table.taxRate, builder: (column) => column);

  GeneratedColumn<double> get taxAmount =>
      $composableBuilder(column: $table.taxAmount, builder: (column) => column);

  GeneratedColumn<String> get taxCode =>
      $composableBuilder(column: $table.taxCode, builder: (column) => column);

  GeneratedColumn<double> get lineTotal =>
      $composableBuilder(column: $table.lineTotal, builder: (column) => column);
}

class $$CreditDebitNoteItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CreditDebitNoteItemsTable,
    CreditDebitNoteItem,
    $$CreditDebitNoteItemsTableFilterComposer,
    $$CreditDebitNoteItemsTableOrderingComposer,
    $$CreditDebitNoteItemsTableAnnotationComposer,
    $$CreditDebitNoteItemsTableCreateCompanionBuilder,
    $$CreditDebitNoteItemsTableUpdateCompanionBuilder,
    (
      CreditDebitNoteItem,
      BaseReferences<_$AppDatabase, $CreditDebitNoteItemsTable,
          CreditDebitNoteItem>
    ),
    CreditDebitNoteItem,
    PrefetchHooks Function()> {
  $$CreditDebitNoteItemsTableTableManager(
      _$AppDatabase db, $CreditDebitNoteItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditDebitNoteItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditDebitNoteItemsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditDebitNoteItemsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> noteId = const Value.absent(),
            Value<int?> itemId = const Value.absent(),
            Value<String> itemName = const Value.absent(),
            Value<double> qty = const Value.absent(),
            Value<double> unitRate = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<double?> taxAmount = const Value.absent(),
            Value<String?> taxCode = const Value.absent(),
            Value<double> lineTotal = const Value.absent(),
          }) =>
              CreditDebitNoteItemsCompanion(
            id: id,
            noteId: noteId,
            itemId: itemId,
            itemName: itemName,
            qty: qty,
            unitRate: unitRate,
            taxRate: taxRate,
            taxAmount: taxAmount,
            taxCode: taxCode,
            lineTotal: lineTotal,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int noteId,
            Value<int?> itemId = const Value.absent(),
            required String itemName,
            Value<double> qty = const Value.absent(),
            Value<double> unitRate = const Value.absent(),
            Value<double?> taxRate = const Value.absent(),
            Value<double?> taxAmount = const Value.absent(),
            Value<String?> taxCode = const Value.absent(),
            Value<double> lineTotal = const Value.absent(),
          }) =>
              CreditDebitNoteItemsCompanion.insert(
            id: id,
            noteId: noteId,
            itemId: itemId,
            itemName: itemName,
            qty: qty,
            unitRate: unitRate,
            taxRate: taxRate,
            taxAmount: taxAmount,
            taxCode: taxCode,
            lineTotal: lineTotal,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CreditDebitNoteItemsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $CreditDebitNoteItemsTable,
        CreditDebitNoteItem,
        $$CreditDebitNoteItemsTableFilterComposer,
        $$CreditDebitNoteItemsTableOrderingComposer,
        $$CreditDebitNoteItemsTableAnnotationComposer,
        $$CreditDebitNoteItemsTableCreateCompanionBuilder,
        $$CreditDebitNoteItemsTableUpdateCompanionBuilder,
        (
          CreditDebitNoteItem,
          BaseReferences<_$AppDatabase, $CreditDebitNoteItemsTable,
              CreditDebitNoteItem>
        ),
        CreditDebitNoteItem,
        PrefetchHooks Function()>;
typedef $$ExpenseCategoriesTableCreateCompanionBuilder
    = ExpenseCategoriesCompanion Function({
  Value<int> id,
  required String type,
  required String name,
  Value<int?> parentId,
  Value<String> iconKey,
  Value<int> isSystem,
  Value<int> sortOrder,
});
typedef $$ExpenseCategoriesTableUpdateCompanionBuilder
    = ExpenseCategoriesCompanion Function({
  Value<int> id,
  Value<String> type,
  Value<String> name,
  Value<int?> parentId,
  Value<String> iconKey,
  Value<int> isSystem,
  Value<int> sortOrder,
});

class $$ExpenseCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get parentId => $composableBuilder(
      column: $table.parentId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconKey => $composableBuilder(
      column: $table.iconKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$ExpenseCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get parentId => $composableBuilder(
      column: $table.parentId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconKey => $composableBuilder(
      column: $table.iconKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$ExpenseCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$ExpenseCategoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExpenseCategoriesTable,
    ExpenseCategory,
    $$ExpenseCategoriesTableFilterComposer,
    $$ExpenseCategoriesTableOrderingComposer,
    $$ExpenseCategoriesTableAnnotationComposer,
    $$ExpenseCategoriesTableCreateCompanionBuilder,
    $$ExpenseCategoriesTableUpdateCompanionBuilder,
    (
      ExpenseCategory,
      BaseReferences<_$AppDatabase, $ExpenseCategoriesTable, ExpenseCategory>
    ),
    ExpenseCategory,
    PrefetchHooks Function()> {
  $$ExpenseCategoriesTableTableManager(
      _$AppDatabase db, $ExpenseCategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseCategoriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int?> parentId = const Value.absent(),
            Value<String> iconKey = const Value.absent(),
            Value<int> isSystem = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
          }) =>
              ExpenseCategoriesCompanion(
            id: id,
            type: type,
            name: name,
            parentId: parentId,
            iconKey: iconKey,
            isSystem: isSystem,
            sortOrder: sortOrder,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String type,
            required String name,
            Value<int?> parentId = const Value.absent(),
            Value<String> iconKey = const Value.absent(),
            Value<int> isSystem = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
          }) =>
              ExpenseCategoriesCompanion.insert(
            id: id,
            type: type,
            name: name,
            parentId: parentId,
            iconKey: iconKey,
            isSystem: isSystem,
            sortOrder: sortOrder,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExpenseCategoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExpenseCategoriesTable,
    ExpenseCategory,
    $$ExpenseCategoriesTableFilterComposer,
    $$ExpenseCategoriesTableOrderingComposer,
    $$ExpenseCategoriesTableAnnotationComposer,
    $$ExpenseCategoriesTableCreateCompanionBuilder,
    $$ExpenseCategoriesTableUpdateCompanionBuilder,
    (
      ExpenseCategory,
      BaseReferences<_$AppDatabase, $ExpenseCategoriesTable, ExpenseCategory>
    ),
    ExpenseCategory,
    PrefetchHooks Function()>;
typedef $$AssetUnitsTableCreateCompanionBuilder = AssetUnitsCompanion Function({
  Value<int> id,
  required int itemId,
  required String serialNo,
  Value<String> status,
  Value<String?> purchaseDate,
  Value<double?> purchaseCost,
  Value<int?> currentOrderId,
  Value<String?> notes,
});
typedef $$AssetUnitsTableUpdateCompanionBuilder = AssetUnitsCompanion Function({
  Value<int> id,
  Value<int> itemId,
  Value<String> serialNo,
  Value<String> status,
  Value<String?> purchaseDate,
  Value<double?> purchaseCost,
  Value<int?> currentOrderId,
  Value<String?> notes,
});

final class $$AssetUnitsTableReferences
    extends BaseReferences<_$AppDatabase, $AssetUnitsTable, AssetUnit> {
  $$AssetUnitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ItemsTable _itemIdTable(_$AppDatabase db) =>
      db.items.createAlias('asset_units__itemId__items__id');

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<int>('itemId')!;

    final manager = $$ItemsTableTableManager($_db, $_db.items)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AssetUnitsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetUnitsTable> {
  $$AssetUnitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get serialNo => $composableBuilder(
      column: $table.serialNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get purchaseCost => $composableBuilder(
      column: $table.purchaseCost, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentOrderId => $composableBuilder(
      column: $table.currentOrderId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableFilterComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AssetUnitsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetUnitsTable> {
  $$AssetUnitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get serialNo => $composableBuilder(
      column: $table.serialNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get purchaseCost => $composableBuilder(
      column: $table.purchaseCost,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentOrderId => $composableBuilder(
      column: $table.currentOrderId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableOrderingComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AssetUnitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetUnitsTable> {
  $$AssetUnitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serialNo =>
      $composableBuilder(column: $table.serialNo, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => column);

  GeneratedColumn<double> get purchaseCost => $composableBuilder(
      column: $table.purchaseCost, builder: (column) => column);

  GeneratedColumn<int> get currentOrderId => $composableBuilder(
      column: $table.currentOrderId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.itemId,
        referencedTable: $db.items,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.items,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AssetUnitsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AssetUnitsTable,
    AssetUnit,
    $$AssetUnitsTableFilterComposer,
    $$AssetUnitsTableOrderingComposer,
    $$AssetUnitsTableAnnotationComposer,
    $$AssetUnitsTableCreateCompanionBuilder,
    $$AssetUnitsTableUpdateCompanionBuilder,
    (AssetUnit, $$AssetUnitsTableReferences),
    AssetUnit,
    PrefetchHooks Function({bool itemId})> {
  $$AssetUnitsTableTableManager(_$AppDatabase db, $AssetUnitsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetUnitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetUnitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetUnitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> itemId = const Value.absent(),
            Value<String> serialNo = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> purchaseDate = const Value.absent(),
            Value<double?> purchaseCost = const Value.absent(),
            Value<int?> currentOrderId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              AssetUnitsCompanion(
            id: id,
            itemId: itemId,
            serialNo: serialNo,
            status: status,
            purchaseDate: purchaseDate,
            purchaseCost: purchaseCost,
            currentOrderId: currentOrderId,
            notes: notes,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int itemId,
            required String serialNo,
            Value<String> status = const Value.absent(),
            Value<String?> purchaseDate = const Value.absent(),
            Value<double?> purchaseCost = const Value.absent(),
            Value<int?> currentOrderId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              AssetUnitsCompanion.insert(
            id: id,
            itemId: itemId,
            serialNo: serialNo,
            status: status,
            purchaseDate: purchaseDate,
            purchaseCost: purchaseCost,
            currentOrderId: currentOrderId,
            notes: notes,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$AssetUnitsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({itemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (itemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.itemId,
                    referencedTable:
                        $$AssetUnitsTableReferences._itemIdTable(db),
                    referencedColumn:
                        $$AssetUnitsTableReferences._itemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$AssetUnitsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AssetUnitsTable,
    AssetUnit,
    $$AssetUnitsTableFilterComposer,
    $$AssetUnitsTableOrderingComposer,
    $$AssetUnitsTableAnnotationComposer,
    $$AssetUnitsTableCreateCompanionBuilder,
    $$AssetUnitsTableUpdateCompanionBuilder,
    (AssetUnit, $$AssetUnitsTableReferences),
    AssetUnit,
    PrefetchHooks Function({bool itemId})>;
typedef $$CashAccountsTableCreateCompanionBuilder = CashAccountsCompanion
    Function({
  Value<int> id,
  required String name,
  Value<String> baseType,
  Value<String?> accountSubtype,
  Value<double?> openingBalance,
  Value<String?> openingBalanceDate,
  Value<String?> bankName,
  Value<String?> bankAccountName,
  Value<String?> bankAccountNo,
  Value<String?> bankCode,
  Value<String?> bankExtra,
  Value<String?> upiId,
  Value<String?> upiName,
  Value<String?> paymentLink,
  Value<int?> showOnPdf,
  Value<int?> isActive,
  Value<String?> notes,
});
typedef $$CashAccountsTableUpdateCompanionBuilder = CashAccountsCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> baseType,
  Value<String?> accountSubtype,
  Value<double?> openingBalance,
  Value<String?> openingBalanceDate,
  Value<String?> bankName,
  Value<String?> bankAccountName,
  Value<String?> bankAccountNo,
  Value<String?> bankCode,
  Value<String?> bankExtra,
  Value<String?> upiId,
  Value<String?> upiName,
  Value<String?> paymentLink,
  Value<int?> showOnPdf,
  Value<int?> isActive,
  Value<String?> notes,
});

class $$CashAccountsTableFilterComposer
    extends Composer<_$AppDatabase, $CashAccountsTable> {
  $$CashAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baseType => $composableBuilder(
      column: $table.baseType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountSubtype => $composableBuilder(
      column: $table.accountSubtype,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get openingBalance => $composableBuilder(
      column: $table.openingBalance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get openingBalanceDate => $composableBuilder(
      column: $table.openingBalanceDate,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankAccountName => $composableBuilder(
      column: $table.bankAccountName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankAccountNo => $composableBuilder(
      column: $table.bankAccountNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankCode => $composableBuilder(
      column: $table.bankCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bankExtra => $composableBuilder(
      column: $table.bankExtra, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get upiId => $composableBuilder(
      column: $table.upiId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get upiName => $composableBuilder(
      column: $table.upiName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentLink => $composableBuilder(
      column: $table.paymentLink, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get showOnPdf => $composableBuilder(
      column: $table.showOnPdf, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));
}

class $$CashAccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $CashAccountsTable> {
  $$CashAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseType => $composableBuilder(
      column: $table.baseType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountSubtype => $composableBuilder(
      column: $table.accountSubtype,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get openingBalance => $composableBuilder(
      column: $table.openingBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get openingBalanceDate => $composableBuilder(
      column: $table.openingBalanceDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankName => $composableBuilder(
      column: $table.bankName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankAccountName => $composableBuilder(
      column: $table.bankAccountName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankAccountNo => $composableBuilder(
      column: $table.bankAccountNo,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankCode => $composableBuilder(
      column: $table.bankCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bankExtra => $composableBuilder(
      column: $table.bankExtra, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get upiId => $composableBuilder(
      column: $table.upiId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get upiName => $composableBuilder(
      column: $table.upiName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentLink => $composableBuilder(
      column: $table.paymentLink, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get showOnPdf => $composableBuilder(
      column: $table.showOnPdf, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));
}

class $$CashAccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashAccountsTable> {
  $$CashAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get baseType =>
      $composableBuilder(column: $table.baseType, builder: (column) => column);

  GeneratedColumn<String> get accountSubtype => $composableBuilder(
      column: $table.accountSubtype, builder: (column) => column);

  GeneratedColumn<double> get openingBalance => $composableBuilder(
      column: $table.openingBalance, builder: (column) => column);

  GeneratedColumn<String> get openingBalanceDate => $composableBuilder(
      column: $table.openingBalanceDate, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get bankAccountName => $composableBuilder(
      column: $table.bankAccountName, builder: (column) => column);

  GeneratedColumn<String> get bankAccountNo => $composableBuilder(
      column: $table.bankAccountNo, builder: (column) => column);

  GeneratedColumn<String> get bankCode =>
      $composableBuilder(column: $table.bankCode, builder: (column) => column);

  GeneratedColumn<String> get bankExtra =>
      $composableBuilder(column: $table.bankExtra, builder: (column) => column);

  GeneratedColumn<String> get upiId =>
      $composableBuilder(column: $table.upiId, builder: (column) => column);

  GeneratedColumn<String> get upiName =>
      $composableBuilder(column: $table.upiName, builder: (column) => column);

  GeneratedColumn<String> get paymentLink => $composableBuilder(
      column: $table.paymentLink, builder: (column) => column);

  GeneratedColumn<int> get showOnPdf =>
      $composableBuilder(column: $table.showOnPdf, builder: (column) => column);

  GeneratedColumn<int> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$CashAccountsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CashAccountsTable,
    CashAccount,
    $$CashAccountsTableFilterComposer,
    $$CashAccountsTableOrderingComposer,
    $$CashAccountsTableAnnotationComposer,
    $$CashAccountsTableCreateCompanionBuilder,
    $$CashAccountsTableUpdateCompanionBuilder,
    (
      CashAccount,
      BaseReferences<_$AppDatabase, $CashAccountsTable, CashAccount>
    ),
    CashAccount,
    PrefetchHooks Function()> {
  $$CashAccountsTableTableManager(_$AppDatabase db, $CashAccountsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> baseType = const Value.absent(),
            Value<String?> accountSubtype = const Value.absent(),
            Value<double?> openingBalance = const Value.absent(),
            Value<String?> openingBalanceDate = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> bankAccountName = const Value.absent(),
            Value<String?> bankAccountNo = const Value.absent(),
            Value<String?> bankCode = const Value.absent(),
            Value<String?> bankExtra = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> upiName = const Value.absent(),
            Value<String?> paymentLink = const Value.absent(),
            Value<int?> showOnPdf = const Value.absent(),
            Value<int?> isActive = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              CashAccountsCompanion(
            id: id,
            name: name,
            baseType: baseType,
            accountSubtype: accountSubtype,
            openingBalance: openingBalance,
            openingBalanceDate: openingBalanceDate,
            bankName: bankName,
            bankAccountName: bankAccountName,
            bankAccountNo: bankAccountNo,
            bankCode: bankCode,
            bankExtra: bankExtra,
            upiId: upiId,
            upiName: upiName,
            paymentLink: paymentLink,
            showOnPdf: showOnPdf,
            isActive: isActive,
            notes: notes,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> baseType = const Value.absent(),
            Value<String?> accountSubtype = const Value.absent(),
            Value<double?> openingBalance = const Value.absent(),
            Value<String?> openingBalanceDate = const Value.absent(),
            Value<String?> bankName = const Value.absent(),
            Value<String?> bankAccountName = const Value.absent(),
            Value<String?> bankAccountNo = const Value.absent(),
            Value<String?> bankCode = const Value.absent(),
            Value<String?> bankExtra = const Value.absent(),
            Value<String?> upiId = const Value.absent(),
            Value<String?> upiName = const Value.absent(),
            Value<String?> paymentLink = const Value.absent(),
            Value<int?> showOnPdf = const Value.absent(),
            Value<int?> isActive = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              CashAccountsCompanion.insert(
            id: id,
            name: name,
            baseType: baseType,
            accountSubtype: accountSubtype,
            openingBalance: openingBalance,
            openingBalanceDate: openingBalanceDate,
            bankName: bankName,
            bankAccountName: bankAccountName,
            bankAccountNo: bankAccountNo,
            bankCode: bankCode,
            bankExtra: bankExtra,
            upiId: upiId,
            upiName: upiName,
            paymentLink: paymentLink,
            showOnPdf: showOnPdf,
            isActive: isActive,
            notes: notes,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CashAccountsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CashAccountsTable,
    CashAccount,
    $$CashAccountsTableFilterComposer,
    $$CashAccountsTableOrderingComposer,
    $$CashAccountsTableAnnotationComposer,
    $$CashAccountsTableCreateCompanionBuilder,
    $$CashAccountsTableUpdateCompanionBuilder,
    (
      CashAccount,
      BaseReferences<_$AppDatabase, $CashAccountsTable, CashAccount>
    ),
    CashAccount,
    PrefetchHooks Function()>;
typedef $$AuditLogsTableCreateCompanionBuilder = AuditLogsCompanion Function({
  Value<int> id,
  required String entityType,
  Value<int?> entityId,
  required String action,
  Value<String?> summary,
  Value<String?> beforeJson,
  Value<String?> afterJson,
  required String createdAt,
});
typedef $$AuditLogsTableUpdateCompanionBuilder = AuditLogsCompanion Function({
  Value<int> id,
  Value<String> entityType,
  Value<int?> entityId,
  Value<String> action,
  Value<String?> summary,
  Value<String?> beforeJson,
  Value<String?> afterJson,
  Value<String> createdAt,
});

class $$AuditLogsTableFilterComposer
    extends Composer<_$AppDatabase, $AuditLogsTable> {
  $$AuditLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get beforeJson => $composableBuilder(
      column: $table.beforeJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get afterJson => $composableBuilder(
      column: $table.afterJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AuditLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditLogsTable> {
  $$AuditLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get entityId => $composableBuilder(
      column: $table.entityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get action => $composableBuilder(
      column: $table.action, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summary => $composableBuilder(
      column: $table.summary, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get beforeJson => $composableBuilder(
      column: $table.beforeJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get afterJson => $composableBuilder(
      column: $table.afterJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AuditLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditLogsTable> {
  $$AuditLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<int> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get beforeJson => $composableBuilder(
      column: $table.beforeJson, builder: (column) => column);

  GeneratedColumn<String> get afterJson =>
      $composableBuilder(column: $table.afterJson, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AuditLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AuditLogsTable,
    AuditLog,
    $$AuditLogsTableFilterComposer,
    $$AuditLogsTableOrderingComposer,
    $$AuditLogsTableAnnotationComposer,
    $$AuditLogsTableCreateCompanionBuilder,
    $$AuditLogsTableUpdateCompanionBuilder,
    (AuditLog, BaseReferences<_$AppDatabase, $AuditLogsTable, AuditLog>),
    AuditLog,
    PrefetchHooks Function()> {
  $$AuditLogsTableTableManager(_$AppDatabase db, $AuditLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<int?> entityId = const Value.absent(),
            Value<String> action = const Value.absent(),
            Value<String?> summary = const Value.absent(),
            Value<String?> beforeJson = const Value.absent(),
            Value<String?> afterJson = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
          }) =>
              AuditLogsCompanion(
            id: id,
            entityType: entityType,
            entityId: entityId,
            action: action,
            summary: summary,
            beforeJson: beforeJson,
            afterJson: afterJson,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String entityType,
            Value<int?> entityId = const Value.absent(),
            required String action,
            Value<String?> summary = const Value.absent(),
            Value<String?> beforeJson = const Value.absent(),
            Value<String?> afterJson = const Value.absent(),
            required String createdAt,
          }) =>
              AuditLogsCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            action: action,
            summary: summary,
            beforeJson: beforeJson,
            afterJson: afterJson,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AuditLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AuditLogsTable,
    AuditLog,
    $$AuditLogsTableFilterComposer,
    $$AuditLogsTableOrderingComposer,
    $$AuditLogsTableAnnotationComposer,
    $$AuditLogsTableCreateCompanionBuilder,
    $$AuditLogsTableUpdateCompanionBuilder,
    (AuditLog, BaseReferences<_$AppDatabase, $AuditLogsTable, AuditLog>),
    AuditLog,
    PrefetchHooks Function()>;
typedef $$ChartOfAccountsTableCreateCompanionBuilder = ChartOfAccountsCompanion
    Function({
  required String code,
  required String name,
  required String type,
  Value<int?> isSystem,
  Value<int> rowid,
});
typedef $$ChartOfAccountsTableUpdateCompanionBuilder = ChartOfAccountsCompanion
    Function({
  Value<String> code,
  Value<String> name,
  Value<String> type,
  Value<int?> isSystem,
  Value<int> rowid,
});

class $$ChartOfAccountsTableFilterComposer
    extends Composer<_$AppDatabase, $ChartOfAccountsTable> {
  $$ChartOfAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnFilters(column));
}

class $$ChartOfAccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChartOfAccountsTable> {
  $$ChartOfAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
      column: $table.code, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get isSystem => $composableBuilder(
      column: $table.isSystem, builder: (column) => ColumnOrderings(column));
}

class $$ChartOfAccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChartOfAccountsTable> {
  $$ChartOfAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get isSystem =>
      $composableBuilder(column: $table.isSystem, builder: (column) => column);
}

class $$ChartOfAccountsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChartOfAccountsTable,
    ChartOfAccount,
    $$ChartOfAccountsTableFilterComposer,
    $$ChartOfAccountsTableOrderingComposer,
    $$ChartOfAccountsTableAnnotationComposer,
    $$ChartOfAccountsTableCreateCompanionBuilder,
    $$ChartOfAccountsTableUpdateCompanionBuilder,
    (
      ChartOfAccount,
      BaseReferences<_$AppDatabase, $ChartOfAccountsTable, ChartOfAccount>
    ),
    ChartOfAccount,
    PrefetchHooks Function()> {
  $$ChartOfAccountsTableTableManager(
      _$AppDatabase db, $ChartOfAccountsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChartOfAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChartOfAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChartOfAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> code = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<int?> isSystem = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChartOfAccountsCompanion(
            code: code,
            name: name,
            type: type,
            isSystem: isSystem,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String code,
            required String name,
            required String type,
            Value<int?> isSystem = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChartOfAccountsCompanion.insert(
            code: code,
            name: name,
            type: type,
            isSystem: isSystem,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ChartOfAccountsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChartOfAccountsTable,
    ChartOfAccount,
    $$ChartOfAccountsTableFilterComposer,
    $$ChartOfAccountsTableOrderingComposer,
    $$ChartOfAccountsTableAnnotationComposer,
    $$ChartOfAccountsTableCreateCompanionBuilder,
    $$ChartOfAccountsTableUpdateCompanionBuilder,
    (
      ChartOfAccount,
      BaseReferences<_$AppDatabase, $ChartOfAccountsTable, ChartOfAccount>
    ),
    ChartOfAccount,
    PrefetchHooks Function()>;
typedef $$JournalEntriesTableCreateCompanionBuilder = JournalEntriesCompanion
    Function({
  Value<int> id,
  Value<String?> entryNo,
  required String entryDate,
  Value<String?> sourceType,
  Value<int?> sourceId,
  Value<String?> memo,
  required String createdAt,
});
typedef $$JournalEntriesTableUpdateCompanionBuilder = JournalEntriesCompanion
    Function({
  Value<int> id,
  Value<String?> entryNo,
  Value<String> entryDate,
  Value<String?> sourceType,
  Value<int?> sourceId,
  Value<String?> memo,
  Value<String> createdAt,
});

final class $$JournalEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $JournalEntriesTable, JournalEntry> {
  $$JournalEntriesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$JournalLinesTable, List<JournalLine>>
      _journalLinesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.journalLines,
              aliasName: 'journal_entries__id__journal_lines__journalEntryId');

  $$JournalLinesTableProcessedTableManager get journalLinesRefs {
    final manager = $$JournalLinesTableTableManager($_db, $_db.journalLines)
        .filter((f) => f.journalEntryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_journalLinesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$JournalEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entryNo => $composableBuilder(
      column: $table.entryNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entryDate => $composableBuilder(
      column: $table.entryDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get memo => $composableBuilder(
      column: $table.memo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> journalLinesRefs(
      Expression<bool> Function($$JournalLinesTableFilterComposer f) f) {
    final $$JournalLinesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.journalLines,
        getReferencedColumn: (t) => t.journalEntryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JournalLinesTableFilterComposer(
              $db: $db,
              $table: $db.journalLines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$JournalEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entryNo => $composableBuilder(
      column: $table.entryNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entryDate => $composableBuilder(
      column: $table.entryDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sourceId => $composableBuilder(
      column: $table.sourceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memo => $composableBuilder(
      column: $table.memo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$JournalEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalEntriesTable> {
  $$JournalEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entryNo =>
      $composableBuilder(column: $table.entryNo, builder: (column) => column);

  GeneratedColumn<String> get entryDate =>
      $composableBuilder(column: $table.entryDate, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
      column: $table.sourceType, builder: (column) => column);

  GeneratedColumn<int> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> journalLinesRefs<T extends Object>(
      Expression<T> Function($$JournalLinesTableAnnotationComposer a) f) {
    final $$JournalLinesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.journalLines,
        getReferencedColumn: (t) => t.journalEntryId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JournalLinesTableAnnotationComposer(
              $db: $db,
              $table: $db.journalLines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$JournalEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $JournalEntriesTable,
    JournalEntry,
    $$JournalEntriesTableFilterComposer,
    $$JournalEntriesTableOrderingComposer,
    $$JournalEntriesTableAnnotationComposer,
    $$JournalEntriesTableCreateCompanionBuilder,
    $$JournalEntriesTableUpdateCompanionBuilder,
    (JournalEntry, $$JournalEntriesTableReferences),
    JournalEntry,
    PrefetchHooks Function({bool journalLinesRefs})> {
  $$JournalEntriesTableTableManager(
      _$AppDatabase db, $JournalEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> entryNo = const Value.absent(),
            Value<String> entryDate = const Value.absent(),
            Value<String?> sourceType = const Value.absent(),
            Value<int?> sourceId = const Value.absent(),
            Value<String?> memo = const Value.absent(),
            Value<String> createdAt = const Value.absent(),
          }) =>
              JournalEntriesCompanion(
            id: id,
            entryNo: entryNo,
            entryDate: entryDate,
            sourceType: sourceType,
            sourceId: sourceId,
            memo: memo,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> entryNo = const Value.absent(),
            required String entryDate,
            Value<String?> sourceType = const Value.absent(),
            Value<int?> sourceId = const Value.absent(),
            Value<String?> memo = const Value.absent(),
            required String createdAt,
          }) =>
              JournalEntriesCompanion.insert(
            id: id,
            entryNo: entryNo,
            entryDate: entryDate,
            sourceType: sourceType,
            sourceId: sourceId,
            memo: memo,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$JournalEntriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({journalLinesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (journalLinesRefs) db.journalLines],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (journalLinesRefs)
                    await $_getPrefetchedData<JournalEntry,
                            $JournalEntriesTable, JournalLine>(
                        currentTable: table,
                        referencedTable: $$JournalEntriesTableReferences
                            ._journalLinesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$JournalEntriesTableReferences(db, table, p0)
                                .journalLinesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.journalEntryId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$JournalEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $JournalEntriesTable,
    JournalEntry,
    $$JournalEntriesTableFilterComposer,
    $$JournalEntriesTableOrderingComposer,
    $$JournalEntriesTableAnnotationComposer,
    $$JournalEntriesTableCreateCompanionBuilder,
    $$JournalEntriesTableUpdateCompanionBuilder,
    (JournalEntry, $$JournalEntriesTableReferences),
    JournalEntry,
    PrefetchHooks Function({bool journalLinesRefs})>;
typedef $$JournalLinesTableCreateCompanionBuilder = JournalLinesCompanion
    Function({
  Value<int> id,
  required int journalEntryId,
  required String accountCode,
  Value<double> debit,
  Value<double> credit,
  Value<String?> memo,
});
typedef $$JournalLinesTableUpdateCompanionBuilder = JournalLinesCompanion
    Function({
  Value<int> id,
  Value<int> journalEntryId,
  Value<String> accountCode,
  Value<double> debit,
  Value<double> credit,
  Value<String?> memo,
});

final class $$JournalLinesTableReferences
    extends BaseReferences<_$AppDatabase, $JournalLinesTable, JournalLine> {
  $$JournalLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JournalEntriesTable _journalEntryIdTable(_$AppDatabase db) =>
      db.journalEntries
          .createAlias('journal_lines__journalEntryId__journal_entries__id');

  $$JournalEntriesTableProcessedTableManager get journalEntryId {
    final $_column = $_itemColumn<int>('journalEntryId')!;

    final manager = $$JournalEntriesTableTableManager($_db, $_db.journalEntries)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_journalEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$JournalLinesTableFilterComposer
    extends Composer<_$AppDatabase, $JournalLinesTable> {
  $$JournalLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountCode => $composableBuilder(
      column: $table.accountCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get debit => $composableBuilder(
      column: $table.debit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get credit => $composableBuilder(
      column: $table.credit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get memo => $composableBuilder(
      column: $table.memo, builder: (column) => ColumnFilters(column));

  $$JournalEntriesTableFilterComposer get journalEntryId {
    final $$JournalEntriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.journalEntryId,
        referencedTable: $db.journalEntries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JournalEntriesTableFilterComposer(
              $db: $db,
              $table: $db.journalEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$JournalLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalLinesTable> {
  $$JournalLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountCode => $composableBuilder(
      column: $table.accountCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get debit => $composableBuilder(
      column: $table.debit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get credit => $composableBuilder(
      column: $table.credit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memo => $composableBuilder(
      column: $table.memo, builder: (column) => ColumnOrderings(column));

  $$JournalEntriesTableOrderingComposer get journalEntryId {
    final $$JournalEntriesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.journalEntryId,
        referencedTable: $db.journalEntries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JournalEntriesTableOrderingComposer(
              $db: $db,
              $table: $db.journalEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$JournalLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalLinesTable> {
  $$JournalLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountCode => $composableBuilder(
      column: $table.accountCode, builder: (column) => column);

  GeneratedColumn<double> get debit =>
      $composableBuilder(column: $table.debit, builder: (column) => column);

  GeneratedColumn<double> get credit =>
      $composableBuilder(column: $table.credit, builder: (column) => column);

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  $$JournalEntriesTableAnnotationComposer get journalEntryId {
    final $$JournalEntriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.journalEntryId,
        referencedTable: $db.journalEntries,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$JournalEntriesTableAnnotationComposer(
              $db: $db,
              $table: $db.journalEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$JournalLinesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $JournalLinesTable,
    JournalLine,
    $$JournalLinesTableFilterComposer,
    $$JournalLinesTableOrderingComposer,
    $$JournalLinesTableAnnotationComposer,
    $$JournalLinesTableCreateCompanionBuilder,
    $$JournalLinesTableUpdateCompanionBuilder,
    (JournalLine, $$JournalLinesTableReferences),
    JournalLine,
    PrefetchHooks Function({bool journalEntryId})> {
  $$JournalLinesTableTableManager(_$AppDatabase db, $JournalLinesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> journalEntryId = const Value.absent(),
            Value<String> accountCode = const Value.absent(),
            Value<double> debit = const Value.absent(),
            Value<double> credit = const Value.absent(),
            Value<String?> memo = const Value.absent(),
          }) =>
              JournalLinesCompanion(
            id: id,
            journalEntryId: journalEntryId,
            accountCode: accountCode,
            debit: debit,
            credit: credit,
            memo: memo,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int journalEntryId,
            required String accountCode,
            Value<double> debit = const Value.absent(),
            Value<double> credit = const Value.absent(),
            Value<String?> memo = const Value.absent(),
          }) =>
              JournalLinesCompanion.insert(
            id: id,
            journalEntryId: journalEntryId,
            accountCode: accountCode,
            debit: debit,
            credit: credit,
            memo: memo,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$JournalLinesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({journalEntryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (journalEntryId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.journalEntryId,
                    referencedTable:
                        $$JournalLinesTableReferences._journalEntryIdTable(db),
                    referencedColumn: $$JournalLinesTableReferences
                        ._journalEntryIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$JournalLinesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $JournalLinesTable,
    JournalLine,
    $$JournalLinesTableFilterComposer,
    $$JournalLinesTableOrderingComposer,
    $$JournalLinesTableAnnotationComposer,
    $$JournalLinesTableCreateCompanionBuilder,
    $$JournalLinesTableUpdateCompanionBuilder,
    (JournalLine, $$JournalLinesTableReferences),
    JournalLine,
    PrefetchHooks Function({bool journalEntryId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$RentalsTableTableManager get rentals =>
      $$RentalsTableTableManager(_db, _db.rentals);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db, _db.orders);
  $$PaymentLogsTableTableManager get paymentLogs =>
      $$PaymentLogsTableTableManager(_db, _db.paymentLogs);
  $$VendorPaymentLogsTableTableManager get vendorPaymentLogs =>
      $$VendorPaymentLogsTableTableManager(_db, _db.vendorPaymentLogs);
  $$BusinessInfosTableTableManager get businessInfos =>
      $$BusinessInfosTableTableManager(_db, _db.businessInfos);
  $$SequencesTableTableManager get sequences =>
      $$SequencesTableTableManager(_db, _db.sequences);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$SuppliersTableTableManager get suppliers =>
      $$SuppliersTableTableManager(_db, _db.suppliers);
  $$PurchaseOrdersTableTableManager get purchaseOrders =>
      $$PurchaseOrdersTableTableManager(_db, _db.purchaseOrders);
  $$PurchaseOrderItemsTableTableManager get purchaseOrderItems =>
      $$PurchaseOrderItemsTableTableManager(_db, _db.purchaseOrderItems);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$MaintenanceLogsTableTableManager get maintenanceLogs =>
      $$MaintenanceLogsTableTableManager(_db, _db.maintenanceLogs);
  $$CreditDebitNotesTableTableManager get creditDebitNotes =>
      $$CreditDebitNotesTableTableManager(_db, _db.creditDebitNotes);
  $$NoteAllocationsTableTableManager get noteAllocations =>
      $$NoteAllocationsTableTableManager(_db, _db.noteAllocations);
  $$CreditDebitNoteItemsTableTableManager get creditDebitNoteItems =>
      $$CreditDebitNoteItemsTableTableManager(_db, _db.creditDebitNoteItems);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(_db, _db.expenseCategories);
  $$AssetUnitsTableTableManager get assetUnits =>
      $$AssetUnitsTableTableManager(_db, _db.assetUnits);
  $$CashAccountsTableTableManager get cashAccounts =>
      $$CashAccountsTableTableManager(_db, _db.cashAccounts);
  $$AuditLogsTableTableManager get auditLogs =>
      $$AuditLogsTableTableManager(_db, _db.auditLogs);
  $$ChartOfAccountsTableTableManager get chartOfAccounts =>
      $$ChartOfAccountsTableTableManager(_db, _db.chartOfAccounts);
  $$JournalEntriesTableTableManager get journalEntries =>
      $$JournalEntriesTableTableManager(_db, _db.journalEntries);
  $$JournalLinesTableTableManager get journalLines =>
      $$JournalLinesTableTableManager(_db, _db.journalLines);
}
