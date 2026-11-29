import 'package:drift/drift.dart';

/// Table: ChaiMenuItems (Dynamic Catalog for Tea Stall / Dhaba)
@DataClassName('ChaiMenuItemEntry')
class ChaiMenuItems extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()(); // Scoped to specific Chai Hotel business
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get urduName => text().withLength(min: 1, max: 100)();
  TextColumn get category => text()(); // beverage, kitchen, outsourced_vendor, bakery_resale, cold_drink
  TextColumn get itemType => text()(); // manufactured, resale, outsourced_vendor
  RealColumn get salePrice => real()();
  RealColumn get vendorCostPrice => real().withDefault(const Constant(0.0))();
  TextColumn get vendorName => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
