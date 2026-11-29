import 'package:drift/drift.dart';

/// Business types supported across the multi-karobar portfolio
enum BusinessType {
  grocery,
  chaiHotel,
  bookshop,
  tandoor,
}

/// Table: Businesses (Owner's Portfolio of Shops)
@DataClassName('BusinessEntry')
class Businesses extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get businessType => text()(); // GROCERY, CHAI_HOTEL, BOOKSHOP, TANDOOR
  TextColumn get address => text().nullable()();
  TextColumn get phone => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
