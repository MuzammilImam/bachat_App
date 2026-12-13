// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pansari_dao.dart';

// ignore_for_file: type=lint
mixin _$PansariDaoMixin on DatabaseAccessor<AppDatabase> {
  $BusinessesTable get businesses => attachedDatabase.businesses;
  $BusinessDailyPnlTable get businessDailyPnl =>
      attachedDatabase.businessDailyPnl;
  $ContactsTable get contacts => attachedDatabase.contacts;
  $BusinessContactLedgersTable get businessContactLedgers =>
      attachedDatabase.businessContactLedgers;
  $LedgerTransactionsTable get ledgerTransactions =>
      attachedDatabase.ledgerTransactions;
  $PansariProductsTable get pansariProducts => attachedDatabase.pansariProducts;
  $PansariProductVariantsTable get pansariProductVariants =>
      attachedDatabase.pansariProductVariants;
  $PansariDealsTable get pansariDeals => attachedDatabase.pansariDeals;
  $PansariBundlesTable get pansariBundles => attachedDatabase.pansariBundles;
  $PansariBundleItemsTable get pansariBundleItems =>
      attachedDatabase.pansariBundleItems;
  $PansariBillsTable get pansariBills => attachedDatabase.pansariBills;
  $PansariBillItemsTable get pansariBillItems =>
      attachedDatabase.pansariBillItems;
  $PansariDistributorClaimsTable get pansariDistributorClaims =>
      attachedDatabase.pansariDistributorClaims;
  $PansariBuyListItemsTable get pansariBuyListItems =>
      attachedDatabase.pansariBuyListItems;
  $PansariExpensesTable get pansariExpenses => attachedDatabase.pansariExpenses;
  $PansariOverheadConfigTable get pansariOverheadConfig =>
      attachedDatabase.pansariOverheadConfig;
  $PansariDailyClosingsTable get pansariDailyClosings =>
      attachedDatabase.pansariDailyClosings;
  PansariDaoManager get managers => PansariDaoManager(this);
}

class PansariDaoManager {
  final _$PansariDaoMixin _db;
  PansariDaoManager(this._db);
  $$BusinessesTableTableManager get businesses =>
      $$BusinessesTableTableManager(_db.attachedDatabase, _db.businesses);
  $$BusinessDailyPnlTableTableManager get businessDailyPnl =>
      $$BusinessDailyPnlTableTableManager(
          _db.attachedDatabase, _db.businessDailyPnl);
  $$ContactsTableTableManager get contacts =>
      $$ContactsTableTableManager(_db.attachedDatabase, _db.contacts);
  $$BusinessContactLedgersTableTableManager get businessContactLedgers =>
      $$BusinessContactLedgersTableTableManager(
          _db.attachedDatabase, _db.businessContactLedgers);
  $$LedgerTransactionsTableTableManager get ledgerTransactions =>
      $$LedgerTransactionsTableTableManager(
          _db.attachedDatabase, _db.ledgerTransactions);
  $$PansariProductsTableTableManager get pansariProducts =>
      $$PansariProductsTableTableManager(
          _db.attachedDatabase, _db.pansariProducts);
  $$PansariProductVariantsTableTableManager get pansariProductVariants =>
      $$PansariProductVariantsTableTableManager(
          _db.attachedDatabase, _db.pansariProductVariants);
  $$PansariDealsTableTableManager get pansariDeals =>
      $$PansariDealsTableTableManager(_db.attachedDatabase, _db.pansariDeals);
  $$PansariBundlesTableTableManager get pansariBundles =>
      $$PansariBundlesTableTableManager(
          _db.attachedDatabase, _db.pansariBundles);
  $$PansariBundleItemsTableTableManager get pansariBundleItems =>
      $$PansariBundleItemsTableTableManager(
          _db.attachedDatabase, _db.pansariBundleItems);
  $$PansariBillsTableTableManager get pansariBills =>
      $$PansariBillsTableTableManager(_db.attachedDatabase, _db.pansariBills);
  $$PansariBillItemsTableTableManager get pansariBillItems =>
      $$PansariBillItemsTableTableManager(
          _db.attachedDatabase, _db.pansariBillItems);
  $$PansariDistributorClaimsTableTableManager get pansariDistributorClaims =>
      $$PansariDistributorClaimsTableTableManager(
          _db.attachedDatabase, _db.pansariDistributorClaims);
  $$PansariBuyListItemsTableTableManager get pansariBuyListItems =>
      $$PansariBuyListItemsTableTableManager(
          _db.attachedDatabase, _db.pansariBuyListItems);
  $$PansariExpensesTableTableManager get pansariExpenses =>
      $$PansariExpensesTableTableManager(
          _db.attachedDatabase, _db.pansariExpenses);
  $$PansariOverheadConfigTableTableManager get pansariOverheadConfig =>
      $$PansariOverheadConfigTableTableManager(
          _db.attachedDatabase, _db.pansariOverheadConfig);
  $$PansariDailyClosingsTableTableManager get pansariDailyClosings =>
      $$PansariDailyClosingsTableTableManager(
          _db.attachedDatabase, _db.pansariDailyClosings);
}
