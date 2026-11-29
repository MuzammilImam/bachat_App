import 'package:drift/drift.dart';

/// Table: DailyGallaBandi (Evening Closing Cash Drawer Audit)
@DataClassName('DailyGallaBandiEntry')
class DailyGallaBandi extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get date => text()(); // ISO YYYY-MM-DD
  RealColumn get morningOpeningCash => real()();
  RealColumn get totalCashSales => real()();
  RealColumn get totalCashPayouts => real()();
  RealColumn get expectedCash => real()(); // opening + sales - payouts
  RealColumn get physicalCashCounted => real()();
  RealColumn get varianceAmount => real()(); // physical - expected
  TextColumn get varianceStatus => text()(); // BALANCED, SURPLUS, SHORTAGE
  TextColumn get notes => text().nullable()();
  DateTimeColumn get reconciledAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {businessId, date}
      ];
}
