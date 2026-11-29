// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BusinessesTable extends Businesses
    with TableInfo<$BusinessesTable, BusinessEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _businessTypeMeta =
      const VerificationMeta('businessType');
  @override
  late final GeneratedColumn<String> businessType = GeneratedColumn<String>(
      'business_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _addressMeta =
      const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, businessType, address, phone, isActive, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'businesses';
  @override
  VerificationContext validateIntegrity(Insertable<BusinessEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('business_type')) {
      context.handle(
          _businessTypeMeta,
          businessType.isAcceptableOrUnknown(
              data['business_type']!, _businessTypeMeta));
    } else if (isInserting) {
      context.missing(_businessTypeMeta);
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BusinessEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      businessType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_type'])!,
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address']),
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BusinessesTable createAlias(String alias) {
    return $BusinessesTable(attachedDatabase, alias);
  }
}

class BusinessEntry extends DataClass implements Insertable<BusinessEntry> {
  final String id;
  final String name;
  final String businessType;
  final String? address;
  final String? phone;
  final bool isActive;
  final DateTime createdAt;
  const BusinessEntry(
      {required this.id,
      required this.name,
      required this.businessType,
      this.address,
      this.phone,
      required this.isActive,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['business_type'] = Variable<String>(businessType);
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BusinessesCompanion toCompanion(bool nullToAbsent) {
    return BusinessesCompanion(
      id: Value(id),
      name: Value(name),
      businessType: Value(businessType),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory BusinessEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      businessType: serializer.fromJson<String>(json['businessType']),
      address: serializer.fromJson<String?>(json['address']),
      phone: serializer.fromJson<String?>(json['phone']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'businessType': serializer.toJson<String>(businessType),
      'address': serializer.toJson<String?>(address),
      'phone': serializer.toJson<String?>(phone),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BusinessEntry copyWith(
          {String? id,
          String? name,
          String? businessType,
          Value<String?> address = const Value.absent(),
          Value<String?> phone = const Value.absent(),
          bool? isActive,
          DateTime? createdAt}) =>
      BusinessEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        businessType: businessType ?? this.businessType,
        address: address.present ? address.value : this.address,
        phone: phone.present ? phone.value : this.phone,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
      );
  BusinessEntry copyWithCompanion(BusinessesCompanion data) {
    return BusinessEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      businessType: data.businessType.present
          ? data.businessType.value
          : this.businessType,
      address: data.address.present ? data.address.value : this.address,
      phone: data.phone.present ? data.phone.value : this.phone,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('businessType: $businessType, ')
          ..write('address: $address, ')
          ..write('phone: $phone, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, businessType, address, phone, isActive, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.businessType == this.businessType &&
          other.address == this.address &&
          other.phone == this.phone &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class BusinessesCompanion extends UpdateCompanion<BusinessEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> businessType;
  final Value<String?> address;
  final Value<String?> phone;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BusinessesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.businessType = const Value.absent(),
    this.address = const Value.absent(),
    this.phone = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BusinessesCompanion.insert({
    required String id,
    required String name,
    required String businessType,
    this.address = const Value.absent(),
    this.phone = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        businessType = Value(businessType);
  static Insertable<BusinessEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? businessType,
    Expression<String>? address,
    Expression<String>? phone,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (businessType != null) 'business_type': businessType,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BusinessesCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? businessType,
      Value<String?>? address,
      Value<String?>? phone,
      Value<bool>? isActive,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return BusinessesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      businessType: businessType ?? this.businessType,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (businessType.present) {
      map['business_type'] = Variable<String>(businessType.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusinessesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('businessType: $businessType, ')
          ..write('address: $address, ')
          ..write('phone: $phone, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BusinessDailyPnlTable extends BusinessDailyPnl
    with TableInfo<$BusinessDailyPnlTable, DailyPnlEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessDailyPnlTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES businesses (id)'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _openingGallaMeta =
      const VerificationMeta('openingGalla');
  @override
  late final GeneratedColumn<double> openingGalla = GeneratedColumn<double>(
      'opening_galla', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _totalSalesMeta =
      const VerificationMeta('totalSales');
  @override
  late final GeneratedColumn<double> totalSales = GeneratedColumn<double>(
      'total_sales', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _totalCogsMeta =
      const VerificationMeta('totalCogs');
  @override
  late final GeneratedColumn<double> totalCogs = GeneratedColumn<double>(
      'total_cogs', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _grossProfitMeta =
      const VerificationMeta('grossProfit');
  @override
  late final GeneratedColumn<double> grossProfit = GeneratedColumn<double>(
      'gross_profit', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _dailyExpensesMeta =
      const VerificationMeta('dailyExpenses');
  @override
  late final GeneratedColumn<double> dailyExpenses = GeneratedColumn<double>(
      'daily_expenses', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _rentReserveMeta =
      const VerificationMeta('rentReserve');
  @override
  late final GeneratedColumn<double> rentReserve = GeneratedColumn<double>(
      'rent_reserve', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _electricityReserveMeta =
      const VerificationMeta('electricityReserve');
  @override
  late final GeneratedColumn<double> electricityReserve =
      GeneratedColumn<double>('electricity_reserve', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _netProfitMeta =
      const VerificationMeta('netProfit');
  @override
  late final GeneratedColumn<double> netProfit = GeneratedColumn<double>(
      'net_profit', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _closingGallaMeta =
      const VerificationMeta('closingGalla');
  @override
  late final GeneratedColumn<double> closingGalla = GeneratedColumn<double>(
      'closing_galla', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _gallaVarianceMeta =
      const VerificationMeta('gallaVariance');
  @override
  late final GeneratedColumn<double> gallaVariance = GeneratedColumn<double>(
      'galla_variance', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _auditStatusMeta =
      const VerificationMeta('auditStatus');
  @override
  late final GeneratedColumn<String> auditStatus = GeneratedColumn<String>(
      'audit_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('PENDING'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        date,
        openingGalla,
        totalSales,
        totalCogs,
        grossProfit,
        dailyExpenses,
        rentReserve,
        electricityReserve,
        netProfit,
        closingGalla,
        gallaVariance,
        auditStatus,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'business_daily_pnl';
  @override
  VerificationContext validateIntegrity(Insertable<DailyPnlEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('opening_galla')) {
      context.handle(
          _openingGallaMeta,
          openingGalla.isAcceptableOrUnknown(
              data['opening_galla']!, _openingGallaMeta));
    }
    if (data.containsKey('total_sales')) {
      context.handle(
          _totalSalesMeta,
          totalSales.isAcceptableOrUnknown(
              data['total_sales']!, _totalSalesMeta));
    }
    if (data.containsKey('total_cogs')) {
      context.handle(_totalCogsMeta,
          totalCogs.isAcceptableOrUnknown(data['total_cogs']!, _totalCogsMeta));
    }
    if (data.containsKey('gross_profit')) {
      context.handle(
          _grossProfitMeta,
          grossProfit.isAcceptableOrUnknown(
              data['gross_profit']!, _grossProfitMeta));
    }
    if (data.containsKey('daily_expenses')) {
      context.handle(
          _dailyExpensesMeta,
          dailyExpenses.isAcceptableOrUnknown(
              data['daily_expenses']!, _dailyExpensesMeta));
    }
    if (data.containsKey('rent_reserve')) {
      context.handle(
          _rentReserveMeta,
          rentReserve.isAcceptableOrUnknown(
              data['rent_reserve']!, _rentReserveMeta));
    }
    if (data.containsKey('electricity_reserve')) {
      context.handle(
          _electricityReserveMeta,
          electricityReserve.isAcceptableOrUnknown(
              data['electricity_reserve']!, _electricityReserveMeta));
    }
    if (data.containsKey('net_profit')) {
      context.handle(_netProfitMeta,
          netProfit.isAcceptableOrUnknown(data['net_profit']!, _netProfitMeta));
    }
    if (data.containsKey('closing_galla')) {
      context.handle(
          _closingGallaMeta,
          closingGalla.isAcceptableOrUnknown(
              data['closing_galla']!, _closingGallaMeta));
    }
    if (data.containsKey('galla_variance')) {
      context.handle(
          _gallaVarianceMeta,
          gallaVariance.isAcceptableOrUnknown(
              data['galla_variance']!, _gallaVarianceMeta));
    }
    if (data.containsKey('audit_status')) {
      context.handle(
          _auditStatusMeta,
          auditStatus.isAcceptableOrUnknown(
              data['audit_status']!, _auditStatusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {businessId, date},
      ];
  @override
  DailyPnlEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyPnlEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      openingGalla: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}opening_galla'])!,
      totalSales: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_sales'])!,
      totalCogs: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_cogs'])!,
      grossProfit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}gross_profit'])!,
      dailyExpenses: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}daily_expenses'])!,
      rentReserve: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}rent_reserve'])!,
      electricityReserve: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}electricity_reserve'])!,
      netProfit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}net_profit'])!,
      closingGalla: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}closing_galla'])!,
      gallaVariance: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}galla_variance'])!,
      auditStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}audit_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BusinessDailyPnlTable createAlias(String alias) {
    return $BusinessDailyPnlTable(attachedDatabase, alias);
  }
}

class DailyPnlEntry extends DataClass implements Insertable<DailyPnlEntry> {
  final String id;
  final String businessId;
  final String date;
  final double openingGalla;
  final double totalSales;
  final double totalCogs;
  final double grossProfit;
  final double dailyExpenses;
  final double rentReserve;
  final double electricityReserve;
  final double netProfit;
  final double closingGalla;
  final double gallaVariance;
  final String auditStatus;
  final DateTime createdAt;
  const DailyPnlEntry(
      {required this.id,
      required this.businessId,
      required this.date,
      required this.openingGalla,
      required this.totalSales,
      required this.totalCogs,
      required this.grossProfit,
      required this.dailyExpenses,
      required this.rentReserve,
      required this.electricityReserve,
      required this.netProfit,
      required this.closingGalla,
      required this.gallaVariance,
      required this.auditStatus,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['date'] = Variable<String>(date);
    map['opening_galla'] = Variable<double>(openingGalla);
    map['total_sales'] = Variable<double>(totalSales);
    map['total_cogs'] = Variable<double>(totalCogs);
    map['gross_profit'] = Variable<double>(grossProfit);
    map['daily_expenses'] = Variable<double>(dailyExpenses);
    map['rent_reserve'] = Variable<double>(rentReserve);
    map['electricity_reserve'] = Variable<double>(electricityReserve);
    map['net_profit'] = Variable<double>(netProfit);
    map['closing_galla'] = Variable<double>(closingGalla);
    map['galla_variance'] = Variable<double>(gallaVariance);
    map['audit_status'] = Variable<String>(auditStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BusinessDailyPnlCompanion toCompanion(bool nullToAbsent) {
    return BusinessDailyPnlCompanion(
      id: Value(id),
      businessId: Value(businessId),
      date: Value(date),
      openingGalla: Value(openingGalla),
      totalSales: Value(totalSales),
      totalCogs: Value(totalCogs),
      grossProfit: Value(grossProfit),
      dailyExpenses: Value(dailyExpenses),
      rentReserve: Value(rentReserve),
      electricityReserve: Value(electricityReserve),
      netProfit: Value(netProfit),
      closingGalla: Value(closingGalla),
      gallaVariance: Value(gallaVariance),
      auditStatus: Value(auditStatus),
      createdAt: Value(createdAt),
    );
  }

  factory DailyPnlEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyPnlEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      date: serializer.fromJson<String>(json['date']),
      openingGalla: serializer.fromJson<double>(json['openingGalla']),
      totalSales: serializer.fromJson<double>(json['totalSales']),
      totalCogs: serializer.fromJson<double>(json['totalCogs']),
      grossProfit: serializer.fromJson<double>(json['grossProfit']),
      dailyExpenses: serializer.fromJson<double>(json['dailyExpenses']),
      rentReserve: serializer.fromJson<double>(json['rentReserve']),
      electricityReserve:
          serializer.fromJson<double>(json['electricityReserve']),
      netProfit: serializer.fromJson<double>(json['netProfit']),
      closingGalla: serializer.fromJson<double>(json['closingGalla']),
      gallaVariance: serializer.fromJson<double>(json['gallaVariance']),
      auditStatus: serializer.fromJson<String>(json['auditStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'date': serializer.toJson<String>(date),
      'openingGalla': serializer.toJson<double>(openingGalla),
      'totalSales': serializer.toJson<double>(totalSales),
      'totalCogs': serializer.toJson<double>(totalCogs),
      'grossProfit': serializer.toJson<double>(grossProfit),
      'dailyExpenses': serializer.toJson<double>(dailyExpenses),
      'rentReserve': serializer.toJson<double>(rentReserve),
      'electricityReserve': serializer.toJson<double>(electricityReserve),
      'netProfit': serializer.toJson<double>(netProfit),
      'closingGalla': serializer.toJson<double>(closingGalla),
      'gallaVariance': serializer.toJson<double>(gallaVariance),
      'auditStatus': serializer.toJson<String>(auditStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DailyPnlEntry copyWith(
          {String? id,
          String? businessId,
          String? date,
          double? openingGalla,
          double? totalSales,
          double? totalCogs,
          double? grossProfit,
          double? dailyExpenses,
          double? rentReserve,
          double? electricityReserve,
          double? netProfit,
          double? closingGalla,
          double? gallaVariance,
          String? auditStatus,
          DateTime? createdAt}) =>
      DailyPnlEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        date: date ?? this.date,
        openingGalla: openingGalla ?? this.openingGalla,
        totalSales: totalSales ?? this.totalSales,
        totalCogs: totalCogs ?? this.totalCogs,
        grossProfit: grossProfit ?? this.grossProfit,
        dailyExpenses: dailyExpenses ?? this.dailyExpenses,
        rentReserve: rentReserve ?? this.rentReserve,
        electricityReserve: electricityReserve ?? this.electricityReserve,
        netProfit: netProfit ?? this.netProfit,
        closingGalla: closingGalla ?? this.closingGalla,
        gallaVariance: gallaVariance ?? this.gallaVariance,
        auditStatus: auditStatus ?? this.auditStatus,
        createdAt: createdAt ?? this.createdAt,
      );
  DailyPnlEntry copyWithCompanion(BusinessDailyPnlCompanion data) {
    return DailyPnlEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      date: data.date.present ? data.date.value : this.date,
      openingGalla: data.openingGalla.present
          ? data.openingGalla.value
          : this.openingGalla,
      totalSales:
          data.totalSales.present ? data.totalSales.value : this.totalSales,
      totalCogs: data.totalCogs.present ? data.totalCogs.value : this.totalCogs,
      grossProfit:
          data.grossProfit.present ? data.grossProfit.value : this.grossProfit,
      dailyExpenses: data.dailyExpenses.present
          ? data.dailyExpenses.value
          : this.dailyExpenses,
      rentReserve:
          data.rentReserve.present ? data.rentReserve.value : this.rentReserve,
      electricityReserve: data.electricityReserve.present
          ? data.electricityReserve.value
          : this.electricityReserve,
      netProfit: data.netProfit.present ? data.netProfit.value : this.netProfit,
      closingGalla: data.closingGalla.present
          ? data.closingGalla.value
          : this.closingGalla,
      gallaVariance: data.gallaVariance.present
          ? data.gallaVariance.value
          : this.gallaVariance,
      auditStatus:
          data.auditStatus.present ? data.auditStatus.value : this.auditStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyPnlEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('date: $date, ')
          ..write('openingGalla: $openingGalla, ')
          ..write('totalSales: $totalSales, ')
          ..write('totalCogs: $totalCogs, ')
          ..write('grossProfit: $grossProfit, ')
          ..write('dailyExpenses: $dailyExpenses, ')
          ..write('rentReserve: $rentReserve, ')
          ..write('electricityReserve: $electricityReserve, ')
          ..write('netProfit: $netProfit, ')
          ..write('closingGalla: $closingGalla, ')
          ..write('gallaVariance: $gallaVariance, ')
          ..write('auditStatus: $auditStatus, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      date,
      openingGalla,
      totalSales,
      totalCogs,
      grossProfit,
      dailyExpenses,
      rentReserve,
      electricityReserve,
      netProfit,
      closingGalla,
      gallaVariance,
      auditStatus,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyPnlEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.date == this.date &&
          other.openingGalla == this.openingGalla &&
          other.totalSales == this.totalSales &&
          other.totalCogs == this.totalCogs &&
          other.grossProfit == this.grossProfit &&
          other.dailyExpenses == this.dailyExpenses &&
          other.rentReserve == this.rentReserve &&
          other.electricityReserve == this.electricityReserve &&
          other.netProfit == this.netProfit &&
          other.closingGalla == this.closingGalla &&
          other.gallaVariance == this.gallaVariance &&
          other.auditStatus == this.auditStatus &&
          other.createdAt == this.createdAt);
}

class BusinessDailyPnlCompanion extends UpdateCompanion<DailyPnlEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> date;
  final Value<double> openingGalla;
  final Value<double> totalSales;
  final Value<double> totalCogs;
  final Value<double> grossProfit;
  final Value<double> dailyExpenses;
  final Value<double> rentReserve;
  final Value<double> electricityReserve;
  final Value<double> netProfit;
  final Value<double> closingGalla;
  final Value<double> gallaVariance;
  final Value<String> auditStatus;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BusinessDailyPnlCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.date = const Value.absent(),
    this.openingGalla = const Value.absent(),
    this.totalSales = const Value.absent(),
    this.totalCogs = const Value.absent(),
    this.grossProfit = const Value.absent(),
    this.dailyExpenses = const Value.absent(),
    this.rentReserve = const Value.absent(),
    this.electricityReserve = const Value.absent(),
    this.netProfit = const Value.absent(),
    this.closingGalla = const Value.absent(),
    this.gallaVariance = const Value.absent(),
    this.auditStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BusinessDailyPnlCompanion.insert({
    required String id,
    required String businessId,
    required String date,
    this.openingGalla = const Value.absent(),
    this.totalSales = const Value.absent(),
    this.totalCogs = const Value.absent(),
    this.grossProfit = const Value.absent(),
    this.dailyExpenses = const Value.absent(),
    this.rentReserve = const Value.absent(),
    this.electricityReserve = const Value.absent(),
    this.netProfit = const Value.absent(),
    this.closingGalla = const Value.absent(),
    this.gallaVariance = const Value.absent(),
    this.auditStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        date = Value(date);
  static Insertable<DailyPnlEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? date,
    Expression<double>? openingGalla,
    Expression<double>? totalSales,
    Expression<double>? totalCogs,
    Expression<double>? grossProfit,
    Expression<double>? dailyExpenses,
    Expression<double>? rentReserve,
    Expression<double>? electricityReserve,
    Expression<double>? netProfit,
    Expression<double>? closingGalla,
    Expression<double>? gallaVariance,
    Expression<String>? auditStatus,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (date != null) 'date': date,
      if (openingGalla != null) 'opening_galla': openingGalla,
      if (totalSales != null) 'total_sales': totalSales,
      if (totalCogs != null) 'total_cogs': totalCogs,
      if (grossProfit != null) 'gross_profit': grossProfit,
      if (dailyExpenses != null) 'daily_expenses': dailyExpenses,
      if (rentReserve != null) 'rent_reserve': rentReserve,
      if (electricityReserve != null) 'electricity_reserve': electricityReserve,
      if (netProfit != null) 'net_profit': netProfit,
      if (closingGalla != null) 'closing_galla': closingGalla,
      if (gallaVariance != null) 'galla_variance': gallaVariance,
      if (auditStatus != null) 'audit_status': auditStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BusinessDailyPnlCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? date,
      Value<double>? openingGalla,
      Value<double>? totalSales,
      Value<double>? totalCogs,
      Value<double>? grossProfit,
      Value<double>? dailyExpenses,
      Value<double>? rentReserve,
      Value<double>? electricityReserve,
      Value<double>? netProfit,
      Value<double>? closingGalla,
      Value<double>? gallaVariance,
      Value<String>? auditStatus,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return BusinessDailyPnlCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      date: date ?? this.date,
      openingGalla: openingGalla ?? this.openingGalla,
      totalSales: totalSales ?? this.totalSales,
      totalCogs: totalCogs ?? this.totalCogs,
      grossProfit: grossProfit ?? this.grossProfit,
      dailyExpenses: dailyExpenses ?? this.dailyExpenses,
      rentReserve: rentReserve ?? this.rentReserve,
      electricityReserve: electricityReserve ?? this.electricityReserve,
      netProfit: netProfit ?? this.netProfit,
      closingGalla: closingGalla ?? this.closingGalla,
      gallaVariance: gallaVariance ?? this.gallaVariance,
      auditStatus: auditStatus ?? this.auditStatus,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (openingGalla.present) {
      map['opening_galla'] = Variable<double>(openingGalla.value);
    }
    if (totalSales.present) {
      map['total_sales'] = Variable<double>(totalSales.value);
    }
    if (totalCogs.present) {
      map['total_cogs'] = Variable<double>(totalCogs.value);
    }
    if (grossProfit.present) {
      map['gross_profit'] = Variable<double>(grossProfit.value);
    }
    if (dailyExpenses.present) {
      map['daily_expenses'] = Variable<double>(dailyExpenses.value);
    }
    if (rentReserve.present) {
      map['rent_reserve'] = Variable<double>(rentReserve.value);
    }
    if (electricityReserve.present) {
      map['electricity_reserve'] = Variable<double>(electricityReserve.value);
    }
    if (netProfit.present) {
      map['net_profit'] = Variable<double>(netProfit.value);
    }
    if (closingGalla.present) {
      map['closing_galla'] = Variable<double>(closingGalla.value);
    }
    if (gallaVariance.present) {
      map['galla_variance'] = Variable<double>(gallaVariance.value);
    }
    if (auditStatus.present) {
      map['audit_status'] = Variable<String>(auditStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusinessDailyPnlCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('date: $date, ')
          ..write('openingGalla: $openingGalla, ')
          ..write('totalSales: $totalSales, ')
          ..write('totalCogs: $totalCogs, ')
          ..write('grossProfit: $grossProfit, ')
          ..write('dailyExpenses: $dailyExpenses, ')
          ..write('rentReserve: $rentReserve, ')
          ..write('electricityReserve: $electricityReserve, ')
          ..write('netProfit: $netProfit, ')
          ..write('closingGalla: $closingGalla, ')
          ..write('gallaVariance: $gallaVariance, ')
          ..write('auditStatus: $auditStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactsTable extends Contacts
    with TableInfo<$ContactsTable, ContactEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _contactTypeMeta =
      const VerificationMeta('contactType');
  @override
  late final GeneratedColumn<String> contactType = GeneratedColumn<String>(
      'contact_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('CUSTOMER'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, phone, contactType, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contacts';
  @override
  VerificationContext validateIntegrity(Insertable<ContactEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('contact_type')) {
      context.handle(
          _contactTypeMeta,
          contactType.isAcceptableOrUnknown(
              data['contact_type']!, _contactTypeMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContactEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      contactType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_type'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ContactsTable createAlias(String alias) {
    return $ContactsTable(attachedDatabase, alias);
  }
}

class ContactEntry extends DataClass implements Insertable<ContactEntry> {
  final String id;
  final String name;
  final String? phone;
  final String contactType;
  final DateTime createdAt;
  const ContactEntry(
      {required this.id,
      required this.name,
      this.phone,
      required this.contactType,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['contact_type'] = Variable<String>(contactType);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ContactsCompanion toCompanion(bool nullToAbsent) {
    return ContactsCompanion(
      id: Value(id),
      name: Value(name),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      contactType: Value(contactType),
      createdAt: Value(createdAt),
    );
  }

  factory ContactEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactEntry(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      contactType: serializer.fromJson<String>(json['contactType']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'contactType': serializer.toJson<String>(contactType),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ContactEntry copyWith(
          {String? id,
          String? name,
          Value<String?> phone = const Value.absent(),
          String? contactType,
          DateTime? createdAt}) =>
      ContactEntry(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone.present ? phone.value : this.phone,
        contactType: contactType ?? this.contactType,
        createdAt: createdAt ?? this.createdAt,
      );
  ContactEntry copyWithCompanion(ContactsCompanion data) {
    return ContactEntry(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      contactType:
          data.contactType.present ? data.contactType.value : this.contactType,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactEntry(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('contactType: $contactType, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, phone, contactType, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactEntry &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.contactType == this.contactType &&
          other.createdAt == this.createdAt);
}

class ContactsCompanion extends UpdateCompanion<ContactEntry> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<String> contactType;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ContactsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.contactType = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactsCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.contactType = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name);
  static Insertable<ContactEntry> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? contactType,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (contactType != null) 'contact_type': contactType,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? phone,
      Value<String>? contactType,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return ContactsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      contactType: contactType ?? this.contactType,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (contactType.present) {
      map['contact_type'] = Variable<String>(contactType.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('contactType: $contactType, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BusinessContactLedgersTable extends BusinessContactLedgers
    with TableInfo<$BusinessContactLedgersTable, BusinessContactLedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessContactLedgersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES businesses (id)'));
  static const VerificationMeta _contactIdMeta =
      const VerificationMeta('contactId');
  @override
  late final GeneratedColumn<String> contactId = GeneratedColumn<String>(
      'contact_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES contacts (id)'));
  static const VerificationMeta _currentBalanceMeta =
      const VerificationMeta('currentBalance');
  @override
  late final GeneratedColumn<double> currentBalance = GeneratedColumn<double>(
      'current_balance', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _creditLimitMeta =
      const VerificationMeta('creditLimit');
  @override
  late final GeneratedColumn<double> creditLimit = GeneratedColumn<double>(
      'credit_limit', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(5000.0));
  static const VerificationMeta _lastTxDateMeta =
      const VerificationMeta('lastTxDate');
  @override
  late final GeneratedColumn<DateTime> lastTxDate = GeneratedColumn<DateTime>(
      'last_tx_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, businessId, contactId, currentBalance, creditLimit, lastTxDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'business_contact_ledgers';
  @override
  VerificationContext validateIntegrity(
      Insertable<BusinessContactLedgerEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('contact_id')) {
      context.handle(_contactIdMeta,
          contactId.isAcceptableOrUnknown(data['contact_id']!, _contactIdMeta));
    } else if (isInserting) {
      context.missing(_contactIdMeta);
    }
    if (data.containsKey('current_balance')) {
      context.handle(
          _currentBalanceMeta,
          currentBalance.isAcceptableOrUnknown(
              data['current_balance']!, _currentBalanceMeta));
    }
    if (data.containsKey('credit_limit')) {
      context.handle(
          _creditLimitMeta,
          creditLimit.isAcceptableOrUnknown(
              data['credit_limit']!, _creditLimitMeta));
    }
    if (data.containsKey('last_tx_date')) {
      context.handle(
          _lastTxDateMeta,
          lastTxDate.isAcceptableOrUnknown(
              data['last_tx_date']!, _lastTxDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {businessId, contactId},
      ];
  @override
  BusinessContactLedgerEntry map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessContactLedgerEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      contactId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_id'])!,
      currentBalance: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}current_balance'])!,
      creditLimit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}credit_limit'])!,
      lastTxDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_tx_date']),
    );
  }

  @override
  $BusinessContactLedgersTable createAlias(String alias) {
    return $BusinessContactLedgersTable(attachedDatabase, alias);
  }
}

class BusinessContactLedgerEntry extends DataClass
    implements Insertable<BusinessContactLedgerEntry> {
  final String id;
  final String businessId;
  final String contactId;
  final double currentBalance;
  final double creditLimit;
  final DateTime? lastTxDate;
  const BusinessContactLedgerEntry(
      {required this.id,
      required this.businessId,
      required this.contactId,
      required this.currentBalance,
      required this.creditLimit,
      this.lastTxDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['contact_id'] = Variable<String>(contactId);
    map['current_balance'] = Variable<double>(currentBalance);
    map['credit_limit'] = Variable<double>(creditLimit);
    if (!nullToAbsent || lastTxDate != null) {
      map['last_tx_date'] = Variable<DateTime>(lastTxDate);
    }
    return map;
  }

  BusinessContactLedgersCompanion toCompanion(bool nullToAbsent) {
    return BusinessContactLedgersCompanion(
      id: Value(id),
      businessId: Value(businessId),
      contactId: Value(contactId),
      currentBalance: Value(currentBalance),
      creditLimit: Value(creditLimit),
      lastTxDate: lastTxDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastTxDate),
    );
  }

  factory BusinessContactLedgerEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessContactLedgerEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      contactId: serializer.fromJson<String>(json['contactId']),
      currentBalance: serializer.fromJson<double>(json['currentBalance']),
      creditLimit: serializer.fromJson<double>(json['creditLimit']),
      lastTxDate: serializer.fromJson<DateTime?>(json['lastTxDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'contactId': serializer.toJson<String>(contactId),
      'currentBalance': serializer.toJson<double>(currentBalance),
      'creditLimit': serializer.toJson<double>(creditLimit),
      'lastTxDate': serializer.toJson<DateTime?>(lastTxDate),
    };
  }

  BusinessContactLedgerEntry copyWith(
          {String? id,
          String? businessId,
          String? contactId,
          double? currentBalance,
          double? creditLimit,
          Value<DateTime?> lastTxDate = const Value.absent()}) =>
      BusinessContactLedgerEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        contactId: contactId ?? this.contactId,
        currentBalance: currentBalance ?? this.currentBalance,
        creditLimit: creditLimit ?? this.creditLimit,
        lastTxDate: lastTxDate.present ? lastTxDate.value : this.lastTxDate,
      );
  BusinessContactLedgerEntry copyWithCompanion(
      BusinessContactLedgersCompanion data) {
    return BusinessContactLedgerEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      contactId: data.contactId.present ? data.contactId.value : this.contactId,
      currentBalance: data.currentBalance.present
          ? data.currentBalance.value
          : this.currentBalance,
      creditLimit:
          data.creditLimit.present ? data.creditLimit.value : this.creditLimit,
      lastTxDate:
          data.lastTxDate.present ? data.lastTxDate.value : this.lastTxDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessContactLedgerEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('contactId: $contactId, ')
          ..write('currentBalance: $currentBalance, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('lastTxDate: $lastTxDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, businessId, contactId, currentBalance, creditLimit, lastTxDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessContactLedgerEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.contactId == this.contactId &&
          other.currentBalance == this.currentBalance &&
          other.creditLimit == this.creditLimit &&
          other.lastTxDate == this.lastTxDate);
}

class BusinessContactLedgersCompanion
    extends UpdateCompanion<BusinessContactLedgerEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> contactId;
  final Value<double> currentBalance;
  final Value<double> creditLimit;
  final Value<DateTime?> lastTxDate;
  final Value<int> rowid;
  const BusinessContactLedgersCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.contactId = const Value.absent(),
    this.currentBalance = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.lastTxDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BusinessContactLedgersCompanion.insert({
    required String id,
    required String businessId,
    required String contactId,
    this.currentBalance = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.lastTxDate = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        contactId = Value(contactId);
  static Insertable<BusinessContactLedgerEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? contactId,
    Expression<double>? currentBalance,
    Expression<double>? creditLimit,
    Expression<DateTime>? lastTxDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (contactId != null) 'contact_id': contactId,
      if (currentBalance != null) 'current_balance': currentBalance,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (lastTxDate != null) 'last_tx_date': lastTxDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BusinessContactLedgersCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? contactId,
      Value<double>? currentBalance,
      Value<double>? creditLimit,
      Value<DateTime?>? lastTxDate,
      Value<int>? rowid}) {
    return BusinessContactLedgersCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      contactId: contactId ?? this.contactId,
      currentBalance: currentBalance ?? this.currentBalance,
      creditLimit: creditLimit ?? this.creditLimit,
      lastTxDate: lastTxDate ?? this.lastTxDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (contactId.present) {
      map['contact_id'] = Variable<String>(contactId.value);
    }
    if (currentBalance.present) {
      map['current_balance'] = Variable<double>(currentBalance.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<double>(creditLimit.value);
    }
    if (lastTxDate.present) {
      map['last_tx_date'] = Variable<DateTime>(lastTxDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusinessContactLedgersCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('contactId: $contactId, ')
          ..write('currentBalance: $currentBalance, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('lastTxDate: $lastTxDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerTransactionsTable extends LedgerTransactions
    with TableInfo<$LedgerTransactionsTable, LedgerTransactionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<String> ledgerId = GeneratedColumn<String>(
      'ledger_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES business_contact_ledgers (id)'));
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES businesses (id)'));
  static const VerificationMeta _contactIdMeta =
      const VerificationMeta('contactId');
  @override
  late final GeneratedColumn<String> contactId = GeneratedColumn<String>(
      'contact_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES contacts (id)'));
  static const VerificationMeta _txTypeMeta = const VerificationMeta('txType');
  @override
  late final GeneratedColumn<String> txType = GeneratedColumn<String>(
      'tx_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, ledgerId, businessId, contactId, txType, amount, notes, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_transactions';
  @override
  VerificationContext validateIntegrity(
      Insertable<LedgerTransactionEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('contact_id')) {
      context.handle(_contactIdMeta,
          contactId.isAcceptableOrUnknown(data['contact_id']!, _contactIdMeta));
    } else if (isInserting) {
      context.missing(_contactIdMeta);
    }
    if (data.containsKey('tx_type')) {
      context.handle(_txTypeMeta,
          txType.isAcceptableOrUnknown(data['tx_type']!, _txTypeMeta));
    } else if (isInserting) {
      context.missing(_txTypeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerTransactionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerTransactionEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ledger_id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      contactId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_id'])!,
      txType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tx_type'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $LedgerTransactionsTable createAlias(String alias) {
    return $LedgerTransactionsTable(attachedDatabase, alias);
  }
}

class LedgerTransactionEntry extends DataClass
    implements Insertable<LedgerTransactionEntry> {
  final String id;
  final String ledgerId;
  final String businessId;
  final String contactId;
  final String txType;
  final double amount;
  final String? notes;
  final DateTime createdAt;
  const LedgerTransactionEntry(
      {required this.id,
      required this.ledgerId,
      required this.businessId,
      required this.contactId,
      required this.txType,
      required this.amount,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ledger_id'] = Variable<String>(ledgerId);
    map['business_id'] = Variable<String>(businessId);
    map['contact_id'] = Variable<String>(contactId);
    map['tx_type'] = Variable<String>(txType);
    map['amount'] = Variable<double>(amount);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LedgerTransactionsCompanion toCompanion(bool nullToAbsent) {
    return LedgerTransactionsCompanion(
      id: Value(id),
      ledgerId: Value(ledgerId),
      businessId: Value(businessId),
      contactId: Value(contactId),
      txType: Value(txType),
      amount: Value(amount),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory LedgerTransactionEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerTransactionEntry(
      id: serializer.fromJson<String>(json['id']),
      ledgerId: serializer.fromJson<String>(json['ledgerId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      contactId: serializer.fromJson<String>(json['contactId']),
      txType: serializer.fromJson<String>(json['txType']),
      amount: serializer.fromJson<double>(json['amount']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ledgerId': serializer.toJson<String>(ledgerId),
      'businessId': serializer.toJson<String>(businessId),
      'contactId': serializer.toJson<String>(contactId),
      'txType': serializer.toJson<String>(txType),
      'amount': serializer.toJson<double>(amount),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LedgerTransactionEntry copyWith(
          {String? id,
          String? ledgerId,
          String? businessId,
          String? contactId,
          String? txType,
          double? amount,
          Value<String?> notes = const Value.absent(),
          DateTime? createdAt}) =>
      LedgerTransactionEntry(
        id: id ?? this.id,
        ledgerId: ledgerId ?? this.ledgerId,
        businessId: businessId ?? this.businessId,
        contactId: contactId ?? this.contactId,
        txType: txType ?? this.txType,
        amount: amount ?? this.amount,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  LedgerTransactionEntry copyWithCompanion(LedgerTransactionsCompanion data) {
    return LedgerTransactionEntry(
      id: data.id.present ? data.id.value : this.id,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      contactId: data.contactId.present ? data.contactId.value : this.contactId,
      txType: data.txType.present ? data.txType.value : this.txType,
      amount: data.amount.present ? data.amount.value : this.amount,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerTransactionEntry(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('businessId: $businessId, ')
          ..write('contactId: $contactId, ')
          ..write('txType: $txType, ')
          ..write('amount: $amount, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, ledgerId, businessId, contactId, txType, amount, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerTransactionEntry &&
          other.id == this.id &&
          other.ledgerId == this.ledgerId &&
          other.businessId == this.businessId &&
          other.contactId == this.contactId &&
          other.txType == this.txType &&
          other.amount == this.amount &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class LedgerTransactionsCompanion
    extends UpdateCompanion<LedgerTransactionEntry> {
  final Value<String> id;
  final Value<String> ledgerId;
  final Value<String> businessId;
  final Value<String> contactId;
  final Value<String> txType;
  final Value<double> amount;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const LedgerTransactionsCompanion({
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.contactId = const Value.absent(),
    this.txType = const Value.absent(),
    this.amount = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerTransactionsCompanion.insert({
    required String id,
    required String ledgerId,
    required String businessId,
    required String contactId,
    required String txType,
    required double amount,
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        ledgerId = Value(ledgerId),
        businessId = Value(businessId),
        contactId = Value(contactId),
        txType = Value(txType),
        amount = Value(amount);
  static Insertable<LedgerTransactionEntry> custom({
    Expression<String>? id,
    Expression<String>? ledgerId,
    Expression<String>? businessId,
    Expression<String>? contactId,
    Expression<String>? txType,
    Expression<double>? amount,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (businessId != null) 'business_id': businessId,
      if (contactId != null) 'contact_id': contactId,
      if (txType != null) 'tx_type': txType,
      if (amount != null) 'amount': amount,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerTransactionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? ledgerId,
      Value<String>? businessId,
      Value<String>? contactId,
      Value<String>? txType,
      Value<double>? amount,
      Value<String?>? notes,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return LedgerTransactionsCompanion(
      id: id ?? this.id,
      ledgerId: ledgerId ?? this.ledgerId,
      businessId: businessId ?? this.businessId,
      contactId: contactId ?? this.contactId,
      txType: txType ?? this.txType,
      amount: amount ?? this.amount,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<String>(ledgerId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (contactId.present) {
      map['contact_id'] = Variable<String>(contactId.value);
    }
    if (txType.present) {
      map['tx_type'] = Variable<String>(txType.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('businessId: $businessId, ')
          ..write('contactId: $contactId, ')
          ..write('txType: $txType, ')
          ..write('amount: $amount, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChaiMenuItemsTable extends ChaiMenuItems
    with TableInfo<$ChaiMenuItemsTable, ChaiMenuItemEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaiMenuItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _urduNameMeta =
      const VerificationMeta('urduName');
  @override
  late final GeneratedColumn<String> urduName = GeneratedColumn<String>(
      'urdu_name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _itemTypeMeta =
      const VerificationMeta('itemType');
  @override
  late final GeneratedColumn<String> itemType = GeneratedColumn<String>(
      'item_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _salePriceMeta =
      const VerificationMeta('salePrice');
  @override
  late final GeneratedColumn<double> salePrice = GeneratedColumn<double>(
      'sale_price', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _vendorCostPriceMeta =
      const VerificationMeta('vendorCostPrice');
  @override
  late final GeneratedColumn<double> vendorCostPrice = GeneratedColumn<double>(
      'vendor_cost_price', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _vendorNameMeta =
      const VerificationMeta('vendorName');
  @override
  late final GeneratedColumn<String> vendorName = GeneratedColumn<String>(
      'vendor_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        name,
        urduName,
        category,
        itemType,
        salePrice,
        vendorCostPrice,
        vendorName,
        isActive,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chai_menu_items';
  @override
  VerificationContext validateIntegrity(Insertable<ChaiMenuItemEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('urdu_name')) {
      context.handle(_urduNameMeta,
          urduName.isAcceptableOrUnknown(data['urdu_name']!, _urduNameMeta));
    } else if (isInserting) {
      context.missing(_urduNameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('item_type')) {
      context.handle(_itemTypeMeta,
          itemType.isAcceptableOrUnknown(data['item_type']!, _itemTypeMeta));
    } else if (isInserting) {
      context.missing(_itemTypeMeta);
    }
    if (data.containsKey('sale_price')) {
      context.handle(_salePriceMeta,
          salePrice.isAcceptableOrUnknown(data['sale_price']!, _salePriceMeta));
    } else if (isInserting) {
      context.missing(_salePriceMeta);
    }
    if (data.containsKey('vendor_cost_price')) {
      context.handle(
          _vendorCostPriceMeta,
          vendorCostPrice.isAcceptableOrUnknown(
              data['vendor_cost_price']!, _vendorCostPriceMeta));
    }
    if (data.containsKey('vendor_name')) {
      context.handle(
          _vendorNameMeta,
          vendorName.isAcceptableOrUnknown(
              data['vendor_name']!, _vendorNameMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChaiMenuItemEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChaiMenuItemEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      urduName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}urdu_name'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      itemType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}item_type'])!,
      salePrice: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}sale_price'])!,
      vendorCostPrice: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}vendor_cost_price'])!,
      vendorName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vendor_name']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ChaiMenuItemsTable createAlias(String alias) {
    return $ChaiMenuItemsTable(attachedDatabase, alias);
  }
}

class ChaiMenuItemEntry extends DataClass
    implements Insertable<ChaiMenuItemEntry> {
  final String id;
  final String businessId;
  final String name;
  final String urduName;
  final String category;
  final String itemType;
  final double salePrice;
  final double vendorCostPrice;
  final String? vendorName;
  final bool isActive;
  final DateTime createdAt;
  const ChaiMenuItemEntry(
      {required this.id,
      required this.businessId,
      required this.name,
      required this.urduName,
      required this.category,
      required this.itemType,
      required this.salePrice,
      required this.vendorCostPrice,
      this.vendorName,
      required this.isActive,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['name'] = Variable<String>(name);
    map['urdu_name'] = Variable<String>(urduName);
    map['category'] = Variable<String>(category);
    map['item_type'] = Variable<String>(itemType);
    map['sale_price'] = Variable<double>(salePrice);
    map['vendor_cost_price'] = Variable<double>(vendorCostPrice);
    if (!nullToAbsent || vendorName != null) {
      map['vendor_name'] = Variable<String>(vendorName);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChaiMenuItemsCompanion toCompanion(bool nullToAbsent) {
    return ChaiMenuItemsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      name: Value(name),
      urduName: Value(urduName),
      category: Value(category),
      itemType: Value(itemType),
      salePrice: Value(salePrice),
      vendorCostPrice: Value(vendorCostPrice),
      vendorName: vendorName == null && nullToAbsent
          ? const Value.absent()
          : Value(vendorName),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory ChaiMenuItemEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChaiMenuItemEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      urduName: serializer.fromJson<String>(json['urduName']),
      category: serializer.fromJson<String>(json['category']),
      itemType: serializer.fromJson<String>(json['itemType']),
      salePrice: serializer.fromJson<double>(json['salePrice']),
      vendorCostPrice: serializer.fromJson<double>(json['vendorCostPrice']),
      vendorName: serializer.fromJson<String?>(json['vendorName']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'name': serializer.toJson<String>(name),
      'urduName': serializer.toJson<String>(urduName),
      'category': serializer.toJson<String>(category),
      'itemType': serializer.toJson<String>(itemType),
      'salePrice': serializer.toJson<double>(salePrice),
      'vendorCostPrice': serializer.toJson<double>(vendorCostPrice),
      'vendorName': serializer.toJson<String?>(vendorName),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChaiMenuItemEntry copyWith(
          {String? id,
          String? businessId,
          String? name,
          String? urduName,
          String? category,
          String? itemType,
          double? salePrice,
          double? vendorCostPrice,
          Value<String?> vendorName = const Value.absent(),
          bool? isActive,
          DateTime? createdAt}) =>
      ChaiMenuItemEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        name: name ?? this.name,
        urduName: urduName ?? this.urduName,
        category: category ?? this.category,
        itemType: itemType ?? this.itemType,
        salePrice: salePrice ?? this.salePrice,
        vendorCostPrice: vendorCostPrice ?? this.vendorCostPrice,
        vendorName: vendorName.present ? vendorName.value : this.vendorName,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
      );
  ChaiMenuItemEntry copyWithCompanion(ChaiMenuItemsCompanion data) {
    return ChaiMenuItemEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      urduName: data.urduName.present ? data.urduName.value : this.urduName,
      category: data.category.present ? data.category.value : this.category,
      itemType: data.itemType.present ? data.itemType.value : this.itemType,
      salePrice: data.salePrice.present ? data.salePrice.value : this.salePrice,
      vendorCostPrice: data.vendorCostPrice.present
          ? data.vendorCostPrice.value
          : this.vendorCostPrice,
      vendorName:
          data.vendorName.present ? data.vendorName.value : this.vendorName,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChaiMenuItemEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('urduName: $urduName, ')
          ..write('category: $category, ')
          ..write('itemType: $itemType, ')
          ..write('salePrice: $salePrice, ')
          ..write('vendorCostPrice: $vendorCostPrice, ')
          ..write('vendorName: $vendorName, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessId, name, urduName, category,
      itemType, salePrice, vendorCostPrice, vendorName, isActive, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChaiMenuItemEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.urduName == this.urduName &&
          other.category == this.category &&
          other.itemType == this.itemType &&
          other.salePrice == this.salePrice &&
          other.vendorCostPrice == this.vendorCostPrice &&
          other.vendorName == this.vendorName &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class ChaiMenuItemsCompanion extends UpdateCompanion<ChaiMenuItemEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> name;
  final Value<String> urduName;
  final Value<String> category;
  final Value<String> itemType;
  final Value<double> salePrice;
  final Value<double> vendorCostPrice;
  final Value<String?> vendorName;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ChaiMenuItemsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.urduName = const Value.absent(),
    this.category = const Value.absent(),
    this.itemType = const Value.absent(),
    this.salePrice = const Value.absent(),
    this.vendorCostPrice = const Value.absent(),
    this.vendorName = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChaiMenuItemsCompanion.insert({
    required String id,
    required String businessId,
    required String name,
    required String urduName,
    required String category,
    required String itemType,
    required double salePrice,
    this.vendorCostPrice = const Value.absent(),
    this.vendorName = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        name = Value(name),
        urduName = Value(urduName),
        category = Value(category),
        itemType = Value(itemType),
        salePrice = Value(salePrice);
  static Insertable<ChaiMenuItemEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<String>? urduName,
    Expression<String>? category,
    Expression<String>? itemType,
    Expression<double>? salePrice,
    Expression<double>? vendorCostPrice,
    Expression<String>? vendorName,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (name != null) 'name': name,
      if (urduName != null) 'urdu_name': urduName,
      if (category != null) 'category': category,
      if (itemType != null) 'item_type': itemType,
      if (salePrice != null) 'sale_price': salePrice,
      if (vendorCostPrice != null) 'vendor_cost_price': vendorCostPrice,
      if (vendorName != null) 'vendor_name': vendorName,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChaiMenuItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? name,
      Value<String>? urduName,
      Value<String>? category,
      Value<String>? itemType,
      Value<double>? salePrice,
      Value<double>? vendorCostPrice,
      Value<String?>? vendorName,
      Value<bool>? isActive,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return ChaiMenuItemsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      urduName: urduName ?? this.urduName,
      category: category ?? this.category,
      itemType: itemType ?? this.itemType,
      salePrice: salePrice ?? this.salePrice,
      vendorCostPrice: vendorCostPrice ?? this.vendorCostPrice,
      vendorName: vendorName ?? this.vendorName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (urduName.present) {
      map['urdu_name'] = Variable<String>(urduName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (itemType.present) {
      map['item_type'] = Variable<String>(itemType.value);
    }
    if (salePrice.present) {
      map['sale_price'] = Variable<double>(salePrice.value);
    }
    if (vendorCostPrice.present) {
      map['vendor_cost_price'] = Variable<double>(vendorCostPrice.value);
    }
    if (vendorName.present) {
      map['vendor_name'] = Variable<String>(vendorName.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaiMenuItemsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('urduName: $urduName, ')
          ..write('category: $category, ')
          ..write('itemType: $itemType, ')
          ..write('salePrice: $salePrice, ')
          ..write('vendorCostPrice: $vendorCostPrice, ')
          ..write('vendorName: $vendorName, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MilkLedgerEntriesTable extends MilkLedgerEntries
    with TableInfo<$MilkLedgerEntriesTable, MilkLedgerEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MilkLedgerEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entryDateMeta =
      const VerificationMeta('entryDate');
  @override
  late final GeneratedColumn<DateTime> entryDate = GeneratedColumn<DateTime>(
      'entry_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _morningMilkInLitersMeta =
      const VerificationMeta('morningMilkInLiters');
  @override
  late final GeneratedColumn<double> morningMilkInLiters =
      GeneratedColumn<double>('morning_milk_in_liters', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _morningMilkCostMeta =
      const VerificationMeta('morningMilkCost');
  @override
  late final GeneratedColumn<double> morningMilkCost = GeneratedColumn<double>(
      'morning_milk_cost', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _eveningMilkLeftLitersMeta =
      const VerificationMeta('eveningMilkLeftLiters');
  @override
  late final GeneratedColumn<double> eveningMilkLeftLiters =
      GeneratedColumn<double>('evening_milk_left_liters', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _consumedLitersMeta =
      const VerificationMeta('consumedLiters');
  @override
  late final GeneratedColumn<double> consumedLiters = GeneratedColumn<double>(
      'consumed_liters', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _actualMilkCostMeta =
      const VerificationMeta('actualMilkCost');
  @override
  late final GeneratedColumn<double> actualMilkCost = GeneratedColumn<double>(
      'actual_milk_cost', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _estimatedCupsMeta =
      const VerificationMeta('estimatedCups');
  @override
  late final GeneratedColumn<int> estimatedCups = GeneratedColumn<int>(
      'estimated_cups', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _spoilageLitersMeta =
      const VerificationMeta('spoilageLiters');
  @override
  late final GeneratedColumn<double> spoilageLiters = GeneratedColumn<double>(
      'spoilage_liters', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        entryDate,
        morningMilkInLiters,
        morningMilkCost,
        eveningMilkLeftLiters,
        consumedLiters,
        actualMilkCost,
        estimatedCups,
        spoilageLiters,
        notes,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'milk_ledger_entries';
  @override
  VerificationContext validateIntegrity(Insertable<MilkLedgerEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('entry_date')) {
      context.handle(_entryDateMeta,
          entryDate.isAcceptableOrUnknown(data['entry_date']!, _entryDateMeta));
    } else if (isInserting) {
      context.missing(_entryDateMeta);
    }
    if (data.containsKey('morning_milk_in_liters')) {
      context.handle(
          _morningMilkInLitersMeta,
          morningMilkInLiters.isAcceptableOrUnknown(
              data['morning_milk_in_liters']!, _morningMilkInLitersMeta));
    } else if (isInserting) {
      context.missing(_morningMilkInLitersMeta);
    }
    if (data.containsKey('morning_milk_cost')) {
      context.handle(
          _morningMilkCostMeta,
          morningMilkCost.isAcceptableOrUnknown(
              data['morning_milk_cost']!, _morningMilkCostMeta));
    } else if (isInserting) {
      context.missing(_morningMilkCostMeta);
    }
    if (data.containsKey('evening_milk_left_liters')) {
      context.handle(
          _eveningMilkLeftLitersMeta,
          eveningMilkLeftLiters.isAcceptableOrUnknown(
              data['evening_milk_left_liters']!, _eveningMilkLeftLitersMeta));
    }
    if (data.containsKey('consumed_liters')) {
      context.handle(
          _consumedLitersMeta,
          consumedLiters.isAcceptableOrUnknown(
              data['consumed_liters']!, _consumedLitersMeta));
    }
    if (data.containsKey('actual_milk_cost')) {
      context.handle(
          _actualMilkCostMeta,
          actualMilkCost.isAcceptableOrUnknown(
              data['actual_milk_cost']!, _actualMilkCostMeta));
    }
    if (data.containsKey('estimated_cups')) {
      context.handle(
          _estimatedCupsMeta,
          estimatedCups.isAcceptableOrUnknown(
              data['estimated_cups']!, _estimatedCupsMeta));
    }
    if (data.containsKey('spoilage_liters')) {
      context.handle(
          _spoilageLitersMeta,
          spoilageLiters.isAcceptableOrUnknown(
              data['spoilage_liters']!, _spoilageLitersMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MilkLedgerEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MilkLedgerEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      entryDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}entry_date'])!,
      morningMilkInLiters: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}morning_milk_in_liters'])!,
      morningMilkCost: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}morning_milk_cost'])!,
      eveningMilkLeftLiters: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}evening_milk_left_liters'])!,
      consumedLiters: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}consumed_liters'])!,
      actualMilkCost: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}actual_milk_cost'])!,
      estimatedCups: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}estimated_cups'])!,
      spoilageLiters: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}spoilage_liters'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $MilkLedgerEntriesTable createAlias(String alias) {
    return $MilkLedgerEntriesTable(attachedDatabase, alias);
  }
}

class MilkLedgerEntry extends DataClass implements Insertable<MilkLedgerEntry> {
  final String id;
  final String businessId;
  final DateTime entryDate;
  final double morningMilkInLiters;
  final double morningMilkCost;
  final double eveningMilkLeftLiters;
  final double consumedLiters;
  final double actualMilkCost;
  final int estimatedCups;
  final double spoilageLiters;
  final String? notes;
  final DateTime createdAt;
  const MilkLedgerEntry(
      {required this.id,
      required this.businessId,
      required this.entryDate,
      required this.morningMilkInLiters,
      required this.morningMilkCost,
      required this.eveningMilkLeftLiters,
      required this.consumedLiters,
      required this.actualMilkCost,
      required this.estimatedCups,
      required this.spoilageLiters,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['entry_date'] = Variable<DateTime>(entryDate);
    map['morning_milk_in_liters'] = Variable<double>(morningMilkInLiters);
    map['morning_milk_cost'] = Variable<double>(morningMilkCost);
    map['evening_milk_left_liters'] = Variable<double>(eveningMilkLeftLiters);
    map['consumed_liters'] = Variable<double>(consumedLiters);
    map['actual_milk_cost'] = Variable<double>(actualMilkCost);
    map['estimated_cups'] = Variable<int>(estimatedCups);
    map['spoilage_liters'] = Variable<double>(spoilageLiters);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MilkLedgerEntriesCompanion toCompanion(bool nullToAbsent) {
    return MilkLedgerEntriesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      entryDate: Value(entryDate),
      morningMilkInLiters: Value(morningMilkInLiters),
      morningMilkCost: Value(morningMilkCost),
      eveningMilkLeftLiters: Value(eveningMilkLeftLiters),
      consumedLiters: Value(consumedLiters),
      actualMilkCost: Value(actualMilkCost),
      estimatedCups: Value(estimatedCups),
      spoilageLiters: Value(spoilageLiters),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory MilkLedgerEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MilkLedgerEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      entryDate: serializer.fromJson<DateTime>(json['entryDate']),
      morningMilkInLiters:
          serializer.fromJson<double>(json['morningMilkInLiters']),
      morningMilkCost: serializer.fromJson<double>(json['morningMilkCost']),
      eveningMilkLeftLiters:
          serializer.fromJson<double>(json['eveningMilkLeftLiters']),
      consumedLiters: serializer.fromJson<double>(json['consumedLiters']),
      actualMilkCost: serializer.fromJson<double>(json['actualMilkCost']),
      estimatedCups: serializer.fromJson<int>(json['estimatedCups']),
      spoilageLiters: serializer.fromJson<double>(json['spoilageLiters']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'entryDate': serializer.toJson<DateTime>(entryDate),
      'morningMilkInLiters': serializer.toJson<double>(morningMilkInLiters),
      'morningMilkCost': serializer.toJson<double>(morningMilkCost),
      'eveningMilkLeftLiters': serializer.toJson<double>(eveningMilkLeftLiters),
      'consumedLiters': serializer.toJson<double>(consumedLiters),
      'actualMilkCost': serializer.toJson<double>(actualMilkCost),
      'estimatedCups': serializer.toJson<int>(estimatedCups),
      'spoilageLiters': serializer.toJson<double>(spoilageLiters),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MilkLedgerEntry copyWith(
          {String? id,
          String? businessId,
          DateTime? entryDate,
          double? morningMilkInLiters,
          double? morningMilkCost,
          double? eveningMilkLeftLiters,
          double? consumedLiters,
          double? actualMilkCost,
          int? estimatedCups,
          double? spoilageLiters,
          Value<String?> notes = const Value.absent(),
          DateTime? createdAt}) =>
      MilkLedgerEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        entryDate: entryDate ?? this.entryDate,
        morningMilkInLiters: morningMilkInLiters ?? this.morningMilkInLiters,
        morningMilkCost: morningMilkCost ?? this.morningMilkCost,
        eveningMilkLeftLiters:
            eveningMilkLeftLiters ?? this.eveningMilkLeftLiters,
        consumedLiters: consumedLiters ?? this.consumedLiters,
        actualMilkCost: actualMilkCost ?? this.actualMilkCost,
        estimatedCups: estimatedCups ?? this.estimatedCups,
        spoilageLiters: spoilageLiters ?? this.spoilageLiters,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  MilkLedgerEntry copyWithCompanion(MilkLedgerEntriesCompanion data) {
    return MilkLedgerEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      entryDate: data.entryDate.present ? data.entryDate.value : this.entryDate,
      morningMilkInLiters: data.morningMilkInLiters.present
          ? data.morningMilkInLiters.value
          : this.morningMilkInLiters,
      morningMilkCost: data.morningMilkCost.present
          ? data.morningMilkCost.value
          : this.morningMilkCost,
      eveningMilkLeftLiters: data.eveningMilkLeftLiters.present
          ? data.eveningMilkLeftLiters.value
          : this.eveningMilkLeftLiters,
      consumedLiters: data.consumedLiters.present
          ? data.consumedLiters.value
          : this.consumedLiters,
      actualMilkCost: data.actualMilkCost.present
          ? data.actualMilkCost.value
          : this.actualMilkCost,
      estimatedCups: data.estimatedCups.present
          ? data.estimatedCups.value
          : this.estimatedCups,
      spoilageLiters: data.spoilageLiters.present
          ? data.spoilageLiters.value
          : this.spoilageLiters,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MilkLedgerEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('entryDate: $entryDate, ')
          ..write('morningMilkInLiters: $morningMilkInLiters, ')
          ..write('morningMilkCost: $morningMilkCost, ')
          ..write('eveningMilkLeftLiters: $eveningMilkLeftLiters, ')
          ..write('consumedLiters: $consumedLiters, ')
          ..write('actualMilkCost: $actualMilkCost, ')
          ..write('estimatedCups: $estimatedCups, ')
          ..write('spoilageLiters: $spoilageLiters, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      entryDate,
      morningMilkInLiters,
      morningMilkCost,
      eveningMilkLeftLiters,
      consumedLiters,
      actualMilkCost,
      estimatedCups,
      spoilageLiters,
      notes,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MilkLedgerEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.entryDate == this.entryDate &&
          other.morningMilkInLiters == this.morningMilkInLiters &&
          other.morningMilkCost == this.morningMilkCost &&
          other.eveningMilkLeftLiters == this.eveningMilkLeftLiters &&
          other.consumedLiters == this.consumedLiters &&
          other.actualMilkCost == this.actualMilkCost &&
          other.estimatedCups == this.estimatedCups &&
          other.spoilageLiters == this.spoilageLiters &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class MilkLedgerEntriesCompanion extends UpdateCompanion<MilkLedgerEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<DateTime> entryDate;
  final Value<double> morningMilkInLiters;
  final Value<double> morningMilkCost;
  final Value<double> eveningMilkLeftLiters;
  final Value<double> consumedLiters;
  final Value<double> actualMilkCost;
  final Value<int> estimatedCups;
  final Value<double> spoilageLiters;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MilkLedgerEntriesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.entryDate = const Value.absent(),
    this.morningMilkInLiters = const Value.absent(),
    this.morningMilkCost = const Value.absent(),
    this.eveningMilkLeftLiters = const Value.absent(),
    this.consumedLiters = const Value.absent(),
    this.actualMilkCost = const Value.absent(),
    this.estimatedCups = const Value.absent(),
    this.spoilageLiters = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MilkLedgerEntriesCompanion.insert({
    required String id,
    required String businessId,
    required DateTime entryDate,
    required double morningMilkInLiters,
    required double morningMilkCost,
    this.eveningMilkLeftLiters = const Value.absent(),
    this.consumedLiters = const Value.absent(),
    this.actualMilkCost = const Value.absent(),
    this.estimatedCups = const Value.absent(),
    this.spoilageLiters = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        entryDate = Value(entryDate),
        morningMilkInLiters = Value(morningMilkInLiters),
        morningMilkCost = Value(morningMilkCost);
  static Insertable<MilkLedgerEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<DateTime>? entryDate,
    Expression<double>? morningMilkInLiters,
    Expression<double>? morningMilkCost,
    Expression<double>? eveningMilkLeftLiters,
    Expression<double>? consumedLiters,
    Expression<double>? actualMilkCost,
    Expression<int>? estimatedCups,
    Expression<double>? spoilageLiters,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (entryDate != null) 'entry_date': entryDate,
      if (morningMilkInLiters != null)
        'morning_milk_in_liters': morningMilkInLiters,
      if (morningMilkCost != null) 'morning_milk_cost': morningMilkCost,
      if (eveningMilkLeftLiters != null)
        'evening_milk_left_liters': eveningMilkLeftLiters,
      if (consumedLiters != null) 'consumed_liters': consumedLiters,
      if (actualMilkCost != null) 'actual_milk_cost': actualMilkCost,
      if (estimatedCups != null) 'estimated_cups': estimatedCups,
      if (spoilageLiters != null) 'spoilage_liters': spoilageLiters,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MilkLedgerEntriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<DateTime>? entryDate,
      Value<double>? morningMilkInLiters,
      Value<double>? morningMilkCost,
      Value<double>? eveningMilkLeftLiters,
      Value<double>? consumedLiters,
      Value<double>? actualMilkCost,
      Value<int>? estimatedCups,
      Value<double>? spoilageLiters,
      Value<String?>? notes,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return MilkLedgerEntriesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      entryDate: entryDate ?? this.entryDate,
      morningMilkInLiters: morningMilkInLiters ?? this.morningMilkInLiters,
      morningMilkCost: morningMilkCost ?? this.morningMilkCost,
      eveningMilkLeftLiters:
          eveningMilkLeftLiters ?? this.eveningMilkLeftLiters,
      consumedLiters: consumedLiters ?? this.consumedLiters,
      actualMilkCost: actualMilkCost ?? this.actualMilkCost,
      estimatedCups: estimatedCups ?? this.estimatedCups,
      spoilageLiters: spoilageLiters ?? this.spoilageLiters,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (entryDate.present) {
      map['entry_date'] = Variable<DateTime>(entryDate.value);
    }
    if (morningMilkInLiters.present) {
      map['morning_milk_in_liters'] =
          Variable<double>(morningMilkInLiters.value);
    }
    if (morningMilkCost.present) {
      map['morning_milk_cost'] = Variable<double>(morningMilkCost.value);
    }
    if (eveningMilkLeftLiters.present) {
      map['evening_milk_left_liters'] =
          Variable<double>(eveningMilkLeftLiters.value);
    }
    if (consumedLiters.present) {
      map['consumed_liters'] = Variable<double>(consumedLiters.value);
    }
    if (actualMilkCost.present) {
      map['actual_milk_cost'] = Variable<double>(actualMilkCost.value);
    }
    if (estimatedCups.present) {
      map['estimated_cups'] = Variable<int>(estimatedCups.value);
    }
    if (spoilageLiters.present) {
      map['spoilage_liters'] = Variable<double>(spoilageLiters.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MilkLedgerEntriesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('entryDate: $entryDate, ')
          ..write('morningMilkInLiters: $morningMilkInLiters, ')
          ..write('morningMilkCost: $morningMilkCost, ')
          ..write('eveningMilkLeftLiters: $eveningMilkLeftLiters, ')
          ..write('consumedLiters: $consumedLiters, ')
          ..write('actualMilkCost: $actualMilkCost, ')
          ..write('estimatedCups: $estimatedCups, ')
          ..write('spoilageLiters: $spoilageLiters, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutsourcedRotiLedgerTable extends OutsourcedRotiLedger
    with TableInfo<$OutsourcedRotiLedgerTable, OutsourcedRotiEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutsourcedRotiLedgerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vendorIdMeta =
      const VerificationMeta('vendorId');
  @override
  late final GeneratedColumn<String> vendorId = GeneratedColumn<String>(
      'vendor_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _vendorNameMeta =
      const VerificationMeta('vendorName');
  @override
  late final GeneratedColumn<String> vendorName = GeneratedColumn<String>(
      'vendor_name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _itemNameMeta =
      const VerificationMeta('itemName');
  @override
  late final GeneratedColumn<String> itemName = GeneratedColumn<String>(
      'item_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('تندوری روٹی'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _tokensFetchedMeta =
      const VerificationMeta('tokensFetched');
  @override
  late final GeneratedColumn<int> tokensFetched = GeneratedColumn<int>(
      'tokens_fetched', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _unitRateMeta =
      const VerificationMeta('unitRate');
  @override
  late final GeneratedColumn<double> unitRate = GeneratedColumn<double>(
      'unit_rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _totalPayableMeta =
      const VerificationMeta('totalPayable');
  @override
  late final GeneratedColumn<double> totalPayable = GeneratedColumn<double>(
      'total_payable', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _isPaidMeta = const VerificationMeta('isPaid');
  @override
  late final GeneratedColumn<bool> isPaid = GeneratedColumn<bool>(
      'is_paid', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_paid" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
      'paid_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        vendorId,
        vendorName,
        itemName,
        date,
        tokensFetched,
        unitRate,
        totalPayable,
        isPaid,
        paidAt,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outsourced_roti_ledger';
  @override
  VerificationContext validateIntegrity(
      Insertable<OutsourcedRotiEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('vendor_id')) {
      context.handle(_vendorIdMeta,
          vendorId.isAcceptableOrUnknown(data['vendor_id']!, _vendorIdMeta));
    }
    if (data.containsKey('vendor_name')) {
      context.handle(
          _vendorNameMeta,
          vendorName.isAcceptableOrUnknown(
              data['vendor_name']!, _vendorNameMeta));
    } else if (isInserting) {
      context.missing(_vendorNameMeta);
    }
    if (data.containsKey('item_name')) {
      context.handle(_itemNameMeta,
          itemName.isAcceptableOrUnknown(data['item_name']!, _itemNameMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('tokens_fetched')) {
      context.handle(
          _tokensFetchedMeta,
          tokensFetched.isAcceptableOrUnknown(
              data['tokens_fetched']!, _tokensFetchedMeta));
    } else if (isInserting) {
      context.missing(_tokensFetchedMeta);
    }
    if (data.containsKey('unit_rate')) {
      context.handle(_unitRateMeta,
          unitRate.isAcceptableOrUnknown(data['unit_rate']!, _unitRateMeta));
    } else if (isInserting) {
      context.missing(_unitRateMeta);
    }
    if (data.containsKey('total_payable')) {
      context.handle(
          _totalPayableMeta,
          totalPayable.isAcceptableOrUnknown(
              data['total_payable']!, _totalPayableMeta));
    } else if (isInserting) {
      context.missing(_totalPayableMeta);
    }
    if (data.containsKey('is_paid')) {
      context.handle(_isPaidMeta,
          isPaid.isAcceptableOrUnknown(data['is_paid']!, _isPaidMeta));
    }
    if (data.containsKey('paid_at')) {
      context.handle(_paidAtMeta,
          paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutsourcedRotiEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutsourcedRotiEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      vendorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vendor_id']),
      vendorName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vendor_name'])!,
      itemName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}item_name'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      tokensFetched: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tokens_fetched'])!,
      unitRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}unit_rate'])!,
      totalPayable: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_payable'])!,
      isPaid: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_paid'])!,
      paidAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}paid_at']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $OutsourcedRotiLedgerTable createAlias(String alias) {
    return $OutsourcedRotiLedgerTable(attachedDatabase, alias);
  }
}

class OutsourcedRotiEntry extends DataClass
    implements Insertable<OutsourcedRotiEntry> {
  final String id;
  final String businessId;
  final String? vendorId;
  final String vendorName;
  final String itemName;
  final DateTime date;
  final int tokensFetched;
  final double unitRate;
  final double totalPayable;
  final bool isPaid;
  final DateTime? paidAt;
  final DateTime createdAt;
  const OutsourcedRotiEntry(
      {required this.id,
      required this.businessId,
      this.vendorId,
      required this.vendorName,
      required this.itemName,
      required this.date,
      required this.tokensFetched,
      required this.unitRate,
      required this.totalPayable,
      required this.isPaid,
      this.paidAt,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    if (!nullToAbsent || vendorId != null) {
      map['vendor_id'] = Variable<String>(vendorId);
    }
    map['vendor_name'] = Variable<String>(vendorName);
    map['item_name'] = Variable<String>(itemName);
    map['date'] = Variable<DateTime>(date);
    map['tokens_fetched'] = Variable<int>(tokensFetched);
    map['unit_rate'] = Variable<double>(unitRate);
    map['total_payable'] = Variable<double>(totalPayable);
    map['is_paid'] = Variable<bool>(isPaid);
    if (!nullToAbsent || paidAt != null) {
      map['paid_at'] = Variable<DateTime>(paidAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutsourcedRotiLedgerCompanion toCompanion(bool nullToAbsent) {
    return OutsourcedRotiLedgerCompanion(
      id: Value(id),
      businessId: Value(businessId),
      vendorId: vendorId == null && nullToAbsent
          ? const Value.absent()
          : Value(vendorId),
      vendorName: Value(vendorName),
      itemName: Value(itemName),
      date: Value(date),
      tokensFetched: Value(tokensFetched),
      unitRate: Value(unitRate),
      totalPayable: Value(totalPayable),
      isPaid: Value(isPaid),
      paidAt:
          paidAt == null && nullToAbsent ? const Value.absent() : Value(paidAt),
      createdAt: Value(createdAt),
    );
  }

  factory OutsourcedRotiEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutsourcedRotiEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      vendorId: serializer.fromJson<String?>(json['vendorId']),
      vendorName: serializer.fromJson<String>(json['vendorName']),
      itemName: serializer.fromJson<String>(json['itemName']),
      date: serializer.fromJson<DateTime>(json['date']),
      tokensFetched: serializer.fromJson<int>(json['tokensFetched']),
      unitRate: serializer.fromJson<double>(json['unitRate']),
      totalPayable: serializer.fromJson<double>(json['totalPayable']),
      isPaid: serializer.fromJson<bool>(json['isPaid']),
      paidAt: serializer.fromJson<DateTime?>(json['paidAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'vendorId': serializer.toJson<String?>(vendorId),
      'vendorName': serializer.toJson<String>(vendorName),
      'itemName': serializer.toJson<String>(itemName),
      'date': serializer.toJson<DateTime>(date),
      'tokensFetched': serializer.toJson<int>(tokensFetched),
      'unitRate': serializer.toJson<double>(unitRate),
      'totalPayable': serializer.toJson<double>(totalPayable),
      'isPaid': serializer.toJson<bool>(isPaid),
      'paidAt': serializer.toJson<DateTime?>(paidAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutsourcedRotiEntry copyWith(
          {String? id,
          String? businessId,
          Value<String?> vendorId = const Value.absent(),
          String? vendorName,
          String? itemName,
          DateTime? date,
          int? tokensFetched,
          double? unitRate,
          double? totalPayable,
          bool? isPaid,
          Value<DateTime?> paidAt = const Value.absent(),
          DateTime? createdAt}) =>
      OutsourcedRotiEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        vendorId: vendorId.present ? vendorId.value : this.vendorId,
        vendorName: vendorName ?? this.vendorName,
        itemName: itemName ?? this.itemName,
        date: date ?? this.date,
        tokensFetched: tokensFetched ?? this.tokensFetched,
        unitRate: unitRate ?? this.unitRate,
        totalPayable: totalPayable ?? this.totalPayable,
        isPaid: isPaid ?? this.isPaid,
        paidAt: paidAt.present ? paidAt.value : this.paidAt,
        createdAt: createdAt ?? this.createdAt,
      );
  OutsourcedRotiEntry copyWithCompanion(OutsourcedRotiLedgerCompanion data) {
    return OutsourcedRotiEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      vendorId: data.vendorId.present ? data.vendorId.value : this.vendorId,
      vendorName:
          data.vendorName.present ? data.vendorName.value : this.vendorName,
      itemName: data.itemName.present ? data.itemName.value : this.itemName,
      date: data.date.present ? data.date.value : this.date,
      tokensFetched: data.tokensFetched.present
          ? data.tokensFetched.value
          : this.tokensFetched,
      unitRate: data.unitRate.present ? data.unitRate.value : this.unitRate,
      totalPayable: data.totalPayable.present
          ? data.totalPayable.value
          : this.totalPayable,
      isPaid: data.isPaid.present ? data.isPaid.value : this.isPaid,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutsourcedRotiEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('vendorId: $vendorId, ')
          ..write('vendorName: $vendorName, ')
          ..write('itemName: $itemName, ')
          ..write('date: $date, ')
          ..write('tokensFetched: $tokensFetched, ')
          ..write('unitRate: $unitRate, ')
          ..write('totalPayable: $totalPayable, ')
          ..write('isPaid: $isPaid, ')
          ..write('paidAt: $paidAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      vendorId,
      vendorName,
      itemName,
      date,
      tokensFetched,
      unitRate,
      totalPayable,
      isPaid,
      paidAt,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutsourcedRotiEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.vendorId == this.vendorId &&
          other.vendorName == this.vendorName &&
          other.itemName == this.itemName &&
          other.date == this.date &&
          other.tokensFetched == this.tokensFetched &&
          other.unitRate == this.unitRate &&
          other.totalPayable == this.totalPayable &&
          other.isPaid == this.isPaid &&
          other.paidAt == this.paidAt &&
          other.createdAt == this.createdAt);
}

class OutsourcedRotiLedgerCompanion
    extends UpdateCompanion<OutsourcedRotiEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String?> vendorId;
  final Value<String> vendorName;
  final Value<String> itemName;
  final Value<DateTime> date;
  final Value<int> tokensFetched;
  final Value<double> unitRate;
  final Value<double> totalPayable;
  final Value<bool> isPaid;
  final Value<DateTime?> paidAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const OutsourcedRotiLedgerCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.vendorId = const Value.absent(),
    this.vendorName = const Value.absent(),
    this.itemName = const Value.absent(),
    this.date = const Value.absent(),
    this.tokensFetched = const Value.absent(),
    this.unitRate = const Value.absent(),
    this.totalPayable = const Value.absent(),
    this.isPaid = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutsourcedRotiLedgerCompanion.insert({
    required String id,
    required String businessId,
    this.vendorId = const Value.absent(),
    required String vendorName,
    this.itemName = const Value.absent(),
    required DateTime date,
    required int tokensFetched,
    required double unitRate,
    required double totalPayable,
    this.isPaid = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        vendorName = Value(vendorName),
        date = Value(date),
        tokensFetched = Value(tokensFetched),
        unitRate = Value(unitRate),
        totalPayable = Value(totalPayable);
  static Insertable<OutsourcedRotiEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? vendorId,
    Expression<String>? vendorName,
    Expression<String>? itemName,
    Expression<DateTime>? date,
    Expression<int>? tokensFetched,
    Expression<double>? unitRate,
    Expression<double>? totalPayable,
    Expression<bool>? isPaid,
    Expression<DateTime>? paidAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (vendorId != null) 'vendor_id': vendorId,
      if (vendorName != null) 'vendor_name': vendorName,
      if (itemName != null) 'item_name': itemName,
      if (date != null) 'date': date,
      if (tokensFetched != null) 'tokens_fetched': tokensFetched,
      if (unitRate != null) 'unit_rate': unitRate,
      if (totalPayable != null) 'total_payable': totalPayable,
      if (isPaid != null) 'is_paid': isPaid,
      if (paidAt != null) 'paid_at': paidAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutsourcedRotiLedgerCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String?>? vendorId,
      Value<String>? vendorName,
      Value<String>? itemName,
      Value<DateTime>? date,
      Value<int>? tokensFetched,
      Value<double>? unitRate,
      Value<double>? totalPayable,
      Value<bool>? isPaid,
      Value<DateTime?>? paidAt,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return OutsourcedRotiLedgerCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      vendorId: vendorId ?? this.vendorId,
      vendorName: vendorName ?? this.vendorName,
      itemName: itemName ?? this.itemName,
      date: date ?? this.date,
      tokensFetched: tokensFetched ?? this.tokensFetched,
      unitRate: unitRate ?? this.unitRate,
      totalPayable: totalPayable ?? this.totalPayable,
      isPaid: isPaid ?? this.isPaid,
      paidAt: paidAt ?? this.paidAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (vendorId.present) {
      map['vendor_id'] = Variable<String>(vendorId.value);
    }
    if (vendorName.present) {
      map['vendor_name'] = Variable<String>(vendorName.value);
    }
    if (itemName.present) {
      map['item_name'] = Variable<String>(itemName.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (tokensFetched.present) {
      map['tokens_fetched'] = Variable<int>(tokensFetched.value);
    }
    if (unitRate.present) {
      map['unit_rate'] = Variable<double>(unitRate.value);
    }
    if (totalPayable.present) {
      map['total_payable'] = Variable<double>(totalPayable.value);
    }
    if (isPaid.present) {
      map['is_paid'] = Variable<bool>(isPaid.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutsourcedRotiLedgerCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('vendorId: $vendorId, ')
          ..write('vendorName: $vendorName, ')
          ..write('itemName: $itemName, ')
          ..write('date: $date, ')
          ..write('tokensFetched: $tokensFetched, ')
          ..write('unitRate: $unitRate, ')
          ..write('totalPayable: $totalPayable, ')
          ..write('isPaid: $isPaid, ')
          ..write('paidAt: $paidAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HotelStaffMembersTable extends HotelStaffMembers
    with TableInfo<$HotelStaffMembersTable, HotelStaffEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HotelStaffMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _wageTypeMeta =
      const VerificationMeta('wageType');
  @override
  late final GeneratedColumn<String> wageType = GeneratedColumn<String>(
      'wage_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _wageRateMeta =
      const VerificationMeta('wageRate');
  @override
  late final GeneratedColumn<double> wageRate = GeneratedColumn<double>(
      'wage_rate', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        name,
        role,
        wageType,
        wageRate,
        phone,
        isActive,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hotel_staff_members';
  @override
  VerificationContext validateIntegrity(Insertable<HotelStaffEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('wage_type')) {
      context.handle(_wageTypeMeta,
          wageType.isAcceptableOrUnknown(data['wage_type']!, _wageTypeMeta));
    } else if (isInserting) {
      context.missing(_wageTypeMeta);
    }
    if (data.containsKey('wage_rate')) {
      context.handle(_wageRateMeta,
          wageRate.isAcceptableOrUnknown(data['wage_rate']!, _wageRateMeta));
    } else if (isInserting) {
      context.missing(_wageRateMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HotelStaffEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HotelStaffEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      wageType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}wage_type'])!,
      wageRate: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}wage_rate'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $HotelStaffMembersTable createAlias(String alias) {
    return $HotelStaffMembersTable(attachedDatabase, alias);
  }
}

class HotelStaffEntry extends DataClass implements Insertable<HotelStaffEntry> {
  final String id;
  final String businessId;
  final String name;
  final String role;
  final String wageType;
  final double wageRate;
  final String? phone;
  final bool isActive;
  final DateTime createdAt;
  const HotelStaffEntry(
      {required this.id,
      required this.businessId,
      required this.name,
      required this.role,
      required this.wageType,
      required this.wageRate,
      this.phone,
      required this.isActive,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['name'] = Variable<String>(name);
    map['role'] = Variable<String>(role);
    map['wage_type'] = Variable<String>(wageType);
    map['wage_rate'] = Variable<double>(wageRate);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HotelStaffMembersCompanion toCompanion(bool nullToAbsent) {
    return HotelStaffMembersCompanion(
      id: Value(id),
      businessId: Value(businessId),
      name: Value(name),
      role: Value(role),
      wageType: Value(wageType),
      wageRate: Value(wageRate),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
    );
  }

  factory HotelStaffEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HotelStaffEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      role: serializer.fromJson<String>(json['role']),
      wageType: serializer.fromJson<String>(json['wageType']),
      wageRate: serializer.fromJson<double>(json['wageRate']),
      phone: serializer.fromJson<String?>(json['phone']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'name': serializer.toJson<String>(name),
      'role': serializer.toJson<String>(role),
      'wageType': serializer.toJson<String>(wageType),
      'wageRate': serializer.toJson<double>(wageRate),
      'phone': serializer.toJson<String?>(phone),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HotelStaffEntry copyWith(
          {String? id,
          String? businessId,
          String? name,
          String? role,
          String? wageType,
          double? wageRate,
          Value<String?> phone = const Value.absent(),
          bool? isActive,
          DateTime? createdAt}) =>
      HotelStaffEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        name: name ?? this.name,
        role: role ?? this.role,
        wageType: wageType ?? this.wageType,
        wageRate: wageRate ?? this.wageRate,
        phone: phone.present ? phone.value : this.phone,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
      );
  HotelStaffEntry copyWithCompanion(HotelStaffMembersCompanion data) {
    return HotelStaffEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      role: data.role.present ? data.role.value : this.role,
      wageType: data.wageType.present ? data.wageType.value : this.wageType,
      wageRate: data.wageRate.present ? data.wageRate.value : this.wageRate,
      phone: data.phone.present ? data.phone.value : this.phone,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HotelStaffEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('wageType: $wageType, ')
          ..write('wageRate: $wageRate, ')
          ..write('phone: $phone, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessId, name, role, wageType,
      wageRate, phone, isActive, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HotelStaffEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.role == this.role &&
          other.wageType == this.wageType &&
          other.wageRate == this.wageRate &&
          other.phone == this.phone &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt);
}

class HotelStaffMembersCompanion extends UpdateCompanion<HotelStaffEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> name;
  final Value<String> role;
  final Value<String> wageType;
  final Value<double> wageRate;
  final Value<String?> phone;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const HotelStaffMembersCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.role = const Value.absent(),
    this.wageType = const Value.absent(),
    this.wageRate = const Value.absent(),
    this.phone = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HotelStaffMembersCompanion.insert({
    required String id,
    required String businessId,
    required String name,
    required String role,
    required String wageType,
    required double wageRate,
    this.phone = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        name = Value(name),
        role = Value(role),
        wageType = Value(wageType),
        wageRate = Value(wageRate);
  static Insertable<HotelStaffEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<String>? role,
    Expression<String>? wageType,
    Expression<double>? wageRate,
    Expression<String>? phone,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (name != null) 'name': name,
      if (role != null) 'role': role,
      if (wageType != null) 'wage_type': wageType,
      if (wageRate != null) 'wage_rate': wageRate,
      if (phone != null) 'phone': phone,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HotelStaffMembersCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? name,
      Value<String>? role,
      Value<String>? wageType,
      Value<double>? wageRate,
      Value<String?>? phone,
      Value<bool>? isActive,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return HotelStaffMembersCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      role: role ?? this.role,
      wageType: wageType ?? this.wageType,
      wageRate: wageRate ?? this.wageRate,
      phone: phone ?? this.phone,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (wageType.present) {
      map['wage_type'] = Variable<String>(wageType.value);
    }
    if (wageRate.present) {
      map['wage_rate'] = Variable<double>(wageRate.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HotelStaffMembersCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('role: $role, ')
          ..write('wageType: $wageType, ')
          ..write('wageRate: $wageRate, ')
          ..write('phone: $phone, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HotelStaffAdvancesTable extends HotelStaffAdvances
    with TableInfo<$HotelStaffAdvancesTable, HotelStaffAdvanceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HotelStaffAdvancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _staffIdMeta =
      const VerificationMeta('staffId');
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
      'staff_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
      'reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeductedMeta =
      const VerificationMeta('isDeducted');
  @override
  late final GeneratedColumn<bool> isDeducted = GeneratedColumn<bool>(
      'is_deducted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deducted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, businessId, staffId, amount, date, reason, isDeducted, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hotel_staff_advances';
  @override
  VerificationContext validateIntegrity(
      Insertable<HotelStaffAdvanceEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('staff_id')) {
      context.handle(_staffIdMeta,
          staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta));
    } else if (isInserting) {
      context.missing(_staffIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(_reasonMeta,
          reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta));
    }
    if (data.containsKey('is_deducted')) {
      context.handle(
          _isDeductedMeta,
          isDeducted.isAcceptableOrUnknown(
              data['is_deducted']!, _isDeductedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HotelStaffAdvanceEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HotelStaffAdvanceEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      staffId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}staff_id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      reason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reason']),
      isDeducted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deducted'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $HotelStaffAdvancesTable createAlias(String alias) {
    return $HotelStaffAdvancesTable(attachedDatabase, alias);
  }
}

class HotelStaffAdvanceEntry extends DataClass
    implements Insertable<HotelStaffAdvanceEntry> {
  final String id;
  final String businessId;
  final String staffId;
  final double amount;
  final DateTime date;
  final String? reason;
  final bool isDeducted;
  final DateTime createdAt;
  const HotelStaffAdvanceEntry(
      {required this.id,
      required this.businessId,
      required this.staffId,
      required this.amount,
      required this.date,
      this.reason,
      required this.isDeducted,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['staff_id'] = Variable<String>(staffId);
    map['amount'] = Variable<double>(amount);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['is_deducted'] = Variable<bool>(isDeducted);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HotelStaffAdvancesCompanion toCompanion(bool nullToAbsent) {
    return HotelStaffAdvancesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      staffId: Value(staffId),
      amount: Value(amount),
      date: Value(date),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
      isDeducted: Value(isDeducted),
      createdAt: Value(createdAt),
    );
  }

  factory HotelStaffAdvanceEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HotelStaffAdvanceEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      staffId: serializer.fromJson<String>(json['staffId']),
      amount: serializer.fromJson<double>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      reason: serializer.fromJson<String?>(json['reason']),
      isDeducted: serializer.fromJson<bool>(json['isDeducted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'staffId': serializer.toJson<String>(staffId),
      'amount': serializer.toJson<double>(amount),
      'date': serializer.toJson<DateTime>(date),
      'reason': serializer.toJson<String?>(reason),
      'isDeducted': serializer.toJson<bool>(isDeducted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HotelStaffAdvanceEntry copyWith(
          {String? id,
          String? businessId,
          String? staffId,
          double? amount,
          DateTime? date,
          Value<String?> reason = const Value.absent(),
          bool? isDeducted,
          DateTime? createdAt}) =>
      HotelStaffAdvanceEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        staffId: staffId ?? this.staffId,
        amount: amount ?? this.amount,
        date: date ?? this.date,
        reason: reason.present ? reason.value : this.reason,
        isDeducted: isDeducted ?? this.isDeducted,
        createdAt: createdAt ?? this.createdAt,
      );
  HotelStaffAdvanceEntry copyWithCompanion(HotelStaffAdvancesCompanion data) {
    return HotelStaffAdvanceEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      reason: data.reason.present ? data.reason.value : this.reason,
      isDeducted:
          data.isDeducted.present ? data.isDeducted.value : this.isDeducted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HotelStaffAdvanceEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('staffId: $staffId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('reason: $reason, ')
          ..write('isDeducted: $isDeducted, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, businessId, staffId, amount, date, reason, isDeducted, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HotelStaffAdvanceEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.staffId == this.staffId &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.reason == this.reason &&
          other.isDeducted == this.isDeducted &&
          other.createdAt == this.createdAt);
}

class HotelStaffAdvancesCompanion
    extends UpdateCompanion<HotelStaffAdvanceEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> staffId;
  final Value<double> amount;
  final Value<DateTime> date;
  final Value<String?> reason;
  final Value<bool> isDeducted;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const HotelStaffAdvancesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.staffId = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.reason = const Value.absent(),
    this.isDeducted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HotelStaffAdvancesCompanion.insert({
    required String id,
    required String businessId,
    required String staffId,
    required double amount,
    required DateTime date,
    this.reason = const Value.absent(),
    this.isDeducted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        staffId = Value(staffId),
        amount = Value(amount),
        date = Value(date);
  static Insertable<HotelStaffAdvanceEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? staffId,
    Expression<double>? amount,
    Expression<DateTime>? date,
    Expression<String>? reason,
    Expression<bool>? isDeducted,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (staffId != null) 'staff_id': staffId,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (reason != null) 'reason': reason,
      if (isDeducted != null) 'is_deducted': isDeducted,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HotelStaffAdvancesCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? staffId,
      Value<double>? amount,
      Value<DateTime>? date,
      Value<String?>? reason,
      Value<bool>? isDeducted,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return HotelStaffAdvancesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      staffId: staffId ?? this.staffId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      isDeducted: isDeducted ?? this.isDeducted,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (isDeducted.present) {
      map['is_deducted'] = Variable<bool>(isDeducted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HotelStaffAdvancesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('staffId: $staffId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('reason: $reason, ')
          ..write('isDeducted: $isDeducted, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HotelStaffAttendanceTable extends HotelStaffAttendance
    with TableInfo<$HotelStaffAttendanceTable, HotelStaffAttendanceEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HotelStaffAttendanceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _staffIdMeta =
      const VerificationMeta('staffId');
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
      'staff_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('present'));
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<double> units = GeneratedColumn<double>(
      'units', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, businessId, staffId, date, status, units, notes, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hotel_staff_attendance';
  @override
  VerificationContext validateIntegrity(
      Insertable<HotelStaffAttendanceEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('staff_id')) {
      context.handle(_staffIdMeta,
          staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta));
    } else if (isInserting) {
      context.missing(_staffIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('units')) {
      context.handle(
          _unitsMeta, units.isAcceptableOrUnknown(data['units']!, _unitsMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HotelStaffAttendanceEntry map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HotelStaffAttendanceEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      staffId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}staff_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      units: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}units'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $HotelStaffAttendanceTable createAlias(String alias) {
    return $HotelStaffAttendanceTable(attachedDatabase, alias);
  }
}

class HotelStaffAttendanceEntry extends DataClass
    implements Insertable<HotelStaffAttendanceEntry> {
  final String id;
  final String businessId;
  final String staffId;
  final DateTime date;
  final String status;
  final double units;
  final String? notes;
  final DateTime createdAt;
  const HotelStaffAttendanceEntry(
      {required this.id,
      required this.businessId,
      required this.staffId,
      required this.date,
      required this.status,
      required this.units,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['staff_id'] = Variable<String>(staffId);
    map['date'] = Variable<DateTime>(date);
    map['status'] = Variable<String>(status);
    map['units'] = Variable<double>(units);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HotelStaffAttendanceCompanion toCompanion(bool nullToAbsent) {
    return HotelStaffAttendanceCompanion(
      id: Value(id),
      businessId: Value(businessId),
      staffId: Value(staffId),
      date: Value(date),
      status: Value(status),
      units: Value(units),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory HotelStaffAttendanceEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HotelStaffAttendanceEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      staffId: serializer.fromJson<String>(json['staffId']),
      date: serializer.fromJson<DateTime>(json['date']),
      status: serializer.fromJson<String>(json['status']),
      units: serializer.fromJson<double>(json['units']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'staffId': serializer.toJson<String>(staffId),
      'date': serializer.toJson<DateTime>(date),
      'status': serializer.toJson<String>(status),
      'units': serializer.toJson<double>(units),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HotelStaffAttendanceEntry copyWith(
          {String? id,
          String? businessId,
          String? staffId,
          DateTime? date,
          String? status,
          double? units,
          Value<String?> notes = const Value.absent(),
          DateTime? createdAt}) =>
      HotelStaffAttendanceEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        staffId: staffId ?? this.staffId,
        date: date ?? this.date,
        status: status ?? this.status,
        units: units ?? this.units,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  HotelStaffAttendanceEntry copyWithCompanion(
      HotelStaffAttendanceCompanion data) {
    return HotelStaffAttendanceEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
      date: data.date.present ? data.date.value : this.date,
      status: data.status.present ? data.status.value : this.status,
      units: data.units.present ? data.units.value : this.units,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HotelStaffAttendanceEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('staffId: $staffId, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('units: $units, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, businessId, staffId, date, status, units, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HotelStaffAttendanceEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.staffId == this.staffId &&
          other.date == this.date &&
          other.status == this.status &&
          other.units == this.units &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class HotelStaffAttendanceCompanion
    extends UpdateCompanion<HotelStaffAttendanceEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> staffId;
  final Value<DateTime> date;
  final Value<String> status;
  final Value<double> units;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const HotelStaffAttendanceCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.staffId = const Value.absent(),
    this.date = const Value.absent(),
    this.status = const Value.absent(),
    this.units = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HotelStaffAttendanceCompanion.insert({
    required String id,
    required String businessId,
    required String staffId,
    required DateTime date,
    this.status = const Value.absent(),
    this.units = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        staffId = Value(staffId),
        date = Value(date);
  static Insertable<HotelStaffAttendanceEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? staffId,
    Expression<DateTime>? date,
    Expression<String>? status,
    Expression<double>? units,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (staffId != null) 'staff_id': staffId,
      if (date != null) 'date': date,
      if (status != null) 'status': status,
      if (units != null) 'units': units,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HotelStaffAttendanceCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? staffId,
      Value<DateTime>? date,
      Value<String>? status,
      Value<double>? units,
      Value<String?>? notes,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return HotelStaffAttendanceCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      staffId: staffId ?? this.staffId,
      date: date ?? this.date,
      status: status ?? this.status,
      units: units ?? this.units,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (units.present) {
      map['units'] = Variable<double>(units.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HotelStaffAttendanceCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('staffId: $staffId, ')
          ..write('date: $date, ')
          ..write('status: $status, ')
          ..write('units: $units, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HotelCustomerBillsTable extends HotelCustomerBills
    with TableInfo<$HotelCustomerBillsTable, HotelCustomerBillEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HotelCustomerBillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _billNumberMeta =
      const VerificationMeta('billNumber');
  @override
  late final GeneratedColumn<String> billNumber = GeneratedColumn<String>(
      'bill_number', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 50),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _customerIdMeta =
      const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
      'customer_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tableOrTokenMeta =
      const VerificationMeta('tableOrToken');
  @override
  late final GeneratedColumn<String> tableOrToken = GeneratedColumn<String>(
      'table_or_token', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Counter'));
  static const VerificationMeta _totalAmountMeta =
      const VerificationMeta('totalAmount');
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
      'total_amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _discountAmountMeta =
      const VerificationMeta('discountAmount');
  @override
  late final GeneratedColumn<double> discountAmount = GeneratedColumn<double>(
      'discount_amount', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _netAmountMeta =
      const VerificationMeta('netAmount');
  @override
  late final GeneratedColumn<double> netAmount = GeneratedColumn<double>(
      'net_amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _totalCostMeta =
      const VerificationMeta('totalCost');
  @override
  late final GeneratedColumn<double> totalCost = GeneratedColumn<double>(
      'total_cost', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _grossProfitMeta =
      const VerificationMeta('grossProfit');
  @override
  late final GeneratedColumn<double> grossProfit = GeneratedColumn<double>(
      'gross_profit', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _paymentStatusMeta =
      const VerificationMeta('paymentStatus');
  @override
  late final GeneratedColumn<String> paymentStatus = GeneratedColumn<String>(
      'payment_status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _settledAtMeta =
      const VerificationMeta('settledAt');
  @override
  late final GeneratedColumn<DateTime> settledAt = GeneratedColumn<DateTime>(
      'settled_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        billNumber,
        customerId,
        tableOrToken,
        totalAmount,
        discountAmount,
        netAmount,
        totalCost,
        grossProfit,
        paymentStatus,
        createdAt,
        settledAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hotel_customer_bills';
  @override
  VerificationContext validateIntegrity(
      Insertable<HotelCustomerBillEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('bill_number')) {
      context.handle(
          _billNumberMeta,
          billNumber.isAcceptableOrUnknown(
              data['bill_number']!, _billNumberMeta));
    } else if (isInserting) {
      context.missing(_billNumberMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
          _customerIdMeta,
          customerId.isAcceptableOrUnknown(
              data['customer_id']!, _customerIdMeta));
    }
    if (data.containsKey('table_or_token')) {
      context.handle(
          _tableOrTokenMeta,
          tableOrToken.isAcceptableOrUnknown(
              data['table_or_token']!, _tableOrTokenMeta));
    }
    if (data.containsKey('total_amount')) {
      context.handle(
          _totalAmountMeta,
          totalAmount.isAcceptableOrUnknown(
              data['total_amount']!, _totalAmountMeta));
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('discount_amount')) {
      context.handle(
          _discountAmountMeta,
          discountAmount.isAcceptableOrUnknown(
              data['discount_amount']!, _discountAmountMeta));
    }
    if (data.containsKey('net_amount')) {
      context.handle(_netAmountMeta,
          netAmount.isAcceptableOrUnknown(data['net_amount']!, _netAmountMeta));
    } else if (isInserting) {
      context.missing(_netAmountMeta);
    }
    if (data.containsKey('total_cost')) {
      context.handle(_totalCostMeta,
          totalCost.isAcceptableOrUnknown(data['total_cost']!, _totalCostMeta));
    }
    if (data.containsKey('gross_profit')) {
      context.handle(
          _grossProfitMeta,
          grossProfit.isAcceptableOrUnknown(
              data['gross_profit']!, _grossProfitMeta));
    }
    if (data.containsKey('payment_status')) {
      context.handle(
          _paymentStatusMeta,
          paymentStatus.isAcceptableOrUnknown(
              data['payment_status']!, _paymentStatusMeta));
    } else if (isInserting) {
      context.missing(_paymentStatusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('settled_at')) {
      context.handle(_settledAtMeta,
          settledAt.isAcceptableOrUnknown(data['settled_at']!, _settledAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HotelCustomerBillEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HotelCustomerBillEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      billNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bill_number'])!,
      customerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}customer_id']),
      tableOrToken: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}table_or_token'])!,
      totalAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_amount'])!,
      discountAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}discount_amount'])!,
      netAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}net_amount'])!,
      totalCost: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_cost'])!,
      grossProfit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}gross_profit'])!,
      paymentStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      settledAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}settled_at']),
    );
  }

  @override
  $HotelCustomerBillsTable createAlias(String alias) {
    return $HotelCustomerBillsTable(attachedDatabase, alias);
  }
}

class HotelCustomerBillEntry extends DataClass
    implements Insertable<HotelCustomerBillEntry> {
  final String id;
  final String businessId;
  final String billNumber;
  final String? customerId;
  final String tableOrToken;
  final double totalAmount;
  final double discountAmount;
  final double netAmount;
  final double totalCost;
  final double grossProfit;
  final String paymentStatus;
  final DateTime createdAt;
  final DateTime? settledAt;
  const HotelCustomerBillEntry(
      {required this.id,
      required this.businessId,
      required this.billNumber,
      this.customerId,
      required this.tableOrToken,
      required this.totalAmount,
      required this.discountAmount,
      required this.netAmount,
      required this.totalCost,
      required this.grossProfit,
      required this.paymentStatus,
      required this.createdAt,
      this.settledAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['bill_number'] = Variable<String>(billNumber);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['table_or_token'] = Variable<String>(tableOrToken);
    map['total_amount'] = Variable<double>(totalAmount);
    map['discount_amount'] = Variable<double>(discountAmount);
    map['net_amount'] = Variable<double>(netAmount);
    map['total_cost'] = Variable<double>(totalCost);
    map['gross_profit'] = Variable<double>(grossProfit);
    map['payment_status'] = Variable<String>(paymentStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || settledAt != null) {
      map['settled_at'] = Variable<DateTime>(settledAt);
    }
    return map;
  }

  HotelCustomerBillsCompanion toCompanion(bool nullToAbsent) {
    return HotelCustomerBillsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      billNumber: Value(billNumber),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      tableOrToken: Value(tableOrToken),
      totalAmount: Value(totalAmount),
      discountAmount: Value(discountAmount),
      netAmount: Value(netAmount),
      totalCost: Value(totalCost),
      grossProfit: Value(grossProfit),
      paymentStatus: Value(paymentStatus),
      createdAt: Value(createdAt),
      settledAt: settledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(settledAt),
    );
  }

  factory HotelCustomerBillEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HotelCustomerBillEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      billNumber: serializer.fromJson<String>(json['billNumber']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      tableOrToken: serializer.fromJson<String>(json['tableOrToken']),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
      discountAmount: serializer.fromJson<double>(json['discountAmount']),
      netAmount: serializer.fromJson<double>(json['netAmount']),
      totalCost: serializer.fromJson<double>(json['totalCost']),
      grossProfit: serializer.fromJson<double>(json['grossProfit']),
      paymentStatus: serializer.fromJson<String>(json['paymentStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      settledAt: serializer.fromJson<DateTime?>(json['settledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'billNumber': serializer.toJson<String>(billNumber),
      'customerId': serializer.toJson<String?>(customerId),
      'tableOrToken': serializer.toJson<String>(tableOrToken),
      'totalAmount': serializer.toJson<double>(totalAmount),
      'discountAmount': serializer.toJson<double>(discountAmount),
      'netAmount': serializer.toJson<double>(netAmount),
      'totalCost': serializer.toJson<double>(totalCost),
      'grossProfit': serializer.toJson<double>(grossProfit),
      'paymentStatus': serializer.toJson<String>(paymentStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'settledAt': serializer.toJson<DateTime?>(settledAt),
    };
  }

  HotelCustomerBillEntry copyWith(
          {String? id,
          String? businessId,
          String? billNumber,
          Value<String?> customerId = const Value.absent(),
          String? tableOrToken,
          double? totalAmount,
          double? discountAmount,
          double? netAmount,
          double? totalCost,
          double? grossProfit,
          String? paymentStatus,
          DateTime? createdAt,
          Value<DateTime?> settledAt = const Value.absent()}) =>
      HotelCustomerBillEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        billNumber: billNumber ?? this.billNumber,
        customerId: customerId.present ? customerId.value : this.customerId,
        tableOrToken: tableOrToken ?? this.tableOrToken,
        totalAmount: totalAmount ?? this.totalAmount,
        discountAmount: discountAmount ?? this.discountAmount,
        netAmount: netAmount ?? this.netAmount,
        totalCost: totalCost ?? this.totalCost,
        grossProfit: grossProfit ?? this.grossProfit,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        createdAt: createdAt ?? this.createdAt,
        settledAt: settledAt.present ? settledAt.value : this.settledAt,
      );
  HotelCustomerBillEntry copyWithCompanion(HotelCustomerBillsCompanion data) {
    return HotelCustomerBillEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      billNumber:
          data.billNumber.present ? data.billNumber.value : this.billNumber,
      customerId:
          data.customerId.present ? data.customerId.value : this.customerId,
      tableOrToken: data.tableOrToken.present
          ? data.tableOrToken.value
          : this.tableOrToken,
      totalAmount:
          data.totalAmount.present ? data.totalAmount.value : this.totalAmount,
      discountAmount: data.discountAmount.present
          ? data.discountAmount.value
          : this.discountAmount,
      netAmount: data.netAmount.present ? data.netAmount.value : this.netAmount,
      totalCost: data.totalCost.present ? data.totalCost.value : this.totalCost,
      grossProfit:
          data.grossProfit.present ? data.grossProfit.value : this.grossProfit,
      paymentStatus: data.paymentStatus.present
          ? data.paymentStatus.value
          : this.paymentStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      settledAt: data.settledAt.present ? data.settledAt.value : this.settledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HotelCustomerBillEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('billNumber: $billNumber, ')
          ..write('customerId: $customerId, ')
          ..write('tableOrToken: $tableOrToken, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('discountAmount: $discountAmount, ')
          ..write('netAmount: $netAmount, ')
          ..write('totalCost: $totalCost, ')
          ..write('grossProfit: $grossProfit, ')
          ..write('paymentStatus: $paymentStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('settledAt: $settledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      billNumber,
      customerId,
      tableOrToken,
      totalAmount,
      discountAmount,
      netAmount,
      totalCost,
      grossProfit,
      paymentStatus,
      createdAt,
      settledAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HotelCustomerBillEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.billNumber == this.billNumber &&
          other.customerId == this.customerId &&
          other.tableOrToken == this.tableOrToken &&
          other.totalAmount == this.totalAmount &&
          other.discountAmount == this.discountAmount &&
          other.netAmount == this.netAmount &&
          other.totalCost == this.totalCost &&
          other.grossProfit == this.grossProfit &&
          other.paymentStatus == this.paymentStatus &&
          other.createdAt == this.createdAt &&
          other.settledAt == this.settledAt);
}

class HotelCustomerBillsCompanion
    extends UpdateCompanion<HotelCustomerBillEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> billNumber;
  final Value<String?> customerId;
  final Value<String> tableOrToken;
  final Value<double> totalAmount;
  final Value<double> discountAmount;
  final Value<double> netAmount;
  final Value<double> totalCost;
  final Value<double> grossProfit;
  final Value<String> paymentStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime?> settledAt;
  final Value<int> rowid;
  const HotelCustomerBillsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.billNumber = const Value.absent(),
    this.customerId = const Value.absent(),
    this.tableOrToken = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.discountAmount = const Value.absent(),
    this.netAmount = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.grossProfit = const Value.absent(),
    this.paymentStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.settledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HotelCustomerBillsCompanion.insert({
    required String id,
    required String businessId,
    required String billNumber,
    this.customerId = const Value.absent(),
    this.tableOrToken = const Value.absent(),
    required double totalAmount,
    this.discountAmount = const Value.absent(),
    required double netAmount,
    this.totalCost = const Value.absent(),
    this.grossProfit = const Value.absent(),
    required String paymentStatus,
    this.createdAt = const Value.absent(),
    this.settledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        billNumber = Value(billNumber),
        totalAmount = Value(totalAmount),
        netAmount = Value(netAmount),
        paymentStatus = Value(paymentStatus);
  static Insertable<HotelCustomerBillEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? billNumber,
    Expression<String>? customerId,
    Expression<String>? tableOrToken,
    Expression<double>? totalAmount,
    Expression<double>? discountAmount,
    Expression<double>? netAmount,
    Expression<double>? totalCost,
    Expression<double>? grossProfit,
    Expression<String>? paymentStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? settledAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (billNumber != null) 'bill_number': billNumber,
      if (customerId != null) 'customer_id': customerId,
      if (tableOrToken != null) 'table_or_token': tableOrToken,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (discountAmount != null) 'discount_amount': discountAmount,
      if (netAmount != null) 'net_amount': netAmount,
      if (totalCost != null) 'total_cost': totalCost,
      if (grossProfit != null) 'gross_profit': grossProfit,
      if (paymentStatus != null) 'payment_status': paymentStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (settledAt != null) 'settled_at': settledAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HotelCustomerBillsCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? billNumber,
      Value<String?>? customerId,
      Value<String>? tableOrToken,
      Value<double>? totalAmount,
      Value<double>? discountAmount,
      Value<double>? netAmount,
      Value<double>? totalCost,
      Value<double>? grossProfit,
      Value<String>? paymentStatus,
      Value<DateTime>? createdAt,
      Value<DateTime?>? settledAt,
      Value<int>? rowid}) {
    return HotelCustomerBillsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      billNumber: billNumber ?? this.billNumber,
      customerId: customerId ?? this.customerId,
      tableOrToken: tableOrToken ?? this.tableOrToken,
      totalAmount: totalAmount ?? this.totalAmount,
      discountAmount: discountAmount ?? this.discountAmount,
      netAmount: netAmount ?? this.netAmount,
      totalCost: totalCost ?? this.totalCost,
      grossProfit: grossProfit ?? this.grossProfit,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
      settledAt: settledAt ?? this.settledAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (billNumber.present) {
      map['bill_number'] = Variable<String>(billNumber.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (tableOrToken.present) {
      map['table_or_token'] = Variable<String>(tableOrToken.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (discountAmount.present) {
      map['discount_amount'] = Variable<double>(discountAmount.value);
    }
    if (netAmount.present) {
      map['net_amount'] = Variable<double>(netAmount.value);
    }
    if (totalCost.present) {
      map['total_cost'] = Variable<double>(totalCost.value);
    }
    if (grossProfit.present) {
      map['gross_profit'] = Variable<double>(grossProfit.value);
    }
    if (paymentStatus.present) {
      map['payment_status'] = Variable<String>(paymentStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (settledAt.present) {
      map['settled_at'] = Variable<DateTime>(settledAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HotelCustomerBillsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('billNumber: $billNumber, ')
          ..write('customerId: $customerId, ')
          ..write('tableOrToken: $tableOrToken, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('discountAmount: $discountAmount, ')
          ..write('netAmount: $netAmount, ')
          ..write('totalCost: $totalCost, ')
          ..write('grossProfit: $grossProfit, ')
          ..write('paymentStatus: $paymentStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('settledAt: $settledAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HotelCustomerBillItemsTable extends HotelCustomerBillItems
    with TableInfo<$HotelCustomerBillItemsTable, HotelCustomerBillItemEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HotelCustomerBillItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<String> billId = GeneratedColumn<String>(
      'bill_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _menuItemIdMeta =
      const VerificationMeta('menuItemId');
  @override
  late final GeneratedColumn<String> menuItemId = GeneratedColumn<String>(
      'menu_item_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _itemNameSnapshotMeta =
      const VerificationMeta('itemNameSnapshot');
  @override
  late final GeneratedColumn<String> itemNameSnapshot = GeneratedColumn<String>(
      'item_name_snapshot', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
      'quantity', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _unitPriceMeta =
      const VerificationMeta('unitPrice');
  @override
  late final GeneratedColumn<double> unitPrice = GeneratedColumn<double>(
      'unit_price', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _unitCostSnapshotMeta =
      const VerificationMeta('unitCostSnapshot');
  @override
  late final GeneratedColumn<double> unitCostSnapshot = GeneratedColumn<double>(
      'unit_cost_snapshot', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _lineTotalMeta =
      const VerificationMeta('lineTotal');
  @override
  late final GeneratedColumn<double> lineTotal = GeneratedColumn<double>(
      'line_total', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _lineCostMeta =
      const VerificationMeta('lineCost');
  @override
  late final GeneratedColumn<double> lineCost = GeneratedColumn<double>(
      'line_cost', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _lineProfitMeta =
      const VerificationMeta('lineProfit');
  @override
  late final GeneratedColumn<double> lineProfit = GeneratedColumn<double>(
      'line_profit', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        billId,
        menuItemId,
        itemNameSnapshot,
        quantity,
        unitPrice,
        unitCostSnapshot,
        lineTotal,
        lineCost,
        lineProfit
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hotel_customer_bill_items';
  @override
  VerificationContext validateIntegrity(
      Insertable<HotelCustomerBillItemEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bill_id')) {
      context.handle(_billIdMeta,
          billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta));
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('menu_item_id')) {
      context.handle(
          _menuItemIdMeta,
          menuItemId.isAcceptableOrUnknown(
              data['menu_item_id']!, _menuItemIdMeta));
    } else if (isInserting) {
      context.missing(_menuItemIdMeta);
    }
    if (data.containsKey('item_name_snapshot')) {
      context.handle(
          _itemNameSnapshotMeta,
          itemNameSnapshot.isAcceptableOrUnknown(
              data['item_name_snapshot']!, _itemNameSnapshotMeta));
    } else if (isInserting) {
      context.missing(_itemNameSnapshotMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit_price')) {
      context.handle(_unitPriceMeta,
          unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta));
    } else if (isInserting) {
      context.missing(_unitPriceMeta);
    }
    if (data.containsKey('unit_cost_snapshot')) {
      context.handle(
          _unitCostSnapshotMeta,
          unitCostSnapshot.isAcceptableOrUnknown(
              data['unit_cost_snapshot']!, _unitCostSnapshotMeta));
    } else if (isInserting) {
      context.missing(_unitCostSnapshotMeta);
    }
    if (data.containsKey('line_total')) {
      context.handle(_lineTotalMeta,
          lineTotal.isAcceptableOrUnknown(data['line_total']!, _lineTotalMeta));
    } else if (isInserting) {
      context.missing(_lineTotalMeta);
    }
    if (data.containsKey('line_cost')) {
      context.handle(_lineCostMeta,
          lineCost.isAcceptableOrUnknown(data['line_cost']!, _lineCostMeta));
    } else if (isInserting) {
      context.missing(_lineCostMeta);
    }
    if (data.containsKey('line_profit')) {
      context.handle(
          _lineProfitMeta,
          lineProfit.isAcceptableOrUnknown(
              data['line_profit']!, _lineProfitMeta));
    } else if (isInserting) {
      context.missing(_lineProfitMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HotelCustomerBillItemEntry map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HotelCustomerBillItemEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      billId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bill_id'])!,
      menuItemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}menu_item_id'])!,
      itemNameSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}item_name_snapshot'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quantity'])!,
      unitPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}unit_price'])!,
      unitCostSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}unit_cost_snapshot'])!,
      lineTotal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}line_total'])!,
      lineCost: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}line_cost'])!,
      lineProfit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}line_profit'])!,
    );
  }

  @override
  $HotelCustomerBillItemsTable createAlias(String alias) {
    return $HotelCustomerBillItemsTable(attachedDatabase, alias);
  }
}

class HotelCustomerBillItemEntry extends DataClass
    implements Insertable<HotelCustomerBillItemEntry> {
  final String id;
  final String billId;
  final String menuItemId;
  final String itemNameSnapshot;
  final int quantity;
  final double unitPrice;
  final double unitCostSnapshot;
  final double lineTotal;
  final double lineCost;
  final double lineProfit;
  const HotelCustomerBillItemEntry(
      {required this.id,
      required this.billId,
      required this.menuItemId,
      required this.itemNameSnapshot,
      required this.quantity,
      required this.unitPrice,
      required this.unitCostSnapshot,
      required this.lineTotal,
      required this.lineCost,
      required this.lineProfit});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bill_id'] = Variable<String>(billId);
    map['menu_item_id'] = Variable<String>(menuItemId);
    map['item_name_snapshot'] = Variable<String>(itemNameSnapshot);
    map['quantity'] = Variable<int>(quantity);
    map['unit_price'] = Variable<double>(unitPrice);
    map['unit_cost_snapshot'] = Variable<double>(unitCostSnapshot);
    map['line_total'] = Variable<double>(lineTotal);
    map['line_cost'] = Variable<double>(lineCost);
    map['line_profit'] = Variable<double>(lineProfit);
    return map;
  }

  HotelCustomerBillItemsCompanion toCompanion(bool nullToAbsent) {
    return HotelCustomerBillItemsCompanion(
      id: Value(id),
      billId: Value(billId),
      menuItemId: Value(menuItemId),
      itemNameSnapshot: Value(itemNameSnapshot),
      quantity: Value(quantity),
      unitPrice: Value(unitPrice),
      unitCostSnapshot: Value(unitCostSnapshot),
      lineTotal: Value(lineTotal),
      lineCost: Value(lineCost),
      lineProfit: Value(lineProfit),
    );
  }

  factory HotelCustomerBillItemEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HotelCustomerBillItemEntry(
      id: serializer.fromJson<String>(json['id']),
      billId: serializer.fromJson<String>(json['billId']),
      menuItemId: serializer.fromJson<String>(json['menuItemId']),
      itemNameSnapshot: serializer.fromJson<String>(json['itemNameSnapshot']),
      quantity: serializer.fromJson<int>(json['quantity']),
      unitPrice: serializer.fromJson<double>(json['unitPrice']),
      unitCostSnapshot: serializer.fromJson<double>(json['unitCostSnapshot']),
      lineTotal: serializer.fromJson<double>(json['lineTotal']),
      lineCost: serializer.fromJson<double>(json['lineCost']),
      lineProfit: serializer.fromJson<double>(json['lineProfit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'billId': serializer.toJson<String>(billId),
      'menuItemId': serializer.toJson<String>(menuItemId),
      'itemNameSnapshot': serializer.toJson<String>(itemNameSnapshot),
      'quantity': serializer.toJson<int>(quantity),
      'unitPrice': serializer.toJson<double>(unitPrice),
      'unitCostSnapshot': serializer.toJson<double>(unitCostSnapshot),
      'lineTotal': serializer.toJson<double>(lineTotal),
      'lineCost': serializer.toJson<double>(lineCost),
      'lineProfit': serializer.toJson<double>(lineProfit),
    };
  }

  HotelCustomerBillItemEntry copyWith(
          {String? id,
          String? billId,
          String? menuItemId,
          String? itemNameSnapshot,
          int? quantity,
          double? unitPrice,
          double? unitCostSnapshot,
          double? lineTotal,
          double? lineCost,
          double? lineProfit}) =>
      HotelCustomerBillItemEntry(
        id: id ?? this.id,
        billId: billId ?? this.billId,
        menuItemId: menuItemId ?? this.menuItemId,
        itemNameSnapshot: itemNameSnapshot ?? this.itemNameSnapshot,
        quantity: quantity ?? this.quantity,
        unitPrice: unitPrice ?? this.unitPrice,
        unitCostSnapshot: unitCostSnapshot ?? this.unitCostSnapshot,
        lineTotal: lineTotal ?? this.lineTotal,
        lineCost: lineCost ?? this.lineCost,
        lineProfit: lineProfit ?? this.lineProfit,
      );
  HotelCustomerBillItemEntry copyWithCompanion(
      HotelCustomerBillItemsCompanion data) {
    return HotelCustomerBillItemEntry(
      id: data.id.present ? data.id.value : this.id,
      billId: data.billId.present ? data.billId.value : this.billId,
      menuItemId:
          data.menuItemId.present ? data.menuItemId.value : this.menuItemId,
      itemNameSnapshot: data.itemNameSnapshot.present
          ? data.itemNameSnapshot.value
          : this.itemNameSnapshot,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      unitCostSnapshot: data.unitCostSnapshot.present
          ? data.unitCostSnapshot.value
          : this.unitCostSnapshot,
      lineTotal: data.lineTotal.present ? data.lineTotal.value : this.lineTotal,
      lineCost: data.lineCost.present ? data.lineCost.value : this.lineCost,
      lineProfit:
          data.lineProfit.present ? data.lineProfit.value : this.lineProfit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HotelCustomerBillItemEntry(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('menuItemId: $menuItemId, ')
          ..write('itemNameSnapshot: $itemNameSnapshot, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('unitCostSnapshot: $unitCostSnapshot, ')
          ..write('lineTotal: $lineTotal, ')
          ..write('lineCost: $lineCost, ')
          ..write('lineProfit: $lineProfit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, billId, menuItemId, itemNameSnapshot,
      quantity, unitPrice, unitCostSnapshot, lineTotal, lineCost, lineProfit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HotelCustomerBillItemEntry &&
          other.id == this.id &&
          other.billId == this.billId &&
          other.menuItemId == this.menuItemId &&
          other.itemNameSnapshot == this.itemNameSnapshot &&
          other.quantity == this.quantity &&
          other.unitPrice == this.unitPrice &&
          other.unitCostSnapshot == this.unitCostSnapshot &&
          other.lineTotal == this.lineTotal &&
          other.lineCost == this.lineCost &&
          other.lineProfit == this.lineProfit);
}

class HotelCustomerBillItemsCompanion
    extends UpdateCompanion<HotelCustomerBillItemEntry> {
  final Value<String> id;
  final Value<String> billId;
  final Value<String> menuItemId;
  final Value<String> itemNameSnapshot;
  final Value<int> quantity;
  final Value<double> unitPrice;
  final Value<double> unitCostSnapshot;
  final Value<double> lineTotal;
  final Value<double> lineCost;
  final Value<double> lineProfit;
  final Value<int> rowid;
  const HotelCustomerBillItemsCompanion({
    this.id = const Value.absent(),
    this.billId = const Value.absent(),
    this.menuItemId = const Value.absent(),
    this.itemNameSnapshot = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.unitCostSnapshot = const Value.absent(),
    this.lineTotal = const Value.absent(),
    this.lineCost = const Value.absent(),
    this.lineProfit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HotelCustomerBillItemsCompanion.insert({
    required String id,
    required String billId,
    required String menuItemId,
    required String itemNameSnapshot,
    required int quantity,
    required double unitPrice,
    required double unitCostSnapshot,
    required double lineTotal,
    required double lineCost,
    required double lineProfit,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        billId = Value(billId),
        menuItemId = Value(menuItemId),
        itemNameSnapshot = Value(itemNameSnapshot),
        quantity = Value(quantity),
        unitPrice = Value(unitPrice),
        unitCostSnapshot = Value(unitCostSnapshot),
        lineTotal = Value(lineTotal),
        lineCost = Value(lineCost),
        lineProfit = Value(lineProfit);
  static Insertable<HotelCustomerBillItemEntry> custom({
    Expression<String>? id,
    Expression<String>? billId,
    Expression<String>? menuItemId,
    Expression<String>? itemNameSnapshot,
    Expression<int>? quantity,
    Expression<double>? unitPrice,
    Expression<double>? unitCostSnapshot,
    Expression<double>? lineTotal,
    Expression<double>? lineCost,
    Expression<double>? lineProfit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billId != null) 'bill_id': billId,
      if (menuItemId != null) 'menu_item_id': menuItemId,
      if (itemNameSnapshot != null) 'item_name_snapshot': itemNameSnapshot,
      if (quantity != null) 'quantity': quantity,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (unitCostSnapshot != null) 'unit_cost_snapshot': unitCostSnapshot,
      if (lineTotal != null) 'line_total': lineTotal,
      if (lineCost != null) 'line_cost': lineCost,
      if (lineProfit != null) 'line_profit': lineProfit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HotelCustomerBillItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? billId,
      Value<String>? menuItemId,
      Value<String>? itemNameSnapshot,
      Value<int>? quantity,
      Value<double>? unitPrice,
      Value<double>? unitCostSnapshot,
      Value<double>? lineTotal,
      Value<double>? lineCost,
      Value<double>? lineProfit,
      Value<int>? rowid}) {
    return HotelCustomerBillItemsCompanion(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      menuItemId: menuItemId ?? this.menuItemId,
      itemNameSnapshot: itemNameSnapshot ?? this.itemNameSnapshot,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCostSnapshot: unitCostSnapshot ?? this.unitCostSnapshot,
      lineTotal: lineTotal ?? this.lineTotal,
      lineCost: lineCost ?? this.lineCost,
      lineProfit: lineProfit ?? this.lineProfit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<String>(billId.value);
    }
    if (menuItemId.present) {
      map['menu_item_id'] = Variable<String>(menuItemId.value);
    }
    if (itemNameSnapshot.present) {
      map['item_name_snapshot'] = Variable<String>(itemNameSnapshot.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (unitCostSnapshot.present) {
      map['unit_cost_snapshot'] = Variable<double>(unitCostSnapshot.value);
    }
    if (lineTotal.present) {
      map['line_total'] = Variable<double>(lineTotal.value);
    }
    if (lineCost.present) {
      map['line_cost'] = Variable<double>(lineCost.value);
    }
    if (lineProfit.present) {
      map['line_profit'] = Variable<double>(lineProfit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HotelCustomerBillItemsCompanion(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('menuItemId: $menuItemId, ')
          ..write('itemNameSnapshot: $itemNameSnapshot, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('unitCostSnapshot: $unitCostSnapshot, ')
          ..write('lineTotal: $lineTotal, ')
          ..write('lineCost: $lineCost, ')
          ..write('lineProfit: $lineProfit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RawMaterialInventoryTable extends RawMaterialInventory
    with TableInfo<$RawMaterialInventoryTable, RawMaterialEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RawMaterialInventoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _urduNameMeta =
      const VerificationMeta('urduName');
  @override
  late final GeneratedColumn<String> urduName = GeneratedColumn<String>(
      'urdu_name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
      'unit', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _currentStockMeta =
      const VerificationMeta('currentStock');
  @override
  late final GeneratedColumn<double> currentStock = GeneratedColumn<double>(
      'current_stock', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _minThresholdMeta =
      const VerificationMeta('minThreshold');
  @override
  late final GeneratedColumn<double> minThreshold = GeneratedColumn<double>(
      'min_threshold', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _latestPurchasePriceMeta =
      const VerificationMeta('latestPurchasePrice');
  @override
  late final GeneratedColumn<double> latestPurchasePrice =
      GeneratedColumn<double>('latest_purchase_price', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _averageUnitCostMeta =
      const VerificationMeta('averageUnitCost');
  @override
  late final GeneratedColumn<double> averageUnitCost = GeneratedColumn<double>(
      'average_unit_cost', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        name,
        urduName,
        unit,
        currentStock,
        minThreshold,
        latestPurchasePrice,
        averageUnitCost,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'raw_material_inventory';
  @override
  VerificationContext validateIntegrity(Insertable<RawMaterialEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('urdu_name')) {
      context.handle(_urduNameMeta,
          urduName.isAcceptableOrUnknown(data['urdu_name']!, _urduNameMeta));
    } else if (isInserting) {
      context.missing(_urduNameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
          _unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('current_stock')) {
      context.handle(
          _currentStockMeta,
          currentStock.isAcceptableOrUnknown(
              data['current_stock']!, _currentStockMeta));
    }
    if (data.containsKey('min_threshold')) {
      context.handle(
          _minThresholdMeta,
          minThreshold.isAcceptableOrUnknown(
              data['min_threshold']!, _minThresholdMeta));
    }
    if (data.containsKey('latest_purchase_price')) {
      context.handle(
          _latestPurchasePriceMeta,
          latestPurchasePrice.isAcceptableOrUnknown(
              data['latest_purchase_price']!, _latestPurchasePriceMeta));
    }
    if (data.containsKey('average_unit_cost')) {
      context.handle(
          _averageUnitCostMeta,
          averageUnitCost.isAcceptableOrUnknown(
              data['average_unit_cost']!, _averageUnitCostMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RawMaterialEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RawMaterialEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      urduName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}urdu_name'])!,
      unit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit'])!,
      currentStock: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}current_stock'])!,
      minThreshold: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}min_threshold'])!,
      latestPurchasePrice: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}latest_purchase_price'])!,
      averageUnitCost: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}average_unit_cost'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $RawMaterialInventoryTable createAlias(String alias) {
    return $RawMaterialInventoryTable(attachedDatabase, alias);
  }
}

class RawMaterialEntry extends DataClass
    implements Insertable<RawMaterialEntry> {
  final String id;
  final String businessId;
  final String name;
  final String urduName;
  final String unit;
  final double currentStock;
  final double minThreshold;
  final double latestPurchasePrice;
  final double averageUnitCost;
  final DateTime updatedAt;
  const RawMaterialEntry(
      {required this.id,
      required this.businessId,
      required this.name,
      required this.urduName,
      required this.unit,
      required this.currentStock,
      required this.minThreshold,
      required this.latestPurchasePrice,
      required this.averageUnitCost,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['name'] = Variable<String>(name);
    map['urdu_name'] = Variable<String>(urduName);
    map['unit'] = Variable<String>(unit);
    map['current_stock'] = Variable<double>(currentStock);
    map['min_threshold'] = Variable<double>(minThreshold);
    map['latest_purchase_price'] = Variable<double>(latestPurchasePrice);
    map['average_unit_cost'] = Variable<double>(averageUnitCost);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RawMaterialInventoryCompanion toCompanion(bool nullToAbsent) {
    return RawMaterialInventoryCompanion(
      id: Value(id),
      businessId: Value(businessId),
      name: Value(name),
      urduName: Value(urduName),
      unit: Value(unit),
      currentStock: Value(currentStock),
      minThreshold: Value(minThreshold),
      latestPurchasePrice: Value(latestPurchasePrice),
      averageUnitCost: Value(averageUnitCost),
      updatedAt: Value(updatedAt),
    );
  }

  factory RawMaterialEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RawMaterialEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      urduName: serializer.fromJson<String>(json['urduName']),
      unit: serializer.fromJson<String>(json['unit']),
      currentStock: serializer.fromJson<double>(json['currentStock']),
      minThreshold: serializer.fromJson<double>(json['minThreshold']),
      latestPurchasePrice:
          serializer.fromJson<double>(json['latestPurchasePrice']),
      averageUnitCost: serializer.fromJson<double>(json['averageUnitCost']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'name': serializer.toJson<String>(name),
      'urduName': serializer.toJson<String>(urduName),
      'unit': serializer.toJson<String>(unit),
      'currentStock': serializer.toJson<double>(currentStock),
      'minThreshold': serializer.toJson<double>(minThreshold),
      'latestPurchasePrice': serializer.toJson<double>(latestPurchasePrice),
      'averageUnitCost': serializer.toJson<double>(averageUnitCost),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RawMaterialEntry copyWith(
          {String? id,
          String? businessId,
          String? name,
          String? urduName,
          String? unit,
          double? currentStock,
          double? minThreshold,
          double? latestPurchasePrice,
          double? averageUnitCost,
          DateTime? updatedAt}) =>
      RawMaterialEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        name: name ?? this.name,
        urduName: urduName ?? this.urduName,
        unit: unit ?? this.unit,
        currentStock: currentStock ?? this.currentStock,
        minThreshold: minThreshold ?? this.minThreshold,
        latestPurchasePrice: latestPurchasePrice ?? this.latestPurchasePrice,
        averageUnitCost: averageUnitCost ?? this.averageUnitCost,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  RawMaterialEntry copyWithCompanion(RawMaterialInventoryCompanion data) {
    return RawMaterialEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      urduName: data.urduName.present ? data.urduName.value : this.urduName,
      unit: data.unit.present ? data.unit.value : this.unit,
      currentStock: data.currentStock.present
          ? data.currentStock.value
          : this.currentStock,
      minThreshold: data.minThreshold.present
          ? data.minThreshold.value
          : this.minThreshold,
      latestPurchasePrice: data.latestPurchasePrice.present
          ? data.latestPurchasePrice.value
          : this.latestPurchasePrice,
      averageUnitCost: data.averageUnitCost.present
          ? data.averageUnitCost.value
          : this.averageUnitCost,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RawMaterialEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('urduName: $urduName, ')
          ..write('unit: $unit, ')
          ..write('currentStock: $currentStock, ')
          ..write('minThreshold: $minThreshold, ')
          ..write('latestPurchasePrice: $latestPurchasePrice, ')
          ..write('averageUnitCost: $averageUnitCost, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      name,
      urduName,
      unit,
      currentStock,
      minThreshold,
      latestPurchasePrice,
      averageUnitCost,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RawMaterialEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.urduName == this.urduName &&
          other.unit == this.unit &&
          other.currentStock == this.currentStock &&
          other.minThreshold == this.minThreshold &&
          other.latestPurchasePrice == this.latestPurchasePrice &&
          other.averageUnitCost == this.averageUnitCost &&
          other.updatedAt == this.updatedAt);
}

class RawMaterialInventoryCompanion extends UpdateCompanion<RawMaterialEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> name;
  final Value<String> urduName;
  final Value<String> unit;
  final Value<double> currentStock;
  final Value<double> minThreshold;
  final Value<double> latestPurchasePrice;
  final Value<double> averageUnitCost;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RawMaterialInventoryCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.urduName = const Value.absent(),
    this.unit = const Value.absent(),
    this.currentStock = const Value.absent(),
    this.minThreshold = const Value.absent(),
    this.latestPurchasePrice = const Value.absent(),
    this.averageUnitCost = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RawMaterialInventoryCompanion.insert({
    required String id,
    required String businessId,
    required String name,
    required String urduName,
    required String unit,
    this.currentStock = const Value.absent(),
    this.minThreshold = const Value.absent(),
    this.latestPurchasePrice = const Value.absent(),
    this.averageUnitCost = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        name = Value(name),
        urduName = Value(urduName),
        unit = Value(unit);
  static Insertable<RawMaterialEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<String>? urduName,
    Expression<String>? unit,
    Expression<double>? currentStock,
    Expression<double>? minThreshold,
    Expression<double>? latestPurchasePrice,
    Expression<double>? averageUnitCost,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (name != null) 'name': name,
      if (urduName != null) 'urdu_name': urduName,
      if (unit != null) 'unit': unit,
      if (currentStock != null) 'current_stock': currentStock,
      if (minThreshold != null) 'min_threshold': minThreshold,
      if (latestPurchasePrice != null)
        'latest_purchase_price': latestPurchasePrice,
      if (averageUnitCost != null) 'average_unit_cost': averageUnitCost,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RawMaterialInventoryCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? name,
      Value<String>? urduName,
      Value<String>? unit,
      Value<double>? currentStock,
      Value<double>? minThreshold,
      Value<double>? latestPurchasePrice,
      Value<double>? averageUnitCost,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return RawMaterialInventoryCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      urduName: urduName ?? this.urduName,
      unit: unit ?? this.unit,
      currentStock: currentStock ?? this.currentStock,
      minThreshold: minThreshold ?? this.minThreshold,
      latestPurchasePrice: latestPurchasePrice ?? this.latestPurchasePrice,
      averageUnitCost: averageUnitCost ?? this.averageUnitCost,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (urduName.present) {
      map['urdu_name'] = Variable<String>(urduName.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (currentStock.present) {
      map['current_stock'] = Variable<double>(currentStock.value);
    }
    if (minThreshold.present) {
      map['min_threshold'] = Variable<double>(minThreshold.value);
    }
    if (latestPurchasePrice.present) {
      map['latest_purchase_price'] =
          Variable<double>(latestPurchasePrice.value);
    }
    if (averageUnitCost.present) {
      map['average_unit_cost'] = Variable<double>(averageUnitCost.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RawMaterialInventoryCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('urduName: $urduName, ')
          ..write('unit: $unit, ')
          ..write('currentStock: $currentStock, ')
          ..write('minThreshold: $minThreshold, ')
          ..write('latestPurchasePrice: $latestPurchasePrice, ')
          ..write('averageUnitCost: $averageUnitCost, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockAuditLogsTable extends StockAuditLogs
    with TableInfo<$StockAuditLogsTable, StockAuditLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockAuditLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _materialIdMeta =
      const VerificationMeta('materialId');
  @override
  late final GeneratedColumn<String> materialId = GeneratedColumn<String>(
      'material_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _auditTimestampMeta =
      const VerificationMeta('auditTimestamp');
  @override
  late final GeneratedColumn<DateTime> auditTimestamp =
      GeneratedColumn<DateTime>('audit_timestamp', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _auditedByMeta =
      const VerificationMeta('auditedBy');
  @override
  late final GeneratedColumn<String> auditedBy = GeneratedColumn<String>(
      'audited_by', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Owner'));
  static const VerificationMeta _expectedStockMeta =
      const VerificationMeta('expectedStock');
  @override
  late final GeneratedColumn<double> expectedStock = GeneratedColumn<double>(
      'expected_stock', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _actualPhysicalStockMeta =
      const VerificationMeta('actualPhysicalStock');
  @override
  late final GeneratedColumn<double> actualPhysicalStock =
      GeneratedColumn<double>('actual_physical_stock', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _varianceQuantityMeta =
      const VerificationMeta('varianceQuantity');
  @override
  late final GeneratedColumn<double> varianceQuantity = GeneratedColumn<double>(
      'variance_quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _variancePercentageMeta =
      const VerificationMeta('variancePercentage');
  @override
  late final GeneratedColumn<double> variancePercentage =
      GeneratedColumn<double>('variance_percentage', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _varianceLossAmountMeta =
      const VerificationMeta('varianceLossAmount');
  @override
  late final GeneratedColumn<double> varianceLossAmount =
      GeneratedColumn<double>('variance_loss_amount', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _alertTriggeredMeta =
      const VerificationMeta('alertTriggered');
  @override
  late final GeneratedColumn<bool> alertTriggered = GeneratedColumn<bool>(
      'alert_triggered', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("alert_triggered" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _actionTakenMeta =
      const VerificationMeta('actionTaken');
  @override
  late final GeneratedColumn<String> actionTaken = GeneratedColumn<String>(
      'action_taken', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        materialId,
        auditTimestamp,
        auditedBy,
        expectedStock,
        actualPhysicalStock,
        varianceQuantity,
        variancePercentage,
        varianceLossAmount,
        alertTriggered,
        actionTaken,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_audit_logs';
  @override
  VerificationContext validateIntegrity(Insertable<StockAuditLogEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('material_id')) {
      context.handle(
          _materialIdMeta,
          materialId.isAcceptableOrUnknown(
              data['material_id']!, _materialIdMeta));
    } else if (isInserting) {
      context.missing(_materialIdMeta);
    }
    if (data.containsKey('audit_timestamp')) {
      context.handle(
          _auditTimestampMeta,
          auditTimestamp.isAcceptableOrUnknown(
              data['audit_timestamp']!, _auditTimestampMeta));
    } else if (isInserting) {
      context.missing(_auditTimestampMeta);
    }
    if (data.containsKey('audited_by')) {
      context.handle(_auditedByMeta,
          auditedBy.isAcceptableOrUnknown(data['audited_by']!, _auditedByMeta));
    }
    if (data.containsKey('expected_stock')) {
      context.handle(
          _expectedStockMeta,
          expectedStock.isAcceptableOrUnknown(
              data['expected_stock']!, _expectedStockMeta));
    } else if (isInserting) {
      context.missing(_expectedStockMeta);
    }
    if (data.containsKey('actual_physical_stock')) {
      context.handle(
          _actualPhysicalStockMeta,
          actualPhysicalStock.isAcceptableOrUnknown(
              data['actual_physical_stock']!, _actualPhysicalStockMeta));
    } else if (isInserting) {
      context.missing(_actualPhysicalStockMeta);
    }
    if (data.containsKey('variance_quantity')) {
      context.handle(
          _varianceQuantityMeta,
          varianceQuantity.isAcceptableOrUnknown(
              data['variance_quantity']!, _varianceQuantityMeta));
    } else if (isInserting) {
      context.missing(_varianceQuantityMeta);
    }
    if (data.containsKey('variance_percentage')) {
      context.handle(
          _variancePercentageMeta,
          variancePercentage.isAcceptableOrUnknown(
              data['variance_percentage']!, _variancePercentageMeta));
    } else if (isInserting) {
      context.missing(_variancePercentageMeta);
    }
    if (data.containsKey('variance_loss_amount')) {
      context.handle(
          _varianceLossAmountMeta,
          varianceLossAmount.isAcceptableOrUnknown(
              data['variance_loss_amount']!, _varianceLossAmountMeta));
    } else if (isInserting) {
      context.missing(_varianceLossAmountMeta);
    }
    if (data.containsKey('alert_triggered')) {
      context.handle(
          _alertTriggeredMeta,
          alertTriggered.isAcceptableOrUnknown(
              data['alert_triggered']!, _alertTriggeredMeta));
    }
    if (data.containsKey('action_taken')) {
      context.handle(
          _actionTakenMeta,
          actionTaken.isAcceptableOrUnknown(
              data['action_taken']!, _actionTakenMeta));
    } else if (isInserting) {
      context.missing(_actionTakenMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockAuditLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockAuditLogEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      materialId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}material_id'])!,
      auditTimestamp: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}audit_timestamp'])!,
      auditedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}audited_by'])!,
      expectedStock: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}expected_stock'])!,
      actualPhysicalStock: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}actual_physical_stock'])!,
      varianceQuantity: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}variance_quantity'])!,
      variancePercentage: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}variance_percentage'])!,
      varianceLossAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}variance_loss_amount'])!,
      alertTriggered: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}alert_triggered'])!,
      actionTaken: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action_taken'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $StockAuditLogsTable createAlias(String alias) {
    return $StockAuditLogsTable(attachedDatabase, alias);
  }
}

class StockAuditLogEntry extends DataClass
    implements Insertable<StockAuditLogEntry> {
  final String id;
  final String businessId;
  final String materialId;
  final DateTime auditTimestamp;
  final String auditedBy;
  final double expectedStock;
  final double actualPhysicalStock;
  final double varianceQuantity;
  final double variancePercentage;
  final double varianceLossAmount;
  final bool alertTriggered;
  final String actionTaken;
  final DateTime createdAt;
  const StockAuditLogEntry(
      {required this.id,
      required this.businessId,
      required this.materialId,
      required this.auditTimestamp,
      required this.auditedBy,
      required this.expectedStock,
      required this.actualPhysicalStock,
      required this.varianceQuantity,
      required this.variancePercentage,
      required this.varianceLossAmount,
      required this.alertTriggered,
      required this.actionTaken,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['material_id'] = Variable<String>(materialId);
    map['audit_timestamp'] = Variable<DateTime>(auditTimestamp);
    map['audited_by'] = Variable<String>(auditedBy);
    map['expected_stock'] = Variable<double>(expectedStock);
    map['actual_physical_stock'] = Variable<double>(actualPhysicalStock);
    map['variance_quantity'] = Variable<double>(varianceQuantity);
    map['variance_percentage'] = Variable<double>(variancePercentage);
    map['variance_loss_amount'] = Variable<double>(varianceLossAmount);
    map['alert_triggered'] = Variable<bool>(alertTriggered);
    map['action_taken'] = Variable<String>(actionTaken);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StockAuditLogsCompanion toCompanion(bool nullToAbsent) {
    return StockAuditLogsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      materialId: Value(materialId),
      auditTimestamp: Value(auditTimestamp),
      auditedBy: Value(auditedBy),
      expectedStock: Value(expectedStock),
      actualPhysicalStock: Value(actualPhysicalStock),
      varianceQuantity: Value(varianceQuantity),
      variancePercentage: Value(variancePercentage),
      varianceLossAmount: Value(varianceLossAmount),
      alertTriggered: Value(alertTriggered),
      actionTaken: Value(actionTaken),
      createdAt: Value(createdAt),
    );
  }

  factory StockAuditLogEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockAuditLogEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      materialId: serializer.fromJson<String>(json['materialId']),
      auditTimestamp: serializer.fromJson<DateTime>(json['auditTimestamp']),
      auditedBy: serializer.fromJson<String>(json['auditedBy']),
      expectedStock: serializer.fromJson<double>(json['expectedStock']),
      actualPhysicalStock:
          serializer.fromJson<double>(json['actualPhysicalStock']),
      varianceQuantity: serializer.fromJson<double>(json['varianceQuantity']),
      variancePercentage:
          serializer.fromJson<double>(json['variancePercentage']),
      varianceLossAmount:
          serializer.fromJson<double>(json['varianceLossAmount']),
      alertTriggered: serializer.fromJson<bool>(json['alertTriggered']),
      actionTaken: serializer.fromJson<String>(json['actionTaken']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'materialId': serializer.toJson<String>(materialId),
      'auditTimestamp': serializer.toJson<DateTime>(auditTimestamp),
      'auditedBy': serializer.toJson<String>(auditedBy),
      'expectedStock': serializer.toJson<double>(expectedStock),
      'actualPhysicalStock': serializer.toJson<double>(actualPhysicalStock),
      'varianceQuantity': serializer.toJson<double>(varianceQuantity),
      'variancePercentage': serializer.toJson<double>(variancePercentage),
      'varianceLossAmount': serializer.toJson<double>(varianceLossAmount),
      'alertTriggered': serializer.toJson<bool>(alertTriggered),
      'actionTaken': serializer.toJson<String>(actionTaken),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StockAuditLogEntry copyWith(
          {String? id,
          String? businessId,
          String? materialId,
          DateTime? auditTimestamp,
          String? auditedBy,
          double? expectedStock,
          double? actualPhysicalStock,
          double? varianceQuantity,
          double? variancePercentage,
          double? varianceLossAmount,
          bool? alertTriggered,
          String? actionTaken,
          DateTime? createdAt}) =>
      StockAuditLogEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        materialId: materialId ?? this.materialId,
        auditTimestamp: auditTimestamp ?? this.auditTimestamp,
        auditedBy: auditedBy ?? this.auditedBy,
        expectedStock: expectedStock ?? this.expectedStock,
        actualPhysicalStock: actualPhysicalStock ?? this.actualPhysicalStock,
        varianceQuantity: varianceQuantity ?? this.varianceQuantity,
        variancePercentage: variancePercentage ?? this.variancePercentage,
        varianceLossAmount: varianceLossAmount ?? this.varianceLossAmount,
        alertTriggered: alertTriggered ?? this.alertTriggered,
        actionTaken: actionTaken ?? this.actionTaken,
        createdAt: createdAt ?? this.createdAt,
      );
  StockAuditLogEntry copyWithCompanion(StockAuditLogsCompanion data) {
    return StockAuditLogEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      materialId:
          data.materialId.present ? data.materialId.value : this.materialId,
      auditTimestamp: data.auditTimestamp.present
          ? data.auditTimestamp.value
          : this.auditTimestamp,
      auditedBy: data.auditedBy.present ? data.auditedBy.value : this.auditedBy,
      expectedStock: data.expectedStock.present
          ? data.expectedStock.value
          : this.expectedStock,
      actualPhysicalStock: data.actualPhysicalStock.present
          ? data.actualPhysicalStock.value
          : this.actualPhysicalStock,
      varianceQuantity: data.varianceQuantity.present
          ? data.varianceQuantity.value
          : this.varianceQuantity,
      variancePercentage: data.variancePercentage.present
          ? data.variancePercentage.value
          : this.variancePercentage,
      varianceLossAmount: data.varianceLossAmount.present
          ? data.varianceLossAmount.value
          : this.varianceLossAmount,
      alertTriggered: data.alertTriggered.present
          ? data.alertTriggered.value
          : this.alertTriggered,
      actionTaken:
          data.actionTaken.present ? data.actionTaken.value : this.actionTaken,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockAuditLogEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('materialId: $materialId, ')
          ..write('auditTimestamp: $auditTimestamp, ')
          ..write('auditedBy: $auditedBy, ')
          ..write('expectedStock: $expectedStock, ')
          ..write('actualPhysicalStock: $actualPhysicalStock, ')
          ..write('varianceQuantity: $varianceQuantity, ')
          ..write('variancePercentage: $variancePercentage, ')
          ..write('varianceLossAmount: $varianceLossAmount, ')
          ..write('alertTriggered: $alertTriggered, ')
          ..write('actionTaken: $actionTaken, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      materialId,
      auditTimestamp,
      auditedBy,
      expectedStock,
      actualPhysicalStock,
      varianceQuantity,
      variancePercentage,
      varianceLossAmount,
      alertTriggered,
      actionTaken,
      createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockAuditLogEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.materialId == this.materialId &&
          other.auditTimestamp == this.auditTimestamp &&
          other.auditedBy == this.auditedBy &&
          other.expectedStock == this.expectedStock &&
          other.actualPhysicalStock == this.actualPhysicalStock &&
          other.varianceQuantity == this.varianceQuantity &&
          other.variancePercentage == this.variancePercentage &&
          other.varianceLossAmount == this.varianceLossAmount &&
          other.alertTriggered == this.alertTriggered &&
          other.actionTaken == this.actionTaken &&
          other.createdAt == this.createdAt);
}

class StockAuditLogsCompanion extends UpdateCompanion<StockAuditLogEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> materialId;
  final Value<DateTime> auditTimestamp;
  final Value<String> auditedBy;
  final Value<double> expectedStock;
  final Value<double> actualPhysicalStock;
  final Value<double> varianceQuantity;
  final Value<double> variancePercentage;
  final Value<double> varianceLossAmount;
  final Value<bool> alertTriggered;
  final Value<String> actionTaken;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StockAuditLogsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.materialId = const Value.absent(),
    this.auditTimestamp = const Value.absent(),
    this.auditedBy = const Value.absent(),
    this.expectedStock = const Value.absent(),
    this.actualPhysicalStock = const Value.absent(),
    this.varianceQuantity = const Value.absent(),
    this.variancePercentage = const Value.absent(),
    this.varianceLossAmount = const Value.absent(),
    this.alertTriggered = const Value.absent(),
    this.actionTaken = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockAuditLogsCompanion.insert({
    required String id,
    required String businessId,
    required String materialId,
    required DateTime auditTimestamp,
    this.auditedBy = const Value.absent(),
    required double expectedStock,
    required double actualPhysicalStock,
    required double varianceQuantity,
    required double variancePercentage,
    required double varianceLossAmount,
    this.alertTriggered = const Value.absent(),
    required String actionTaken,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        materialId = Value(materialId),
        auditTimestamp = Value(auditTimestamp),
        expectedStock = Value(expectedStock),
        actualPhysicalStock = Value(actualPhysicalStock),
        varianceQuantity = Value(varianceQuantity),
        variancePercentage = Value(variancePercentage),
        varianceLossAmount = Value(varianceLossAmount),
        actionTaken = Value(actionTaken);
  static Insertable<StockAuditLogEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? materialId,
    Expression<DateTime>? auditTimestamp,
    Expression<String>? auditedBy,
    Expression<double>? expectedStock,
    Expression<double>? actualPhysicalStock,
    Expression<double>? varianceQuantity,
    Expression<double>? variancePercentage,
    Expression<double>? varianceLossAmount,
    Expression<bool>? alertTriggered,
    Expression<String>? actionTaken,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (materialId != null) 'material_id': materialId,
      if (auditTimestamp != null) 'audit_timestamp': auditTimestamp,
      if (auditedBy != null) 'audited_by': auditedBy,
      if (expectedStock != null) 'expected_stock': expectedStock,
      if (actualPhysicalStock != null)
        'actual_physical_stock': actualPhysicalStock,
      if (varianceQuantity != null) 'variance_quantity': varianceQuantity,
      if (variancePercentage != null) 'variance_percentage': variancePercentage,
      if (varianceLossAmount != null)
        'variance_loss_amount': varianceLossAmount,
      if (alertTriggered != null) 'alert_triggered': alertTriggered,
      if (actionTaken != null) 'action_taken': actionTaken,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockAuditLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? materialId,
      Value<DateTime>? auditTimestamp,
      Value<String>? auditedBy,
      Value<double>? expectedStock,
      Value<double>? actualPhysicalStock,
      Value<double>? varianceQuantity,
      Value<double>? variancePercentage,
      Value<double>? varianceLossAmount,
      Value<bool>? alertTriggered,
      Value<String>? actionTaken,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return StockAuditLogsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      materialId: materialId ?? this.materialId,
      auditTimestamp: auditTimestamp ?? this.auditTimestamp,
      auditedBy: auditedBy ?? this.auditedBy,
      expectedStock: expectedStock ?? this.expectedStock,
      actualPhysicalStock: actualPhysicalStock ?? this.actualPhysicalStock,
      varianceQuantity: varianceQuantity ?? this.varianceQuantity,
      variancePercentage: variancePercentage ?? this.variancePercentage,
      varianceLossAmount: varianceLossAmount ?? this.varianceLossAmount,
      alertTriggered: alertTriggered ?? this.alertTriggered,
      actionTaken: actionTaken ?? this.actionTaken,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (materialId.present) {
      map['material_id'] = Variable<String>(materialId.value);
    }
    if (auditTimestamp.present) {
      map['audit_timestamp'] = Variable<DateTime>(auditTimestamp.value);
    }
    if (auditedBy.present) {
      map['audited_by'] = Variable<String>(auditedBy.value);
    }
    if (expectedStock.present) {
      map['expected_stock'] = Variable<double>(expectedStock.value);
    }
    if (actualPhysicalStock.present) {
      map['actual_physical_stock'] =
          Variable<double>(actualPhysicalStock.value);
    }
    if (varianceQuantity.present) {
      map['variance_quantity'] = Variable<double>(varianceQuantity.value);
    }
    if (variancePercentage.present) {
      map['variance_percentage'] = Variable<double>(variancePercentage.value);
    }
    if (varianceLossAmount.present) {
      map['variance_loss_amount'] = Variable<double>(varianceLossAmount.value);
    }
    if (alertTriggered.present) {
      map['alert_triggered'] = Variable<bool>(alertTriggered.value);
    }
    if (actionTaken.present) {
      map['action_taken'] = Variable<String>(actionTaken.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockAuditLogsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('materialId: $materialId, ')
          ..write('auditTimestamp: $auditTimestamp, ')
          ..write('auditedBy: $auditedBy, ')
          ..write('expectedStock: $expectedStock, ')
          ..write('actualPhysicalStock: $actualPhysicalStock, ')
          ..write('varianceQuantity: $varianceQuantity, ')
          ..write('variancePercentage: $variancePercentage, ')
          ..write('varianceLossAmount: $varianceLossAmount, ')
          ..write('alertTriggered: $alertTriggered, ')
          ..write('actionTaken: $actionTaken, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RawMaterialPriceHistoryTable extends RawMaterialPriceHistory
    with TableInfo<$RawMaterialPriceHistoryTable, PriceHistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RawMaterialPriceHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _materialIdMeta =
      const VerificationMeta('materialId');
  @override
  late final GeneratedColumn<String> materialId = GeneratedColumn<String>(
      'material_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _purchaseDateMeta =
      const VerificationMeta('purchaseDate');
  @override
  late final GeneratedColumn<DateTime> purchaseDate = GeneratedColumn<DateTime>(
      'purchase_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _supplierIdMeta =
      const VerificationMeta('supplierId');
  @override
  late final GeneratedColumn<String> supplierId = GeneratedColumn<String>(
      'supplier_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _quantityBoughtMeta =
      const VerificationMeta('quantityBought');
  @override
  late final GeneratedColumn<double> quantityBought = GeneratedColumn<double>(
      'quantity_bought', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _pricePerUnitMeta =
      const VerificationMeta('pricePerUnit');
  @override
  late final GeneratedColumn<double> pricePerUnit = GeneratedColumn<double>(
      'price_per_unit', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _inflationDeltaPctMeta =
      const VerificationMeta('inflationDeltaPct');
  @override
  late final GeneratedColumn<double> inflationDeltaPct =
      GeneratedColumn<double>('inflation_delta_pct', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        materialId,
        purchaseDate,
        supplierId,
        quantityBought,
        pricePerUnit,
        inflationDeltaPct,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'raw_material_price_history';
  @override
  VerificationContext validateIntegrity(Insertable<PriceHistoryEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('material_id')) {
      context.handle(
          _materialIdMeta,
          materialId.isAcceptableOrUnknown(
              data['material_id']!, _materialIdMeta));
    } else if (isInserting) {
      context.missing(_materialIdMeta);
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
          _purchaseDateMeta,
          purchaseDate.isAcceptableOrUnknown(
              data['purchase_date']!, _purchaseDateMeta));
    } else if (isInserting) {
      context.missing(_purchaseDateMeta);
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
          _supplierIdMeta,
          supplierId.isAcceptableOrUnknown(
              data['supplier_id']!, _supplierIdMeta));
    }
    if (data.containsKey('quantity_bought')) {
      context.handle(
          _quantityBoughtMeta,
          quantityBought.isAcceptableOrUnknown(
              data['quantity_bought']!, _quantityBoughtMeta));
    } else if (isInserting) {
      context.missing(_quantityBoughtMeta);
    }
    if (data.containsKey('price_per_unit')) {
      context.handle(
          _pricePerUnitMeta,
          pricePerUnit.isAcceptableOrUnknown(
              data['price_per_unit']!, _pricePerUnitMeta));
    } else if (isInserting) {
      context.missing(_pricePerUnitMeta);
    }
    if (data.containsKey('inflation_delta_pct')) {
      context.handle(
          _inflationDeltaPctMeta,
          inflationDeltaPct.isAcceptableOrUnknown(
              data['inflation_delta_pct']!, _inflationDeltaPctMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PriceHistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceHistoryEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      materialId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}material_id'])!,
      purchaseDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}purchase_date'])!,
      supplierId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}supplier_id']),
      quantityBought: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}quantity_bought'])!,
      pricePerUnit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}price_per_unit'])!,
      inflationDeltaPct: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}inflation_delta_pct'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $RawMaterialPriceHistoryTable createAlias(String alias) {
    return $RawMaterialPriceHistoryTable(attachedDatabase, alias);
  }
}

class PriceHistoryEntry extends DataClass
    implements Insertable<PriceHistoryEntry> {
  final String id;
  final String businessId;
  final String materialId;
  final DateTime purchaseDate;
  final String? supplierId;
  final double quantityBought;
  final double pricePerUnit;
  final double inflationDeltaPct;
  final DateTime createdAt;
  const PriceHistoryEntry(
      {required this.id,
      required this.businessId,
      required this.materialId,
      required this.purchaseDate,
      this.supplierId,
      required this.quantityBought,
      required this.pricePerUnit,
      required this.inflationDeltaPct,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['material_id'] = Variable<String>(materialId);
    map['purchase_date'] = Variable<DateTime>(purchaseDate);
    if (!nullToAbsent || supplierId != null) {
      map['supplier_id'] = Variable<String>(supplierId);
    }
    map['quantity_bought'] = Variable<double>(quantityBought);
    map['price_per_unit'] = Variable<double>(pricePerUnit);
    map['inflation_delta_pct'] = Variable<double>(inflationDeltaPct);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RawMaterialPriceHistoryCompanion toCompanion(bool nullToAbsent) {
    return RawMaterialPriceHistoryCompanion(
      id: Value(id),
      businessId: Value(businessId),
      materialId: Value(materialId),
      purchaseDate: Value(purchaseDate),
      supplierId: supplierId == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierId),
      quantityBought: Value(quantityBought),
      pricePerUnit: Value(pricePerUnit),
      inflationDeltaPct: Value(inflationDeltaPct),
      createdAt: Value(createdAt),
    );
  }

  factory PriceHistoryEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceHistoryEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      materialId: serializer.fromJson<String>(json['materialId']),
      purchaseDate: serializer.fromJson<DateTime>(json['purchaseDate']),
      supplierId: serializer.fromJson<String?>(json['supplierId']),
      quantityBought: serializer.fromJson<double>(json['quantityBought']),
      pricePerUnit: serializer.fromJson<double>(json['pricePerUnit']),
      inflationDeltaPct: serializer.fromJson<double>(json['inflationDeltaPct']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'materialId': serializer.toJson<String>(materialId),
      'purchaseDate': serializer.toJson<DateTime>(purchaseDate),
      'supplierId': serializer.toJson<String?>(supplierId),
      'quantityBought': serializer.toJson<double>(quantityBought),
      'pricePerUnit': serializer.toJson<double>(pricePerUnit),
      'inflationDeltaPct': serializer.toJson<double>(inflationDeltaPct),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PriceHistoryEntry copyWith(
          {String? id,
          String? businessId,
          String? materialId,
          DateTime? purchaseDate,
          Value<String?> supplierId = const Value.absent(),
          double? quantityBought,
          double? pricePerUnit,
          double? inflationDeltaPct,
          DateTime? createdAt}) =>
      PriceHistoryEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        materialId: materialId ?? this.materialId,
        purchaseDate: purchaseDate ?? this.purchaseDate,
        supplierId: supplierId.present ? supplierId.value : this.supplierId,
        quantityBought: quantityBought ?? this.quantityBought,
        pricePerUnit: pricePerUnit ?? this.pricePerUnit,
        inflationDeltaPct: inflationDeltaPct ?? this.inflationDeltaPct,
        createdAt: createdAt ?? this.createdAt,
      );
  PriceHistoryEntry copyWithCompanion(RawMaterialPriceHistoryCompanion data) {
    return PriceHistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      materialId:
          data.materialId.present ? data.materialId.value : this.materialId,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      supplierId:
          data.supplierId.present ? data.supplierId.value : this.supplierId,
      quantityBought: data.quantityBought.present
          ? data.quantityBought.value
          : this.quantityBought,
      pricePerUnit: data.pricePerUnit.present
          ? data.pricePerUnit.value
          : this.pricePerUnit,
      inflationDeltaPct: data.inflationDeltaPct.present
          ? data.inflationDeltaPct.value
          : this.inflationDeltaPct,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceHistoryEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('materialId: $materialId, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('supplierId: $supplierId, ')
          ..write('quantityBought: $quantityBought, ')
          ..write('pricePerUnit: $pricePerUnit, ')
          ..write('inflationDeltaPct: $inflationDeltaPct, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessId, materialId, purchaseDate,
      supplierId, quantityBought, pricePerUnit, inflationDeltaPct, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceHistoryEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.materialId == this.materialId &&
          other.purchaseDate == this.purchaseDate &&
          other.supplierId == this.supplierId &&
          other.quantityBought == this.quantityBought &&
          other.pricePerUnit == this.pricePerUnit &&
          other.inflationDeltaPct == this.inflationDeltaPct &&
          other.createdAt == this.createdAt);
}

class RawMaterialPriceHistoryCompanion
    extends UpdateCompanion<PriceHistoryEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> materialId;
  final Value<DateTime> purchaseDate;
  final Value<String?> supplierId;
  final Value<double> quantityBought;
  final Value<double> pricePerUnit;
  final Value<double> inflationDeltaPct;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const RawMaterialPriceHistoryCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.materialId = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.quantityBought = const Value.absent(),
    this.pricePerUnit = const Value.absent(),
    this.inflationDeltaPct = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RawMaterialPriceHistoryCompanion.insert({
    required String id,
    required String businessId,
    required String materialId,
    required DateTime purchaseDate,
    this.supplierId = const Value.absent(),
    required double quantityBought,
    required double pricePerUnit,
    this.inflationDeltaPct = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        materialId = Value(materialId),
        purchaseDate = Value(purchaseDate),
        quantityBought = Value(quantityBought),
        pricePerUnit = Value(pricePerUnit);
  static Insertable<PriceHistoryEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? materialId,
    Expression<DateTime>? purchaseDate,
    Expression<String>? supplierId,
    Expression<double>? quantityBought,
    Expression<double>? pricePerUnit,
    Expression<double>? inflationDeltaPct,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (materialId != null) 'material_id': materialId,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (supplierId != null) 'supplier_id': supplierId,
      if (quantityBought != null) 'quantity_bought': quantityBought,
      if (pricePerUnit != null) 'price_per_unit': pricePerUnit,
      if (inflationDeltaPct != null) 'inflation_delta_pct': inflationDeltaPct,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RawMaterialPriceHistoryCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? materialId,
      Value<DateTime>? purchaseDate,
      Value<String?>? supplierId,
      Value<double>? quantityBought,
      Value<double>? pricePerUnit,
      Value<double>? inflationDeltaPct,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return RawMaterialPriceHistoryCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      materialId: materialId ?? this.materialId,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      supplierId: supplierId ?? this.supplierId,
      quantityBought: quantityBought ?? this.quantityBought,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      inflationDeltaPct: inflationDeltaPct ?? this.inflationDeltaPct,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (materialId.present) {
      map['material_id'] = Variable<String>(materialId.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<String>(supplierId.value);
    }
    if (quantityBought.present) {
      map['quantity_bought'] = Variable<double>(quantityBought.value);
    }
    if (pricePerUnit.present) {
      map['price_per_unit'] = Variable<double>(pricePerUnit.value);
    }
    if (inflationDeltaPct.present) {
      map['inflation_delta_pct'] = Variable<double>(inflationDeltaPct.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RawMaterialPriceHistoryCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('materialId: $materialId, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('supplierId: $supplierId, ')
          ..write('quantityBought: $quantityBought, ')
          ..write('pricePerUnit: $pricePerUnit, ')
          ..write('inflationDeltaPct: $inflationDeltaPct, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HotelOperatingExpensesTable extends HotelOperatingExpenses
    with TableInfo<$HotelOperatingExpensesTable, HotelOperatingExpenseEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HotelOperatingExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _urduTitleMeta =
      const VerificationMeta('urduTitle');
  @override
  late final GeneratedColumn<String> urduTitle = GeneratedColumn<String>(
      'urdu_title', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _paymentModeMeta =
      const VerificationMeta('paymentMode');
  @override
  late final GeneratedColumn<String> paymentMode = GeneratedColumn<String>(
      'payment_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('cash'));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        date,
        category,
        urduTitle,
        amount,
        paymentMode,
        notes,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hotel_operating_expenses';
  @override
  VerificationContext validateIntegrity(
      Insertable<HotelOperatingExpenseEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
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
    if (data.containsKey('urdu_title')) {
      context.handle(_urduTitleMeta,
          urduTitle.isAcceptableOrUnknown(data['urdu_title']!, _urduTitleMeta));
    } else if (isInserting) {
      context.missing(_urduTitleMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('payment_mode')) {
      context.handle(
          _paymentModeMeta,
          paymentMode.isAcceptableOrUnknown(
              data['payment_mode']!, _paymentModeMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HotelOperatingExpenseEntry map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HotelOperatingExpenseEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      urduTitle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}urdu_title'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      paymentMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payment_mode'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $HotelOperatingExpensesTable createAlias(String alias) {
    return $HotelOperatingExpensesTable(attachedDatabase, alias);
  }
}

class HotelOperatingExpenseEntry extends DataClass
    implements Insertable<HotelOperatingExpenseEntry> {
  final String id;
  final String businessId;
  final DateTime date;
  final String category;
  final String urduTitle;
  final double amount;
  final String paymentMode;
  final String? notes;
  final DateTime createdAt;
  const HotelOperatingExpenseEntry(
      {required this.id,
      required this.businessId,
      required this.date,
      required this.category,
      required this.urduTitle,
      required this.amount,
      required this.paymentMode,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['date'] = Variable<DateTime>(date);
    map['category'] = Variable<String>(category);
    map['urdu_title'] = Variable<String>(urduTitle);
    map['amount'] = Variable<double>(amount);
    map['payment_mode'] = Variable<String>(paymentMode);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HotelOperatingExpensesCompanion toCompanion(bool nullToAbsent) {
    return HotelOperatingExpensesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      date: Value(date),
      category: Value(category),
      urduTitle: Value(urduTitle),
      amount: Value(amount),
      paymentMode: Value(paymentMode),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory HotelOperatingExpenseEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HotelOperatingExpenseEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      date: serializer.fromJson<DateTime>(json['date']),
      category: serializer.fromJson<String>(json['category']),
      urduTitle: serializer.fromJson<String>(json['urduTitle']),
      amount: serializer.fromJson<double>(json['amount']),
      paymentMode: serializer.fromJson<String>(json['paymentMode']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'date': serializer.toJson<DateTime>(date),
      'category': serializer.toJson<String>(category),
      'urduTitle': serializer.toJson<String>(urduTitle),
      'amount': serializer.toJson<double>(amount),
      'paymentMode': serializer.toJson<String>(paymentMode),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  HotelOperatingExpenseEntry copyWith(
          {String? id,
          String? businessId,
          DateTime? date,
          String? category,
          String? urduTitle,
          double? amount,
          String? paymentMode,
          Value<String?> notes = const Value.absent(),
          DateTime? createdAt}) =>
      HotelOperatingExpenseEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        date: date ?? this.date,
        category: category ?? this.category,
        urduTitle: urduTitle ?? this.urduTitle,
        amount: amount ?? this.amount,
        paymentMode: paymentMode ?? this.paymentMode,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  HotelOperatingExpenseEntry copyWithCompanion(
      HotelOperatingExpensesCompanion data) {
    return HotelOperatingExpenseEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      date: data.date.present ? data.date.value : this.date,
      category: data.category.present ? data.category.value : this.category,
      urduTitle: data.urduTitle.present ? data.urduTitle.value : this.urduTitle,
      amount: data.amount.present ? data.amount.value : this.amount,
      paymentMode:
          data.paymentMode.present ? data.paymentMode.value : this.paymentMode,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HotelOperatingExpenseEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('urduTitle: $urduTitle, ')
          ..write('amount: $amount, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessId, date, category, urduTitle,
      amount, paymentMode, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HotelOperatingExpenseEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.date == this.date &&
          other.category == this.category &&
          other.urduTitle == this.urduTitle &&
          other.amount == this.amount &&
          other.paymentMode == this.paymentMode &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class HotelOperatingExpensesCompanion
    extends UpdateCompanion<HotelOperatingExpenseEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<DateTime> date;
  final Value<String> category;
  final Value<String> urduTitle;
  final Value<double> amount;
  final Value<String> paymentMode;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const HotelOperatingExpensesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.date = const Value.absent(),
    this.category = const Value.absent(),
    this.urduTitle = const Value.absent(),
    this.amount = const Value.absent(),
    this.paymentMode = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HotelOperatingExpensesCompanion.insert({
    required String id,
    required String businessId,
    required DateTime date,
    required String category,
    required String urduTitle,
    required double amount,
    this.paymentMode = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        date = Value(date),
        category = Value(category),
        urduTitle = Value(urduTitle),
        amount = Value(amount);
  static Insertable<HotelOperatingExpenseEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<DateTime>? date,
    Expression<String>? category,
    Expression<String>? urduTitle,
    Expression<double>? amount,
    Expression<String>? paymentMode,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (date != null) 'date': date,
      if (category != null) 'category': category,
      if (urduTitle != null) 'urdu_title': urduTitle,
      if (amount != null) 'amount': amount,
      if (paymentMode != null) 'payment_mode': paymentMode,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HotelOperatingExpensesCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<DateTime>? date,
      Value<String>? category,
      Value<String>? urduTitle,
      Value<double>? amount,
      Value<String>? paymentMode,
      Value<String?>? notes,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return HotelOperatingExpensesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      date: date ?? this.date,
      category: category ?? this.category,
      urduTitle: urduTitle ?? this.urduTitle,
      amount: amount ?? this.amount,
      paymentMode: paymentMode ?? this.paymentMode,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (urduTitle.present) {
      map['urdu_title'] = Variable<String>(urduTitle.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (paymentMode.present) {
      map['payment_mode'] = Variable<String>(paymentMode.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HotelOperatingExpensesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('date: $date, ')
          ..write('category: $category, ')
          ..write('urduTitle: $urduTitle, ')
          ..write('amount: $amount, ')
          ..write('paymentMode: $paymentMode, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HotelFixedAssetsTable extends HotelFixedAssets
    with TableInfo<$HotelFixedAssetsTable, HotelFixedAssetEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HotelFixedAssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _urduNameMeta =
      const VerificationMeta('urduName');
  @override
  late final GeneratedColumn<String> urduName = GeneratedColumn<String>(
      'urdu_name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
      'quantity', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _purchaseCostMeta =
      const VerificationMeta('purchaseCost');
  @override
  late final GeneratedColumn<double> purchaseCost = GeneratedColumn<double>(
      'purchase_cost', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _currentValuationMeta =
      const VerificationMeta('currentValuation');
  @override
  late final GeneratedColumn<double> currentValuation = GeneratedColumn<double>(
      'current_valuation', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _acquiredDateMeta =
      const VerificationMeta('acquiredDate');
  @override
  late final GeneratedColumn<DateTime> acquiredDate = GeneratedColumn<DateTime>(
      'acquired_date', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        name,
        urduName,
        category,
        quantity,
        purchaseCost,
        currentValuation,
        acquiredDate
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hotel_fixed_assets';
  @override
  VerificationContext validateIntegrity(
      Insertable<HotelFixedAssetEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('urdu_name')) {
      context.handle(_urduNameMeta,
          urduName.isAcceptableOrUnknown(data['urdu_name']!, _urduNameMeta));
    } else if (isInserting) {
      context.missing(_urduNameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('purchase_cost')) {
      context.handle(
          _purchaseCostMeta,
          purchaseCost.isAcceptableOrUnknown(
              data['purchase_cost']!, _purchaseCostMeta));
    } else if (isInserting) {
      context.missing(_purchaseCostMeta);
    }
    if (data.containsKey('current_valuation')) {
      context.handle(
          _currentValuationMeta,
          currentValuation.isAcceptableOrUnknown(
              data['current_valuation']!, _currentValuationMeta));
    } else if (isInserting) {
      context.missing(_currentValuationMeta);
    }
    if (data.containsKey('acquired_date')) {
      context.handle(
          _acquiredDateMeta,
          acquiredDate.isAcceptableOrUnknown(
              data['acquired_date']!, _acquiredDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HotelFixedAssetEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HotelFixedAssetEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      urduName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}urdu_name'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quantity'])!,
      purchaseCost: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}purchase_cost'])!,
      currentValuation: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}current_valuation'])!,
      acquiredDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}acquired_date'])!,
    );
  }

  @override
  $HotelFixedAssetsTable createAlias(String alias) {
    return $HotelFixedAssetsTable(attachedDatabase, alias);
  }
}

class HotelFixedAssetEntry extends DataClass
    implements Insertable<HotelFixedAssetEntry> {
  final String id;
  final String businessId;
  final String name;
  final String urduName;
  final String category;
  final int quantity;
  final double purchaseCost;
  final double currentValuation;
  final DateTime acquiredDate;
  const HotelFixedAssetEntry(
      {required this.id,
      required this.businessId,
      required this.name,
      required this.urduName,
      required this.category,
      required this.quantity,
      required this.purchaseCost,
      required this.currentValuation,
      required this.acquiredDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['name'] = Variable<String>(name);
    map['urdu_name'] = Variable<String>(urduName);
    map['category'] = Variable<String>(category);
    map['quantity'] = Variable<int>(quantity);
    map['purchase_cost'] = Variable<double>(purchaseCost);
    map['current_valuation'] = Variable<double>(currentValuation);
    map['acquired_date'] = Variable<DateTime>(acquiredDate);
    return map;
  }

  HotelFixedAssetsCompanion toCompanion(bool nullToAbsent) {
    return HotelFixedAssetsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      name: Value(name),
      urduName: Value(urduName),
      category: Value(category),
      quantity: Value(quantity),
      purchaseCost: Value(purchaseCost),
      currentValuation: Value(currentValuation),
      acquiredDate: Value(acquiredDate),
    );
  }

  factory HotelFixedAssetEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HotelFixedAssetEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      urduName: serializer.fromJson<String>(json['urduName']),
      category: serializer.fromJson<String>(json['category']),
      quantity: serializer.fromJson<int>(json['quantity']),
      purchaseCost: serializer.fromJson<double>(json['purchaseCost']),
      currentValuation: serializer.fromJson<double>(json['currentValuation']),
      acquiredDate: serializer.fromJson<DateTime>(json['acquiredDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'name': serializer.toJson<String>(name),
      'urduName': serializer.toJson<String>(urduName),
      'category': serializer.toJson<String>(category),
      'quantity': serializer.toJson<int>(quantity),
      'purchaseCost': serializer.toJson<double>(purchaseCost),
      'currentValuation': serializer.toJson<double>(currentValuation),
      'acquiredDate': serializer.toJson<DateTime>(acquiredDate),
    };
  }

  HotelFixedAssetEntry copyWith(
          {String? id,
          String? businessId,
          String? name,
          String? urduName,
          String? category,
          int? quantity,
          double? purchaseCost,
          double? currentValuation,
          DateTime? acquiredDate}) =>
      HotelFixedAssetEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        name: name ?? this.name,
        urduName: urduName ?? this.urduName,
        category: category ?? this.category,
        quantity: quantity ?? this.quantity,
        purchaseCost: purchaseCost ?? this.purchaseCost,
        currentValuation: currentValuation ?? this.currentValuation,
        acquiredDate: acquiredDate ?? this.acquiredDate,
      );
  HotelFixedAssetEntry copyWithCompanion(HotelFixedAssetsCompanion data) {
    return HotelFixedAssetEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      urduName: data.urduName.present ? data.urduName.value : this.urduName,
      category: data.category.present ? data.category.value : this.category,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      purchaseCost: data.purchaseCost.present
          ? data.purchaseCost.value
          : this.purchaseCost,
      currentValuation: data.currentValuation.present
          ? data.currentValuation.value
          : this.currentValuation,
      acquiredDate: data.acquiredDate.present
          ? data.acquiredDate.value
          : this.acquiredDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HotelFixedAssetEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('urduName: $urduName, ')
          ..write('category: $category, ')
          ..write('quantity: $quantity, ')
          ..write('purchaseCost: $purchaseCost, ')
          ..write('currentValuation: $currentValuation, ')
          ..write('acquiredDate: $acquiredDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessId, name, urduName, category,
      quantity, purchaseCost, currentValuation, acquiredDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HotelFixedAssetEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.urduName == this.urduName &&
          other.category == this.category &&
          other.quantity == this.quantity &&
          other.purchaseCost == this.purchaseCost &&
          other.currentValuation == this.currentValuation &&
          other.acquiredDate == this.acquiredDate);
}

class HotelFixedAssetsCompanion extends UpdateCompanion<HotelFixedAssetEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> name;
  final Value<String> urduName;
  final Value<String> category;
  final Value<int> quantity;
  final Value<double> purchaseCost;
  final Value<double> currentValuation;
  final Value<DateTime> acquiredDate;
  final Value<int> rowid;
  const HotelFixedAssetsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.urduName = const Value.absent(),
    this.category = const Value.absent(),
    this.quantity = const Value.absent(),
    this.purchaseCost = const Value.absent(),
    this.currentValuation = const Value.absent(),
    this.acquiredDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HotelFixedAssetsCompanion.insert({
    required String id,
    required String businessId,
    required String name,
    required String urduName,
    required String category,
    required int quantity,
    required double purchaseCost,
    required double currentValuation,
    this.acquiredDate = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        name = Value(name),
        urduName = Value(urduName),
        category = Value(category),
        quantity = Value(quantity),
        purchaseCost = Value(purchaseCost),
        currentValuation = Value(currentValuation);
  static Insertable<HotelFixedAssetEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<String>? urduName,
    Expression<String>? category,
    Expression<int>? quantity,
    Expression<double>? purchaseCost,
    Expression<double>? currentValuation,
    Expression<DateTime>? acquiredDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (name != null) 'name': name,
      if (urduName != null) 'urdu_name': urduName,
      if (category != null) 'category': category,
      if (quantity != null) 'quantity': quantity,
      if (purchaseCost != null) 'purchase_cost': purchaseCost,
      if (currentValuation != null) 'current_valuation': currentValuation,
      if (acquiredDate != null) 'acquired_date': acquiredDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HotelFixedAssetsCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? name,
      Value<String>? urduName,
      Value<String>? category,
      Value<int>? quantity,
      Value<double>? purchaseCost,
      Value<double>? currentValuation,
      Value<DateTime>? acquiredDate,
      Value<int>? rowid}) {
    return HotelFixedAssetsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      urduName: urduName ?? this.urduName,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      purchaseCost: purchaseCost ?? this.purchaseCost,
      currentValuation: currentValuation ?? this.currentValuation,
      acquiredDate: acquiredDate ?? this.acquiredDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (urduName.present) {
      map['urdu_name'] = Variable<String>(urduName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (purchaseCost.present) {
      map['purchase_cost'] = Variable<double>(purchaseCost.value);
    }
    if (currentValuation.present) {
      map['current_valuation'] = Variable<double>(currentValuation.value);
    }
    if (acquiredDate.present) {
      map['acquired_date'] = Variable<DateTime>(acquiredDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HotelFixedAssetsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('urduName: $urduName, ')
          ..write('category: $category, ')
          ..write('quantity: $quantity, ')
          ..write('purchaseCost: $purchaseCost, ')
          ..write('currentValuation: $currentValuation, ')
          ..write('acquiredDate: $acquiredDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetLossLogsTable extends AssetLossLogs
    with TableInfo<$AssetLossLogsTable, AssetLossLogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetLossLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _assetIdMeta =
      const VerificationMeta('assetId');
  @override
  late final GeneratedColumn<String> assetId = GeneratedColumn<String>(
      'asset_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _lossTypeMeta =
      const VerificationMeta('lossType');
  @override
  late final GeneratedColumn<String> lossType = GeneratedColumn<String>(
      'loss_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _itemsDamagedCountMeta =
      const VerificationMeta('itemsDamagedCount');
  @override
  late final GeneratedColumn<int> itemsDamagedCount = GeneratedColumn<int>(
      'items_damaged_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _expenseAmountMeta =
      const VerificationMeta('expenseAmount');
  @override
  late final GeneratedColumn<double> expenseAmount = GeneratedColumn<double>(
      'expense_amount', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        assetId,
        date,
        lossType,
        itemsDamagedCount,
        expenseAmount,
        notes,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'asset_loss_logs';
  @override
  VerificationContext validateIntegrity(Insertable<AssetLossLogEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('asset_id')) {
      context.handle(_assetIdMeta,
          assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta));
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('loss_type')) {
      context.handle(_lossTypeMeta,
          lossType.isAcceptableOrUnknown(data['loss_type']!, _lossTypeMeta));
    } else if (isInserting) {
      context.missing(_lossTypeMeta);
    }
    if (data.containsKey('items_damaged_count')) {
      context.handle(
          _itemsDamagedCountMeta,
          itemsDamagedCount.isAcceptableOrUnknown(
              data['items_damaged_count']!, _itemsDamagedCountMeta));
    }
    if (data.containsKey('expense_amount')) {
      context.handle(
          _expenseAmountMeta,
          expenseAmount.isAcceptableOrUnknown(
              data['expense_amount']!, _expenseAmountMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssetLossLogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetLossLogEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      assetId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}asset_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      lossType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}loss_type'])!,
      itemsDamagedCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}items_damaged_count'])!,
      expenseAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}expense_amount'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AssetLossLogsTable createAlias(String alias) {
    return $AssetLossLogsTable(attachedDatabase, alias);
  }
}

class AssetLossLogEntry extends DataClass
    implements Insertable<AssetLossLogEntry> {
  final String id;
  final String businessId;
  final String assetId;
  final DateTime date;
  final String lossType;
  final int itemsDamagedCount;
  final double expenseAmount;
  final String? notes;
  final DateTime createdAt;
  const AssetLossLogEntry(
      {required this.id,
      required this.businessId,
      required this.assetId,
      required this.date,
      required this.lossType,
      required this.itemsDamagedCount,
      required this.expenseAmount,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['asset_id'] = Variable<String>(assetId);
    map['date'] = Variable<DateTime>(date);
    map['loss_type'] = Variable<String>(lossType);
    map['items_damaged_count'] = Variable<int>(itemsDamagedCount);
    map['expense_amount'] = Variable<double>(expenseAmount);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AssetLossLogsCompanion toCompanion(bool nullToAbsent) {
    return AssetLossLogsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      assetId: Value(assetId),
      date: Value(date),
      lossType: Value(lossType),
      itemsDamagedCount: Value(itemsDamagedCount),
      expenseAmount: Value(expenseAmount),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory AssetLossLogEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetLossLogEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      assetId: serializer.fromJson<String>(json['assetId']),
      date: serializer.fromJson<DateTime>(json['date']),
      lossType: serializer.fromJson<String>(json['lossType']),
      itemsDamagedCount: serializer.fromJson<int>(json['itemsDamagedCount']),
      expenseAmount: serializer.fromJson<double>(json['expenseAmount']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'assetId': serializer.toJson<String>(assetId),
      'date': serializer.toJson<DateTime>(date),
      'lossType': serializer.toJson<String>(lossType),
      'itemsDamagedCount': serializer.toJson<int>(itemsDamagedCount),
      'expenseAmount': serializer.toJson<double>(expenseAmount),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AssetLossLogEntry copyWith(
          {String? id,
          String? businessId,
          String? assetId,
          DateTime? date,
          String? lossType,
          int? itemsDamagedCount,
          double? expenseAmount,
          Value<String?> notes = const Value.absent(),
          DateTime? createdAt}) =>
      AssetLossLogEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        assetId: assetId ?? this.assetId,
        date: date ?? this.date,
        lossType: lossType ?? this.lossType,
        itemsDamagedCount: itemsDamagedCount ?? this.itemsDamagedCount,
        expenseAmount: expenseAmount ?? this.expenseAmount,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  AssetLossLogEntry copyWithCompanion(AssetLossLogsCompanion data) {
    return AssetLossLogEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      date: data.date.present ? data.date.value : this.date,
      lossType: data.lossType.present ? data.lossType.value : this.lossType,
      itemsDamagedCount: data.itemsDamagedCount.present
          ? data.itemsDamagedCount.value
          : this.itemsDamagedCount,
      expenseAmount: data.expenseAmount.present
          ? data.expenseAmount.value
          : this.expenseAmount,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetLossLogEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('assetId: $assetId, ')
          ..write('date: $date, ')
          ..write('lossType: $lossType, ')
          ..write('itemsDamagedCount: $itemsDamagedCount, ')
          ..write('expenseAmount: $expenseAmount, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessId, assetId, date, lossType,
      itemsDamagedCount, expenseAmount, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetLossLogEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.assetId == this.assetId &&
          other.date == this.date &&
          other.lossType == this.lossType &&
          other.itemsDamagedCount == this.itemsDamagedCount &&
          other.expenseAmount == this.expenseAmount &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class AssetLossLogsCompanion extends UpdateCompanion<AssetLossLogEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> assetId;
  final Value<DateTime> date;
  final Value<String> lossType;
  final Value<int> itemsDamagedCount;
  final Value<double> expenseAmount;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AssetLossLogsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.assetId = const Value.absent(),
    this.date = const Value.absent(),
    this.lossType = const Value.absent(),
    this.itemsDamagedCount = const Value.absent(),
    this.expenseAmount = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetLossLogsCompanion.insert({
    required String id,
    required String businessId,
    required String assetId,
    required DateTime date,
    required String lossType,
    this.itemsDamagedCount = const Value.absent(),
    this.expenseAmount = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        assetId = Value(assetId),
        date = Value(date),
        lossType = Value(lossType);
  static Insertable<AssetLossLogEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? assetId,
    Expression<DateTime>? date,
    Expression<String>? lossType,
    Expression<int>? itemsDamagedCount,
    Expression<double>? expenseAmount,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (assetId != null) 'asset_id': assetId,
      if (date != null) 'date': date,
      if (lossType != null) 'loss_type': lossType,
      if (itemsDamagedCount != null) 'items_damaged_count': itemsDamagedCount,
      if (expenseAmount != null) 'expense_amount': expenseAmount,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetLossLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? assetId,
      Value<DateTime>? date,
      Value<String>? lossType,
      Value<int>? itemsDamagedCount,
      Value<double>? expenseAmount,
      Value<String?>? notes,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return AssetLossLogsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      assetId: assetId ?? this.assetId,
      date: date ?? this.date,
      lossType: lossType ?? this.lossType,
      itemsDamagedCount: itemsDamagedCount ?? this.itemsDamagedCount,
      expenseAmount: expenseAmount ?? this.expenseAmount,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (assetId.present) {
      map['asset_id'] = Variable<String>(assetId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (lossType.present) {
      map['loss_type'] = Variable<String>(lossType.value);
    }
    if (itemsDamagedCount.present) {
      map['items_damaged_count'] = Variable<int>(itemsDamagedCount.value);
    }
    if (expenseAmount.present) {
      map['expense_amount'] = Variable<double>(expenseAmount.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetLossLogsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('assetId: $assetId, ')
          ..write('date: $date, ')
          ..write('lossType: $lossType, ')
          ..write('itemsDamagedCount: $itemsDamagedCount, ')
          ..write('expenseAmount: $expenseAmount, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyGallaBandiTable extends DailyGallaBandi
    with TableInfo<$DailyGallaBandiTable, DailyGallaBandiEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyGallaBandiTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessIdMeta =
      const VerificationMeta('businessId');
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
      'business_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _morningOpeningCashMeta =
      const VerificationMeta('morningOpeningCash');
  @override
  late final GeneratedColumn<double> morningOpeningCash =
      GeneratedColumn<double>('morning_opening_cash', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _totalCashSalesMeta =
      const VerificationMeta('totalCashSales');
  @override
  late final GeneratedColumn<double> totalCashSales = GeneratedColumn<double>(
      'total_cash_sales', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _totalCashPayoutsMeta =
      const VerificationMeta('totalCashPayouts');
  @override
  late final GeneratedColumn<double> totalCashPayouts = GeneratedColumn<double>(
      'total_cash_payouts', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _expectedCashMeta =
      const VerificationMeta('expectedCash');
  @override
  late final GeneratedColumn<double> expectedCash = GeneratedColumn<double>(
      'expected_cash', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _physicalCashCountedMeta =
      const VerificationMeta('physicalCashCounted');
  @override
  late final GeneratedColumn<double> physicalCashCounted =
      GeneratedColumn<double>('physical_cash_counted', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _varianceAmountMeta =
      const VerificationMeta('varianceAmount');
  @override
  late final GeneratedColumn<double> varianceAmount = GeneratedColumn<double>(
      'variance_amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _varianceStatusMeta =
      const VerificationMeta('varianceStatus');
  @override
  late final GeneratedColumn<String> varianceStatus = GeneratedColumn<String>(
      'variance_status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _reconciledAtMeta =
      const VerificationMeta('reconciledAt');
  @override
  late final GeneratedColumn<DateTime> reconciledAt = GeneratedColumn<DateTime>(
      'reconciled_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessId,
        date,
        morningOpeningCash,
        totalCashSales,
        totalCashPayouts,
        expectedCash,
        physicalCashCounted,
        varianceAmount,
        varianceStatus,
        notes,
        reconciledAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_galla_bandi';
  @override
  VerificationContext validateIntegrity(
      Insertable<DailyGallaBandiEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
          _businessIdMeta,
          businessId.isAcceptableOrUnknown(
              data['business_id']!, _businessIdMeta));
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('morning_opening_cash')) {
      context.handle(
          _morningOpeningCashMeta,
          morningOpeningCash.isAcceptableOrUnknown(
              data['morning_opening_cash']!, _morningOpeningCashMeta));
    } else if (isInserting) {
      context.missing(_morningOpeningCashMeta);
    }
    if (data.containsKey('total_cash_sales')) {
      context.handle(
          _totalCashSalesMeta,
          totalCashSales.isAcceptableOrUnknown(
              data['total_cash_sales']!, _totalCashSalesMeta));
    } else if (isInserting) {
      context.missing(_totalCashSalesMeta);
    }
    if (data.containsKey('total_cash_payouts')) {
      context.handle(
          _totalCashPayoutsMeta,
          totalCashPayouts.isAcceptableOrUnknown(
              data['total_cash_payouts']!, _totalCashPayoutsMeta));
    } else if (isInserting) {
      context.missing(_totalCashPayoutsMeta);
    }
    if (data.containsKey('expected_cash')) {
      context.handle(
          _expectedCashMeta,
          expectedCash.isAcceptableOrUnknown(
              data['expected_cash']!, _expectedCashMeta));
    } else if (isInserting) {
      context.missing(_expectedCashMeta);
    }
    if (data.containsKey('physical_cash_counted')) {
      context.handle(
          _physicalCashCountedMeta,
          physicalCashCounted.isAcceptableOrUnknown(
              data['physical_cash_counted']!, _physicalCashCountedMeta));
    } else if (isInserting) {
      context.missing(_physicalCashCountedMeta);
    }
    if (data.containsKey('variance_amount')) {
      context.handle(
          _varianceAmountMeta,
          varianceAmount.isAcceptableOrUnknown(
              data['variance_amount']!, _varianceAmountMeta));
    } else if (isInserting) {
      context.missing(_varianceAmountMeta);
    }
    if (data.containsKey('variance_status')) {
      context.handle(
          _varianceStatusMeta,
          varianceStatus.isAcceptableOrUnknown(
              data['variance_status']!, _varianceStatusMeta));
    } else if (isInserting) {
      context.missing(_varianceStatusMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('reconciled_at')) {
      context.handle(
          _reconciledAtMeta,
          reconciledAt.isAcceptableOrUnknown(
              data['reconciled_at']!, _reconciledAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {businessId, date},
      ];
  @override
  DailyGallaBandiEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyGallaBandiEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      morningOpeningCash: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}morning_opening_cash'])!,
      totalCashSales: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}total_cash_sales'])!,
      totalCashPayouts: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}total_cash_payouts'])!,
      expectedCash: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}expected_cash'])!,
      physicalCashCounted: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}physical_cash_counted'])!,
      varianceAmount: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}variance_amount'])!,
      varianceStatus: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}variance_status'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      reconciledAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}reconciled_at'])!,
    );
  }

  @override
  $DailyGallaBandiTable createAlias(String alias) {
    return $DailyGallaBandiTable(attachedDatabase, alias);
  }
}

class DailyGallaBandiEntry extends DataClass
    implements Insertable<DailyGallaBandiEntry> {
  final String id;
  final String businessId;
  final String date;
  final double morningOpeningCash;
  final double totalCashSales;
  final double totalCashPayouts;
  final double expectedCash;
  final double physicalCashCounted;
  final double varianceAmount;
  final String varianceStatus;
  final String? notes;
  final DateTime reconciledAt;
  const DailyGallaBandiEntry(
      {required this.id,
      required this.businessId,
      required this.date,
      required this.morningOpeningCash,
      required this.totalCashSales,
      required this.totalCashPayouts,
      required this.expectedCash,
      required this.physicalCashCounted,
      required this.varianceAmount,
      required this.varianceStatus,
      this.notes,
      required this.reconciledAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['date'] = Variable<String>(date);
    map['morning_opening_cash'] = Variable<double>(morningOpeningCash);
    map['total_cash_sales'] = Variable<double>(totalCashSales);
    map['total_cash_payouts'] = Variable<double>(totalCashPayouts);
    map['expected_cash'] = Variable<double>(expectedCash);
    map['physical_cash_counted'] = Variable<double>(physicalCashCounted);
    map['variance_amount'] = Variable<double>(varianceAmount);
    map['variance_status'] = Variable<String>(varianceStatus);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['reconciled_at'] = Variable<DateTime>(reconciledAt);
    return map;
  }

  DailyGallaBandiCompanion toCompanion(bool nullToAbsent) {
    return DailyGallaBandiCompanion(
      id: Value(id),
      businessId: Value(businessId),
      date: Value(date),
      morningOpeningCash: Value(morningOpeningCash),
      totalCashSales: Value(totalCashSales),
      totalCashPayouts: Value(totalCashPayouts),
      expectedCash: Value(expectedCash),
      physicalCashCounted: Value(physicalCashCounted),
      varianceAmount: Value(varianceAmount),
      varianceStatus: Value(varianceStatus),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      reconciledAt: Value(reconciledAt),
    );
  }

  factory DailyGallaBandiEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyGallaBandiEntry(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      date: serializer.fromJson<String>(json['date']),
      morningOpeningCash:
          serializer.fromJson<double>(json['morningOpeningCash']),
      totalCashSales: serializer.fromJson<double>(json['totalCashSales']),
      totalCashPayouts: serializer.fromJson<double>(json['totalCashPayouts']),
      expectedCash: serializer.fromJson<double>(json['expectedCash']),
      physicalCashCounted:
          serializer.fromJson<double>(json['physicalCashCounted']),
      varianceAmount: serializer.fromJson<double>(json['varianceAmount']),
      varianceStatus: serializer.fromJson<String>(json['varianceStatus']),
      notes: serializer.fromJson<String?>(json['notes']),
      reconciledAt: serializer.fromJson<DateTime>(json['reconciledAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'date': serializer.toJson<String>(date),
      'morningOpeningCash': serializer.toJson<double>(morningOpeningCash),
      'totalCashSales': serializer.toJson<double>(totalCashSales),
      'totalCashPayouts': serializer.toJson<double>(totalCashPayouts),
      'expectedCash': serializer.toJson<double>(expectedCash),
      'physicalCashCounted': serializer.toJson<double>(physicalCashCounted),
      'varianceAmount': serializer.toJson<double>(varianceAmount),
      'varianceStatus': serializer.toJson<String>(varianceStatus),
      'notes': serializer.toJson<String?>(notes),
      'reconciledAt': serializer.toJson<DateTime>(reconciledAt),
    };
  }

  DailyGallaBandiEntry copyWith(
          {String? id,
          String? businessId,
          String? date,
          double? morningOpeningCash,
          double? totalCashSales,
          double? totalCashPayouts,
          double? expectedCash,
          double? physicalCashCounted,
          double? varianceAmount,
          String? varianceStatus,
          Value<String?> notes = const Value.absent(),
          DateTime? reconciledAt}) =>
      DailyGallaBandiEntry(
        id: id ?? this.id,
        businessId: businessId ?? this.businessId,
        date: date ?? this.date,
        morningOpeningCash: morningOpeningCash ?? this.morningOpeningCash,
        totalCashSales: totalCashSales ?? this.totalCashSales,
        totalCashPayouts: totalCashPayouts ?? this.totalCashPayouts,
        expectedCash: expectedCash ?? this.expectedCash,
        physicalCashCounted: physicalCashCounted ?? this.physicalCashCounted,
        varianceAmount: varianceAmount ?? this.varianceAmount,
        varianceStatus: varianceStatus ?? this.varianceStatus,
        notes: notes.present ? notes.value : this.notes,
        reconciledAt: reconciledAt ?? this.reconciledAt,
      );
  DailyGallaBandiEntry copyWithCompanion(DailyGallaBandiCompanion data) {
    return DailyGallaBandiEntry(
      id: data.id.present ? data.id.value : this.id,
      businessId:
          data.businessId.present ? data.businessId.value : this.businessId,
      date: data.date.present ? data.date.value : this.date,
      morningOpeningCash: data.morningOpeningCash.present
          ? data.morningOpeningCash.value
          : this.morningOpeningCash,
      totalCashSales: data.totalCashSales.present
          ? data.totalCashSales.value
          : this.totalCashSales,
      totalCashPayouts: data.totalCashPayouts.present
          ? data.totalCashPayouts.value
          : this.totalCashPayouts,
      expectedCash: data.expectedCash.present
          ? data.expectedCash.value
          : this.expectedCash,
      physicalCashCounted: data.physicalCashCounted.present
          ? data.physicalCashCounted.value
          : this.physicalCashCounted,
      varianceAmount: data.varianceAmount.present
          ? data.varianceAmount.value
          : this.varianceAmount,
      varianceStatus: data.varianceStatus.present
          ? data.varianceStatus.value
          : this.varianceStatus,
      notes: data.notes.present ? data.notes.value : this.notes,
      reconciledAt: data.reconciledAt.present
          ? data.reconciledAt.value
          : this.reconciledAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyGallaBandiEntry(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('date: $date, ')
          ..write('morningOpeningCash: $morningOpeningCash, ')
          ..write('totalCashSales: $totalCashSales, ')
          ..write('totalCashPayouts: $totalCashPayouts, ')
          ..write('expectedCash: $expectedCash, ')
          ..write('physicalCashCounted: $physicalCashCounted, ')
          ..write('varianceAmount: $varianceAmount, ')
          ..write('varianceStatus: $varianceStatus, ')
          ..write('notes: $notes, ')
          ..write('reconciledAt: $reconciledAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      businessId,
      date,
      morningOpeningCash,
      totalCashSales,
      totalCashPayouts,
      expectedCash,
      physicalCashCounted,
      varianceAmount,
      varianceStatus,
      notes,
      reconciledAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyGallaBandiEntry &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.date == this.date &&
          other.morningOpeningCash == this.morningOpeningCash &&
          other.totalCashSales == this.totalCashSales &&
          other.totalCashPayouts == this.totalCashPayouts &&
          other.expectedCash == this.expectedCash &&
          other.physicalCashCounted == this.physicalCashCounted &&
          other.varianceAmount == this.varianceAmount &&
          other.varianceStatus == this.varianceStatus &&
          other.notes == this.notes &&
          other.reconciledAt == this.reconciledAt);
}

class DailyGallaBandiCompanion extends UpdateCompanion<DailyGallaBandiEntry> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> date;
  final Value<double> morningOpeningCash;
  final Value<double> totalCashSales;
  final Value<double> totalCashPayouts;
  final Value<double> expectedCash;
  final Value<double> physicalCashCounted;
  final Value<double> varianceAmount;
  final Value<String> varianceStatus;
  final Value<String?> notes;
  final Value<DateTime> reconciledAt;
  final Value<int> rowid;
  const DailyGallaBandiCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.date = const Value.absent(),
    this.morningOpeningCash = const Value.absent(),
    this.totalCashSales = const Value.absent(),
    this.totalCashPayouts = const Value.absent(),
    this.expectedCash = const Value.absent(),
    this.physicalCashCounted = const Value.absent(),
    this.varianceAmount = const Value.absent(),
    this.varianceStatus = const Value.absent(),
    this.notes = const Value.absent(),
    this.reconciledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyGallaBandiCompanion.insert({
    required String id,
    required String businessId,
    required String date,
    required double morningOpeningCash,
    required double totalCashSales,
    required double totalCashPayouts,
    required double expectedCash,
    required double physicalCashCounted,
    required double varianceAmount,
    required String varianceStatus,
    this.notes = const Value.absent(),
    this.reconciledAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessId = Value(businessId),
        date = Value(date),
        morningOpeningCash = Value(morningOpeningCash),
        totalCashSales = Value(totalCashSales),
        totalCashPayouts = Value(totalCashPayouts),
        expectedCash = Value(expectedCash),
        physicalCashCounted = Value(physicalCashCounted),
        varianceAmount = Value(varianceAmount),
        varianceStatus = Value(varianceStatus);
  static Insertable<DailyGallaBandiEntry> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? date,
    Expression<double>? morningOpeningCash,
    Expression<double>? totalCashSales,
    Expression<double>? totalCashPayouts,
    Expression<double>? expectedCash,
    Expression<double>? physicalCashCounted,
    Expression<double>? varianceAmount,
    Expression<String>? varianceStatus,
    Expression<String>? notes,
    Expression<DateTime>? reconciledAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (date != null) 'date': date,
      if (morningOpeningCash != null)
        'morning_opening_cash': morningOpeningCash,
      if (totalCashSales != null) 'total_cash_sales': totalCashSales,
      if (totalCashPayouts != null) 'total_cash_payouts': totalCashPayouts,
      if (expectedCash != null) 'expected_cash': expectedCash,
      if (physicalCashCounted != null)
        'physical_cash_counted': physicalCashCounted,
      if (varianceAmount != null) 'variance_amount': varianceAmount,
      if (varianceStatus != null) 'variance_status': varianceStatus,
      if (notes != null) 'notes': notes,
      if (reconciledAt != null) 'reconciled_at': reconciledAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyGallaBandiCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessId,
      Value<String>? date,
      Value<double>? morningOpeningCash,
      Value<double>? totalCashSales,
      Value<double>? totalCashPayouts,
      Value<double>? expectedCash,
      Value<double>? physicalCashCounted,
      Value<double>? varianceAmount,
      Value<String>? varianceStatus,
      Value<String?>? notes,
      Value<DateTime>? reconciledAt,
      Value<int>? rowid}) {
    return DailyGallaBandiCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      date: date ?? this.date,
      morningOpeningCash: morningOpeningCash ?? this.morningOpeningCash,
      totalCashSales: totalCashSales ?? this.totalCashSales,
      totalCashPayouts: totalCashPayouts ?? this.totalCashPayouts,
      expectedCash: expectedCash ?? this.expectedCash,
      physicalCashCounted: physicalCashCounted ?? this.physicalCashCounted,
      varianceAmount: varianceAmount ?? this.varianceAmount,
      varianceStatus: varianceStatus ?? this.varianceStatus,
      notes: notes ?? this.notes,
      reconciledAt: reconciledAt ?? this.reconciledAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (morningOpeningCash.present) {
      map['morning_opening_cash'] = Variable<double>(morningOpeningCash.value);
    }
    if (totalCashSales.present) {
      map['total_cash_sales'] = Variable<double>(totalCashSales.value);
    }
    if (totalCashPayouts.present) {
      map['total_cash_payouts'] = Variable<double>(totalCashPayouts.value);
    }
    if (expectedCash.present) {
      map['expected_cash'] = Variable<double>(expectedCash.value);
    }
    if (physicalCashCounted.present) {
      map['physical_cash_counted'] =
          Variable<double>(physicalCashCounted.value);
    }
    if (varianceAmount.present) {
      map['variance_amount'] = Variable<double>(varianceAmount.value);
    }
    if (varianceStatus.present) {
      map['variance_status'] = Variable<String>(varianceStatus.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (reconciledAt.present) {
      map['reconciled_at'] = Variable<DateTime>(reconciledAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyGallaBandiCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('date: $date, ')
          ..write('morningOpeningCash: $morningOpeningCash, ')
          ..write('totalCashSales: $totalCashSales, ')
          ..write('totalCashPayouts: $totalCashPayouts, ')
          ..write('expectedCash: $expectedCash, ')
          ..write('physicalCashCounted: $physicalCashCounted, ')
          ..write('varianceAmount: $varianceAmount, ')
          ..write('varianceStatus: $varianceStatus, ')
          ..write('notes: $notes, ')
          ..write('reconciledAt: $reconciledAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BusinessesTable businesses = $BusinessesTable(this);
  late final $BusinessDailyPnlTable businessDailyPnl =
      $BusinessDailyPnlTable(this);
  late final $ContactsTable contacts = $ContactsTable(this);
  late final $BusinessContactLedgersTable businessContactLedgers =
      $BusinessContactLedgersTable(this);
  late final $LedgerTransactionsTable ledgerTransactions =
      $LedgerTransactionsTable(this);
  late final $ChaiMenuItemsTable chaiMenuItems = $ChaiMenuItemsTable(this);
  late final $MilkLedgerEntriesTable milkLedgerEntries =
      $MilkLedgerEntriesTable(this);
  late final $OutsourcedRotiLedgerTable outsourcedRotiLedger =
      $OutsourcedRotiLedgerTable(this);
  late final $HotelStaffMembersTable hotelStaffMembers =
      $HotelStaffMembersTable(this);
  late final $HotelStaffAdvancesTable hotelStaffAdvances =
      $HotelStaffAdvancesTable(this);
  late final $HotelStaffAttendanceTable hotelStaffAttendance =
      $HotelStaffAttendanceTable(this);
  late final $HotelCustomerBillsTable hotelCustomerBills =
      $HotelCustomerBillsTable(this);
  late final $HotelCustomerBillItemsTable hotelCustomerBillItems =
      $HotelCustomerBillItemsTable(this);
  late final $RawMaterialInventoryTable rawMaterialInventory =
      $RawMaterialInventoryTable(this);
  late final $StockAuditLogsTable stockAuditLogs = $StockAuditLogsTable(this);
  late final $RawMaterialPriceHistoryTable rawMaterialPriceHistory =
      $RawMaterialPriceHistoryTable(this);
  late final $HotelOperatingExpensesTable hotelOperatingExpenses =
      $HotelOperatingExpensesTable(this);
  late final $HotelFixedAssetsTable hotelFixedAssets =
      $HotelFixedAssetsTable(this);
  late final $AssetLossLogsTable assetLossLogs = $AssetLossLogsTable(this);
  late final $DailyGallaBandiTable dailyGallaBandi =
      $DailyGallaBandiTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        businesses,
        businessDailyPnl,
        contacts,
        businessContactLedgers,
        ledgerTransactions,
        chaiMenuItems,
        milkLedgerEntries,
        outsourcedRotiLedger,
        hotelStaffMembers,
        hotelStaffAdvances,
        hotelStaffAttendance,
        hotelCustomerBills,
        hotelCustomerBillItems,
        rawMaterialInventory,
        stockAuditLogs,
        rawMaterialPriceHistory,
        hotelOperatingExpenses,
        hotelFixedAssets,
        assetLossLogs,
        dailyGallaBandi
      ];
}

typedef $$BusinessesTableCreateCompanionBuilder = BusinessesCompanion Function({
  required String id,
  required String name,
  required String businessType,
  Value<String?> address,
  Value<String?> phone,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$BusinessesTableUpdateCompanionBuilder = BusinessesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> businessType,
  Value<String?> address,
  Value<String?> phone,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$BusinessesTableReferences
    extends BaseReferences<_$AppDatabase, $BusinessesTable, BusinessEntry> {
  $$BusinessesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BusinessDailyPnlTable, List<DailyPnlEntry>>
      _businessDailyPnlRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.businessDailyPnl,
              aliasName: 'businesses__id__business_daily_pnl__business_id');

  $$BusinessDailyPnlTableProcessedTableManager get businessDailyPnlRefs {
    final manager = $$BusinessDailyPnlTableTableManager(
            $_db, $_db.businessDailyPnl)
        .filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_businessDailyPnlRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BusinessContactLedgersTable,
      List<BusinessContactLedgerEntry>> _businessContactLedgersRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.businessContactLedgers,
          aliasName: 'businesses__id__business_contact_ledgers__business_id');

  $$BusinessContactLedgersTableProcessedTableManager
      get businessContactLedgersRefs {
    final manager = $$BusinessContactLedgersTableTableManager(
            $_db, $_db.businessContactLedgers)
        .filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_businessContactLedgersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$LedgerTransactionsTable,
      List<LedgerTransactionEntry>> _ledgerTransactionsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.ledgerTransactions,
          aliasName: 'businesses__id__ledger_transactions__business_id');

  $$LedgerTransactionsTableProcessedTableManager get ledgerTransactionsRefs {
    final manager = $$LedgerTransactionsTableTableManager(
            $_db, $_db.ledgerTransactions)
        .filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_ledgerTransactionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$BusinessesTableFilterComposer
    extends Composer<_$AppDatabase, $BusinessesTable> {
  $$BusinessesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessType => $composableBuilder(
      column: $table.businessType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> businessDailyPnlRefs(
      Expression<bool> Function($$BusinessDailyPnlTableFilterComposer f) f) {
    final $$BusinessDailyPnlTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.businessDailyPnl,
        getReferencedColumn: (t) => t.businessId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessDailyPnlTableFilterComposer(
              $db: $db,
              $table: $db.businessDailyPnl,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> businessContactLedgersRefs(
      Expression<bool> Function($$BusinessContactLedgersTableFilterComposer f)
          f) {
    final $$BusinessContactLedgersTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.businessContactLedgers,
            getReferencedColumn: (t) => t.businessId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$BusinessContactLedgersTableFilterComposer(
                  $db: $db,
                  $table: $db.businessContactLedgers,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<bool> ledgerTransactionsRefs(
      Expression<bool> Function($$LedgerTransactionsTableFilterComposer f) f) {
    final $$LedgerTransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.ledgerTransactions,
        getReferencedColumn: (t) => t.businessId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LedgerTransactionsTableFilterComposer(
              $db: $db,
              $table: $db.ledgerTransactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$BusinessesTableOrderingComposer
    extends Composer<_$AppDatabase, $BusinessesTable> {
  $$BusinessesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessType => $composableBuilder(
      column: $table.businessType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$BusinessesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BusinessesTable> {
  $$BusinessesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get businessType => $composableBuilder(
      column: $table.businessType, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> businessDailyPnlRefs<T extends Object>(
      Expression<T> Function($$BusinessDailyPnlTableAnnotationComposer a) f) {
    final $$BusinessDailyPnlTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.businessDailyPnl,
        getReferencedColumn: (t) => t.businessId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessDailyPnlTableAnnotationComposer(
              $db: $db,
              $table: $db.businessDailyPnl,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> businessContactLedgersRefs<T extends Object>(
      Expression<T> Function($$BusinessContactLedgersTableAnnotationComposer a)
          f) {
    final $$BusinessContactLedgersTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.businessContactLedgers,
            getReferencedColumn: (t) => t.businessId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$BusinessContactLedgersTableAnnotationComposer(
                  $db: $db,
                  $table: $db.businessContactLedgers,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> ledgerTransactionsRefs<T extends Object>(
      Expression<T> Function($$LedgerTransactionsTableAnnotationComposer a) f) {
    final $$LedgerTransactionsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.ledgerTransactions,
            getReferencedColumn: (t) => t.businessId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LedgerTransactionsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.ledgerTransactions,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$BusinessesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BusinessesTable,
    BusinessEntry,
    $$BusinessesTableFilterComposer,
    $$BusinessesTableOrderingComposer,
    $$BusinessesTableAnnotationComposer,
    $$BusinessesTableCreateCompanionBuilder,
    $$BusinessesTableUpdateCompanionBuilder,
    (BusinessEntry, $$BusinessesTableReferences),
    BusinessEntry,
    PrefetchHooks Function(
        {bool businessDailyPnlRefs,
        bool businessContactLedgersRefs,
        bool ledgerTransactionsRefs})> {
  $$BusinessesTableTableManager(_$AppDatabase db, $BusinessesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusinessesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BusinessesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BusinessesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> businessType = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BusinessesCompanion(
            id: id,
            name: name,
            businessType: businessType,
            address: address,
            phone: phone,
            isActive: isActive,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String businessType,
            Value<String?> address = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BusinessesCompanion.insert(
            id: id,
            name: name,
            businessType: businessType,
            address: address,
            phone: phone,
            isActive: isActive,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BusinessesTable, BusinessEntry>(table),
                    $$BusinessesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {businessDailyPnlRefs = false,
              businessContactLedgersRefs = false,
              ledgerTransactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (businessDailyPnlRefs) db.businessDailyPnl,
                if (businessContactLedgersRefs) db.businessContactLedgers,
                if (ledgerTransactionsRefs) db.ledgerTransactions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (businessDailyPnlRefs)
                    await $_getPrefetchedDataByColumns<
                            BusinessEntry,
                            $BusinessesTable,
                            DailyPnlEntry,
                            $BusinessDailyPnlTable>(
                        currentTable: table,
                        referencedTable: $$BusinessesTableReferences
                            ._businessDailyPnlRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BusinessesTableReferences(db, table, p0)
                                .businessDailyPnlRefs,
                        currentColumn: 'id',
                        referencedColumn: 'business_id',
                        typedResults: items),
                  if (businessContactLedgersRefs)
                    await $_getPrefetchedDataByColumns<
                            BusinessEntry,
                            $BusinessesTable,
                            BusinessContactLedgerEntry,
                            $BusinessContactLedgersTable>(
                        currentTable: table,
                        referencedTable: $$BusinessesTableReferences
                            ._businessContactLedgersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BusinessesTableReferences(db, table, p0)
                                .businessContactLedgersRefs,
                        currentColumn: 'id',
                        referencedColumn: 'business_id',
                        typedResults: items),
                  if (ledgerTransactionsRefs)
                    await $_getPrefetchedDataByColumns<
                            BusinessEntry,
                            $BusinessesTable,
                            LedgerTransactionEntry,
                            $LedgerTransactionsTable>(
                        currentTable: table,
                        referencedTable: $$BusinessesTableReferences
                            ._ledgerTransactionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BusinessesTableReferences(db, table, p0)
                                .ledgerTransactionsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'business_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$BusinessesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BusinessesTable,
    BusinessEntry,
    $$BusinessesTableFilterComposer,
    $$BusinessesTableOrderingComposer,
    $$BusinessesTableAnnotationComposer,
    $$BusinessesTableCreateCompanionBuilder,
    $$BusinessesTableUpdateCompanionBuilder,
    (BusinessEntry, $$BusinessesTableReferences),
    BusinessEntry,
    PrefetchHooks Function(
        {bool businessDailyPnlRefs,
        bool businessContactLedgersRefs,
        bool ledgerTransactionsRefs})>;
typedef $$BusinessDailyPnlTableCreateCompanionBuilder
    = BusinessDailyPnlCompanion Function({
  required String id,
  required String businessId,
  required String date,
  Value<double> openingGalla,
  Value<double> totalSales,
  Value<double> totalCogs,
  Value<double> grossProfit,
  Value<double> dailyExpenses,
  Value<double> rentReserve,
  Value<double> electricityReserve,
  Value<double> netProfit,
  Value<double> closingGalla,
  Value<double> gallaVariance,
  Value<String> auditStatus,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$BusinessDailyPnlTableUpdateCompanionBuilder
    = BusinessDailyPnlCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> date,
  Value<double> openingGalla,
  Value<double> totalSales,
  Value<double> totalCogs,
  Value<double> grossProfit,
  Value<double> dailyExpenses,
  Value<double> rentReserve,
  Value<double> electricityReserve,
  Value<double> netProfit,
  Value<double> closingGalla,
  Value<double> gallaVariance,
  Value<String> auditStatus,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$BusinessDailyPnlTableReferences extends BaseReferences<
    _$AppDatabase, $BusinessDailyPnlTable, DailyPnlEntry> {
  $$BusinessDailyPnlTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $BusinessesTable _businessIdTable(_$AppDatabase db) => db.businesses
      .createAlias('business_daily_pnl__business_id__businesses__id');

  $$BusinessesTableProcessedTableManager get businessId {
    final $_column = $_itemColumn<String>('business_id')!;

    final manager = $$BusinessesTableTableManager($_db, $_db.businesses)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_businessIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BusinessDailyPnlTableFilterComposer
    extends Composer<_$AppDatabase, $BusinessDailyPnlTable> {
  $$BusinessDailyPnlTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get openingGalla => $composableBuilder(
      column: $table.openingGalla, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalSales => $composableBuilder(
      column: $table.totalSales, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalCogs => $composableBuilder(
      column: $table.totalCogs, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get grossProfit => $composableBuilder(
      column: $table.grossProfit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get dailyExpenses => $composableBuilder(
      column: $table.dailyExpenses, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rentReserve => $composableBuilder(
      column: $table.rentReserve, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get electricityReserve => $composableBuilder(
      column: $table.electricityReserve,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get netProfit => $composableBuilder(
      column: $table.netProfit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get closingGalla => $composableBuilder(
      column: $table.closingGalla, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get gallaVariance => $composableBuilder(
      column: $table.gallaVariance, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get auditStatus => $composableBuilder(
      column: $table.auditStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$BusinessesTableFilterComposer get businessId {
    final $$BusinessesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.businesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessesTableFilterComposer(
              $db: $db,
              $table: $db.businesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BusinessDailyPnlTableOrderingComposer
    extends Composer<_$AppDatabase, $BusinessDailyPnlTable> {
  $$BusinessDailyPnlTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get openingGalla => $composableBuilder(
      column: $table.openingGalla,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalSales => $composableBuilder(
      column: $table.totalSales, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalCogs => $composableBuilder(
      column: $table.totalCogs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get grossProfit => $composableBuilder(
      column: $table.grossProfit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get dailyExpenses => $composableBuilder(
      column: $table.dailyExpenses,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rentReserve => $composableBuilder(
      column: $table.rentReserve, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get electricityReserve => $composableBuilder(
      column: $table.electricityReserve,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get netProfit => $composableBuilder(
      column: $table.netProfit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get closingGalla => $composableBuilder(
      column: $table.closingGalla,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get gallaVariance => $composableBuilder(
      column: $table.gallaVariance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get auditStatus => $composableBuilder(
      column: $table.auditStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$BusinessesTableOrderingComposer get businessId {
    final $$BusinessesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.businesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessesTableOrderingComposer(
              $db: $db,
              $table: $db.businesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BusinessDailyPnlTableAnnotationComposer
    extends Composer<_$AppDatabase, $BusinessDailyPnlTable> {
  $$BusinessDailyPnlTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get openingGalla => $composableBuilder(
      column: $table.openingGalla, builder: (column) => column);

  GeneratedColumn<double> get totalSales => $composableBuilder(
      column: $table.totalSales, builder: (column) => column);

  GeneratedColumn<double> get totalCogs =>
      $composableBuilder(column: $table.totalCogs, builder: (column) => column);

  GeneratedColumn<double> get grossProfit => $composableBuilder(
      column: $table.grossProfit, builder: (column) => column);

  GeneratedColumn<double> get dailyExpenses => $composableBuilder(
      column: $table.dailyExpenses, builder: (column) => column);

  GeneratedColumn<double> get rentReserve => $composableBuilder(
      column: $table.rentReserve, builder: (column) => column);

  GeneratedColumn<double> get electricityReserve => $composableBuilder(
      column: $table.electricityReserve, builder: (column) => column);

  GeneratedColumn<double> get netProfit =>
      $composableBuilder(column: $table.netProfit, builder: (column) => column);

  GeneratedColumn<double> get closingGalla => $composableBuilder(
      column: $table.closingGalla, builder: (column) => column);

  GeneratedColumn<double> get gallaVariance => $composableBuilder(
      column: $table.gallaVariance, builder: (column) => column);

  GeneratedColumn<String> get auditStatus => $composableBuilder(
      column: $table.auditStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BusinessesTableAnnotationComposer get businessId {
    final $$BusinessesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.businesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessesTableAnnotationComposer(
              $db: $db,
              $table: $db.businesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BusinessDailyPnlTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BusinessDailyPnlTable,
    DailyPnlEntry,
    $$BusinessDailyPnlTableFilterComposer,
    $$BusinessDailyPnlTableOrderingComposer,
    $$BusinessDailyPnlTableAnnotationComposer,
    $$BusinessDailyPnlTableCreateCompanionBuilder,
    $$BusinessDailyPnlTableUpdateCompanionBuilder,
    (DailyPnlEntry, $$BusinessDailyPnlTableReferences),
    DailyPnlEntry,
    PrefetchHooks Function({bool businessId})> {
  $$BusinessDailyPnlTableTableManager(
      _$AppDatabase db, $BusinessDailyPnlTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusinessDailyPnlTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BusinessDailyPnlTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BusinessDailyPnlTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double> openingGalla = const Value.absent(),
            Value<double> totalSales = const Value.absent(),
            Value<double> totalCogs = const Value.absent(),
            Value<double> grossProfit = const Value.absent(),
            Value<double> dailyExpenses = const Value.absent(),
            Value<double> rentReserve = const Value.absent(),
            Value<double> electricityReserve = const Value.absent(),
            Value<double> netProfit = const Value.absent(),
            Value<double> closingGalla = const Value.absent(),
            Value<double> gallaVariance = const Value.absent(),
            Value<String> auditStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BusinessDailyPnlCompanion(
            id: id,
            businessId: businessId,
            date: date,
            openingGalla: openingGalla,
            totalSales: totalSales,
            totalCogs: totalCogs,
            grossProfit: grossProfit,
            dailyExpenses: dailyExpenses,
            rentReserve: rentReserve,
            electricityReserve: electricityReserve,
            netProfit: netProfit,
            closingGalla: closingGalla,
            gallaVariance: gallaVariance,
            auditStatus: auditStatus,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String date,
            Value<double> openingGalla = const Value.absent(),
            Value<double> totalSales = const Value.absent(),
            Value<double> totalCogs = const Value.absent(),
            Value<double> grossProfit = const Value.absent(),
            Value<double> dailyExpenses = const Value.absent(),
            Value<double> rentReserve = const Value.absent(),
            Value<double> electricityReserve = const Value.absent(),
            Value<double> netProfit = const Value.absent(),
            Value<double> closingGalla = const Value.absent(),
            Value<double> gallaVariance = const Value.absent(),
            Value<String> auditStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BusinessDailyPnlCompanion.insert(
            id: id,
            businessId: businessId,
            date: date,
            openingGalla: openingGalla,
            totalSales: totalSales,
            totalCogs: totalCogs,
            grossProfit: grossProfit,
            dailyExpenses: dailyExpenses,
            rentReserve: rentReserve,
            electricityReserve: electricityReserve,
            netProfit: netProfit,
            closingGalla: closingGalla,
            gallaVariance: gallaVariance,
            auditStatus: auditStatus,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BusinessDailyPnlTable, DailyPnlEntry>(table),
                    $$BusinessDailyPnlTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({businessId = false}) {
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
                if (businessId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.businessId,
                    referencedTable:
                        $$BusinessDailyPnlTableReferences._businessIdTable(db),
                    referencedColumn: $$BusinessDailyPnlTableReferences
                        ._businessIdTable(db)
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

typedef $$BusinessDailyPnlTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BusinessDailyPnlTable,
    DailyPnlEntry,
    $$BusinessDailyPnlTableFilterComposer,
    $$BusinessDailyPnlTableOrderingComposer,
    $$BusinessDailyPnlTableAnnotationComposer,
    $$BusinessDailyPnlTableCreateCompanionBuilder,
    $$BusinessDailyPnlTableUpdateCompanionBuilder,
    (DailyPnlEntry, $$BusinessDailyPnlTableReferences),
    DailyPnlEntry,
    PrefetchHooks Function({bool businessId})>;
typedef $$ContactsTableCreateCompanionBuilder = ContactsCompanion Function({
  required String id,
  required String name,
  Value<String?> phone,
  Value<String> contactType,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$ContactsTableUpdateCompanionBuilder = ContactsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> phone,
  Value<String> contactType,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$ContactsTableReferences
    extends BaseReferences<_$AppDatabase, $ContactsTable, ContactEntry> {
  $$ContactsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BusinessContactLedgersTable,
      List<BusinessContactLedgerEntry>> _businessContactLedgersRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.businessContactLedgers,
          aliasName: 'contacts__id__business_contact_ledgers__contact_id');

  $$BusinessContactLedgersTableProcessedTableManager
      get businessContactLedgersRefs {
    final manager = $$BusinessContactLedgersTableTableManager(
            $_db, $_db.businessContactLedgers)
        .filter((f) => f.contactId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_businessContactLedgersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$LedgerTransactionsTable,
      List<LedgerTransactionEntry>> _ledgerTransactionsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.ledgerTransactions,
          aliasName: 'contacts__id__ledger_transactions__contact_id');

  $$LedgerTransactionsTableProcessedTableManager get ledgerTransactionsRefs {
    final manager = $$LedgerTransactionsTableTableManager(
            $_db, $_db.ledgerTransactions)
        .filter((f) => f.contactId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_ledgerTransactionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ContactsTableFilterComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contactType => $composableBuilder(
      column: $table.contactType, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> businessContactLedgersRefs(
      Expression<bool> Function($$BusinessContactLedgersTableFilterComposer f)
          f) {
    final $$BusinessContactLedgersTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.businessContactLedgers,
            getReferencedColumn: (t) => t.contactId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$BusinessContactLedgersTableFilterComposer(
                  $db: $db,
                  $table: $db.businessContactLedgers,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<bool> ledgerTransactionsRefs(
      Expression<bool> Function($$LedgerTransactionsTableFilterComposer f) f) {
    final $$LedgerTransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.ledgerTransactions,
        getReferencedColumn: (t) => t.contactId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LedgerTransactionsTableFilterComposer(
              $db: $db,
              $table: $db.ledgerTransactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ContactsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contactType => $composableBuilder(
      column: $table.contactType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$ContactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get contactType => $composableBuilder(
      column: $table.contactType, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> businessContactLedgersRefs<T extends Object>(
      Expression<T> Function($$BusinessContactLedgersTableAnnotationComposer a)
          f) {
    final $$BusinessContactLedgersTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.businessContactLedgers,
            getReferencedColumn: (t) => t.contactId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$BusinessContactLedgersTableAnnotationComposer(
                  $db: $db,
                  $table: $db.businessContactLedgers,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> ledgerTransactionsRefs<T extends Object>(
      Expression<T> Function($$LedgerTransactionsTableAnnotationComposer a) f) {
    final $$LedgerTransactionsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.ledgerTransactions,
            getReferencedColumn: (t) => t.contactId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LedgerTransactionsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.ledgerTransactions,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$ContactsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ContactsTable,
    ContactEntry,
    $$ContactsTableFilterComposer,
    $$ContactsTableOrderingComposer,
    $$ContactsTableAnnotationComposer,
    $$ContactsTableCreateCompanionBuilder,
    $$ContactsTableUpdateCompanionBuilder,
    (ContactEntry, $$ContactsTableReferences),
    ContactEntry,
    PrefetchHooks Function(
        {bool businessContactLedgersRefs, bool ledgerTransactionsRefs})> {
  $$ContactsTableTableManager(_$AppDatabase db, $ContactsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String> contactType = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactsCompanion(
            id: id,
            name: name,
            phone: phone,
            contactType: contactType,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> phone = const Value.absent(),
            Value<String> contactType = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactsCompanion.insert(
            id: id,
            name: name,
            phone: phone,
            contactType: contactType,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ContactsTable, ContactEntry>(table),
                    $$ContactsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {businessContactLedgersRefs = false,
              ledgerTransactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (businessContactLedgersRefs) db.businessContactLedgers,
                if (ledgerTransactionsRefs) db.ledgerTransactions
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (businessContactLedgersRefs)
                    await $_getPrefetchedDataByColumns<
                            ContactEntry,
                            $ContactsTable,
                            BusinessContactLedgerEntry,
                            $BusinessContactLedgersTable>(
                        currentTable: table,
                        referencedTable: $$ContactsTableReferences
                            ._businessContactLedgersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ContactsTableReferences(db, table, p0)
                                .businessContactLedgersRefs,
                        currentColumn: 'id',
                        referencedColumn: 'contact_id',
                        typedResults: items),
                  if (ledgerTransactionsRefs)
                    await $_getPrefetchedDataByColumns<
                            ContactEntry,
                            $ContactsTable,
                            LedgerTransactionEntry,
                            $LedgerTransactionsTable>(
                        currentTable: table,
                        referencedTable: $$ContactsTableReferences
                            ._ledgerTransactionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ContactsTableReferences(db, table, p0)
                                .ledgerTransactionsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'contact_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ContactsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ContactsTable,
    ContactEntry,
    $$ContactsTableFilterComposer,
    $$ContactsTableOrderingComposer,
    $$ContactsTableAnnotationComposer,
    $$ContactsTableCreateCompanionBuilder,
    $$ContactsTableUpdateCompanionBuilder,
    (ContactEntry, $$ContactsTableReferences),
    ContactEntry,
    PrefetchHooks Function(
        {bool businessContactLedgersRefs, bool ledgerTransactionsRefs})>;
typedef $$BusinessContactLedgersTableCreateCompanionBuilder
    = BusinessContactLedgersCompanion Function({
  required String id,
  required String businessId,
  required String contactId,
  Value<double> currentBalance,
  Value<double> creditLimit,
  Value<DateTime?> lastTxDate,
  Value<int> rowid,
});
typedef $$BusinessContactLedgersTableUpdateCompanionBuilder
    = BusinessContactLedgersCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> contactId,
  Value<double> currentBalance,
  Value<double> creditLimit,
  Value<DateTime?> lastTxDate,
  Value<int> rowid,
});

final class $$BusinessContactLedgersTableReferences extends BaseReferences<
    _$AppDatabase, $BusinessContactLedgersTable, BusinessContactLedgerEntry> {
  $$BusinessContactLedgersTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $BusinessesTable _businessIdTable(_$AppDatabase db) => db.businesses
      .createAlias('business_contact_ledgers__business_id__businesses__id');

  $$BusinessesTableProcessedTableManager get businessId {
    final $_column = $_itemColumn<String>('business_id')!;

    final manager = $$BusinessesTableTableManager($_db, $_db.businesses)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_businessIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ContactsTable _contactIdTable(_$AppDatabase db) => db.contacts
      .createAlias('business_contact_ledgers__contact_id__contacts__id');

  $$ContactsTableProcessedTableManager get contactId {
    final $_column = $_itemColumn<String>('contact_id')!;

    final manager = $$ContactsTableTableManager($_db, $_db.contacts)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contactIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$LedgerTransactionsTable,
      List<LedgerTransactionEntry>> _ledgerTransactionsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.ledgerTransactions,
          aliasName:
              'business_contact_ledgers__id__ledger_transactions__ledger_id');

  $$LedgerTransactionsTableProcessedTableManager get ledgerTransactionsRefs {
    final manager = $$LedgerTransactionsTableTableManager(
            $_db, $_db.ledgerTransactions)
        .filter((f) => f.ledgerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_ledgerTransactionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$BusinessContactLedgersTableFilterComposer
    extends Composer<_$AppDatabase, $BusinessContactLedgersTable> {
  $$BusinessContactLedgersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get currentBalance => $composableBuilder(
      column: $table.currentBalance,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastTxDate => $composableBuilder(
      column: $table.lastTxDate, builder: (column) => ColumnFilters(column));

  $$BusinessesTableFilterComposer get businessId {
    final $$BusinessesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.businesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessesTableFilterComposer(
              $db: $db,
              $table: $db.businesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ContactsTableFilterComposer get contactId {
    final $$ContactsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableFilterComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> ledgerTransactionsRefs(
      Expression<bool> Function($$LedgerTransactionsTableFilterComposer f) f) {
    final $$LedgerTransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.ledgerTransactions,
        getReferencedColumn: (t) => t.ledgerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LedgerTransactionsTableFilterComposer(
              $db: $db,
              $table: $db.ledgerTransactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$BusinessContactLedgersTableOrderingComposer
    extends Composer<_$AppDatabase, $BusinessContactLedgersTable> {
  $$BusinessContactLedgersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get currentBalance => $composableBuilder(
      column: $table.currentBalance,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastTxDate => $composableBuilder(
      column: $table.lastTxDate, builder: (column) => ColumnOrderings(column));

  $$BusinessesTableOrderingComposer get businessId {
    final $$BusinessesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.businesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessesTableOrderingComposer(
              $db: $db,
              $table: $db.businesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ContactsTableOrderingComposer get contactId {
    final $$ContactsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableOrderingComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BusinessContactLedgersTableAnnotationComposer
    extends Composer<_$AppDatabase, $BusinessContactLedgersTable> {
  $$BusinessContactLedgersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get currentBalance => $composableBuilder(
      column: $table.currentBalance, builder: (column) => column);

  GeneratedColumn<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => column);

  GeneratedColumn<DateTime> get lastTxDate => $composableBuilder(
      column: $table.lastTxDate, builder: (column) => column);

  $$BusinessesTableAnnotationComposer get businessId {
    final $$BusinessesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.businesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessesTableAnnotationComposer(
              $db: $db,
              $table: $db.businesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ContactsTableAnnotationComposer get contactId {
    final $$ContactsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableAnnotationComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> ledgerTransactionsRefs<T extends Object>(
      Expression<T> Function($$LedgerTransactionsTableAnnotationComposer a) f) {
    final $$LedgerTransactionsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.ledgerTransactions,
            getReferencedColumn: (t) => t.ledgerId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$LedgerTransactionsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.ledgerTransactions,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }
}

class $$BusinessContactLedgersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BusinessContactLedgersTable,
    BusinessContactLedgerEntry,
    $$BusinessContactLedgersTableFilterComposer,
    $$BusinessContactLedgersTableOrderingComposer,
    $$BusinessContactLedgersTableAnnotationComposer,
    $$BusinessContactLedgersTableCreateCompanionBuilder,
    $$BusinessContactLedgersTableUpdateCompanionBuilder,
    (BusinessContactLedgerEntry, $$BusinessContactLedgersTableReferences),
    BusinessContactLedgerEntry,
    PrefetchHooks Function(
        {bool businessId, bool contactId, bool ledgerTransactionsRefs})> {
  $$BusinessContactLedgersTableTableManager(
      _$AppDatabase db, $BusinessContactLedgersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusinessContactLedgersTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$BusinessContactLedgersTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BusinessContactLedgersTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> contactId = const Value.absent(),
            Value<double> currentBalance = const Value.absent(),
            Value<double> creditLimit = const Value.absent(),
            Value<DateTime?> lastTxDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BusinessContactLedgersCompanion(
            id: id,
            businessId: businessId,
            contactId: contactId,
            currentBalance: currentBalance,
            creditLimit: creditLimit,
            lastTxDate: lastTxDate,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String contactId,
            Value<double> currentBalance = const Value.absent(),
            Value<double> creditLimit = const Value.absent(),
            Value<DateTime?> lastTxDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BusinessContactLedgersCompanion.insert(
            id: id,
            businessId: businessId,
            contactId: contactId,
            currentBalance: currentBalance,
            creditLimit: creditLimit,
            lastTxDate: lastTxDate,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BusinessContactLedgersTable,
                        BusinessContactLedgerEntry>(table),
                    $$BusinessContactLedgersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {businessId = false,
              contactId = false,
              ledgerTransactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (ledgerTransactionsRefs) db.ledgerTransactions
              ],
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
                if (businessId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.businessId,
                    referencedTable: $$BusinessContactLedgersTableReferences
                        ._businessIdTable(db),
                    referencedColumn: $$BusinessContactLedgersTableReferences
                        ._businessIdTable(db)
                        .id,
                  ) as T;
                }
                if (contactId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.contactId,
                    referencedTable: $$BusinessContactLedgersTableReferences
                        ._contactIdTable(db),
                    referencedColumn: $$BusinessContactLedgersTableReferences
                        ._contactIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ledgerTransactionsRefs)
                    await $_getPrefetchedDataByColumns<
                            BusinessContactLedgerEntry,
                            $BusinessContactLedgersTable,
                            LedgerTransactionEntry,
                            $LedgerTransactionsTable>(
                        currentTable: table,
                        referencedTable: $$BusinessContactLedgersTableReferences
                            ._ledgerTransactionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BusinessContactLedgersTableReferences(
                                    db, table, p0)
                                .ledgerTransactionsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'ledger_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$BusinessContactLedgersTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $BusinessContactLedgersTable,
        BusinessContactLedgerEntry,
        $$BusinessContactLedgersTableFilterComposer,
        $$BusinessContactLedgersTableOrderingComposer,
        $$BusinessContactLedgersTableAnnotationComposer,
        $$BusinessContactLedgersTableCreateCompanionBuilder,
        $$BusinessContactLedgersTableUpdateCompanionBuilder,
        (BusinessContactLedgerEntry, $$BusinessContactLedgersTableReferences),
        BusinessContactLedgerEntry,
        PrefetchHooks Function(
            {bool businessId, bool contactId, bool ledgerTransactionsRefs})>;
typedef $$LedgerTransactionsTableCreateCompanionBuilder
    = LedgerTransactionsCompanion Function({
  required String id,
  required String ledgerId,
  required String businessId,
  required String contactId,
  required String txType,
  required double amount,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$LedgerTransactionsTableUpdateCompanionBuilder
    = LedgerTransactionsCompanion Function({
  Value<String> id,
  Value<String> ledgerId,
  Value<String> businessId,
  Value<String> contactId,
  Value<String> txType,
  Value<double> amount,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$LedgerTransactionsTableReferences extends BaseReferences<
    _$AppDatabase, $LedgerTransactionsTable, LedgerTransactionEntry> {
  $$LedgerTransactionsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $BusinessContactLedgersTable _ledgerIdTable(_$AppDatabase db) =>
      db.businessContactLedgers.createAlias(
          'ledger_transactions__ledger_id__business_contact_ledgers__id');

  $$BusinessContactLedgersTableProcessedTableManager get ledgerId {
    final $_column = $_itemColumn<String>('ledger_id')!;

    final manager = $$BusinessContactLedgersTableTableManager(
            $_db, $_db.businessContactLedgers)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ledgerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $BusinessesTable _businessIdTable(_$AppDatabase db) => db.businesses
      .createAlias('ledger_transactions__business_id__businesses__id');

  $$BusinessesTableProcessedTableManager get businessId {
    final $_column = $_itemColumn<String>('business_id')!;

    final manager = $$BusinessesTableTableManager($_db, $_db.businesses)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_businessIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ContactsTable _contactIdTable(_$AppDatabase db) =>
      db.contacts.createAlias('ledger_transactions__contact_id__contacts__id');

  $$ContactsTableProcessedTableManager get contactId {
    final $_column = $_itemColumn<String>('contact_id')!;

    final manager = $$ContactsTableTableManager($_db, $_db.contacts)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_contactIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LedgerTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $LedgerTransactionsTable> {
  $$LedgerTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get txType => $composableBuilder(
      column: $table.txType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$BusinessContactLedgersTableFilterComposer get ledgerId {
    final $$BusinessContactLedgersTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.ledgerId,
            referencedTable: $db.businessContactLedgers,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$BusinessContactLedgersTableFilterComposer(
                  $db: $db,
                  $table: $db.businessContactLedgers,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$BusinessesTableFilterComposer get businessId {
    final $$BusinessesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.businesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessesTableFilterComposer(
              $db: $db,
              $table: $db.businesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ContactsTableFilterComposer get contactId {
    final $$ContactsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableFilterComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LedgerTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LedgerTransactionsTable> {
  $$LedgerTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get txType => $composableBuilder(
      column: $table.txType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$BusinessContactLedgersTableOrderingComposer get ledgerId {
    final $$BusinessContactLedgersTableOrderingComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.ledgerId,
            referencedTable: $db.businessContactLedgers,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$BusinessContactLedgersTableOrderingComposer(
                  $db: $db,
                  $table: $db.businessContactLedgers,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$BusinessesTableOrderingComposer get businessId {
    final $$BusinessesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.businesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessesTableOrderingComposer(
              $db: $db,
              $table: $db.businesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ContactsTableOrderingComposer get contactId {
    final $$ContactsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableOrderingComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LedgerTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LedgerTransactionsTable> {
  $$LedgerTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get txType =>
      $composableBuilder(column: $table.txType, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BusinessContactLedgersTableAnnotationComposer get ledgerId {
    final $$BusinessContactLedgersTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.ledgerId,
            referencedTable: $db.businessContactLedgers,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$BusinessContactLedgersTableAnnotationComposer(
                  $db: $db,
                  $table: $db.businessContactLedgers,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$BusinessesTableAnnotationComposer get businessId {
    final $$BusinessesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.businessId,
        referencedTable: $db.businesses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BusinessesTableAnnotationComposer(
              $db: $db,
              $table: $db.businesses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ContactsTableAnnotationComposer get contactId {
    final $$ContactsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.contactId,
        referencedTable: $db.contacts,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ContactsTableAnnotationComposer(
              $db: $db,
              $table: $db.contacts,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LedgerTransactionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LedgerTransactionsTable,
    LedgerTransactionEntry,
    $$LedgerTransactionsTableFilterComposer,
    $$LedgerTransactionsTableOrderingComposer,
    $$LedgerTransactionsTableAnnotationComposer,
    $$LedgerTransactionsTableCreateCompanionBuilder,
    $$LedgerTransactionsTableUpdateCompanionBuilder,
    (LedgerTransactionEntry, $$LedgerTransactionsTableReferences),
    LedgerTransactionEntry,
    PrefetchHooks Function({bool ledgerId, bool businessId, bool contactId})> {
  $$LedgerTransactionsTableTableManager(
      _$AppDatabase db, $LedgerTransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerTransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerTransactionsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> ledgerId = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> contactId = const Value.absent(),
            Value<String> txType = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LedgerTransactionsCompanion(
            id: id,
            ledgerId: ledgerId,
            businessId: businessId,
            contactId: contactId,
            txType: txType,
            amount: amount,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String ledgerId,
            required String businessId,
            required String contactId,
            required String txType,
            required double amount,
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LedgerTransactionsCompanion.insert(
            id: id,
            ledgerId: ledgerId,
            businessId: businessId,
            contactId: contactId,
            txType: txType,
            amount: amount,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LedgerTransactionsTable,
                        LedgerTransactionEntry>(table),
                    $$LedgerTransactionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {ledgerId = false, businessId = false, contactId = false}) {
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
                if (ledgerId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.ledgerId,
                    referencedTable:
                        $$LedgerTransactionsTableReferences._ledgerIdTable(db),
                    referencedColumn: $$LedgerTransactionsTableReferences
                        ._ledgerIdTable(db)
                        .id,
                  ) as T;
                }
                if (businessId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.businessId,
                    referencedTable: $$LedgerTransactionsTableReferences
                        ._businessIdTable(db),
                    referencedColumn: $$LedgerTransactionsTableReferences
                        ._businessIdTable(db)
                        .id,
                  ) as T;
                }
                if (contactId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.contactId,
                    referencedTable:
                        $$LedgerTransactionsTableReferences._contactIdTable(db),
                    referencedColumn: $$LedgerTransactionsTableReferences
                        ._contactIdTable(db)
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

typedef $$LedgerTransactionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LedgerTransactionsTable,
    LedgerTransactionEntry,
    $$LedgerTransactionsTableFilterComposer,
    $$LedgerTransactionsTableOrderingComposer,
    $$LedgerTransactionsTableAnnotationComposer,
    $$LedgerTransactionsTableCreateCompanionBuilder,
    $$LedgerTransactionsTableUpdateCompanionBuilder,
    (LedgerTransactionEntry, $$LedgerTransactionsTableReferences),
    LedgerTransactionEntry,
    PrefetchHooks Function({bool ledgerId, bool businessId, bool contactId})>;
typedef $$ChaiMenuItemsTableCreateCompanionBuilder = ChaiMenuItemsCompanion
    Function({
  required String id,
  required String businessId,
  required String name,
  required String urduName,
  required String category,
  required String itemType,
  required double salePrice,
  Value<double> vendorCostPrice,
  Value<String?> vendorName,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$ChaiMenuItemsTableUpdateCompanionBuilder = ChaiMenuItemsCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> name,
  Value<String> urduName,
  Value<String> category,
  Value<String> itemType,
  Value<double> salePrice,
  Value<double> vendorCostPrice,
  Value<String?> vendorName,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$ChaiMenuItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ChaiMenuItemsTable> {
  $$ChaiMenuItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get urduName => $composableBuilder(
      column: $table.urduName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemType => $composableBuilder(
      column: $table.itemType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get salePrice => $composableBuilder(
      column: $table.salePrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get vendorCostPrice => $composableBuilder(
      column: $table.vendorCostPrice,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vendorName => $composableBuilder(
      column: $table.vendorName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$ChaiMenuItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaiMenuItemsTable> {
  $$ChaiMenuItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get urduName => $composableBuilder(
      column: $table.urduName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemType => $composableBuilder(
      column: $table.itemType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get salePrice => $composableBuilder(
      column: $table.salePrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get vendorCostPrice => $composableBuilder(
      column: $table.vendorCostPrice,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vendorName => $composableBuilder(
      column: $table.vendorName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$ChaiMenuItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaiMenuItemsTable> {
  $$ChaiMenuItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get urduName =>
      $composableBuilder(column: $table.urduName, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get itemType =>
      $composableBuilder(column: $table.itemType, builder: (column) => column);

  GeneratedColumn<double> get salePrice =>
      $composableBuilder(column: $table.salePrice, builder: (column) => column);

  GeneratedColumn<double> get vendorCostPrice => $composableBuilder(
      column: $table.vendorCostPrice, builder: (column) => column);

  GeneratedColumn<String> get vendorName => $composableBuilder(
      column: $table.vendorName, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ChaiMenuItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChaiMenuItemsTable,
    ChaiMenuItemEntry,
    $$ChaiMenuItemsTableFilterComposer,
    $$ChaiMenuItemsTableOrderingComposer,
    $$ChaiMenuItemsTableAnnotationComposer,
    $$ChaiMenuItemsTableCreateCompanionBuilder,
    $$ChaiMenuItemsTableUpdateCompanionBuilder,
    (
      ChaiMenuItemEntry,
      BaseReferences<_$AppDatabase, $ChaiMenuItemsTable, ChaiMenuItemEntry>
    ),
    ChaiMenuItemEntry,
    PrefetchHooks Function()> {
  $$ChaiMenuItemsTableTableManager(_$AppDatabase db, $ChaiMenuItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaiMenuItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaiMenuItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaiMenuItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> urduName = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> itemType = const Value.absent(),
            Value<double> salePrice = const Value.absent(),
            Value<double> vendorCostPrice = const Value.absent(),
            Value<String?> vendorName = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChaiMenuItemsCompanion(
            id: id,
            businessId: businessId,
            name: name,
            urduName: urduName,
            category: category,
            itemType: itemType,
            salePrice: salePrice,
            vendorCostPrice: vendorCostPrice,
            vendorName: vendorName,
            isActive: isActive,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String name,
            required String urduName,
            required String category,
            required String itemType,
            required double salePrice,
            Value<double> vendorCostPrice = const Value.absent(),
            Value<String?> vendorName = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChaiMenuItemsCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            urduName: urduName,
            category: category,
            itemType: itemType,
            salePrice: salePrice,
            vendorCostPrice: vendorCostPrice,
            vendorName: vendorName,
            isActive: isActive,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ChaiMenuItemsTable, ChaiMenuItemEntry>(table),
                    BaseReferences<_$AppDatabase, $ChaiMenuItemsTable,
                        ChaiMenuItemEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ChaiMenuItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChaiMenuItemsTable,
    ChaiMenuItemEntry,
    $$ChaiMenuItemsTableFilterComposer,
    $$ChaiMenuItemsTableOrderingComposer,
    $$ChaiMenuItemsTableAnnotationComposer,
    $$ChaiMenuItemsTableCreateCompanionBuilder,
    $$ChaiMenuItemsTableUpdateCompanionBuilder,
    (
      ChaiMenuItemEntry,
      BaseReferences<_$AppDatabase, $ChaiMenuItemsTable, ChaiMenuItemEntry>
    ),
    ChaiMenuItemEntry,
    PrefetchHooks Function()>;
typedef $$MilkLedgerEntriesTableCreateCompanionBuilder
    = MilkLedgerEntriesCompanion Function({
  required String id,
  required String businessId,
  required DateTime entryDate,
  required double morningMilkInLiters,
  required double morningMilkCost,
  Value<double> eveningMilkLeftLiters,
  Value<double> consumedLiters,
  Value<double> actualMilkCost,
  Value<int> estimatedCups,
  Value<double> spoilageLiters,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$MilkLedgerEntriesTableUpdateCompanionBuilder
    = MilkLedgerEntriesCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<DateTime> entryDate,
  Value<double> morningMilkInLiters,
  Value<double> morningMilkCost,
  Value<double> eveningMilkLeftLiters,
  Value<double> consumedLiters,
  Value<double> actualMilkCost,
  Value<int> estimatedCups,
  Value<double> spoilageLiters,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$MilkLedgerEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MilkLedgerEntriesTable> {
  $$MilkLedgerEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get entryDate => $composableBuilder(
      column: $table.entryDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get morningMilkInLiters => $composableBuilder(
      column: $table.morningMilkInLiters,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get morningMilkCost => $composableBuilder(
      column: $table.morningMilkCost,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get eveningMilkLeftLiters => $composableBuilder(
      column: $table.eveningMilkLeftLiters,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get consumedLiters => $composableBuilder(
      column: $table.consumedLiters,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get actualMilkCost => $composableBuilder(
      column: $table.actualMilkCost,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get estimatedCups => $composableBuilder(
      column: $table.estimatedCups, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get spoilageLiters => $composableBuilder(
      column: $table.spoilageLiters,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$MilkLedgerEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MilkLedgerEntriesTable> {
  $$MilkLedgerEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get entryDate => $composableBuilder(
      column: $table.entryDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get morningMilkInLiters => $composableBuilder(
      column: $table.morningMilkInLiters,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get morningMilkCost => $composableBuilder(
      column: $table.morningMilkCost,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get eveningMilkLeftLiters => $composableBuilder(
      column: $table.eveningMilkLeftLiters,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get consumedLiters => $composableBuilder(
      column: $table.consumedLiters,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get actualMilkCost => $composableBuilder(
      column: $table.actualMilkCost,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get estimatedCups => $composableBuilder(
      column: $table.estimatedCups,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get spoilageLiters => $composableBuilder(
      column: $table.spoilageLiters,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$MilkLedgerEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MilkLedgerEntriesTable> {
  $$MilkLedgerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<DateTime> get entryDate =>
      $composableBuilder(column: $table.entryDate, builder: (column) => column);

  GeneratedColumn<double> get morningMilkInLiters => $composableBuilder(
      column: $table.morningMilkInLiters, builder: (column) => column);

  GeneratedColumn<double> get morningMilkCost => $composableBuilder(
      column: $table.morningMilkCost, builder: (column) => column);

  GeneratedColumn<double> get eveningMilkLeftLiters => $composableBuilder(
      column: $table.eveningMilkLeftLiters, builder: (column) => column);

  GeneratedColumn<double> get consumedLiters => $composableBuilder(
      column: $table.consumedLiters, builder: (column) => column);

  GeneratedColumn<double> get actualMilkCost => $composableBuilder(
      column: $table.actualMilkCost, builder: (column) => column);

  GeneratedColumn<int> get estimatedCups => $composableBuilder(
      column: $table.estimatedCups, builder: (column) => column);

  GeneratedColumn<double> get spoilageLiters => $composableBuilder(
      column: $table.spoilageLiters, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$MilkLedgerEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MilkLedgerEntriesTable,
    MilkLedgerEntry,
    $$MilkLedgerEntriesTableFilterComposer,
    $$MilkLedgerEntriesTableOrderingComposer,
    $$MilkLedgerEntriesTableAnnotationComposer,
    $$MilkLedgerEntriesTableCreateCompanionBuilder,
    $$MilkLedgerEntriesTableUpdateCompanionBuilder,
    (
      MilkLedgerEntry,
      BaseReferences<_$AppDatabase, $MilkLedgerEntriesTable, MilkLedgerEntry>
    ),
    MilkLedgerEntry,
    PrefetchHooks Function()> {
  $$MilkLedgerEntriesTableTableManager(
      _$AppDatabase db, $MilkLedgerEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MilkLedgerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MilkLedgerEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MilkLedgerEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<DateTime> entryDate = const Value.absent(),
            Value<double> morningMilkInLiters = const Value.absent(),
            Value<double> morningMilkCost = const Value.absent(),
            Value<double> eveningMilkLeftLiters = const Value.absent(),
            Value<double> consumedLiters = const Value.absent(),
            Value<double> actualMilkCost = const Value.absent(),
            Value<int> estimatedCups = const Value.absent(),
            Value<double> spoilageLiters = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MilkLedgerEntriesCompanion(
            id: id,
            businessId: businessId,
            entryDate: entryDate,
            morningMilkInLiters: morningMilkInLiters,
            morningMilkCost: morningMilkCost,
            eveningMilkLeftLiters: eveningMilkLeftLiters,
            consumedLiters: consumedLiters,
            actualMilkCost: actualMilkCost,
            estimatedCups: estimatedCups,
            spoilageLiters: spoilageLiters,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required DateTime entryDate,
            required double morningMilkInLiters,
            required double morningMilkCost,
            Value<double> eveningMilkLeftLiters = const Value.absent(),
            Value<double> consumedLiters = const Value.absent(),
            Value<double> actualMilkCost = const Value.absent(),
            Value<int> estimatedCups = const Value.absent(),
            Value<double> spoilageLiters = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MilkLedgerEntriesCompanion.insert(
            id: id,
            businessId: businessId,
            entryDate: entryDate,
            morningMilkInLiters: morningMilkInLiters,
            morningMilkCost: morningMilkCost,
            eveningMilkLeftLiters: eveningMilkLeftLiters,
            consumedLiters: consumedLiters,
            actualMilkCost: actualMilkCost,
            estimatedCups: estimatedCups,
            spoilageLiters: spoilageLiters,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MilkLedgerEntriesTable, MilkLedgerEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $MilkLedgerEntriesTable,
                        MilkLedgerEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MilkLedgerEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MilkLedgerEntriesTable,
    MilkLedgerEntry,
    $$MilkLedgerEntriesTableFilterComposer,
    $$MilkLedgerEntriesTableOrderingComposer,
    $$MilkLedgerEntriesTableAnnotationComposer,
    $$MilkLedgerEntriesTableCreateCompanionBuilder,
    $$MilkLedgerEntriesTableUpdateCompanionBuilder,
    (
      MilkLedgerEntry,
      BaseReferences<_$AppDatabase, $MilkLedgerEntriesTable, MilkLedgerEntry>
    ),
    MilkLedgerEntry,
    PrefetchHooks Function()>;
typedef $$OutsourcedRotiLedgerTableCreateCompanionBuilder
    = OutsourcedRotiLedgerCompanion Function({
  required String id,
  required String businessId,
  Value<String?> vendorId,
  required String vendorName,
  Value<String> itemName,
  required DateTime date,
  required int tokensFetched,
  required double unitRate,
  required double totalPayable,
  Value<bool> isPaid,
  Value<DateTime?> paidAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$OutsourcedRotiLedgerTableUpdateCompanionBuilder
    = OutsourcedRotiLedgerCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String?> vendorId,
  Value<String> vendorName,
  Value<String> itemName,
  Value<DateTime> date,
  Value<int> tokensFetched,
  Value<double> unitRate,
  Value<double> totalPayable,
  Value<bool> isPaid,
  Value<DateTime?> paidAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$OutsourcedRotiLedgerTableFilterComposer
    extends Composer<_$AppDatabase, $OutsourcedRotiLedgerTable> {
  $$OutsourcedRotiLedgerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vendorId => $composableBuilder(
      column: $table.vendorId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vendorName => $composableBuilder(
      column: $table.vendorName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemName => $composableBuilder(
      column: $table.itemName, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tokensFetched => $composableBuilder(
      column: $table.tokensFetched, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get unitRate => $composableBuilder(
      column: $table.unitRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalPayable => $composableBuilder(
      column: $table.totalPayable, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPaid => $composableBuilder(
      column: $table.isPaid, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
      column: $table.paidAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$OutsourcedRotiLedgerTableOrderingComposer
    extends Composer<_$AppDatabase, $OutsourcedRotiLedgerTable> {
  $$OutsourcedRotiLedgerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vendorId => $composableBuilder(
      column: $table.vendorId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vendorName => $composableBuilder(
      column: $table.vendorName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemName => $composableBuilder(
      column: $table.itemName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tokensFetched => $composableBuilder(
      column: $table.tokensFetched,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get unitRate => $composableBuilder(
      column: $table.unitRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalPayable => $composableBuilder(
      column: $table.totalPayable,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPaid => $composableBuilder(
      column: $table.isPaid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
      column: $table.paidAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$OutsourcedRotiLedgerTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutsourcedRotiLedgerTable> {
  $$OutsourcedRotiLedgerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get vendorId =>
      $composableBuilder(column: $table.vendorId, builder: (column) => column);

  GeneratedColumn<String> get vendorName => $composableBuilder(
      column: $table.vendorName, builder: (column) => column);

  GeneratedColumn<String> get itemName =>
      $composableBuilder(column: $table.itemName, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get tokensFetched => $composableBuilder(
      column: $table.tokensFetched, builder: (column) => column);

  GeneratedColumn<double> get unitRate =>
      $composableBuilder(column: $table.unitRate, builder: (column) => column);

  GeneratedColumn<double> get totalPayable => $composableBuilder(
      column: $table.totalPayable, builder: (column) => column);

  GeneratedColumn<bool> get isPaid =>
      $composableBuilder(column: $table.isPaid, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$OutsourcedRotiLedgerTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OutsourcedRotiLedgerTable,
    OutsourcedRotiEntry,
    $$OutsourcedRotiLedgerTableFilterComposer,
    $$OutsourcedRotiLedgerTableOrderingComposer,
    $$OutsourcedRotiLedgerTableAnnotationComposer,
    $$OutsourcedRotiLedgerTableCreateCompanionBuilder,
    $$OutsourcedRotiLedgerTableUpdateCompanionBuilder,
    (
      OutsourcedRotiEntry,
      BaseReferences<_$AppDatabase, $OutsourcedRotiLedgerTable,
          OutsourcedRotiEntry>
    ),
    OutsourcedRotiEntry,
    PrefetchHooks Function()> {
  $$OutsourcedRotiLedgerTableTableManager(
      _$AppDatabase db, $OutsourcedRotiLedgerTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutsourcedRotiLedgerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutsourcedRotiLedgerTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutsourcedRotiLedgerTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String?> vendorId = const Value.absent(),
            Value<String> vendorName = const Value.absent(),
            Value<String> itemName = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<int> tokensFetched = const Value.absent(),
            Value<double> unitRate = const Value.absent(),
            Value<double> totalPayable = const Value.absent(),
            Value<bool> isPaid = const Value.absent(),
            Value<DateTime?> paidAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutsourcedRotiLedgerCompanion(
            id: id,
            businessId: businessId,
            vendorId: vendorId,
            vendorName: vendorName,
            itemName: itemName,
            date: date,
            tokensFetched: tokensFetched,
            unitRate: unitRate,
            totalPayable: totalPayable,
            isPaid: isPaid,
            paidAt: paidAt,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            Value<String?> vendorId = const Value.absent(),
            required String vendorName,
            Value<String> itemName = const Value.absent(),
            required DateTime date,
            required int tokensFetched,
            required double unitRate,
            required double totalPayable,
            Value<bool> isPaid = const Value.absent(),
            Value<DateTime?> paidAt = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              OutsourcedRotiLedgerCompanion.insert(
            id: id,
            businessId: businessId,
            vendorId: vendorId,
            vendorName: vendorName,
            itemName: itemName,
            date: date,
            tokensFetched: tokensFetched,
            unitRate: unitRate,
            totalPayable: totalPayable,
            isPaid: isPaid,
            paidAt: paidAt,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$OutsourcedRotiLedgerTable,
                        OutsourcedRotiEntry>(table),
                    BaseReferences<_$AppDatabase, $OutsourcedRotiLedgerTable,
                        OutsourcedRotiEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OutsourcedRotiLedgerTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $OutsourcedRotiLedgerTable,
        OutsourcedRotiEntry,
        $$OutsourcedRotiLedgerTableFilterComposer,
        $$OutsourcedRotiLedgerTableOrderingComposer,
        $$OutsourcedRotiLedgerTableAnnotationComposer,
        $$OutsourcedRotiLedgerTableCreateCompanionBuilder,
        $$OutsourcedRotiLedgerTableUpdateCompanionBuilder,
        (
          OutsourcedRotiEntry,
          BaseReferences<_$AppDatabase, $OutsourcedRotiLedgerTable,
              OutsourcedRotiEntry>
        ),
        OutsourcedRotiEntry,
        PrefetchHooks Function()>;
typedef $$HotelStaffMembersTableCreateCompanionBuilder
    = HotelStaffMembersCompanion Function({
  required String id,
  required String businessId,
  required String name,
  required String role,
  required String wageType,
  required double wageRate,
  Value<String?> phone,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$HotelStaffMembersTableUpdateCompanionBuilder
    = HotelStaffMembersCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> name,
  Value<String> role,
  Value<String> wageType,
  Value<double> wageRate,
  Value<String?> phone,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$HotelStaffMembersTableFilterComposer
    extends Composer<_$AppDatabase, $HotelStaffMembersTable> {
  $$HotelStaffMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get wageType => $composableBuilder(
      column: $table.wageType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get wageRate => $composableBuilder(
      column: $table.wageRate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$HotelStaffMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $HotelStaffMembersTable> {
  $$HotelStaffMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get wageType => $composableBuilder(
      column: $table.wageType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get wageRate => $composableBuilder(
      column: $table.wageRate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$HotelStaffMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $HotelStaffMembersTable> {
  $$HotelStaffMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get wageType =>
      $composableBuilder(column: $table.wageType, builder: (column) => column);

  GeneratedColumn<double> get wageRate =>
      $composableBuilder(column: $table.wageRate, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HotelStaffMembersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HotelStaffMembersTable,
    HotelStaffEntry,
    $$HotelStaffMembersTableFilterComposer,
    $$HotelStaffMembersTableOrderingComposer,
    $$HotelStaffMembersTableAnnotationComposer,
    $$HotelStaffMembersTableCreateCompanionBuilder,
    $$HotelStaffMembersTableUpdateCompanionBuilder,
    (
      HotelStaffEntry,
      BaseReferences<_$AppDatabase, $HotelStaffMembersTable, HotelStaffEntry>
    ),
    HotelStaffEntry,
    PrefetchHooks Function()> {
  $$HotelStaffMembersTableTableManager(
      _$AppDatabase db, $HotelStaffMembersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HotelStaffMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HotelStaffMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HotelStaffMembersTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> wageType = const Value.absent(),
            Value<double> wageRate = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelStaffMembersCompanion(
            id: id,
            businessId: businessId,
            name: name,
            role: role,
            wageType: wageType,
            wageRate: wageRate,
            phone: phone,
            isActive: isActive,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String name,
            required String role,
            required String wageType,
            required double wageRate,
            Value<String?> phone = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelStaffMembersCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            role: role,
            wageType: wageType,
            wageRate: wageRate,
            phone: phone,
            isActive: isActive,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$HotelStaffMembersTable, HotelStaffEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $HotelStaffMembersTable,
                        HotelStaffEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HotelStaffMembersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HotelStaffMembersTable,
    HotelStaffEntry,
    $$HotelStaffMembersTableFilterComposer,
    $$HotelStaffMembersTableOrderingComposer,
    $$HotelStaffMembersTableAnnotationComposer,
    $$HotelStaffMembersTableCreateCompanionBuilder,
    $$HotelStaffMembersTableUpdateCompanionBuilder,
    (
      HotelStaffEntry,
      BaseReferences<_$AppDatabase, $HotelStaffMembersTable, HotelStaffEntry>
    ),
    HotelStaffEntry,
    PrefetchHooks Function()>;
typedef $$HotelStaffAdvancesTableCreateCompanionBuilder
    = HotelStaffAdvancesCompanion Function({
  required String id,
  required String businessId,
  required String staffId,
  required double amount,
  required DateTime date,
  Value<String?> reason,
  Value<bool> isDeducted,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$HotelStaffAdvancesTableUpdateCompanionBuilder
    = HotelStaffAdvancesCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> staffId,
  Value<double> amount,
  Value<DateTime> date,
  Value<String?> reason,
  Value<bool> isDeducted,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$HotelStaffAdvancesTableFilterComposer
    extends Composer<_$AppDatabase, $HotelStaffAdvancesTable> {
  $$HotelStaffAdvancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get staffId => $composableBuilder(
      column: $table.staffId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeducted => $composableBuilder(
      column: $table.isDeducted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$HotelStaffAdvancesTableOrderingComposer
    extends Composer<_$AppDatabase, $HotelStaffAdvancesTable> {
  $$HotelStaffAdvancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get staffId => $composableBuilder(
      column: $table.staffId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reason => $composableBuilder(
      column: $table.reason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeducted => $composableBuilder(
      column: $table.isDeducted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$HotelStaffAdvancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HotelStaffAdvancesTable> {
  $$HotelStaffAdvancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<bool> get isDeducted => $composableBuilder(
      column: $table.isDeducted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HotelStaffAdvancesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HotelStaffAdvancesTable,
    HotelStaffAdvanceEntry,
    $$HotelStaffAdvancesTableFilterComposer,
    $$HotelStaffAdvancesTableOrderingComposer,
    $$HotelStaffAdvancesTableAnnotationComposer,
    $$HotelStaffAdvancesTableCreateCompanionBuilder,
    $$HotelStaffAdvancesTableUpdateCompanionBuilder,
    (
      HotelStaffAdvanceEntry,
      BaseReferences<_$AppDatabase, $HotelStaffAdvancesTable,
          HotelStaffAdvanceEntry>
    ),
    HotelStaffAdvanceEntry,
    PrefetchHooks Function()> {
  $$HotelStaffAdvancesTableTableManager(
      _$AppDatabase db, $HotelStaffAdvancesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HotelStaffAdvancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HotelStaffAdvancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HotelStaffAdvancesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> staffId = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String?> reason = const Value.absent(),
            Value<bool> isDeducted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelStaffAdvancesCompanion(
            id: id,
            businessId: businessId,
            staffId: staffId,
            amount: amount,
            date: date,
            reason: reason,
            isDeducted: isDeducted,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String staffId,
            required double amount,
            required DateTime date,
            Value<String?> reason = const Value.absent(),
            Value<bool> isDeducted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelStaffAdvancesCompanion.insert(
            id: id,
            businessId: businessId,
            staffId: staffId,
            amount: amount,
            date: date,
            reason: reason,
            isDeducted: isDeducted,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$HotelStaffAdvancesTable,
                        HotelStaffAdvanceEntry>(table),
                    BaseReferences<_$AppDatabase, $HotelStaffAdvancesTable,
                        HotelStaffAdvanceEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HotelStaffAdvancesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HotelStaffAdvancesTable,
    HotelStaffAdvanceEntry,
    $$HotelStaffAdvancesTableFilterComposer,
    $$HotelStaffAdvancesTableOrderingComposer,
    $$HotelStaffAdvancesTableAnnotationComposer,
    $$HotelStaffAdvancesTableCreateCompanionBuilder,
    $$HotelStaffAdvancesTableUpdateCompanionBuilder,
    (
      HotelStaffAdvanceEntry,
      BaseReferences<_$AppDatabase, $HotelStaffAdvancesTable,
          HotelStaffAdvanceEntry>
    ),
    HotelStaffAdvanceEntry,
    PrefetchHooks Function()>;
typedef $$HotelStaffAttendanceTableCreateCompanionBuilder
    = HotelStaffAttendanceCompanion Function({
  required String id,
  required String businessId,
  required String staffId,
  required DateTime date,
  Value<String> status,
  Value<double> units,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$HotelStaffAttendanceTableUpdateCompanionBuilder
    = HotelStaffAttendanceCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> staffId,
  Value<DateTime> date,
  Value<String> status,
  Value<double> units,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$HotelStaffAttendanceTableFilterComposer
    extends Composer<_$AppDatabase, $HotelStaffAttendanceTable> {
  $$HotelStaffAttendanceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get staffId => $composableBuilder(
      column: $table.staffId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get units => $composableBuilder(
      column: $table.units, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$HotelStaffAttendanceTableOrderingComposer
    extends Composer<_$AppDatabase, $HotelStaffAttendanceTable> {
  $$HotelStaffAttendanceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get staffId => $composableBuilder(
      column: $table.staffId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get units => $composableBuilder(
      column: $table.units, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$HotelStaffAttendanceTableAnnotationComposer
    extends Composer<_$AppDatabase, $HotelStaffAttendanceTable> {
  $$HotelStaffAttendanceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HotelStaffAttendanceTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HotelStaffAttendanceTable,
    HotelStaffAttendanceEntry,
    $$HotelStaffAttendanceTableFilterComposer,
    $$HotelStaffAttendanceTableOrderingComposer,
    $$HotelStaffAttendanceTableAnnotationComposer,
    $$HotelStaffAttendanceTableCreateCompanionBuilder,
    $$HotelStaffAttendanceTableUpdateCompanionBuilder,
    (
      HotelStaffAttendanceEntry,
      BaseReferences<_$AppDatabase, $HotelStaffAttendanceTable,
          HotelStaffAttendanceEntry>
    ),
    HotelStaffAttendanceEntry,
    PrefetchHooks Function()> {
  $$HotelStaffAttendanceTableTableManager(
      _$AppDatabase db, $HotelStaffAttendanceTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HotelStaffAttendanceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HotelStaffAttendanceTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HotelStaffAttendanceTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> staffId = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<double> units = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelStaffAttendanceCompanion(
            id: id,
            businessId: businessId,
            staffId: staffId,
            date: date,
            status: status,
            units: units,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String staffId,
            required DateTime date,
            Value<String> status = const Value.absent(),
            Value<double> units = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelStaffAttendanceCompanion.insert(
            id: id,
            businessId: businessId,
            staffId: staffId,
            date: date,
            status: status,
            units: units,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$HotelStaffAttendanceTable,
                        HotelStaffAttendanceEntry>(table),
                    BaseReferences<_$AppDatabase, $HotelStaffAttendanceTable,
                        HotelStaffAttendanceEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HotelStaffAttendanceTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $HotelStaffAttendanceTable,
        HotelStaffAttendanceEntry,
        $$HotelStaffAttendanceTableFilterComposer,
        $$HotelStaffAttendanceTableOrderingComposer,
        $$HotelStaffAttendanceTableAnnotationComposer,
        $$HotelStaffAttendanceTableCreateCompanionBuilder,
        $$HotelStaffAttendanceTableUpdateCompanionBuilder,
        (
          HotelStaffAttendanceEntry,
          BaseReferences<_$AppDatabase, $HotelStaffAttendanceTable,
              HotelStaffAttendanceEntry>
        ),
        HotelStaffAttendanceEntry,
        PrefetchHooks Function()>;
typedef $$HotelCustomerBillsTableCreateCompanionBuilder
    = HotelCustomerBillsCompanion Function({
  required String id,
  required String businessId,
  required String billNumber,
  Value<String?> customerId,
  Value<String> tableOrToken,
  required double totalAmount,
  Value<double> discountAmount,
  required double netAmount,
  Value<double> totalCost,
  Value<double> grossProfit,
  required String paymentStatus,
  Value<DateTime> createdAt,
  Value<DateTime?> settledAt,
  Value<int> rowid,
});
typedef $$HotelCustomerBillsTableUpdateCompanionBuilder
    = HotelCustomerBillsCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> billNumber,
  Value<String?> customerId,
  Value<String> tableOrToken,
  Value<double> totalAmount,
  Value<double> discountAmount,
  Value<double> netAmount,
  Value<double> totalCost,
  Value<double> grossProfit,
  Value<String> paymentStatus,
  Value<DateTime> createdAt,
  Value<DateTime?> settledAt,
  Value<int> rowid,
});

class $$HotelCustomerBillsTableFilterComposer
    extends Composer<_$AppDatabase, $HotelCustomerBillsTable> {
  $$HotelCustomerBillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get billNumber => $composableBuilder(
      column: $table.billNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tableOrToken => $composableBuilder(
      column: $table.tableOrToken, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalAmount => $composableBuilder(
      column: $table.totalAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get discountAmount => $composableBuilder(
      column: $table.discountAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get netAmount => $composableBuilder(
      column: $table.netAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalCost => $composableBuilder(
      column: $table.totalCost, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get grossProfit => $composableBuilder(
      column: $table.grossProfit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentStatus => $composableBuilder(
      column: $table.paymentStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get settledAt => $composableBuilder(
      column: $table.settledAt, builder: (column) => ColumnFilters(column));
}

class $$HotelCustomerBillsTableOrderingComposer
    extends Composer<_$AppDatabase, $HotelCustomerBillsTable> {
  $$HotelCustomerBillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get billNumber => $composableBuilder(
      column: $table.billNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tableOrToken => $composableBuilder(
      column: $table.tableOrToken,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalAmount => $composableBuilder(
      column: $table.totalAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get discountAmount => $composableBuilder(
      column: $table.discountAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get netAmount => $composableBuilder(
      column: $table.netAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalCost => $composableBuilder(
      column: $table.totalCost, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get grossProfit => $composableBuilder(
      column: $table.grossProfit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentStatus => $composableBuilder(
      column: $table.paymentStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get settledAt => $composableBuilder(
      column: $table.settledAt, builder: (column) => ColumnOrderings(column));
}

class $$HotelCustomerBillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HotelCustomerBillsTable> {
  $$HotelCustomerBillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get billNumber => $composableBuilder(
      column: $table.billNumber, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
      column: $table.customerId, builder: (column) => column);

  GeneratedColumn<String> get tableOrToken => $composableBuilder(
      column: $table.tableOrToken, builder: (column) => column);

  GeneratedColumn<double> get totalAmount => $composableBuilder(
      column: $table.totalAmount, builder: (column) => column);

  GeneratedColumn<double> get discountAmount => $composableBuilder(
      column: $table.discountAmount, builder: (column) => column);

  GeneratedColumn<double> get netAmount =>
      $composableBuilder(column: $table.netAmount, builder: (column) => column);

  GeneratedColumn<double> get totalCost =>
      $composableBuilder(column: $table.totalCost, builder: (column) => column);

  GeneratedColumn<double> get grossProfit => $composableBuilder(
      column: $table.grossProfit, builder: (column) => column);

  GeneratedColumn<String> get paymentStatus => $composableBuilder(
      column: $table.paymentStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get settledAt =>
      $composableBuilder(column: $table.settledAt, builder: (column) => column);
}

class $$HotelCustomerBillsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HotelCustomerBillsTable,
    HotelCustomerBillEntry,
    $$HotelCustomerBillsTableFilterComposer,
    $$HotelCustomerBillsTableOrderingComposer,
    $$HotelCustomerBillsTableAnnotationComposer,
    $$HotelCustomerBillsTableCreateCompanionBuilder,
    $$HotelCustomerBillsTableUpdateCompanionBuilder,
    (
      HotelCustomerBillEntry,
      BaseReferences<_$AppDatabase, $HotelCustomerBillsTable,
          HotelCustomerBillEntry>
    ),
    HotelCustomerBillEntry,
    PrefetchHooks Function()> {
  $$HotelCustomerBillsTableTableManager(
      _$AppDatabase db, $HotelCustomerBillsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HotelCustomerBillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HotelCustomerBillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HotelCustomerBillsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> billNumber = const Value.absent(),
            Value<String?> customerId = const Value.absent(),
            Value<String> tableOrToken = const Value.absent(),
            Value<double> totalAmount = const Value.absent(),
            Value<double> discountAmount = const Value.absent(),
            Value<double> netAmount = const Value.absent(),
            Value<double> totalCost = const Value.absent(),
            Value<double> grossProfit = const Value.absent(),
            Value<String> paymentStatus = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> settledAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelCustomerBillsCompanion(
            id: id,
            businessId: businessId,
            billNumber: billNumber,
            customerId: customerId,
            tableOrToken: tableOrToken,
            totalAmount: totalAmount,
            discountAmount: discountAmount,
            netAmount: netAmount,
            totalCost: totalCost,
            grossProfit: grossProfit,
            paymentStatus: paymentStatus,
            createdAt: createdAt,
            settledAt: settledAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String billNumber,
            Value<String?> customerId = const Value.absent(),
            Value<String> tableOrToken = const Value.absent(),
            required double totalAmount,
            Value<double> discountAmount = const Value.absent(),
            required double netAmount,
            Value<double> totalCost = const Value.absent(),
            Value<double> grossProfit = const Value.absent(),
            required String paymentStatus,
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime?> settledAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelCustomerBillsCompanion.insert(
            id: id,
            businessId: businessId,
            billNumber: billNumber,
            customerId: customerId,
            tableOrToken: tableOrToken,
            totalAmount: totalAmount,
            discountAmount: discountAmount,
            netAmount: netAmount,
            totalCost: totalCost,
            grossProfit: grossProfit,
            paymentStatus: paymentStatus,
            createdAt: createdAt,
            settledAt: settledAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$HotelCustomerBillsTable,
                        HotelCustomerBillEntry>(table),
                    BaseReferences<_$AppDatabase, $HotelCustomerBillsTable,
                        HotelCustomerBillEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HotelCustomerBillsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HotelCustomerBillsTable,
    HotelCustomerBillEntry,
    $$HotelCustomerBillsTableFilterComposer,
    $$HotelCustomerBillsTableOrderingComposer,
    $$HotelCustomerBillsTableAnnotationComposer,
    $$HotelCustomerBillsTableCreateCompanionBuilder,
    $$HotelCustomerBillsTableUpdateCompanionBuilder,
    (
      HotelCustomerBillEntry,
      BaseReferences<_$AppDatabase, $HotelCustomerBillsTable,
          HotelCustomerBillEntry>
    ),
    HotelCustomerBillEntry,
    PrefetchHooks Function()>;
typedef $$HotelCustomerBillItemsTableCreateCompanionBuilder
    = HotelCustomerBillItemsCompanion Function({
  required String id,
  required String billId,
  required String menuItemId,
  required String itemNameSnapshot,
  required int quantity,
  required double unitPrice,
  required double unitCostSnapshot,
  required double lineTotal,
  required double lineCost,
  required double lineProfit,
  Value<int> rowid,
});
typedef $$HotelCustomerBillItemsTableUpdateCompanionBuilder
    = HotelCustomerBillItemsCompanion Function({
  Value<String> id,
  Value<String> billId,
  Value<String> menuItemId,
  Value<String> itemNameSnapshot,
  Value<int> quantity,
  Value<double> unitPrice,
  Value<double> unitCostSnapshot,
  Value<double> lineTotal,
  Value<double> lineCost,
  Value<double> lineProfit,
  Value<int> rowid,
});

class $$HotelCustomerBillItemsTableFilterComposer
    extends Composer<_$AppDatabase, $HotelCustomerBillItemsTable> {
  $$HotelCustomerBillItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get billId => $composableBuilder(
      column: $table.billId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get menuItemId => $composableBuilder(
      column: $table.menuItemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemNameSnapshot => $composableBuilder(
      column: $table.itemNameSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get unitPrice => $composableBuilder(
      column: $table.unitPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get unitCostSnapshot => $composableBuilder(
      column: $table.unitCostSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lineTotal => $composableBuilder(
      column: $table.lineTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lineCost => $composableBuilder(
      column: $table.lineCost, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lineProfit => $composableBuilder(
      column: $table.lineProfit, builder: (column) => ColumnFilters(column));
}

class $$HotelCustomerBillItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $HotelCustomerBillItemsTable> {
  $$HotelCustomerBillItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get billId => $composableBuilder(
      column: $table.billId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get menuItemId => $composableBuilder(
      column: $table.menuItemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemNameSnapshot => $composableBuilder(
      column: $table.itemNameSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get unitPrice => $composableBuilder(
      column: $table.unitPrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get unitCostSnapshot => $composableBuilder(
      column: $table.unitCostSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lineTotal => $composableBuilder(
      column: $table.lineTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lineCost => $composableBuilder(
      column: $table.lineCost, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lineProfit => $composableBuilder(
      column: $table.lineProfit, builder: (column) => ColumnOrderings(column));
}

class $$HotelCustomerBillItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HotelCustomerBillItemsTable> {
  $$HotelCustomerBillItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get billId =>
      $composableBuilder(column: $table.billId, builder: (column) => column);

  GeneratedColumn<String> get menuItemId => $composableBuilder(
      column: $table.menuItemId, builder: (column) => column);

  GeneratedColumn<String> get itemNameSnapshot => $composableBuilder(
      column: $table.itemNameSnapshot, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<double> get unitCostSnapshot => $composableBuilder(
      column: $table.unitCostSnapshot, builder: (column) => column);

  GeneratedColumn<double> get lineTotal =>
      $composableBuilder(column: $table.lineTotal, builder: (column) => column);

  GeneratedColumn<double> get lineCost =>
      $composableBuilder(column: $table.lineCost, builder: (column) => column);

  GeneratedColumn<double> get lineProfit => $composableBuilder(
      column: $table.lineProfit, builder: (column) => column);
}

class $$HotelCustomerBillItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HotelCustomerBillItemsTable,
    HotelCustomerBillItemEntry,
    $$HotelCustomerBillItemsTableFilterComposer,
    $$HotelCustomerBillItemsTableOrderingComposer,
    $$HotelCustomerBillItemsTableAnnotationComposer,
    $$HotelCustomerBillItemsTableCreateCompanionBuilder,
    $$HotelCustomerBillItemsTableUpdateCompanionBuilder,
    (
      HotelCustomerBillItemEntry,
      BaseReferences<_$AppDatabase, $HotelCustomerBillItemsTable,
          HotelCustomerBillItemEntry>
    ),
    HotelCustomerBillItemEntry,
    PrefetchHooks Function()> {
  $$HotelCustomerBillItemsTableTableManager(
      _$AppDatabase db, $HotelCustomerBillItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HotelCustomerBillItemsTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$HotelCustomerBillItemsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HotelCustomerBillItemsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> billId = const Value.absent(),
            Value<String> menuItemId = const Value.absent(),
            Value<String> itemNameSnapshot = const Value.absent(),
            Value<int> quantity = const Value.absent(),
            Value<double> unitPrice = const Value.absent(),
            Value<double> unitCostSnapshot = const Value.absent(),
            Value<double> lineTotal = const Value.absent(),
            Value<double> lineCost = const Value.absent(),
            Value<double> lineProfit = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelCustomerBillItemsCompanion(
            id: id,
            billId: billId,
            menuItemId: menuItemId,
            itemNameSnapshot: itemNameSnapshot,
            quantity: quantity,
            unitPrice: unitPrice,
            unitCostSnapshot: unitCostSnapshot,
            lineTotal: lineTotal,
            lineCost: lineCost,
            lineProfit: lineProfit,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String billId,
            required String menuItemId,
            required String itemNameSnapshot,
            required int quantity,
            required double unitPrice,
            required double unitCostSnapshot,
            required double lineTotal,
            required double lineCost,
            required double lineProfit,
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelCustomerBillItemsCompanion.insert(
            id: id,
            billId: billId,
            menuItemId: menuItemId,
            itemNameSnapshot: itemNameSnapshot,
            quantity: quantity,
            unitPrice: unitPrice,
            unitCostSnapshot: unitCostSnapshot,
            lineTotal: lineTotal,
            lineCost: lineCost,
            lineProfit: lineProfit,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$HotelCustomerBillItemsTable,
                        HotelCustomerBillItemEntry>(table),
                    BaseReferences<_$AppDatabase, $HotelCustomerBillItemsTable,
                        HotelCustomerBillItemEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HotelCustomerBillItemsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $HotelCustomerBillItemsTable,
        HotelCustomerBillItemEntry,
        $$HotelCustomerBillItemsTableFilterComposer,
        $$HotelCustomerBillItemsTableOrderingComposer,
        $$HotelCustomerBillItemsTableAnnotationComposer,
        $$HotelCustomerBillItemsTableCreateCompanionBuilder,
        $$HotelCustomerBillItemsTableUpdateCompanionBuilder,
        (
          HotelCustomerBillItemEntry,
          BaseReferences<_$AppDatabase, $HotelCustomerBillItemsTable,
              HotelCustomerBillItemEntry>
        ),
        HotelCustomerBillItemEntry,
        PrefetchHooks Function()>;
typedef $$RawMaterialInventoryTableCreateCompanionBuilder
    = RawMaterialInventoryCompanion Function({
  required String id,
  required String businessId,
  required String name,
  required String urduName,
  required String unit,
  Value<double> currentStock,
  Value<double> minThreshold,
  Value<double> latestPurchasePrice,
  Value<double> averageUnitCost,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$RawMaterialInventoryTableUpdateCompanionBuilder
    = RawMaterialInventoryCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> name,
  Value<String> urduName,
  Value<String> unit,
  Value<double> currentStock,
  Value<double> minThreshold,
  Value<double> latestPurchasePrice,
  Value<double> averageUnitCost,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$RawMaterialInventoryTableFilterComposer
    extends Composer<_$AppDatabase, $RawMaterialInventoryTable> {
  $$RawMaterialInventoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get urduName => $composableBuilder(
      column: $table.urduName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get currentStock => $composableBuilder(
      column: $table.currentStock, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get minThreshold => $composableBuilder(
      column: $table.minThreshold, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latestPurchasePrice => $composableBuilder(
      column: $table.latestPurchasePrice,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get averageUnitCost => $composableBuilder(
      column: $table.averageUnitCost,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$RawMaterialInventoryTableOrderingComposer
    extends Composer<_$AppDatabase, $RawMaterialInventoryTable> {
  $$RawMaterialInventoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get urduName => $composableBuilder(
      column: $table.urduName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get currentStock => $composableBuilder(
      column: $table.currentStock,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get minThreshold => $composableBuilder(
      column: $table.minThreshold,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latestPurchasePrice => $composableBuilder(
      column: $table.latestPurchasePrice,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get averageUnitCost => $composableBuilder(
      column: $table.averageUnitCost,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$RawMaterialInventoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $RawMaterialInventoryTable> {
  $$RawMaterialInventoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get urduName =>
      $composableBuilder(column: $table.urduName, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get currentStock => $composableBuilder(
      column: $table.currentStock, builder: (column) => column);

  GeneratedColumn<double> get minThreshold => $composableBuilder(
      column: $table.minThreshold, builder: (column) => column);

  GeneratedColumn<double> get latestPurchasePrice => $composableBuilder(
      column: $table.latestPurchasePrice, builder: (column) => column);

  GeneratedColumn<double> get averageUnitCost => $composableBuilder(
      column: $table.averageUnitCost, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RawMaterialInventoryTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RawMaterialInventoryTable,
    RawMaterialEntry,
    $$RawMaterialInventoryTableFilterComposer,
    $$RawMaterialInventoryTableOrderingComposer,
    $$RawMaterialInventoryTableAnnotationComposer,
    $$RawMaterialInventoryTableCreateCompanionBuilder,
    $$RawMaterialInventoryTableUpdateCompanionBuilder,
    (
      RawMaterialEntry,
      BaseReferences<_$AppDatabase, $RawMaterialInventoryTable,
          RawMaterialEntry>
    ),
    RawMaterialEntry,
    PrefetchHooks Function()> {
  $$RawMaterialInventoryTableTableManager(
      _$AppDatabase db, $RawMaterialInventoryTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RawMaterialInventoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RawMaterialInventoryTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RawMaterialInventoryTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> urduName = const Value.absent(),
            Value<String> unit = const Value.absent(),
            Value<double> currentStock = const Value.absent(),
            Value<double> minThreshold = const Value.absent(),
            Value<double> latestPurchasePrice = const Value.absent(),
            Value<double> averageUnitCost = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RawMaterialInventoryCompanion(
            id: id,
            businessId: businessId,
            name: name,
            urduName: urduName,
            unit: unit,
            currentStock: currentStock,
            minThreshold: minThreshold,
            latestPurchasePrice: latestPurchasePrice,
            averageUnitCost: averageUnitCost,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String name,
            required String urduName,
            required String unit,
            Value<double> currentStock = const Value.absent(),
            Value<double> minThreshold = const Value.absent(),
            Value<double> latestPurchasePrice = const Value.absent(),
            Value<double> averageUnitCost = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RawMaterialInventoryCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            urduName: urduName,
            unit: unit,
            currentStock: currentStock,
            minThreshold: minThreshold,
            latestPurchasePrice: latestPurchasePrice,
            averageUnitCost: averageUnitCost,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$RawMaterialInventoryTable, RawMaterialEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $RawMaterialInventoryTable,
                        RawMaterialEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RawMaterialInventoryTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $RawMaterialInventoryTable,
        RawMaterialEntry,
        $$RawMaterialInventoryTableFilterComposer,
        $$RawMaterialInventoryTableOrderingComposer,
        $$RawMaterialInventoryTableAnnotationComposer,
        $$RawMaterialInventoryTableCreateCompanionBuilder,
        $$RawMaterialInventoryTableUpdateCompanionBuilder,
        (
          RawMaterialEntry,
          BaseReferences<_$AppDatabase, $RawMaterialInventoryTable,
              RawMaterialEntry>
        ),
        RawMaterialEntry,
        PrefetchHooks Function()>;
typedef $$StockAuditLogsTableCreateCompanionBuilder = StockAuditLogsCompanion
    Function({
  required String id,
  required String businessId,
  required String materialId,
  required DateTime auditTimestamp,
  Value<String> auditedBy,
  required double expectedStock,
  required double actualPhysicalStock,
  required double varianceQuantity,
  required double variancePercentage,
  required double varianceLossAmount,
  Value<bool> alertTriggered,
  required String actionTaken,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$StockAuditLogsTableUpdateCompanionBuilder = StockAuditLogsCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> materialId,
  Value<DateTime> auditTimestamp,
  Value<String> auditedBy,
  Value<double> expectedStock,
  Value<double> actualPhysicalStock,
  Value<double> varianceQuantity,
  Value<double> variancePercentage,
  Value<double> varianceLossAmount,
  Value<bool> alertTriggered,
  Value<String> actionTaken,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$StockAuditLogsTableFilterComposer
    extends Composer<_$AppDatabase, $StockAuditLogsTable> {
  $$StockAuditLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get materialId => $composableBuilder(
      column: $table.materialId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get auditTimestamp => $composableBuilder(
      column: $table.auditTimestamp,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get auditedBy => $composableBuilder(
      column: $table.auditedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get expectedStock => $composableBuilder(
      column: $table.expectedStock, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get actualPhysicalStock => $composableBuilder(
      column: $table.actualPhysicalStock,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get varianceQuantity => $composableBuilder(
      column: $table.varianceQuantity,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get variancePercentage => $composableBuilder(
      column: $table.variancePercentage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get varianceLossAmount => $composableBuilder(
      column: $table.varianceLossAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get alertTriggered => $composableBuilder(
      column: $table.alertTriggered,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actionTaken => $composableBuilder(
      column: $table.actionTaken, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$StockAuditLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $StockAuditLogsTable> {
  $$StockAuditLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get materialId => $composableBuilder(
      column: $table.materialId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get auditTimestamp => $composableBuilder(
      column: $table.auditTimestamp,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get auditedBy => $composableBuilder(
      column: $table.auditedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get expectedStock => $composableBuilder(
      column: $table.expectedStock,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get actualPhysicalStock => $composableBuilder(
      column: $table.actualPhysicalStock,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get varianceQuantity => $composableBuilder(
      column: $table.varianceQuantity,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get variancePercentage => $composableBuilder(
      column: $table.variancePercentage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get varianceLossAmount => $composableBuilder(
      column: $table.varianceLossAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get alertTriggered => $composableBuilder(
      column: $table.alertTriggered,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actionTaken => $composableBuilder(
      column: $table.actionTaken, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$StockAuditLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockAuditLogsTable> {
  $$StockAuditLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get materialId => $composableBuilder(
      column: $table.materialId, builder: (column) => column);

  GeneratedColumn<DateTime> get auditTimestamp => $composableBuilder(
      column: $table.auditTimestamp, builder: (column) => column);

  GeneratedColumn<String> get auditedBy =>
      $composableBuilder(column: $table.auditedBy, builder: (column) => column);

  GeneratedColumn<double> get expectedStock => $composableBuilder(
      column: $table.expectedStock, builder: (column) => column);

  GeneratedColumn<double> get actualPhysicalStock => $composableBuilder(
      column: $table.actualPhysicalStock, builder: (column) => column);

  GeneratedColumn<double> get varianceQuantity => $composableBuilder(
      column: $table.varianceQuantity, builder: (column) => column);

  GeneratedColumn<double> get variancePercentage => $composableBuilder(
      column: $table.variancePercentage, builder: (column) => column);

  GeneratedColumn<double> get varianceLossAmount => $composableBuilder(
      column: $table.varianceLossAmount, builder: (column) => column);

  GeneratedColumn<bool> get alertTriggered => $composableBuilder(
      column: $table.alertTriggered, builder: (column) => column);

  GeneratedColumn<String> get actionTaken => $composableBuilder(
      column: $table.actionTaken, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StockAuditLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StockAuditLogsTable,
    StockAuditLogEntry,
    $$StockAuditLogsTableFilterComposer,
    $$StockAuditLogsTableOrderingComposer,
    $$StockAuditLogsTableAnnotationComposer,
    $$StockAuditLogsTableCreateCompanionBuilder,
    $$StockAuditLogsTableUpdateCompanionBuilder,
    (
      StockAuditLogEntry,
      BaseReferences<_$AppDatabase, $StockAuditLogsTable, StockAuditLogEntry>
    ),
    StockAuditLogEntry,
    PrefetchHooks Function()> {
  $$StockAuditLogsTableTableManager(
      _$AppDatabase db, $StockAuditLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockAuditLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockAuditLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockAuditLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> materialId = const Value.absent(),
            Value<DateTime> auditTimestamp = const Value.absent(),
            Value<String> auditedBy = const Value.absent(),
            Value<double> expectedStock = const Value.absent(),
            Value<double> actualPhysicalStock = const Value.absent(),
            Value<double> varianceQuantity = const Value.absent(),
            Value<double> variancePercentage = const Value.absent(),
            Value<double> varianceLossAmount = const Value.absent(),
            Value<bool> alertTriggered = const Value.absent(),
            Value<String> actionTaken = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StockAuditLogsCompanion(
            id: id,
            businessId: businessId,
            materialId: materialId,
            auditTimestamp: auditTimestamp,
            auditedBy: auditedBy,
            expectedStock: expectedStock,
            actualPhysicalStock: actualPhysicalStock,
            varianceQuantity: varianceQuantity,
            variancePercentage: variancePercentage,
            varianceLossAmount: varianceLossAmount,
            alertTriggered: alertTriggered,
            actionTaken: actionTaken,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String materialId,
            required DateTime auditTimestamp,
            Value<String> auditedBy = const Value.absent(),
            required double expectedStock,
            required double actualPhysicalStock,
            required double varianceQuantity,
            required double variancePercentage,
            required double varianceLossAmount,
            Value<bool> alertTriggered = const Value.absent(),
            required String actionTaken,
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StockAuditLogsCompanion.insert(
            id: id,
            businessId: businessId,
            materialId: materialId,
            auditTimestamp: auditTimestamp,
            auditedBy: auditedBy,
            expectedStock: expectedStock,
            actualPhysicalStock: actualPhysicalStock,
            varianceQuantity: varianceQuantity,
            variancePercentage: variancePercentage,
            varianceLossAmount: varianceLossAmount,
            alertTriggered: alertTriggered,
            actionTaken: actionTaken,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$StockAuditLogsTable, StockAuditLogEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $StockAuditLogsTable,
                        StockAuditLogEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StockAuditLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StockAuditLogsTable,
    StockAuditLogEntry,
    $$StockAuditLogsTableFilterComposer,
    $$StockAuditLogsTableOrderingComposer,
    $$StockAuditLogsTableAnnotationComposer,
    $$StockAuditLogsTableCreateCompanionBuilder,
    $$StockAuditLogsTableUpdateCompanionBuilder,
    (
      StockAuditLogEntry,
      BaseReferences<_$AppDatabase, $StockAuditLogsTable, StockAuditLogEntry>
    ),
    StockAuditLogEntry,
    PrefetchHooks Function()>;
typedef $$RawMaterialPriceHistoryTableCreateCompanionBuilder
    = RawMaterialPriceHistoryCompanion Function({
  required String id,
  required String businessId,
  required String materialId,
  required DateTime purchaseDate,
  Value<String?> supplierId,
  required double quantityBought,
  required double pricePerUnit,
  Value<double> inflationDeltaPct,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$RawMaterialPriceHistoryTableUpdateCompanionBuilder
    = RawMaterialPriceHistoryCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> materialId,
  Value<DateTime> purchaseDate,
  Value<String?> supplierId,
  Value<double> quantityBought,
  Value<double> pricePerUnit,
  Value<double> inflationDeltaPct,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$RawMaterialPriceHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $RawMaterialPriceHistoryTable> {
  $$RawMaterialPriceHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get materialId => $composableBuilder(
      column: $table.materialId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get supplierId => $composableBuilder(
      column: $table.supplierId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantityBought => $composableBuilder(
      column: $table.quantityBought,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get pricePerUnit => $composableBuilder(
      column: $table.pricePerUnit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get inflationDeltaPct => $composableBuilder(
      column: $table.inflationDeltaPct,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$RawMaterialPriceHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $RawMaterialPriceHistoryTable> {
  $$RawMaterialPriceHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get materialId => $composableBuilder(
      column: $table.materialId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get supplierId => $composableBuilder(
      column: $table.supplierId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantityBought => $composableBuilder(
      column: $table.quantityBought,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get pricePerUnit => $composableBuilder(
      column: $table.pricePerUnit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get inflationDeltaPct => $composableBuilder(
      column: $table.inflationDeltaPct,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$RawMaterialPriceHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $RawMaterialPriceHistoryTable> {
  $$RawMaterialPriceHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get materialId => $composableBuilder(
      column: $table.materialId, builder: (column) => column);

  GeneratedColumn<DateTime> get purchaseDate => $composableBuilder(
      column: $table.purchaseDate, builder: (column) => column);

  GeneratedColumn<String> get supplierId => $composableBuilder(
      column: $table.supplierId, builder: (column) => column);

  GeneratedColumn<double> get quantityBought => $composableBuilder(
      column: $table.quantityBought, builder: (column) => column);

  GeneratedColumn<double> get pricePerUnit => $composableBuilder(
      column: $table.pricePerUnit, builder: (column) => column);

  GeneratedColumn<double> get inflationDeltaPct => $composableBuilder(
      column: $table.inflationDeltaPct, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RawMaterialPriceHistoryTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RawMaterialPriceHistoryTable,
    PriceHistoryEntry,
    $$RawMaterialPriceHistoryTableFilterComposer,
    $$RawMaterialPriceHistoryTableOrderingComposer,
    $$RawMaterialPriceHistoryTableAnnotationComposer,
    $$RawMaterialPriceHistoryTableCreateCompanionBuilder,
    $$RawMaterialPriceHistoryTableUpdateCompanionBuilder,
    (
      PriceHistoryEntry,
      BaseReferences<_$AppDatabase, $RawMaterialPriceHistoryTable,
          PriceHistoryEntry>
    ),
    PriceHistoryEntry,
    PrefetchHooks Function()> {
  $$RawMaterialPriceHistoryTableTableManager(
      _$AppDatabase db, $RawMaterialPriceHistoryTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RawMaterialPriceHistoryTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$RawMaterialPriceHistoryTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RawMaterialPriceHistoryTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> materialId = const Value.absent(),
            Value<DateTime> purchaseDate = const Value.absent(),
            Value<String?> supplierId = const Value.absent(),
            Value<double> quantityBought = const Value.absent(),
            Value<double> pricePerUnit = const Value.absent(),
            Value<double> inflationDeltaPct = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RawMaterialPriceHistoryCompanion(
            id: id,
            businessId: businessId,
            materialId: materialId,
            purchaseDate: purchaseDate,
            supplierId: supplierId,
            quantityBought: quantityBought,
            pricePerUnit: pricePerUnit,
            inflationDeltaPct: inflationDeltaPct,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String materialId,
            required DateTime purchaseDate,
            Value<String?> supplierId = const Value.absent(),
            required double quantityBought,
            required double pricePerUnit,
            Value<double> inflationDeltaPct = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RawMaterialPriceHistoryCompanion.insert(
            id: id,
            businessId: businessId,
            materialId: materialId,
            purchaseDate: purchaseDate,
            supplierId: supplierId,
            quantityBought: quantityBought,
            pricePerUnit: pricePerUnit,
            inflationDeltaPct: inflationDeltaPct,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$RawMaterialPriceHistoryTable,
                        PriceHistoryEntry>(table),
                    BaseReferences<_$AppDatabase, $RawMaterialPriceHistoryTable,
                        PriceHistoryEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RawMaterialPriceHistoryTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $RawMaterialPriceHistoryTable,
        PriceHistoryEntry,
        $$RawMaterialPriceHistoryTableFilterComposer,
        $$RawMaterialPriceHistoryTableOrderingComposer,
        $$RawMaterialPriceHistoryTableAnnotationComposer,
        $$RawMaterialPriceHistoryTableCreateCompanionBuilder,
        $$RawMaterialPriceHistoryTableUpdateCompanionBuilder,
        (
          PriceHistoryEntry,
          BaseReferences<_$AppDatabase, $RawMaterialPriceHistoryTable,
              PriceHistoryEntry>
        ),
        PriceHistoryEntry,
        PrefetchHooks Function()>;
typedef $$HotelOperatingExpensesTableCreateCompanionBuilder
    = HotelOperatingExpensesCompanion Function({
  required String id,
  required String businessId,
  required DateTime date,
  required String category,
  required String urduTitle,
  required double amount,
  Value<String> paymentMode,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$HotelOperatingExpensesTableUpdateCompanionBuilder
    = HotelOperatingExpensesCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<DateTime> date,
  Value<String> category,
  Value<String> urduTitle,
  Value<double> amount,
  Value<String> paymentMode,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$HotelOperatingExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $HotelOperatingExpensesTable> {
  $$HotelOperatingExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get urduTitle => $composableBuilder(
      column: $table.urduTitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentMode => $composableBuilder(
      column: $table.paymentMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$HotelOperatingExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $HotelOperatingExpensesTable> {
  $$HotelOperatingExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get urduTitle => $composableBuilder(
      column: $table.urduTitle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentMode => $composableBuilder(
      column: $table.paymentMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$HotelOperatingExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HotelOperatingExpensesTable> {
  $$HotelOperatingExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get urduTitle =>
      $composableBuilder(column: $table.urduTitle, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get paymentMode => $composableBuilder(
      column: $table.paymentMode, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HotelOperatingExpensesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HotelOperatingExpensesTable,
    HotelOperatingExpenseEntry,
    $$HotelOperatingExpensesTableFilterComposer,
    $$HotelOperatingExpensesTableOrderingComposer,
    $$HotelOperatingExpensesTableAnnotationComposer,
    $$HotelOperatingExpensesTableCreateCompanionBuilder,
    $$HotelOperatingExpensesTableUpdateCompanionBuilder,
    (
      HotelOperatingExpenseEntry,
      BaseReferences<_$AppDatabase, $HotelOperatingExpensesTable,
          HotelOperatingExpenseEntry>
    ),
    HotelOperatingExpenseEntry,
    PrefetchHooks Function()> {
  $$HotelOperatingExpensesTableTableManager(
      _$AppDatabase db, $HotelOperatingExpensesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HotelOperatingExpensesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$HotelOperatingExpensesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HotelOperatingExpensesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> urduTitle = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> paymentMode = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelOperatingExpensesCompanion(
            id: id,
            businessId: businessId,
            date: date,
            category: category,
            urduTitle: urduTitle,
            amount: amount,
            paymentMode: paymentMode,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required DateTime date,
            required String category,
            required String urduTitle,
            required double amount,
            Value<String> paymentMode = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelOperatingExpensesCompanion.insert(
            id: id,
            businessId: businessId,
            date: date,
            category: category,
            urduTitle: urduTitle,
            amount: amount,
            paymentMode: paymentMode,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$HotelOperatingExpensesTable,
                        HotelOperatingExpenseEntry>(table),
                    BaseReferences<_$AppDatabase, $HotelOperatingExpensesTable,
                        HotelOperatingExpenseEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HotelOperatingExpensesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $HotelOperatingExpensesTable,
        HotelOperatingExpenseEntry,
        $$HotelOperatingExpensesTableFilterComposer,
        $$HotelOperatingExpensesTableOrderingComposer,
        $$HotelOperatingExpensesTableAnnotationComposer,
        $$HotelOperatingExpensesTableCreateCompanionBuilder,
        $$HotelOperatingExpensesTableUpdateCompanionBuilder,
        (
          HotelOperatingExpenseEntry,
          BaseReferences<_$AppDatabase, $HotelOperatingExpensesTable,
              HotelOperatingExpenseEntry>
        ),
        HotelOperatingExpenseEntry,
        PrefetchHooks Function()>;
typedef $$HotelFixedAssetsTableCreateCompanionBuilder
    = HotelFixedAssetsCompanion Function({
  required String id,
  required String businessId,
  required String name,
  required String urduName,
  required String category,
  required int quantity,
  required double purchaseCost,
  required double currentValuation,
  Value<DateTime> acquiredDate,
  Value<int> rowid,
});
typedef $$HotelFixedAssetsTableUpdateCompanionBuilder
    = HotelFixedAssetsCompanion Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> name,
  Value<String> urduName,
  Value<String> category,
  Value<int> quantity,
  Value<double> purchaseCost,
  Value<double> currentValuation,
  Value<DateTime> acquiredDate,
  Value<int> rowid,
});

class $$HotelFixedAssetsTableFilterComposer
    extends Composer<_$AppDatabase, $HotelFixedAssetsTable> {
  $$HotelFixedAssetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get urduName => $composableBuilder(
      column: $table.urduName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get purchaseCost => $composableBuilder(
      column: $table.purchaseCost, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get currentValuation => $composableBuilder(
      column: $table.currentValuation,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get acquiredDate => $composableBuilder(
      column: $table.acquiredDate, builder: (column) => ColumnFilters(column));
}

class $$HotelFixedAssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $HotelFixedAssetsTable> {
  $$HotelFixedAssetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get urduName => $composableBuilder(
      column: $table.urduName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get purchaseCost => $composableBuilder(
      column: $table.purchaseCost,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get currentValuation => $composableBuilder(
      column: $table.currentValuation,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get acquiredDate => $composableBuilder(
      column: $table.acquiredDate,
      builder: (column) => ColumnOrderings(column));
}

class $$HotelFixedAssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HotelFixedAssetsTable> {
  $$HotelFixedAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get urduName =>
      $composableBuilder(column: $table.urduName, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get purchaseCost => $composableBuilder(
      column: $table.purchaseCost, builder: (column) => column);

  GeneratedColumn<double> get currentValuation => $composableBuilder(
      column: $table.currentValuation, builder: (column) => column);

  GeneratedColumn<DateTime> get acquiredDate => $composableBuilder(
      column: $table.acquiredDate, builder: (column) => column);
}

class $$HotelFixedAssetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HotelFixedAssetsTable,
    HotelFixedAssetEntry,
    $$HotelFixedAssetsTableFilterComposer,
    $$HotelFixedAssetsTableOrderingComposer,
    $$HotelFixedAssetsTableAnnotationComposer,
    $$HotelFixedAssetsTableCreateCompanionBuilder,
    $$HotelFixedAssetsTableUpdateCompanionBuilder,
    (
      HotelFixedAssetEntry,
      BaseReferences<_$AppDatabase, $HotelFixedAssetsTable,
          HotelFixedAssetEntry>
    ),
    HotelFixedAssetEntry,
    PrefetchHooks Function()> {
  $$HotelFixedAssetsTableTableManager(
      _$AppDatabase db, $HotelFixedAssetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HotelFixedAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HotelFixedAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HotelFixedAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> urduName = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<int> quantity = const Value.absent(),
            Value<double> purchaseCost = const Value.absent(),
            Value<double> currentValuation = const Value.absent(),
            Value<DateTime> acquiredDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelFixedAssetsCompanion(
            id: id,
            businessId: businessId,
            name: name,
            urduName: urduName,
            category: category,
            quantity: quantity,
            purchaseCost: purchaseCost,
            currentValuation: currentValuation,
            acquiredDate: acquiredDate,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String name,
            required String urduName,
            required String category,
            required int quantity,
            required double purchaseCost,
            required double currentValuation,
            Value<DateTime> acquiredDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HotelFixedAssetsCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            urduName: urduName,
            category: category,
            quantity: quantity,
            purchaseCost: purchaseCost,
            currentValuation: currentValuation,
            acquiredDate: acquiredDate,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$HotelFixedAssetsTable, HotelFixedAssetEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $HotelFixedAssetsTable,
                        HotelFixedAssetEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HotelFixedAssetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HotelFixedAssetsTable,
    HotelFixedAssetEntry,
    $$HotelFixedAssetsTableFilterComposer,
    $$HotelFixedAssetsTableOrderingComposer,
    $$HotelFixedAssetsTableAnnotationComposer,
    $$HotelFixedAssetsTableCreateCompanionBuilder,
    $$HotelFixedAssetsTableUpdateCompanionBuilder,
    (
      HotelFixedAssetEntry,
      BaseReferences<_$AppDatabase, $HotelFixedAssetsTable,
          HotelFixedAssetEntry>
    ),
    HotelFixedAssetEntry,
    PrefetchHooks Function()>;
typedef $$AssetLossLogsTableCreateCompanionBuilder = AssetLossLogsCompanion
    Function({
  required String id,
  required String businessId,
  required String assetId,
  required DateTime date,
  required String lossType,
  Value<int> itemsDamagedCount,
  Value<double> expenseAmount,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$AssetLossLogsTableUpdateCompanionBuilder = AssetLossLogsCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> assetId,
  Value<DateTime> date,
  Value<String> lossType,
  Value<int> itemsDamagedCount,
  Value<double> expenseAmount,
  Value<String?> notes,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$AssetLossLogsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetLossLogsTable> {
  $$AssetLossLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get assetId => $composableBuilder(
      column: $table.assetId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lossType => $composableBuilder(
      column: $table.lossType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get itemsDamagedCount => $composableBuilder(
      column: $table.itemsDamagedCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get expenseAmount => $composableBuilder(
      column: $table.expenseAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AssetLossLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetLossLogsTable> {
  $$AssetLossLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get assetId => $composableBuilder(
      column: $table.assetId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lossType => $composableBuilder(
      column: $table.lossType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get itemsDamagedCount => $composableBuilder(
      column: $table.itemsDamagedCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get expenseAmount => $composableBuilder(
      column: $table.expenseAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AssetLossLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetLossLogsTable> {
  $$AssetLossLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get assetId =>
      $composableBuilder(column: $table.assetId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get lossType =>
      $composableBuilder(column: $table.lossType, builder: (column) => column);

  GeneratedColumn<int> get itemsDamagedCount => $composableBuilder(
      column: $table.itemsDamagedCount, builder: (column) => column);

  GeneratedColumn<double> get expenseAmount => $composableBuilder(
      column: $table.expenseAmount, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AssetLossLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AssetLossLogsTable,
    AssetLossLogEntry,
    $$AssetLossLogsTableFilterComposer,
    $$AssetLossLogsTableOrderingComposer,
    $$AssetLossLogsTableAnnotationComposer,
    $$AssetLossLogsTableCreateCompanionBuilder,
    $$AssetLossLogsTableUpdateCompanionBuilder,
    (
      AssetLossLogEntry,
      BaseReferences<_$AppDatabase, $AssetLossLogsTable, AssetLossLogEntry>
    ),
    AssetLossLogEntry,
    PrefetchHooks Function()> {
  $$AssetLossLogsTableTableManager(_$AppDatabase db, $AssetLossLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetLossLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetLossLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetLossLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> assetId = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> lossType = const Value.absent(),
            Value<int> itemsDamagedCount = const Value.absent(),
            Value<double> expenseAmount = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssetLossLogsCompanion(
            id: id,
            businessId: businessId,
            assetId: assetId,
            date: date,
            lossType: lossType,
            itemsDamagedCount: itemsDamagedCount,
            expenseAmount: expenseAmount,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String assetId,
            required DateTime date,
            required String lossType,
            Value<int> itemsDamagedCount = const Value.absent(),
            Value<double> expenseAmount = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssetLossLogsCompanion.insert(
            id: id,
            businessId: businessId,
            assetId: assetId,
            date: date,
            lossType: lossType,
            itemsDamagedCount: itemsDamagedCount,
            expenseAmount: expenseAmount,
            notes: notes,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AssetLossLogsTable, AssetLossLogEntry>(table),
                    BaseReferences<_$AppDatabase, $AssetLossLogsTable,
                        AssetLossLogEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AssetLossLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AssetLossLogsTable,
    AssetLossLogEntry,
    $$AssetLossLogsTableFilterComposer,
    $$AssetLossLogsTableOrderingComposer,
    $$AssetLossLogsTableAnnotationComposer,
    $$AssetLossLogsTableCreateCompanionBuilder,
    $$AssetLossLogsTableUpdateCompanionBuilder,
    (
      AssetLossLogEntry,
      BaseReferences<_$AppDatabase, $AssetLossLogsTable, AssetLossLogEntry>
    ),
    AssetLossLogEntry,
    PrefetchHooks Function()>;
typedef $$DailyGallaBandiTableCreateCompanionBuilder = DailyGallaBandiCompanion
    Function({
  required String id,
  required String businessId,
  required String date,
  required double morningOpeningCash,
  required double totalCashSales,
  required double totalCashPayouts,
  required double expectedCash,
  required double physicalCashCounted,
  required double varianceAmount,
  required String varianceStatus,
  Value<String?> notes,
  Value<DateTime> reconciledAt,
  Value<int> rowid,
});
typedef $$DailyGallaBandiTableUpdateCompanionBuilder = DailyGallaBandiCompanion
    Function({
  Value<String> id,
  Value<String> businessId,
  Value<String> date,
  Value<double> morningOpeningCash,
  Value<double> totalCashSales,
  Value<double> totalCashPayouts,
  Value<double> expectedCash,
  Value<double> physicalCashCounted,
  Value<double> varianceAmount,
  Value<String> varianceStatus,
  Value<String?> notes,
  Value<DateTime> reconciledAt,
  Value<int> rowid,
});

class $$DailyGallaBandiTableFilterComposer
    extends Composer<_$AppDatabase, $DailyGallaBandiTable> {
  $$DailyGallaBandiTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get morningOpeningCash => $composableBuilder(
      column: $table.morningOpeningCash,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalCashSales => $composableBuilder(
      column: $table.totalCashSales,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalCashPayouts => $composableBuilder(
      column: $table.totalCashPayouts,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get expectedCash => $composableBuilder(
      column: $table.expectedCash, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get physicalCashCounted => $composableBuilder(
      column: $table.physicalCashCounted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get varianceAmount => $composableBuilder(
      column: $table.varianceAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get varianceStatus => $composableBuilder(
      column: $table.varianceStatus,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get reconciledAt => $composableBuilder(
      column: $table.reconciledAt, builder: (column) => ColumnFilters(column));
}

class $$DailyGallaBandiTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyGallaBandiTable> {
  $$DailyGallaBandiTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get morningOpeningCash => $composableBuilder(
      column: $table.morningOpeningCash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalCashSales => $composableBuilder(
      column: $table.totalCashSales,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalCashPayouts => $composableBuilder(
      column: $table.totalCashPayouts,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get expectedCash => $composableBuilder(
      column: $table.expectedCash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get physicalCashCounted => $composableBuilder(
      column: $table.physicalCashCounted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get varianceAmount => $composableBuilder(
      column: $table.varianceAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get varianceStatus => $composableBuilder(
      column: $table.varianceStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get reconciledAt => $composableBuilder(
      column: $table.reconciledAt,
      builder: (column) => ColumnOrderings(column));
}

class $$DailyGallaBandiTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyGallaBandiTable> {
  $$DailyGallaBandiTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessId => $composableBuilder(
      column: $table.businessId, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get morningOpeningCash => $composableBuilder(
      column: $table.morningOpeningCash, builder: (column) => column);

  GeneratedColumn<double> get totalCashSales => $composableBuilder(
      column: $table.totalCashSales, builder: (column) => column);

  GeneratedColumn<double> get totalCashPayouts => $composableBuilder(
      column: $table.totalCashPayouts, builder: (column) => column);

  GeneratedColumn<double> get expectedCash => $composableBuilder(
      column: $table.expectedCash, builder: (column) => column);

  GeneratedColumn<double> get physicalCashCounted => $composableBuilder(
      column: $table.physicalCashCounted, builder: (column) => column);

  GeneratedColumn<double> get varianceAmount => $composableBuilder(
      column: $table.varianceAmount, builder: (column) => column);

  GeneratedColumn<String> get varianceStatus => $composableBuilder(
      column: $table.varianceStatus, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get reconciledAt => $composableBuilder(
      column: $table.reconciledAt, builder: (column) => column);
}

class $$DailyGallaBandiTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DailyGallaBandiTable,
    DailyGallaBandiEntry,
    $$DailyGallaBandiTableFilterComposer,
    $$DailyGallaBandiTableOrderingComposer,
    $$DailyGallaBandiTableAnnotationComposer,
    $$DailyGallaBandiTableCreateCompanionBuilder,
    $$DailyGallaBandiTableUpdateCompanionBuilder,
    (
      DailyGallaBandiEntry,
      BaseReferences<_$AppDatabase, $DailyGallaBandiTable, DailyGallaBandiEntry>
    ),
    DailyGallaBandiEntry,
    PrefetchHooks Function()> {
  $$DailyGallaBandiTableTableManager(
      _$AppDatabase db, $DailyGallaBandiTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyGallaBandiTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyGallaBandiTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyGallaBandiTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessId = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double> morningOpeningCash = const Value.absent(),
            Value<double> totalCashSales = const Value.absent(),
            Value<double> totalCashPayouts = const Value.absent(),
            Value<double> expectedCash = const Value.absent(),
            Value<double> physicalCashCounted = const Value.absent(),
            Value<double> varianceAmount = const Value.absent(),
            Value<String> varianceStatus = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> reconciledAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyGallaBandiCompanion(
            id: id,
            businessId: businessId,
            date: date,
            morningOpeningCash: morningOpeningCash,
            totalCashSales: totalCashSales,
            totalCashPayouts: totalCashPayouts,
            expectedCash: expectedCash,
            physicalCashCounted: physicalCashCounted,
            varianceAmount: varianceAmount,
            varianceStatus: varianceStatus,
            notes: notes,
            reconciledAt: reconciledAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessId,
            required String date,
            required double morningOpeningCash,
            required double totalCashSales,
            required double totalCashPayouts,
            required double expectedCash,
            required double physicalCashCounted,
            required double varianceAmount,
            required String varianceStatus,
            Value<String?> notes = const Value.absent(),
            Value<DateTime> reconciledAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyGallaBandiCompanion.insert(
            id: id,
            businessId: businessId,
            date: date,
            morningOpeningCash: morningOpeningCash,
            totalCashSales: totalCashSales,
            totalCashPayouts: totalCashPayouts,
            expectedCash: expectedCash,
            physicalCashCounted: physicalCashCounted,
            varianceAmount: varianceAmount,
            varianceStatus: varianceStatus,
            notes: notes,
            reconciledAt: reconciledAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$DailyGallaBandiTable, DailyGallaBandiEntry>(
                        table),
                    BaseReferences<_$AppDatabase, $DailyGallaBandiTable,
                        DailyGallaBandiEntry>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DailyGallaBandiTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DailyGallaBandiTable,
    DailyGallaBandiEntry,
    $$DailyGallaBandiTableFilterComposer,
    $$DailyGallaBandiTableOrderingComposer,
    $$DailyGallaBandiTableAnnotationComposer,
    $$DailyGallaBandiTableCreateCompanionBuilder,
    $$DailyGallaBandiTableUpdateCompanionBuilder,
    (
      DailyGallaBandiEntry,
      BaseReferences<_$AppDatabase, $DailyGallaBandiTable, DailyGallaBandiEntry>
    ),
    DailyGallaBandiEntry,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BusinessesTableTableManager get businesses =>
      $$BusinessesTableTableManager(_db, _db.businesses);
  $$BusinessDailyPnlTableTableManager get businessDailyPnl =>
      $$BusinessDailyPnlTableTableManager(_db, _db.businessDailyPnl);
  $$ContactsTableTableManager get contacts =>
      $$ContactsTableTableManager(_db, _db.contacts);
  $$BusinessContactLedgersTableTableManager get businessContactLedgers =>
      $$BusinessContactLedgersTableTableManager(
          _db, _db.businessContactLedgers);
  $$LedgerTransactionsTableTableManager get ledgerTransactions =>
      $$LedgerTransactionsTableTableManager(_db, _db.ledgerTransactions);
  $$ChaiMenuItemsTableTableManager get chaiMenuItems =>
      $$ChaiMenuItemsTableTableManager(_db, _db.chaiMenuItems);
  $$MilkLedgerEntriesTableTableManager get milkLedgerEntries =>
      $$MilkLedgerEntriesTableTableManager(_db, _db.milkLedgerEntries);
  $$OutsourcedRotiLedgerTableTableManager get outsourcedRotiLedger =>
      $$OutsourcedRotiLedgerTableTableManager(_db, _db.outsourcedRotiLedger);
  $$HotelStaffMembersTableTableManager get hotelStaffMembers =>
      $$HotelStaffMembersTableTableManager(_db, _db.hotelStaffMembers);
  $$HotelStaffAdvancesTableTableManager get hotelStaffAdvances =>
      $$HotelStaffAdvancesTableTableManager(_db, _db.hotelStaffAdvances);
  $$HotelStaffAttendanceTableTableManager get hotelStaffAttendance =>
      $$HotelStaffAttendanceTableTableManager(_db, _db.hotelStaffAttendance);
  $$HotelCustomerBillsTableTableManager get hotelCustomerBills =>
      $$HotelCustomerBillsTableTableManager(_db, _db.hotelCustomerBills);
  $$HotelCustomerBillItemsTableTableManager get hotelCustomerBillItems =>
      $$HotelCustomerBillItemsTableTableManager(
          _db, _db.hotelCustomerBillItems);
  $$RawMaterialInventoryTableTableManager get rawMaterialInventory =>
      $$RawMaterialInventoryTableTableManager(_db, _db.rawMaterialInventory);
  $$StockAuditLogsTableTableManager get stockAuditLogs =>
      $$StockAuditLogsTableTableManager(_db, _db.stockAuditLogs);
  $$RawMaterialPriceHistoryTableTableManager get rawMaterialPriceHistory =>
      $$RawMaterialPriceHistoryTableTableManager(
          _db, _db.rawMaterialPriceHistory);
  $$HotelOperatingExpensesTableTableManager get hotelOperatingExpenses =>
      $$HotelOperatingExpensesTableTableManager(
          _db, _db.hotelOperatingExpenses);
  $$HotelFixedAssetsTableTableManager get hotelFixedAssets =>
      $$HotelFixedAssetsTableTableManager(_db, _db.hotelFixedAssets);
  $$AssetLossLogsTableTableManager get assetLossLogs =>
      $$AssetLossLogsTableTableManager(_db, _db.assetLossLogs);
  $$DailyGallaBandiTableTableManager get dailyGallaBandi =>
      $$DailyGallaBandiTableTableManager(_db, _db.dailyGallaBandi);
}
