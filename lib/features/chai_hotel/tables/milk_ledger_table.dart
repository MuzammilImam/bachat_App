import 'package:drift/drift.dart';

/// Table: MilkLedgerEntries (Zero-Friction "Doodh In — Doodh Out" Ledger)
@DataClassName('MilkLedgerEntry')
class MilkLedgerEntries extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()(); // Scoped to specific Chai Hotel business
  DateTimeColumn get entryDate => dateTime()();
  RealColumn get morningMilkInLiters => real()();
  RealColumn get morningMilkCost => real()();
  RealColumn get eveningMilkLeftLiters => real().withDefault(const Constant(0.0))();
  RealColumn get consumedLiters => real().withDefault(const Constant(0.0))();
  RealColumn get actualMilkCost => real().withDefault(const Constant(0.0))();
  IntColumn get estimatedCups => integer().withDefault(const Constant(0))();
  RealColumn get spoilageLiters => real().withDefault(const Constant(0.0))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
