import 'package:drift/drift.dart';
import 'businesses_table.dart';
import 'contacts_table.dart';

/// Table: BusinessContactLedgers (Per-Shop Customer & Supplier Balances)
@DataClassName('BusinessContactLedgerEntry')
class BusinessContactLedgers extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get contactId => text().references(Contacts, #id)();
  RealColumn get currentBalance => real().withDefault(const Constant(0.0))(); // +ve: Udhaar Receivable, -ve: Payable
  RealColumn get creditLimit => real().withDefault(const Constant(5000.0))();
  DateTimeColumn get lastTxDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {businessId, contactId}
      ];
}

/// Table: LedgerTransactions (Audit Trail of every Khata entry)
@DataClassName('LedgerTransactionEntry')
class LedgerTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get ledgerId => text().references(BusinessContactLedgers, #id)();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get contactId => text().references(Contacts, #id)();
  TextColumn get txType => text()(); // DEBIT (Udhaar Diya), CREDIT (Rupaye Jama Kiye)
  RealColumn get amount => real()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
