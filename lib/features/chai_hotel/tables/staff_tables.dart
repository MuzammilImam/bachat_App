import 'package:drift/drift.dart';

/// Table: HotelStaffMembers
@DataClassName('HotelStaffEntry')
class HotelStaffMembers extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get role => text()(); // karigar, tandoorchi, chota, dishwasher
  TextColumn get wageType => text()(); // daily, monthly
  RealColumn get wageRate => real()();
  TextColumn get phone => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: HotelStaffAdvances (Peshgi Register)
@DataClassName('HotelStaffAdvanceEntry')
class HotelStaffAdvances extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get staffId => text()();
  RealColumn get amount => real()();
  DateTimeColumn get date => dateTime()();
  TextColumn get reason => text().nullable()();
  BoolColumn get isDeducted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: HotelStaffAttendance (Daily Shift Tracking)
@DataClassName('HotelStaffAttendanceEntry')
class HotelStaffAttendance extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get staffId => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get status => text().withDefault(const Constant('present'))(); // present, half_day, absent, leave
  RealColumn get units => real().withDefault(const Constant(1.0))(); // 1.0 = full day, 0.5 = half day, 0.0 = absent
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
