import 'package:drift/drift.dart';

/// Table: HotelFixedAssets (Charpai, Stoves, Boilers, Freezers, Crockery)
@DataClassName('HotelFixedAssetEntry')
class HotelFixedAssets extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get urduName => text().withLength(min: 1, max: 100)();
  TextColumn get category => text()(); // seating, cooking_machinery, crockery_utensils
  IntColumn get quantity => integer()();
  RealColumn get purchaseCost => real()();
  RealColumn get currentValuation => real()();
  DateTimeColumn get acquiredDate => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: AssetLossLogs (Crockery Breakage / Toot-Phoot & Machinery Repairs)
@DataClassName('AssetLossLogEntry')
class AssetLossLogs extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get assetId => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get lossType => text()(); // breakage_toot_phoot, repair_welding
  IntColumn get itemsDamagedCount => integer().withDefault(const Constant(0))();
  RealColumn get expenseAmount => real().withDefault(const Constant(0.0))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
