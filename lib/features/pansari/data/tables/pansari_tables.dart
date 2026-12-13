import 'package:drift/drift.dart';
import '../../../../core/database/tables/businesses_table.dart';
import '../../../../core/database/tables/contacts_table.dart';

/// Table: PansariProducts (Multi-Category Brand -> Product parent catalog)
@DataClassName('PansariProductEntry')
class PansariProducts extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get brandName => text()();
  TextColumn get category => text()();
  TextColumn get productName => text()();
  TextColumn get urduName => text()();
  TextColumn get inventoryType =>
      text().withDefault(const Constant('packaged'))(); // 'packaged' | 'loose'
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: PansariProductVariants (SKU size/pack/rate/stock matrix)
@DataClassName('PansariVariantEntry')
class PansariProductVariants extends Table {
  TextColumn get id => text()();
  TextColumn get productId => text().references(PansariProducts, #id)();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get skuCode => text()();
  TextColumn get variantName => text()();
  TextColumn get sizeLabel => text()();
  TextColumn get unit => text()();
  TextColumn get barcode => text().nullable()();
  RealColumn get cartonPackQty => real().withDefault(const Constant(1.0))();
  RealColumn get cartonCost => real().withDefault(const Constant(0.0))();
  RealColumn get purchasePrice => real().withDefault(const Constant(0.0))();
  RealColumn get salePrice => real().withDefault(const Constant(0.0))();
  RealColumn get currentStock => real().withDefault(const Constant(0.0))();
  RealColumn get beginningStock => real().withDefault(const Constant(0.0))();
  RealColumn get stockReceivedInPeriod =>
      real().withDefault(const Constant(0.0))();
  RealColumn get minReorderLevel => real().withDefault(const Constant(5.0))();
  BoolColumn get isSachetFastBar =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isKeyStaple => boolean().withDefault(const Constant(false))();
  BoolColumn get isSpeedDial => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: PansariDeals (Quantity Wholesale Tiers & Khas Ghaak Custom Customer Rates)
@DataClassName('PansariDealEntry')
class PansariDeals extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get variantId => text().references(PansariProductVariants, #id)();
  TextColumn get dealType =>
      text()(); // 'quantity_tier' | 'customer_custom'
  TextColumn get contactId => text().nullable().references(Contacts, #id)();
  RealColumn get minQuantity => real().withDefault(const Constant(1.0))();
  RealColumn get dealUnitPrice => real()();
  RealColumn get dealTotalPrice => real().nullable()();
  TextColumn get label => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: PansariBundles (Bachat Rashan Packages)
@DataClassName('PansariBundleEntry')
class PansariBundles extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get bundleName => text()();
  TextColumn get urduName => text()();
  RealColumn get bundlePrice => real()();
  RealColumn get retailTotal => real()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: PansariBundleItems (Component SKUs inside a Rashan Bundle)
@DataClassName('PansariBundleItemEntry')
class PansariBundleItems extends Table {
  TextColumn get id => text()();
  TextColumn get bundleId => text().references(PansariBundles, #id)();
  TextColumn get variantId => text().references(PansariProductVariants, #id)();
  RealColumn get quantity => real()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: PansariBills (Counter Cash, Udhaar & Parked Tickets)
@DataClassName('PansariBillEntry')
class PansariBills extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get billNumber => text()();
  TextColumn get customerId => text().nullable().references(Contacts, #id)();
  TextColumn get customerNote => text().nullable()();
  RealColumn get totalAmount => real().withDefault(const Constant(0.0))();
  RealColumn get totalCost => real().withDefault(const Constant(0.0))();
  RealColumn get grossProfit => real().withDefault(const Constant(0.0))();
  TextColumn get paymentStatus =>
      text().withDefault(const Constant('paid_cash'))(); // 'paid_cash'|'unpaid_udhaar'|'parked'
  RealColumn get cashReceived => real().withDefault(const Constant(0.0))();
  RealColumn get changeReturned => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get settledAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: PansariBillItems (Itemized line items with cost snapshot & profit)
@DataClassName('PansariBillItemEntry')
class PansariBillItems extends Table {
  TextColumn get id => text()();
  TextColumn get billId => text().references(PansariBills, #id)();
  TextColumn get variantId =>
      text().nullable().references(PansariProductVariants, #id)();
  TextColumn get itemNameSnapshot => text()();
  RealColumn get quantity => real()();
  TextColumn get unitLabel => text()();
  RealColumn get unitCostSnapshot => real()();
  RealColumn get unitPrice => real()();
  RealColumn get lineTotal => real()();
  RealColumn get lineProfit => real()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: PansariDistributorClaims (Van Delivery Invoices & Wapsi/Toot-Phoot Expiry Claims)
@DataClassName('PansariDistributorClaimEntry')
class PansariDistributorClaims extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get supplierId => text().references(Contacts, #id)();
  TextColumn get invoiceNumber => text()();
  IntColumn get paymentCycleDays =>
      integer().withDefault(const Constant(0))(); // 0 (COD), 7, 15
  RealColumn get deliveryAmount => real().withDefault(const Constant(0.0))();
  RealColumn get claimAmount => real().withDefault(const Constant(0.0))();
  TextColumn get claimNotes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: PansariBuyListItems (Smart Mandi / Company Order List)
@DataClassName('PansariBuyListItemEntry')
class PansariBuyListItems extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get variantId =>
      text().nullable().references(PansariProductVariants, #id)();
  TextColumn get itemName => text()();
  TextColumn get supplierName => text().nullable()();
  TextColumn get neededQtyLabel => text()();
  BoolColumn get isOrdered => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: PansariExpenses (Tier 1 Petty Cash Drawer Expenses & Damaged Write-Offs)
@DataClassName('PansariExpenseEntry')
class PansariExpenses extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get category => text()();
  TextColumn get title => text()();
  RealColumn get amount => real()();
  BoolColumn get deductsFromGalla =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Table: PansariOverheadConfig (Tier 2 Prorated Monthly Rent, Electricity, Committee/Equip)
@DataClassName('PansariOverheadConfigEntry')
class PansariOverheadConfig extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  RealColumn get monthlyRent => real().withDefault(const Constant(0.0))();
  RealColumn get monthlyElectricity =>
      real().withDefault(const Constant(0.0))();
  RealColumn get monthlyCommitteeAndEquip =>
      real().withDefault(const Constant(0.0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {businessId}
      ];
}

/// Table: PansariDailyClosings (3-Minute Evening Audit Snapshot & Day Lock)
@DataClassName('PansariDailyClosingEntry')
class PansariDailyClosings extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(Businesses, #id)();
  TextColumn get dateStr => text()(); // YYYY-MM-DD
  RealColumn get openingGalla => real().withDefault(const Constant(0.0))();
  RealColumn get closingPhysicalCash =>
      real().withDefault(const Constant(0.0))();
  RealColumn get expectedCash => real().withDefault(const Constant(0.0))();
  RealColumn get variance => real().withDefault(const Constant(0.0))();
  RealColumn get totalSales => real().withDefault(const Constant(0.0))();
  RealColumn get totalCogs => real().withDefault(const Constant(0.0))();
  RealColumn get pettyOpEx => real().withDefault(const Constant(0.0))();
  RealColumn get proratedOverhead => real().withDefault(const Constant(0.0))();
  RealColumn get netProfit => real().withDefault(const Constant(0.0))();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {businessId, dateStr}
      ];
}
