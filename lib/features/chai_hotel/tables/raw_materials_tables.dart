import 'package:drift/drift.dart';

/// Table: RawMaterialInventory (Milk, Patti, Cheeni, Maida, Ghee, Eggs, Gas)
@DataClassName('RawMaterialEntry')
class RawMaterialInventory extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get urduName => text().withLength(min: 1, max: 100)();
  TextColumn get unit => text()(); // liters, kg, grams, crates, cylinders, tins
  RealColumn get currentStock => real().withDefault(const Constant(0.0))();
  RealColumn get minThreshold => real().withDefault(const Constant(0.0))();
  RealColumn get latestPurchasePrice => real().withDefault(const Constant(0.0))();
  RealColumn get averageUnitCost => real().withDefault(const Constant(0.0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: StockAuditLogs (Physical Count & Discrepancy Calibration)
@DataClassName('StockAuditLogEntry')
class StockAuditLogs extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get materialId => text()();
  DateTimeColumn get auditTimestamp => dateTime()();
  TextColumn get auditedBy => text().withDefault(const Constant('Owner'))();
  RealColumn get expectedStock => real()();
  RealColumn get actualPhysicalStock => real()();
  RealColumn get varianceQuantity => real()(); // actual - expected
  RealColumn get variancePercentage => real()();
  RealColumn get varianceLossAmount => real()(); // |variance| * price
  BoolColumn get alertTriggered => boolean().withDefault(const Constant(false))();
  TextColumn get actionTaken => text()(); // e.g., "Calibrated to physical count"
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: RawMaterialPriceHistory (Inflation Tracking Log)
@DataClassName('PriceHistoryEntry')
class RawMaterialPriceHistory extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get materialId => text()();
  DateTimeColumn get purchaseDate => dateTime()();
  TextColumn get supplierId => text().nullable()();
  RealColumn get quantityBought => real()();
  RealColumn get pricePerUnit => real()();
  RealColumn get inflationDeltaPct => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
