import 'package:drift/drift.dart';

/// Table: HotelCustomerBills (Itemized Granular Bills)
@DataClassName('HotelCustomerBillEntry')
class HotelCustomerBills extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get billNumber => text().withLength(min: 1, max: 50)();
  TextColumn get customerId => text().nullable()(); // null for walk-ins
  TextColumn get tableOrToken => text().withDefault(const Constant('Counter'))();
  RealColumn get totalAmount => real()();
  RealColumn get discountAmount => real().withDefault(const Constant(0.0))();
  RealColumn get netAmount => real()();
  RealColumn get totalCost => real().withDefault(const Constant(0.0))();
  RealColumn get grossProfit => real().withDefault(const Constant(0.0))();
  TextColumn get paymentStatus => text()(); // paid_cash, paid_digital, unpaid_udhaar
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get settledAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: HotelCustomerBillItems (Line Items with Recipe Cost & Profit Snapshot)
@DataClassName('HotelCustomerBillItemEntry')
class HotelCustomerBillItems extends Table {
  TextColumn get id => text()();
  TextColumn get billId => text()();
  TextColumn get menuItemId => text()();
  TextColumn get itemNameSnapshot => text().withLength(min: 1, max: 100)();
  IntColumn get quantity => integer()();
  RealColumn get unitPrice => real()();
  RealColumn get unitCostSnapshot => real()();
  RealColumn get lineTotal => real()();
  RealColumn get lineCost => real()();
  RealColumn get lineProfit => real()();

  @override
  Set<Column> get primaryKey => {id};
}
