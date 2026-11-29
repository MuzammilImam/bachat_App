import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'tables/businesses_table.dart';
import 'tables/pnl_table.dart';
import 'tables/contacts_table.dart';
import 'tables/ledgers_table.dart';
import '../../features/chai_hotel/tables/chai_menu_tables.dart';
import '../../features/chai_hotel/tables/milk_ledger_table.dart';
import '../../features/chai_hotel/tables/outsourced_roti_table.dart';
import '../../features/chai_hotel/tables/staff_tables.dart';
import '../../features/chai_hotel/tables/customer_bills_tables.dart';
import '../../features/chai_hotel/tables/raw_materials_tables.dart';
import '../../features/chai_hotel/tables/operating_expenses_tables.dart';
import '../../features/chai_hotel/tables/fixed_assets_tables.dart';
import '../../features/chai_hotel/tables/galla_bandi_tables.dart';
import 'connection/connection.dart' as impl;

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Businesses,
  BusinessDailyPnl,
  Contacts,
  BusinessContactLedgers,
  LedgerTransactions,
  ChaiMenuItems,
  MilkLedgerEntries,
  OutsourcedRotiLedger,
  HotelStaffMembers,
  HotelStaffAdvances,
  HotelStaffAttendance,
  HotelCustomerBills,
  HotelCustomerBillItems,
  RawMaterialInventory,
  StockAuditLogs,
  RawMaterialPriceHistory,
  HotelOperatingExpenses,
  HotelFixedAssets,
  AssetLossLogs,
  DailyGallaBandi,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? impl.openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        beforeOpen: (details) async {
          // Enable foreign keys for complete relational integrity
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  // ==========================================
  // MULTI-KAROBAR REACTIVE STREAMS & QUERIES
  // ==========================================

  /// Stream list of all active businesses in owner's portfolio
  Stream<List<BusinessEntry>> watchActiveBusinesses() {
    return (select(businesses)..where((tbl) => tbl.isActive.equals(true))).watch();
  }

  /// Get single business by ID
  Future<BusinessEntry?> getBusinessById(String id) {
    return (select(businesses)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  /// Add a brand new business to the owner's portfolio dynamically
  Future<BusinessEntry> createNewBusiness({
    required String name,
    required String businessType,
    String? address,
    String? phone,
  }) async {
    const uuid = Uuid();
    final id = 'biz_${uuid.v4().substring(0, 8)}';
    final entry = BusinessesCompanion.insert(
      id: id,
      name: name,
      businessType: businessType,
      address: Value(address),
      phone: Value(phone),
      createdAt: Value(DateTime.now()),
    );
    await into(businesses).insert(entry);
    final created = await getBusinessById(id);
    return created!;
  }

  /// Delete a business from portfolio
  Future<void> deleteBusiness(String id) async {
    await (delete(businesses)..where((tbl) => tbl.id.equals(id))).go();
  }

  /// Seed standard starter menu items for Chai Hotel
  Future<void> seedStarterChaiMenu(String businessId) async {
    final existing = await (select(chaiMenuItems)..where((tbl) => tbl.businessId.equals(businessId))).get();
    if (existing.isNotEmpty) return;

    final now = DateTime.now();
    final items = [
      ChaiMenuItemsCompanion.insert(
        id: '${businessId}_karak_${now.microsecondsSinceEpoch}_1',
        businessId: businessId,
        name: 'Karak Chai',
        urduName: 'کڑک چائے',
        category: 'beverage',
        itemType: 'manufactured',
        salePrice: 50.0,
        vendorCostPrice: const Value(25.0),
        createdAt: Value(now),
      ),
      ChaiMenuItemsCompanion.insert(
        id: '${businessId}_doodh_patti_${now.microsecondsSinceEpoch}_2',
        businessId: businessId,
        name: 'Special Doodh Patti',
        urduName: 'سپیشل دودھ پتی',
        category: 'beverage',
        itemType: 'manufactured',
        salePrice: 80.0,
        vendorCostPrice: const Value(40.0),
        createdAt: Value(now),
      ),
      ChaiMenuItemsCompanion.insert(
        id: '${businessId}_paratha_${now.microsecondsSinceEpoch}_3',
        businessId: businessId,
        name: 'Sada Paratha',
        urduName: 'سادہ پراٹھا',
        category: 'food',
        itemType: 'manufactured',
        salePrice: 60.0,
        vendorCostPrice: const Value(28.0),
        createdAt: Value(now),
      ),
      ChaiMenuItemsCompanion.insert(
        id: '${businessId}_omelette_${now.microsecondsSinceEpoch}_4',
        businessId: businessId,
        name: 'Single Omelette',
        urduName: 'سنگل آملیٹ',
        category: 'food',
        itemType: 'manufactured',
        salePrice: 70.0,
        vendorCostPrice: const Value(38.0),
        createdAt: Value(now),
      ),
      ChaiMenuItemsCompanion.insert(
        id: '${businessId}_roti_${now.microsecondsSinceEpoch}_5',
        businessId: businessId,
        name: 'Tandoori Roti',
        urduName: 'تندوری روٹی',
        category: 'outsourced_vendor',
        itemType: 'outsourced_vendor',
        salePrice: 25.0,
        vendorCostPrice: const Value(20.0),
        vendorName: const Value('مدینہ تندور والا'),
        createdAt: Value(now),
      ),
    ];

    await batch((b) {
      b.insertAll(chaiMenuItems, items);
    });
  }

  /// Stream today's isolated P&L record for the selected business
  Stream<DailyPnlEntry?> watchDailyPnl(String businessId, String date) {
    return (select(businessDailyPnl)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.date.equals(date)))
        .watchSingleOrNull();
  }

  /// Consolidated Portfolio Summary across ALL shops for a given date
  Future<Map<String, double>> getConsolidatedPortfolioPnl(String date) async {
    final query = select(businessDailyPnl)..where((tbl) => tbl.date.equals(date));
    final entries = await query.get();

    double totalSales = 0.0;
    double totalGrossProfit = 0.0;
    double totalExpenses = 0.0;
    double totalNetProfit = 0.0;
    double totalGalla = 0.0;

    for (final e in entries) {
      totalSales += e.totalSales;
      totalGrossProfit += e.grossProfit;
      totalExpenses += (e.dailyExpenses + e.rentReserve + e.electricityReserve);
      totalNetProfit += e.netProfit;
      totalGalla += e.closingGalla;
    }

    return {
      'totalSales': totalSales,
      'totalGrossProfit': totalGrossProfit,
      'totalExpenses': totalExpenses,
      'totalNetProfit': totalNetProfit,
      'totalGalla': totalGalla,
    };
  }

  /// Branch-vs-Branch Benchmarking comparison
  Future<List<DailyPnlEntry>> getBranchComparison(String date) {
    return (select(businessDailyPnl)..where((tbl) => tbl.date.equals(date))).get();
  }

  // ==========================================
  // SHARED CONTACTS & LEDGER STREAMS
  // ==========================================

  /// Stream all universal contacts
  Stream<List<ContactEntry>> watchContacts() {
    return select(contacts).watch();
  }

  /// Stream per-shop customer ledger balances for a business
  Stream<List<BusinessContactLedgerEntry>> watchShopLedgers(String businessId) {
    return (select(businessContactLedgers)..where((tbl) => tbl.businessId.equals(businessId))).watch();
  }

  /// Get a contact's consolidated total balance across all owner shops
  Future<double> getContactConsolidatedBalance(String contactId) async {
    final ledgers = await (select(businessContactLedgers)
          ..where((tbl) => tbl.contactId.equals(contactId)))
        .get();

    double total = 0.0;
    for (final l in ledgers) {
      total += l.currentBalance;
    }
    return total;
  }

  // ==========================================
  // CHAI HOTEL & DHABA SPECIFIC QUERIES
  // ==========================================

  /// Stream menu items for active hotel
  Stream<List<ChaiMenuItemEntry>> watchChaiMenuItems(String businessId) {
    return (select(chaiMenuItems)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.isActive.equals(true)))
        .watch();
  }

  /// Stream milk ledger entries for active hotel
  Stream<List<MilkLedgerEntry>> watchMilkLedger(String businessId) {
    return (select(milkLedgerEntries)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.entryDate)]))
        .watch();
  }

  /// Stream outsourced roti ledger entries
  Stream<List<OutsourcedRotiEntry>> watchOutsourcedRotiLedger(String businessId) {
    return (select(outsourcedRotiLedger)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  /// Mark outsourced roti liability as paid (1-Tap settlement)
  Future<void> markOutsourcedRotiPaid(String entryId) async {
    await (update(outsourcedRotiLedger)..where((tbl) => tbl.id.equals(entryId))).write(
      OutsourcedRotiLedgerCompanion(
        isPaid: const Value(true),
        paidAt: Value(DateTime.now()),
      ),
    );
  }

  /// Record Morning Milk: Inward volume & price
  Future<void> recordMorningMilk({
    required String businessId,
    required double liters,
    required double totalCost,
  }) async {
    const uuid = Uuid();
    await into(milkLedgerEntries).insert(MilkLedgerEntriesCompanion.insert(
      id: uuid.v4(),
      businessId: businessId,
      entryDate: DateTime.now(),
      morningMilkInLiters: liters,
      morningMilkCost: totalCost,
    ));
  }

  /// Record Evening Milk: Leftover count & calculate consumed
  Future<void> recordEveningMilk({
    required String entryId,
    required double leftoverLiters,
  }) async {
    final entry = await (select(milkLedgerEntries)..where((tbl) => tbl.id.equals(entryId))).getSingle();
    final consumed = entry.morningMilkInLiters - leftoverLiters;
    final ratePerLiter = entry.morningMilkCost / (entry.morningMilkInLiters > 0 ? entry.morningMilkInLiters : 1.0);
    final actualCost = consumed * ratePerLiter;
    final estimatedCups = (consumed * 6.5).round(); // 6.5 cups per liter standard yield

    await (update(milkLedgerEntries)..where((tbl) => tbl.id.equals(entryId))).write(
      MilkLedgerEntriesCompanion(
        eveningMilkLeftLiters: Value(leftoverLiters),
        consumedLiters: Value(consumed),
        actualMilkCost: Value(actualCost),
        estimatedCups: Value(estimatedCups),
      ),
    );
  }

  /// Stream itemized customer bills for active hotel
  Stream<List<HotelCustomerBillEntry>> watchCustomerBills(String businessId) {
    return (select(hotelCustomerBills)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Stream hotel staff roster
  Stream<List<HotelStaffEntry>> watchHotelStaff(String businessId) {
    return (select(hotelStaffMembers)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.isActive.equals(true)))
        .watch();
  }

  // ==========================================
  // RAW MATERIAL & PHYSICAL COUNT AUDIT QUERIES
  // ==========================================

  /// Stream raw material inventory
  Stream<List<RawMaterialEntry>> watchRawMaterials(String businessId) {
    return (select(rawMaterialInventory)..where((tbl) => tbl.businessId.equals(businessId))).watch();
  }

  /// Physical Stock Audit with Owner Ground Truth Calibration
  Future<StockAuditLogEntry> performPhysicalStockAudit({
    required String businessId,
    required String materialId,
    required double actualPhysicalStock,
    required String auditedBy,
  }) async {
    final material = await (select(rawMaterialInventory)..where((tbl) => tbl.id.equals(materialId))).getSingle();
    final expected = material.currentStock;
    final variance = actualPhysicalStock - expected;
    final variancePct = expected > 0 ? (variance / expected * 100) : 0.0;
    final lossAmount = variance < 0 ? (variance.abs() * material.latestPurchasePrice) : 0.0;
    final alertTriggered = variance < 0 && variance.abs() > (material.minThreshold * 0.1);

    const uuid = Uuid();
    final logId = uuid.v4();
    final logEntry = StockAuditLogsCompanion.insert(
      id: logId,
      businessId: businessId,
      materialId: materialId,
      auditTimestamp: DateTime.now(),
      auditedBy: Value(auditedBy),
      expectedStock: expected,
      actualPhysicalStock: actualPhysicalStock,
      varianceQuantity: variance,
      variancePercentage: variancePct,
      varianceLossAmount: lossAmount,
      alertTriggered: Value(alertTriggered),
      actionTaken: 'سٹاک مالک کے گنتی کے مطابق درست کر دیا گیا (${actualPhysicalStock.toStringAsFixed(1)} ${material.unit})',
    );
    await into(stockAuditLogs).insert(logEntry);

    // Active working stock reset to owner's physical count (Ground Truth Authority Rule)
    await (update(rawMaterialInventory)..where((tbl) => tbl.id.equals(materialId))).write(
      RawMaterialInventoryCompanion(
        currentStock: Value(actualPhysicalStock),
        updatedAt: Value(DateTime.now()),
      ),
    );

    return (select(stockAuditLogs)..where((tbl) => tbl.id.equals(logId))).getSingle();
  }

  /// Stream stock audit logs
  Stream<List<StockAuditLogEntry>> watchStockAuditLogs(String businessId) {
    return (select(stockAuditLogs)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.auditTimestamp)]))
        .watch();
  }

  // ==========================================
  // OPERATING EXPENSES (OpEx) QUERIES
  // ==========================================

  /// Record Operating Expense (Electricity, Gas, Water, Rent, Ice, Consumables)
  Future<void> recordOperatingExpense({
    required String businessId,
    required String category,
    required String urduTitle,
    required double amount,
    String paymentMode = 'cash',
    String? notes,
  }) async {
    const uuid = Uuid();
    await into(hotelOperatingExpenses).insert(
      HotelOperatingExpensesCompanion.insert(
        id: uuid.v4(),
        businessId: businessId,
        date: DateTime.now(),
        category: category,
        urduTitle: urduTitle,
        amount: amount,
        paymentMode: Value(paymentMode),
        notes: Value(notes),
      ),
    );
  }

  /// Stream operating expenses for active hotel
  Stream<List<HotelOperatingExpenseEntry>> watchOperatingExpenses(String businessId) {
    return (select(hotelOperatingExpenses)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  // ==========================================
  // FIXED ASSETS & WEAR-AND-TEAR (CapEx)
  // ==========================================

  /// Stream fixed assets
  Stream<List<HotelFixedAssetEntry>> watchFixedAssets(String businessId) {
    return (select(hotelFixedAssets)..where((tbl) => tbl.businessId.equals(businessId))).watch();
  }

  /// Log Asset Breakage (*Toot-Phoot*) or Maintenance
  Future<void> recordAssetLoss({
    required String businessId,
    required String assetId,
    required String lossType, // breakage_toot_phoot, repair_welding
    required int itemsDamagedCount,
    required double expenseAmount,
    String? notes,
  }) async {
    const uuid = Uuid();
    await into(assetLossLogs).insert(
      AssetLossLogsCompanion.insert(
        id: uuid.v4(),
        businessId: businessId,
        assetId: assetId,
        date: DateTime.now(),
        lossType: lossType,
        itemsDamagedCount: Value(itemsDamagedCount),
        expenseAmount: Value(expenseAmount),
        notes: Value(notes),
      ),
    );
  }

  // ==========================================
  // STAFF ATTENDANCE & ADVANCE (PESHGI) SETTLEMENT
  // ==========================================

  /// Record Staff Daily Attendance
  Future<void> recordStaffAttendance({
    required String businessId,
    required String staffId,
    required String status, // present (1.0), half_day (0.5), absent (0.0), leave (0.0)
    String? notes,
  }) async {
    double units = 1.0;
    if (status == 'half_day') units = 0.5;
    if (status == 'absent' || status == 'leave') units = 0.0;

    const uuid = Uuid();
    await into(hotelStaffAttendance).insert(
      HotelStaffAttendanceCompanion.insert(
        id: uuid.v4(),
        businessId: businessId,
        staffId: staffId,
        date: DateTime.now(),
        status: Value(status),
        units: Value(units),
        notes: Value(notes),
      ),
    );
  }

  /// Record Staff Advance Loan (*Peshgi*)
  Future<void> recordStaffAdvance({
    required String businessId,
    required String staffId,
    required double amount,
    String? reason,
  }) async {
    const uuid = Uuid();
    await into(hotelStaffAdvances).insert(
      HotelStaffAdvancesCompanion.insert(
        id: uuid.v4(),
        businessId: businessId,
        staffId: staffId,
        amount: amount,
        date: DateTime.now(),
        reason: Value(reason),
      ),
    );
  }

  /// Calculate Net Staff Salary Settlement: (Days * Daily Wage) - Peshgi Deductions
  Future<Map<String, double>> calculateStaffSettlement(String staffId) async {
    final staff = await (select(hotelStaffMembers)..where((tbl) => tbl.id.equals(staffId))).getSingle();
    final attendances = await (select(hotelStaffAttendance)..where((tbl) => tbl.staffId.equals(staffId))).get();
    final advances = await (select(hotelStaffAdvances)
          ..where((tbl) => tbl.staffId.equals(staffId) & tbl.isDeducted.equals(false)))
        .get();

    double totalDays = 0.0;
    for (final att in attendances) {
      totalDays += att.units;
    }

    double totalPeshgi = 0.0;
    for (final adv in advances) {
      totalPeshgi += adv.amount;
    }

    final grossEarned = totalDays * staff.wageRate;
    final netPayout = (grossEarned - totalPeshgi).clamp(0.0, double.infinity);

    return {
      'totalDays': totalDays,
      'wageRate': staff.wageRate,
      'grossEarned': grossEarned,
      'totalPeshgi': totalPeshgi,
      'netPayout': netPayout,
    };
  }

  // ==========================================
  // DAILY CASH DRAWER RECONCILIATION (GALLA BANDI)
  // ==========================================

  /// Perform Galla Bandi reconciliation
  Future<DailyGallaBandiEntry> reconcileDailyGalla({
    required String businessId,
    required String dateStr,
    required double morningOpeningCash,
    required double physicalCashCounted,
    String? notes,
  }) async {
    // 1. Calculate today's cash sales from CustomerBills
    final bills = await (select(hotelCustomerBills)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.paymentStatus.equals('paid_cash')))
        .get();
    double totalCashSales = 0.0;
    for (final b in bills) {
      totalCashSales += b.netAmount;
    }

    // 2. Calculate cash expenses and cash payouts
    final expenses = await (select(hotelOperatingExpenses)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.paymentMode.equals('cash')))
        .get();
    double totalCashPayouts = 0.0;
    for (final exp in expenses) {
      totalCashPayouts += exp.amount;
    }

    // Include paid outsourced roti payouts
    final rotiPaid = await (select(outsourcedRotiLedger)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.isPaid.equals(true)))
        .get();
    for (final r in rotiPaid) {
      totalCashPayouts += r.totalPayable;
    }

    final expectedCash = morningOpeningCash + totalCashSales - totalCashPayouts;
    final varianceAmount = physicalCashCounted - expectedCash;

    String varianceStatus = 'BALANCED';
    if (varianceAmount > 10.0) {
      varianceStatus = 'SURPLUS';
    } else if (varianceAmount < -10.0) {
      varianceStatus = 'SHORTAGE';
    }

    const uuid = Uuid();
    final entry = DailyGallaBandiCompanion.insert(
      id: uuid.v4(),
      businessId: businessId,
      date: dateStr,
      morningOpeningCash: morningOpeningCash,
      totalCashSales: totalCashSales,
      totalCashPayouts: totalCashPayouts,
      expectedCash: expectedCash,
      physicalCashCounted: physicalCashCounted,
      varianceAmount: varianceAmount,
      varianceStatus: varianceStatus,
      notes: Value(notes),
    );
    await into(dailyGallaBandi).insertOnConflictUpdate(entry);

    return (select(dailyGallaBandi)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.date.equals(dateStr)))
        .getSingle();
  }

  // ==========================================
  // DUAL-TRACK PROFIT & LOSS (ACCRUAL VS REALIZED CASH)
  // ==========================================

  /// Calculate Dual-Track P&L (Booked / Accrual vs Realized / Cash Profit)
  Future<Map<String, double>> getDualTrackPnl(String businessId, String dateStr) async {
    final allBills = await (select(hotelCustomerBills)..where((tbl) => tbl.businessId.equals(businessId))).get();

    double bookedRevenue = 0.0;
    double directCosts = 0.0;
    double realizedRevenue = 0.0;
    double realizedDirectCosts = 0.0;

    for (final b in allBills) {
      bookedRevenue += b.netAmount;
      directCosts += b.totalCost;
      if (b.paymentStatus != 'unpaid_udhaar') {
        realizedRevenue += b.netAmount;
        realizedDirectCosts += b.totalCost;
      }
    }

    // Direct outsourced roti vendor cost
    final allRoti = await (select(outsourcedRotiLedger)..where((tbl) => tbl.businessId.equals(businessId))).get();
    double rotiCost = 0.0;
    double rotiCashPaid = 0.0;
    for (final r in allRoti) {
      rotiCost += r.totalPayable;
      if (r.isPaid) rotiCashPaid += r.totalPayable;
    }

    // Operating expenses
    final allExp = await (select(hotelOperatingExpenses)..where((tbl) => tbl.businessId.equals(businessId))).get();
    double totalOpEx = 0.0;
    double cashOpEx = 0.0;
    for (final e in allExp) {
      totalOpEx += e.amount;
      if (e.paymentMode == 'cash') cashOpEx += e.amount;
    }

    // Staff wage accruals
    final allStaff = await (select(hotelStaffMembers)..where((tbl) => tbl.businessId.equals(businessId))).get();
    double totalWages = 0.0;
    for (final s in allStaff) {
      totalWages += s.wageRate;
    }

    final bookedGrossProfit = bookedRevenue - (directCosts + rotiCost);
    final bookedNetProfit = bookedGrossProfit - (totalOpEx + totalWages);

    final realizedCashProfit = (realizedRevenue - realizedDirectCosts) - (rotiCashPaid + cashOpEx + totalWages);
    final unrealizedProfit = bookedNetProfit - realizedCashProfit;

    return {
      'bookedRevenue': bookedRevenue,
      'directCosts': directCosts + rotiCost,
      'bookedGrossProfit': bookedGrossProfit,
      'totalOpEx': totalOpEx,
      'totalWages': totalWages,
      'bookedNetProfit': bookedNetProfit,
      'realizedRevenue': realizedRevenue,
      'realizedCashProfit': realizedCashProfit,
      'unrealizedProfit': unrealizedProfit,
    };
  }
}
