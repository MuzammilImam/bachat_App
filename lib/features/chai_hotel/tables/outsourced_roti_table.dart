import 'package:drift/drift.dart';

/// Table: OutsourcedRotiLedger (Pure Pass-Through Vendor Liability)
@DataClassName('OutsourcedRotiEntry')
class OutsourcedRotiLedger extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()(); // Scoped to specific Chai Hotel business
  TextColumn get vendorId => text().nullable()();
  TextColumn get vendorName => text().withLength(min: 1, max: 100)();
  TextColumn get itemName => text().withDefault(const Constant('تندوری روٹی'))();
  DateTimeColumn get date => dateTime()();
  IntColumn get tokensFetched => integer()();
  RealColumn get unitRate => real()(); // Vendor unit rate e.g. Rs. 20
  RealColumn get totalPayable => real()(); // tokensFetched * unitRate e.g. 160 * 20 = Rs. 3,200
  BoolColumn get isPaid => boolean().withDefault(const Constant(false))();
  DateTimeColumn get paidAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
