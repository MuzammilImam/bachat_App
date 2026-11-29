import 'package:drift/drift.dart';

/// Table: Contacts (Global Shared Customers & Suppliers across all shops)
@DataClassName('ContactEntry')
class Contacts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get phone => text().nullable()();
  TextColumn get contactType => text().withDefault(const Constant('CUSTOMER'))(); // CUSTOMER, DISTRIBUTOR, BOTH
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
