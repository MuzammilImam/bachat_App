import 'package:drift/drift.dart';
import 'businesses_table.dart';

/// Table: BusinessDailyPnl (Per-Shop Independent P&L Isolation Table)
/// Guarantees that whether an owner has same-module branches or different-module
/// shops, each business calculates profit, losses, expenses, and drawer cash separately.
@DataClassName('DailyPnlEntry')
class BusinessDailyPnl extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get date => text()(); // ISO-8601 YYYY-MM-DD
  RealColumn get openingGalla => real().withDefault(const Constant(0.0))();
  RealColumn get totalSales => real().withDefault(const Constant(0.0))();
  RealColumn get totalCogs => real().withDefault(const Constant(0.0))();
  RealColumn get grossProfit => real().withDefault(const Constant(0.0))();
  RealColumn get dailyExpenses => real().withDefault(const Constant(0.0))();
  RealColumn get rentReserve => real().withDefault(const Constant(0.0))();
  RealColumn get electricityReserve => real().withDefault(const Constant(0.0))();
  RealColumn get netProfit => real().withDefault(const Constant(0.0))();
  RealColumn get closingGalla => real().withDefault(const Constant(0.0))();
  RealColumn get gallaVariance => real().withDefault(const Constant(0.0))();
  TextColumn get auditStatus => text().withDefault(const Constant('PENDING'))(); // PENDING, COMPLETED
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {businessId, date}
      ];
}
