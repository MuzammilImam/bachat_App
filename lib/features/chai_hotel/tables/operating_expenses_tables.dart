import 'package:drift/drift.dart';

/// Table: HotelOperatingExpenses (Electricity, Gas, Water, Rent, Committee, Consumables)
@DataClassName('HotelOperatingExpenseEntry')
class HotelOperatingExpenses extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get category => text()(); // electricity, gas_lpg, water, rent, committee, ice_consumables
  TextColumn get urduTitle => text().withLength(min: 1, max: 100)();
  RealColumn get amount => real()();
  TextColumn get paymentMode => text().withDefault(const Constant('cash'))(); // cash, digital, udhaar
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
