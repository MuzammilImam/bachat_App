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

typedef PortfolioMetricsMatcher = bool Function(String businessType);
typedef PortfolioMetricsCalculator = Future<Map<String, double>> Function(String businessId);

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

  final List<({PortfolioMetricsMatcher matcher, PortfolioMetricsCalculator calculator})>
      _portfolioContributors = [];

  /// Allows each independent business module to register its live daily P&L calculator
  /// without hardcoding feature queries in core `getLivePortfolioMetrics`.
  void registerPortfolioContributor(
    PortfolioMetricsMatcher matcher,
    PortfolioMetricsCalculator calculator,
  ) {
    _portfolioContributors.add((matcher: matcher, calculator: calculator));
  }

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

  /// Seed standard starter menu items for Chai Hotel (explicitly requested by user)
  Future<void> seedStarterChaiMenu(String businessId, {bool isUrdu = true}) async {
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
        category: 'kitchen',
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
        category: 'kitchen',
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
        vendorName: Value(isUrdu ? 'قریبی تندور' : 'Nearby Tandoor'),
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

  /// Stream active menu items for hotel counter
  Stream<List<ChaiMenuItemEntry>> watchChaiMenuItems(String businessId) {
    return (select(chaiMenuItems)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.isActive.equals(true)))
        .watch();
  }

  /// Stream ALL menu items (including temporarily unavailable items)
  Stream<List<ChaiMenuItemEntry>> watchAllChaiMenuItems(String businessId) {
    return (select(chaiMenuItems)..where((tbl) => tbl.businessId.equals(businessId))).watch();
  }

  /// Toggle availability (`isActive`) of a menu item without deleting history
  Future<void> toggleMenuItemActive(String itemId, bool isActive) async {
    await (update(chaiMenuItems)..where((tbl) => tbl.id.equals(itemId))).write(
      ChaiMenuItemsCompanion(isActive: Value(isActive)),
    );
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
    double cupsPerLiter = 6.5, // Default silent yield: ~150ml (~6.5 cups/L) unless customized in Advanced Recipe Tools
  }) async {
    final entry = await (select(milkLedgerEntries)..where((tbl) => tbl.id.equals(entryId))).getSingle();
    final consumed = (entry.morningMilkInLiters - leftoverLiters).clamp(0.0, entry.morningMilkInLiters);
    final ratePerLiter = entry.morningMilkCost / (entry.morningMilkInLiters > 0 ? entry.morningMilkInLiters : 1.0);
    final actualCost = consumed * ratePerLiter;
    final effectiveYield = cupsPerLiter > 0 ? cupsPerLiter : 6.5;
    final estimatedCups = (consumed * effectiveYield).round();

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

  /// Stream staff attendance logs (newest first)
  Stream<List<HotelStaffAttendanceEntry>> watchStaffAttendance(String businessId) {
    return (select(hotelStaffAttendance)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  /// Stream staff Peshgi advance ledger (newest first)
  Stream<List<HotelStaffAdvanceEntry>> watchStaffAdvances(String businessId) {
    return (select(hotelStaffAdvances)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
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
      actionTaken: 'Calibrated to physical count (${actualPhysicalStock.toStringAsFixed(1)} ${material.unit})',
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

  /// Record Staff Daily Attendance (supports optional date & same-day upsert)
  Future<void> recordStaffAttendance({
    required String businessId,
    required String staffId,
    required String status, // present (1.0), half_day (0.5), paid_leave (1.0), absent (0.0), leave (0.0)
    String? notes,
    DateTime? date,
    bool upsertSameDay = false,
  }) async {
    double units = 1.0;
    if (status == 'half_day') units = 0.5;
    if (status == 'absent' || status == 'leave') units = 0.0;
    if (status == 'paid_leave') units = 1.0;

    final targetDate = date ?? DateTime.now();

    if (upsertSameDay) {
      final allForStaff = await (select(hotelStaffAttendance)
            ..where((tbl) => tbl.businessId.equals(businessId) & tbl.staffId.equals(staffId)))
          .get();
      final matching = allForStaff
          .where((a) =>
              a.date.year == targetDate.year &&
              a.date.month == targetDate.month &&
              a.date.day == targetDate.day)
          .toList();

      if (matching.isNotEmpty) {
        final primary = matching.first;
        await (update(hotelStaffAttendance)..where((tbl) => tbl.id.equals(primary.id))).write(
          HotelStaffAttendanceCompanion(
            date: Value(targetDate),
            status: Value(status),
            units: Value(units),
            notes: Value(notes),
          ),
        );
        for (int i = 1; i < matching.length; i++) {
          await (delete(hotelStaffAttendance)..where((tbl) => tbl.id.equals(matching[i].id))).go();
        }
        return;
      }
    }

    const uuid = Uuid();
    await into(hotelStaffAttendance).insert(
      HotelStaffAttendanceCompanion.insert(
        id: uuid.v4(),
        businessId: businessId,
        staffId: staffId,
        date: targetDate,
        status: Value(status),
        units: Value(units),
        notes: Value(notes),
      ),
    );
  }

  /// Auto-mark all active staff without an attendance entry on [date] as Present (1.0).
  Future<int> markRemainingStaffPresentForDate({
    required String businessId,
    DateTime? date,
  }) async {
    final targetDate = date ?? DateTime.now();
    final activeStaff = await (select(hotelStaffMembers)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.isActive.equals(true)))
        .get();
    final dayLogs = (await (select(hotelStaffAttendance)
              ..where((tbl) => tbl.businessId.equals(businessId)))
            .get())
        .where((a) =>
            a.date.year == targetDate.year &&
            a.date.month == targetDate.month &&
            a.date.day == targetDate.day);
    final markedIds = dayLogs.map((a) => a.staffId).toSet();

    const uuid = Uuid();
    int added = 0;
    await batch((b) {
      for (final member in activeStaff) {
        if (!markedIds.contains(member.id)) {
          added++;
          b.insert(
            hotelStaffAttendance,
            HotelStaffAttendanceCompanion.insert(
              id: uuid.v4(),
              businessId: businessId,
              staffId: member.id,
              date: targetDate,
              status: const Value('present'),
              units: const Value(1.0),
              notes: const Value('auto_present'),
            ),
          );
        }
      }
    });
    return added;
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

  /// Perform Galla Bandi reconciliation for the given date (yyyy-MM-dd)
  Future<DailyGallaBandiEntry> reconcileDailyGalla({
    required String businessId,
    required String dateStr,
    required double morningOpeningCash,
    required double physicalCashCounted,
    String? notes,
  }) async {
    bool isSameDate(DateTime dt) =>
        '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}' ==
        dateStr;

    // 1. Calculate today's cash sales from CustomerBills
    final bills = await (select(hotelCustomerBills)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.paymentStatus.equals('paid_cash')))
        .get();
    double totalCashSales = 0.0;
    for (final b in bills) {
      if (isSameDate(b.settledAt ?? b.createdAt)) {
        totalCashSales += b.netAmount;
      }
    }

    // 2. Calculate today's cash operating expenses
    final expenses = await (select(hotelOperatingExpenses)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.paymentMode.equals('cash')))
        .get();
    double totalCashPayouts = 0.0;
    for (final exp in expenses) {
      if (isSameDate(exp.date)) {
        totalCashPayouts += exp.amount;
      }
    }

    // Include today's paid outsourced roti payouts
    final rotiPaid = await (select(outsourcedRotiLedger)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.isPaid.equals(true)))
        .get();
    for (final r in rotiPaid) {
      if (isSameDate(r.paidAt ?? r.date)) {
        totalCashPayouts += r.totalPayable;
      }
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

  /// Update menu item pricing, names, category, or availability
  Future<void> updateChaiMenuItem({
    required String itemId,
    required String name,
    required String urduName,
    required String category,
    required double salePrice,
    required double vendorCostPrice,
    String? vendorName,
    bool isOutsourced = false,
    bool? isActive,
  }) async {
    await (update(chaiMenuItems)..where((tbl) => tbl.id.equals(itemId))).write(
      ChaiMenuItemsCompanion(
        name: Value(name),
        urduName: Value(urduName),
        category: Value(category),
        itemType: Value((isOutsourced || category == 'outsourced_vendor') ? 'outsourced_vendor' : 'manufactured'),
        salePrice: Value(salePrice),
        vendorCostPrice: Value(vendorCostPrice),
        vendorName: Value(vendorName),
        isActive: isActive != null ? Value(isActive) : const Value.absent(),
      ),
    );
  }

  /// Links an active order to a named Khata customer (Name + Phone + Optional Address) and marks `unpaid_udhaar`.
  Future<String> assignBillToUdhaar({
    required String billId,
    required String businessId,
    required String customerName,
    required String phone,
    String? address,
  }) async {
    final cleanName = customerName.trim();
    final cleanPhone = phone.trim();
    final cleanAddress = address?.trim() ?? '';
    const uuid = Uuid();

    late final String contactId;

    await transaction(() async {
      final existingBill =
          await (select(hotelCustomerBills)..where((tbl) => tbl.id.equals(billId))).getSingle();
      if (existingBill.paymentStatus == 'paid_cash' || existingBill.paymentStatus == 'paid_digital') {
        throw StateError('BILL_ALREADY_PAID:${existingBill.id}');
      }

      // Reuse existing contact if same phone number matches, else create a new CUSTOMER contact
      final matchedContact = await (select(contacts)
            ..where((tbl) => tbl.phone.equals(cleanPhone)))
          .getSingleOrNull();

      if (matchedContact != null) {
        contactId = matchedContact.id;
        if (cleanName.isNotEmpty && matchedContact.name != cleanName) {
          await (update(contacts)..where((tbl) => tbl.id.equals(contactId)))
              .write(ContactsCompanion(name: Value(cleanName)));
        }
      } else {
        contactId = 'cnt_${uuid.v4().substring(0, 8)}';
        await into(contacts).insert(
          ContactsCompanion.insert(
            id: contactId,
            name: cleanName,
            phone: Value(cleanPhone),
            contactType: const Value('CUSTOMER'),
          ),
        );
      }

      final noteBuffer = StringBuffer('Order ${existingBill.billNumber} (${existingBill.tableOrToken})');
      if (cleanAddress.isNotEmpty) {
        noteBuffer.write(' | Address: $cleanAddress');
      }

      await recordLedgerTransaction(
        businessId: businessId,
        contactId: contactId,
        txType: 'DEBIT',
        amount: existingBill.netAmount,
        notes: noteBuffer.toString(),
      );

      await (update(hotelCustomerBills)..where((tbl) => tbl.id.equals(billId))).write(
        HotelCustomerBillsCompanion(
          customerId: Value(contactId),
          paymentStatus: const Value('unpaid_udhaar'),
          settledAt: const Value(null),
        ),
      );
    });

    return contactId;
  }

  /// Settle an open tab or unpaid Udhaar customer bill (strictly one-way: Paid bills cannot revert to unpaid/open)
  Future<void> settleCustomerBill(String billId, {String paymentStatus = 'paid_cash'}) async {
    await transaction(() async {
      final existing =
          await (select(hotelCustomerBills)..where((tbl) => tbl.id.equals(billId))).getSingle();
      if (existing.paymentStatus == 'paid_cash' || existing.paymentStatus == 'paid_digital') {
        throw StateError('BILL_ALREADY_PAID:${existing.id}');
      }
      if (existing.paymentStatus == 'unpaid_udhaar' && paymentStatus == 'open_tab') {
        throw StateError('CANNOT_REOPEN_UDHAAR:${existing.id}');
      }
      final isNowPaid = paymentStatus == 'paid_cash' || paymentStatus == 'paid_digital';
      await (update(hotelCustomerBills)..where((tbl) => tbl.id.equals(billId))).write(
        HotelCustomerBillsCompanion(
          paymentStatus: Value(paymentStatus),
          settledAt: Value(isNowPaid ? DateTime.now() : null),
        ),
      );

      if (isNowPaid && existing.paymentStatus == 'unpaid_udhaar' && existing.customerId != null) {
        await recordLedgerTransaction(
          businessId: existing.businessId,
          contactId: existing.customerId!,
          txType: 'CREDIT',
          amount: existing.netAmount,
          notes: 'Settled ${existing.billNumber} ($paymentStatus)',
        );
      }
    });
  }

  /// Records a partial or full payment against a customer's Udhaar due balance and
  /// settles open `unpaid_udhaar` order tickets if the remaining balance reaches 0.
  Future<void> payUdhaarAmount({
    required String businessId,
    required String contactId,
    required double amount,
    required String paymentStatus, // 'paid_cash' or 'paid_digital'
    String? notes,
  }) async {
    if (amount <= 0) return;
    await transaction(() async {
      await recordLedgerTransaction(
        businessId: businessId,
        contactId: contactId,
        txType: 'CREDIT',
        amount: amount,
        notes: notes ?? 'Due Payment ($paymentStatus)',
      );

      final updatedLedger = await (select(businessContactLedgers)
            ..where((tbl) =>
                tbl.businessId.equals(businessId) & tbl.contactId.equals(contactId)))
          .getSingleOrNull();

      if (updatedLedger != null && updatedLedger.currentBalance <= 0.01) {
        await (update(hotelCustomerBills)
              ..where((tbl) =>
                  tbl.businessId.equals(businessId) &
                  tbl.customerId.equals(contactId) &
                  tbl.paymentStatus.equals('unpaid_udhaar')))
            .write(
          HotelCustomerBillsCompanion(
            paymentStatus: Value(paymentStatus),
            settledAt: Value(DateTime.now()),
          ),
        );
      }
    });
  }

  /// Update order identity (e.g. Dine-In Table # or Takeaway customer label)
  Future<void> updateBillIdentity(String billId, {required String tableOrToken}) async {
    await (update(hotelCustomerBills)..where((tbl) => tbl.id.equals(billId))).write(
      HotelCustomerBillsCompanion(
        tableOrToken: Value(tableOrToken),
      ),
    );
  }

  /// Fetch itemized lines for a specific bill
  Future<List<HotelCustomerBillItemEntry>> getBillItems(String billId) {
    return (select(hotelCustomerBillItems)..where((tbl) => tbl.billId.equals(billId))).get();
  }

  /// Stream all customer bill items for margin analytics
  Stream<List<HotelCustomerBillItemEntry>> watchBillItemsForBusiness(String businessId) {
    final query = select(hotelCustomerBillItems).join([
      innerJoin(hotelCustomerBills, hotelCustomerBills.id.equalsExp(hotelCustomerBillItems.billId)),
    ])..where(hotelCustomerBills.businessId.equals(businessId));
    return query.watch().map((rows) => rows.map((r) => r.readTable(hotelCustomerBillItems)).toList());
  }

  /// Append round items to an existing open Table/Charpai tab
  Future<void> appendRoundToOpenTab({
    required String billId,
    required double addedAmount,
    required double addedCost,
    required List<HotelCustomerBillItemsCompanion> lineItems,
  }) async {
    final existing = await (select(hotelCustomerBills)..where((tbl) => tbl.id.equals(billId))).getSingle();
    final newTotal = existing.totalAmount + addedAmount;
    final newCost = existing.totalCost + addedCost;
    final newNet = newTotal - existing.discountAmount;
    final newProfit = newNet - newCost;

    await (update(hotelCustomerBills)..where((tbl) => tbl.id.equals(billId))).write(
      HotelCustomerBillsCompanion(
        totalAmount: Value(newTotal),
        netAmount: Value(newNet),
        totalCost: Value(newCost),
        grossProfit: Value(newProfit),
      ),
    );

    await batch((b) {
      b.insertAll(hotelCustomerBillItems, lineItems);
    });
  }

  /// Atomically replaces all line items of an existing order (add, qty change, delete)
  Future<void> replaceOrderLineItems({
    required String billId,
    required double newTotalAmount,
    required double newTotalCost,
    required List<HotelCustomerBillItemsCompanion> lineItems,
  }) async {
    await transaction(() async {
      final existing = await (select(hotelCustomerBills)..where((tbl) => tbl.id.equals(billId))).getSingle();
      final newNet = newTotalAmount - existing.discountAmount;
      final newProfit = newNet - newTotalCost;

      await (update(hotelCustomerBills)..where((tbl) => tbl.id.equals(billId))).write(
        HotelCustomerBillsCompanion(
          totalAmount: Value(newTotalAmount),
          netAmount: Value(newNet),
          totalCost: Value(newTotalCost),
          grossProfit: Value(newProfit),
        ),
      );

      await (delete(hotelCustomerBillItems)..where((tbl) => tbl.billId.equals(billId))).go();
      if (lineItems.isNotEmpty) {
        await batch((b) {
          b.insertAll(hotelCustomerBillItems, lineItems);
        });
      }
    });
  }

  /// Record 1-tap Milk Spoilage (Doodh Phatna) without creating fake sales
  Future<void> recordMilkSpoilage({
    required String businessId,
    required double spoiledLiters,
    required String expenseTitle,
    double? explicitLossAmount,
  }) async {
    final entries = await (select(milkLedgerEntries)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.entryDate)]))
        .get();

    double ratePerLiter = 0.0;
    if (entries.isNotEmpty) {
      final latest = entries.first;
      if (latest.morningMilkInLiters > 0) {
        ratePerLiter = latest.morningMilkCost / latest.morningMilkInLiters;
      }
      final updatedIn = (latest.morningMilkInLiters - spoiledLiters).clamp(0.0, double.infinity);
      final updatedCost = (latest.morningMilkCost - (spoiledLiters * ratePerLiter)).clamp(0.0, double.infinity);
      final updatedConsumed = (updatedIn - latest.eveningMilkLeftLiters).clamp(0.0, double.infinity);
      await (update(milkLedgerEntries)..where((tbl) => tbl.id.equals(latest.id))).write(
        MilkLedgerEntriesCompanion(
          morningMilkInLiters: Value(updatedIn),
          morningMilkCost: Value(updatedCost),
          consumedLiters: Value(updatedConsumed),
          actualMilkCost: Value(updatedConsumed * ratePerLiter),
          estimatedCups: Value((updatedConsumed * 6.5).round()),
        ),
      );
    }

    final loss = explicitLossAmount ?? (spoiledLiters * ratePerLiter);
    if (loss > 0) {
      await recordOperatingExpense(
        businessId: businessId,
        category: 'milk_spoilage',
        urduTitle: '$expenseTitle (${spoiledLiters.toStringAsFixed(1)} L)',
        amount: loss,
        paymentMode: 'spoilage_loss',
      );
    }
  }

  /// Stream raw material price history for inflation tracking
  Stream<List<PriceHistoryEntry>> watchRawMaterialPriceHistory(String businessId) {
    return (select(rawMaterialPriceHistory)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.purchaseDate)]))
        .watch();
  }

  /// Record stock purchase & compute price inflation percentage vs previous rate
  Future<double> recordMaterialPurchase({
    required String businessId,
    required String materialId,
    required double quantityBought,
    required double pricePerUnit,
  }) async {
    final mat = await (select(rawMaterialInventory)..where((tbl) => tbl.id.equals(materialId))).getSingle();
    final prevPrice = mat.latestPurchasePrice;
    final inflationPct = prevPrice > 0 ? ((pricePerUnit - prevPrice) / prevPrice) * 100.0 : 0.0;

    final newStock = mat.currentStock + quantityBought;
    final totalOldVal = mat.currentStock * mat.averageUnitCost;
    final totalNewVal = quantityBought * pricePerUnit;
    final newAvg = newStock > 0 ? (totalOldVal + totalNewVal) / newStock : pricePerUnit;

    const uuid = Uuid();
    await into(rawMaterialPriceHistory).insert(
      RawMaterialPriceHistoryCompanion.insert(
        id: uuid.v4(),
        businessId: businessId,
        materialId: materialId,
        purchaseDate: DateTime.now(),
        quantityBought: quantityBought,
        pricePerUnit: pricePerUnit,
        inflationDeltaPct: Value(inflationPct),
      ),
    );

    await (update(rawMaterialInventory)..where((tbl) => tbl.id.equals(materialId))).write(
      RawMaterialInventoryCompanion(
        currentStock: Value(newStock),
        latestPurchasePrice: Value(pricePerUnit),
        averageUnitCost: Value(newAvg),
        updatedAt: Value(DateTime.now()),
      ),
    );

    return inflationPct;
  }

  /// Confirm Staff Salary Payout: deducts advances, marks them settled, and records salary OpEx
  Future<double> settleAndClearStaffSalary({
    required String businessId,
    required String staffId,
    required String staffName,
  }) async {
    final summary = await calculateStaffSettlement(staffId);
    final netPayout = summary['netPayout'] ?? 0.0;

    await (update(hotelStaffAdvances)
          ..where((tbl) => tbl.staffId.equals(staffId) & tbl.isDeducted.equals(false)))
        .write(const HotelStaffAdvancesCompanion(isDeducted: Value(true)));

    if (netPayout > 0) {
      await recordOperatingExpense(
        businessId: businessId,
        category: 'staff_salary',
        urduTitle: staffName,
        amount: netPayout,
        paymentMode: 'cash',
      );
    }
    return netPayout;
  }

  /// Period-Scoped Dual-Track P&L ('daily', 'weekly', 'monthly')
  Future<Map<String, double>> getPeriodDualTrackPnl(
    String businessId, {
    required String period,
  }) async {
    final now = DateTime.now();
    bool inPeriod(DateTime dt) {
      if (period == 'daily') {
        return dt.year == now.year && dt.month == now.month && dt.day == now.day;
      } else if (period == 'weekly') {
        return dt.isAfter(now.subtract(const Duration(days: 7)));
      } else {
        return dt.year == now.year && dt.month == now.month;
      }
    }

    final bills = (await (select(hotelCustomerBills)..where((tbl) => tbl.businessId.equals(businessId))).get())
        .where((b) => inPeriod(b.createdAt))
        .toList();

    double bookedRevenue = 0.0;
    double directCosts = 0.0;
    double realizedRevenue = 0.0;
    double realizedDirectCosts = 0.0;

    for (final b in bills) {
      if (b.paymentStatus == 'open_tab') continue;
      bookedRevenue += b.netAmount;
      directCosts += b.totalCost;
      if (b.paymentStatus != 'unpaid_udhaar') {
        realizedRevenue += b.netAmount;
        realizedDirectCosts += b.totalCost;
      }
    }

    final rotis = (await (select(outsourcedRotiLedger)..where((tbl) => tbl.businessId.equals(businessId))).get())
        .where((r) => inPeriod(r.date))
        .toList();
    double rotiCost = 0.0;
    double rotiCashPaid = 0.0;
    for (final r in rotis) {
      rotiCost += r.totalPayable;
      if (r.isPaid) rotiCashPaid += r.totalPayable;
    }

    final exps = (await (select(hotelOperatingExpenses)..where((tbl) => tbl.businessId.equals(businessId))).get())
        .where((e) => inPeriod(e.date))
        .toList();
    double totalOpEx = 0.0;
    double cashOpEx = 0.0;
    for (final e in exps) {
      totalOpEx += e.amount;
      if (e.paymentMode == 'cash') cashOpEx += e.amount;
    }

    final bookedGrossProfit = bookedRevenue - (directCosts + rotiCost);
    final bookedNetProfit = bookedGrossProfit - totalOpEx;
    final realizedCashProfit = (realizedRevenue - realizedDirectCosts) - (rotiCashPaid + cashOpEx);
    final unrealizedProfit = bookedNetProfit - realizedCashProfit;

    return {
      'bookedRevenue': bookedRevenue,
      'directCosts': directCosts + rotiCost,
      'bookedGrossProfit': bookedGrossProfit,
      'totalOpEx': totalOpEx,
      'bookedNetProfit': bookedNetProfit,
      'realizedRevenue': realizedRevenue,
      'realizedCashProfit': realizedCashProfit,
      'unrealizedProfit': unrealizedProfit,
      'grossMarginPct': bookedRevenue > 0 ? (bookedGrossProfit / bookedRevenue) * 100 : 0.0,
      'netMarginPct': bookedRevenue > 0 ? (bookedNetProfit / bookedRevenue) * 100 : 0.0,
    };
  }

  /// Record a manual outsourced roti batch from an external vendor
  Future<void> recordOutsourcedRotiBatch({
    required String businessId,
    required String vendorName,
    required int tokensFetched,
    required double unitRate,
    String? itemName,
  }) async {
    const uuid = Uuid();
    await into(outsourcedRotiLedger).insert(
      OutsourcedRotiLedgerCompanion.insert(
        id: uuid.v4(),
        businessId: businessId,
        vendorId: Value('vendor_${vendorName.toLowerCase().replaceAll(' ', '_')}'),
        vendorName: vendorName,
        itemName: Value(itemName ?? 'Tandoori Roti'),
        date: DateTime.now(),
        tokensFetched: tokensFetched,
        unitRate: unitRate,
        totalPayable: tokensFetched * unitRate,
        isPaid: const Value(false),
      ),
    );
  }

  /// Register a new staff member
  Future<void> addStaffMember({
    required String businessId,
    required String name,
    required String role,
    required double wageRate,
    String wageType = 'daily',
    String? phone,
  }) async {
    const uuid = Uuid();
    await into(hotelStaffMembers).insert(
      HotelStaffMembersCompanion.insert(
        id: 'staff_${uuid.v4().substring(0, 8)}',
        businessId: businessId,
        name: name,
        role: role,
        wageType: wageType,
        wageRate: wageRate,
        phone: Value(phone),
      ),
    );
  }

  /// Update an existing staff member's profile/wage
  Future<void> updateStaffMember({
    required String staffId,
    required String name,
    required String role,
    required double wageRate,
    String? phone,
  }) async {
    await (update(hotelStaffMembers)..where((tbl) => tbl.id.equals(staffId))).write(
      HotelStaffMembersCompanion(
        name: Value(name),
        role: Value(role),
        wageRate: Value(wageRate),
        phone: Value(phone),
      ),
    );
  }

  /// Permanently delete a staff member along with attendance and advance records
  Future<void> deleteStaffMember(String staffId) async {
    await transaction(() async {
      await (delete(hotelStaffAttendance)..where((tbl) => tbl.staffId.equals(staffId))).go();
      await (delete(hotelStaffAdvances)..where((tbl) => tbl.staffId.equals(staffId))).go();
      await (delete(hotelStaffMembers)..where((tbl) => tbl.id.equals(staffId))).go();
    });
  }

  /// Add a raw material stock item
  Future<void> addRawMaterial({
    required String businessId,
    required String name,
    required String urduName,
    required String unit,
    required double currentStock,
    required double latestPurchasePrice,
    double minThreshold = 2.0,
  }) async {
    const uuid = Uuid();
    await into(rawMaterialInventory).insert(
      RawMaterialInventoryCompanion.insert(
        id: 'mat_${uuid.v4().substring(0, 8)}',
        businessId: businessId,
        name: name,
        urduName: urduName,
        unit: unit,
        currentStock: Value(currentStock),
        minThreshold: Value(minThreshold),
        latestPurchasePrice: Value(latestPurchasePrice),
        averageUnitCost: Value(latestPurchasePrice),
      ),
    );
  }

  /// Register fixed equipment or crockery asset
  Future<void> addFixedAsset({
    required String businessId,
    required String name,
    required String urduName,
    required String category,
    required int quantity,
    required double purchaseCost,
  }) async {
    const uuid = Uuid();
    await into(hotelFixedAssets).insert(
      HotelFixedAssetsCompanion.insert(
        id: 'asset_${uuid.v4().substring(0, 8)}',
        businessId: businessId,
        name: name,
        urduName: urduName,
        category: category,
        quantity: quantity,
        purchaseCost: purchaseCost,
        currentValuation: purchaseCost,
      ),
    );
  }

  /// Watch today's Galla Bandi reconciliation entry
  Stream<DailyGallaBandiEntry?> watchDailyGalla(String businessId, String dateStr) {
    return (select(dailyGallaBandi)
          ..where((tbl) => tbl.businessId.equals(businessId) & tbl.date.equals(dateStr)))
        .watchSingleOrNull();
  }

  /// Watch asset breakage and repair logs
  Stream<List<AssetLossLogEntry>> watchAssetLossLogs(String businessId) {
    return (select(assetLossLogs)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  // ==========================================
  // 3-WAY PRODUCTION RECONCILIATION (§10.5)
  // ==========================================

  Future<Map<String, int>> getThreeWayReconciliation(
    String businessId, {
    required int counterCupsPoured,
  }) async {
    final now = DateTime.now();
    bool isToday(DateTime dt) =>
        dt.year == now.year && dt.month == now.month && dt.day == now.day;

    final milkEntries = (await (select(milkLedgerEntries)
              ..where((tbl) => tbl.businessId.equals(businessId)))
            .get())
        .where((m) => isToday(m.entryDate));
    final milkYieldCups = milkEntries.fold<int>(0, (s, m) => s + m.estimatedCups);

    final todayClosedBillIds = (await (select(hotelCustomerBills)
              ..where((tbl) => tbl.businessId.equals(businessId)))
            .get())
        .where((b) => isToday(b.createdAt) && b.paymentStatus != 'open_tab')
        .map((b) => b.id)
        .toSet();

    final teaMenuIds = (await (select(chaiMenuItems)
              ..where((tbl) => tbl.businessId.equals(businessId) & tbl.category.equals('tea')))
            .get())
        .map((m) => m.id)
        .toSet();

    int billedTeaCups = 0;
    if (todayClosedBillIds.isNotEmpty) {
      final items = await (select(hotelCustomerBillItems)
            ..where((tbl) => tbl.billId.isIn(todayClosedBillIds)))
          .get();
      for (final line in items) {
        if (!todayClosedBillIds.contains(line.billId)) continue;
        final lower = line.itemNameSnapshot.toLowerCase();
        if (teaMenuIds.contains(line.menuItemId) ||
            lower.contains('chai') ||
            lower.contains('tea') ||
            line.itemNameSnapshot.contains('چائے')) {
          billedTeaCups += line.quantity;
        }
      }
    }

    final int effectiveBaseline = counterCupsPoured > 0 ? counterCupsPoured : milkYieldCups;
    final int unbilledGap = effectiveBaseline - billedTeaCups;
    return {
      'milkYieldCups': milkYieldCups,
      'counterCupsPoured': counterCupsPoured,
      'billedTeaCups': billedTeaCups,
      'unbilledGap': unbilledGap,
    };
  }

  // ==========================================
  // 360° CUSTOMER & SUPPLIER KHATA (§9 & §13)
  // ==========================================

  Future<String> createContactAndLedger({
    required String businessId,
    required String name,
    String? phone,
    required String contactType, // CUSTOMER, DISTRIBUTOR, BOTH
    double creditLimit = 5000.0,
    double initialBalance = 0.0,
    String? openingNotes,
  }) async {
    const uuid = Uuid();
    final contactId = 'cnt_${uuid.v4().substring(0, 8)}';
    final ledgerId = 'ldg_${uuid.v4().substring(0, 8)}';

    await transaction(() async {
      await into(contacts).insert(
        ContactsCompanion.insert(
          id: contactId,
          name: name,
          phone: Value(phone),
          contactType: Value(contactType),
        ),
      );
      await into(businessContactLedgers).insert(
        BusinessContactLedgersCompanion.insert(
          id: ledgerId,
          businessId: businessId,
          contactId: contactId,
          currentBalance: Value(initialBalance),
          creditLimit: Value(creditLimit),
          lastTxDate: Value(initialBalance != 0 ? DateTime.now() : null),
        ),
      );
      if (initialBalance != 0) {
        final cleanNote = openingNotes?.trim() ?? '';
        await into(ledgerTransactions).insert(
          LedgerTransactionsCompanion.insert(
            id: uuid.v4(),
            ledgerId: ledgerId,
            businessId: businessId,
            contactId: contactId,
            txType: initialBalance > 0 ? 'DEBIT' : 'SUPPLIER_BILL',
            amount: initialBalance.abs(),
            notes: Value(cleanNote.isNotEmpty ? cleanNote : 'Opening Balance'),
          ),
        );
      }
    });

    return contactId;
  }

  double _signedTxDelta(String txType, double amount) {
    if (txType == 'SETTLED_DEBIT' || txType == 'SETTLED_BILL') return 0.0;
    if (txType == 'DEBIT' || txType == 'SUPPLIER_PAY') return amount;
    return -amount;
  }

  /// Records a Customer Udhaar/Jama/Settled or Supplier Bill/Payment/Settled transaction.
  /// Convention: +ve balance = Receivable from customer, -ve balance = Payable to supplier.
  Future<void> recordLedgerTransaction({
    required String businessId,
    required String contactId,
    required String txType, // DEBIT, CREDIT, SETTLED_DEBIT, SUPPLIER_BILL, SUPPLIER_PAY, SETTLED_BILL
    required double amount,
    String? notes,
  }) async {
    if (amount <= 0) return;
    const uuid = Uuid();

    await transaction(() async {
      var ledger = await (select(businessContactLedgers)
            ..where((tbl) =>
                tbl.businessId.equals(businessId) & tbl.contactId.equals(contactId)))
          .getSingleOrNull();

      if (ledger == null) {
        final newId = 'ldg_${uuid.v4().substring(0, 8)}';
        await into(businessContactLedgers).insert(
          BusinessContactLedgersCompanion.insert(
            id: newId,
            businessId: businessId,
            contactId: contactId,
            currentBalance: const Value(0.0),
          ),
        );
        ledger = await (select(businessContactLedgers)..where((tbl) => tbl.id.equals(newId)))
            .getSingle();
      }

      final delta = _signedTxDelta(txType, amount);
      final updatedBalance = ledger.currentBalance + delta;
      await (update(businessContactLedgers)..where((tbl) => tbl.id.equals(ledger!.id))).write(
        BusinessContactLedgersCompanion(
          currentBalance: Value(updatedBalance),
          lastTxDate: Value(DateTime.now()),
        ),
      );

      await into(ledgerTransactions).insert(
        LedgerTransactionsCompanion.insert(
          id: uuid.v4(),
          ledgerId: ledger.id,
          businessId: businessId,
          contactId: contactId,
          txType: txType,
          amount: amount,
          notes: Value(notes),
        ),
      );
    });
  }

  /// Marks an existing Udhaar (`DEBIT`) or Supplier Bill (`SUPPLIER_BILL`) entry as Completely Settled IN PLACE
  /// (updating its status and DateTime without creating a duplicate row).
  Future<void> markTransactionSettledInPlace({
    required String txId,
    String? settleNote,
  }) async {
    await transaction(() async {
      final oldTx =
          await (select(ledgerTransactions)..where((tbl) => tbl.id.equals(txId))).getSingle();
      if (oldTx.txType != 'DEBIT' && oldTx.txType != 'SUPPLIER_BILL') return;

      final ledger = await (select(businessContactLedgers)
            ..where((tbl) => tbl.id.equals(oldTx.ledgerId)))
          .getSingle();

      final oldSigned = _signedTxDelta(oldTx.txType, oldTx.amount);
      final now = DateTime.now();
      final settledType = oldTx.txType == 'SUPPLIER_BILL' ? 'SETTLED_BILL' : 'SETTLED_DEBIT';
      final existingNote = oldTx.notes?.trim() ?? '';
      final suffix = settleNote?.trim() ?? 'Settled';
      final combinedNote = existingNote.isNotEmpty ? '$existingNote • $suffix' : suffix;

      await (update(businessContactLedgers)..where((tbl) => tbl.id.equals(ledger.id))).write(
        BusinessContactLedgersCompanion(
          currentBalance: Value(ledger.currentBalance - oldSigned),
          lastTxDate: Value(now),
        ),
      );

      await (update(ledgerTransactions)..where((tbl) => tbl.id.equals(txId))).write(
        LedgerTransactionsCompanion(
          txType: Value(settledType),
          notes: Value(combinedNote),
          createdAt: Value(now),
        ),
      );
    });
  }

  /// Increases or decreases an existing active Udhaar/Supplier Bill record IN PLACE with DateTime tracking.
  /// If a decrease covers the entire remaining amount, automatically converts that same record to Settled.
  Future<void> adjustUdhaarTransactionInPlace({
    required String txId,
    required double deltaAmount,
    required bool isIncrease,
    String? auditLabel,
  }) async {
    if (deltaAmount <= 0) return;
    await transaction(() async {
      final oldTx =
          await (select(ledgerTransactions)..where((tbl) => tbl.id.equals(txId))).getSingle();
      if (oldTx.txType != 'DEBIT' && oldTx.txType != 'SUPPLIER_BILL') return;

      if (!isIncrease && deltaAmount >= oldTx.amount - 0.01) {
        final ledger = await (select(businessContactLedgers)
              ..where((tbl) => tbl.id.equals(oldTx.ledgerId)))
            .getSingle();
        final oldSigned = _signedTxDelta(oldTx.txType, oldTx.amount);
        final now = DateTime.now();
        final settledType = oldTx.txType == 'SUPPLIER_BILL' ? 'SETTLED_BILL' : 'SETTLED_DEBIT';
        final existingNote = oldTx.notes?.trim() ?? '';
        final tag = auditLabel?.trim() ?? 'Settled';
        final combinedNote = existingNote.isNotEmpty ? '$existingNote • $tag' : tag;

        await (update(businessContactLedgers)..where((tbl) => tbl.id.equals(ledger.id))).write(
          BusinessContactLedgersCompanion(
            currentBalance: Value(ledger.currentBalance - oldSigned),
            lastTxDate: Value(now),
          ),
        );
        await (update(ledgerTransactions)..where((tbl) => tbl.id.equals(txId))).write(
          LedgerTransactionsCompanion(
            txType: Value(settledType),
            notes: Value(combinedNote),
            createdAt: Value(now),
          ),
        );
        return;
      }

      final ledger = await (select(businessContactLedgers)
            ..where((tbl) => tbl.id.equals(oldTx.ledgerId)))
          .getSingle();
      final newAmount = isIncrease ? (oldTx.amount + deltaAmount) : (oldTx.amount - deltaAmount);
      final oldSigned = _signedTxDelta(oldTx.txType, oldTx.amount);
      final newSigned = _signedTxDelta(oldTx.txType, newAmount);
      final now = DateTime.now();

      final existingNote = oldTx.notes?.trim() ?? '';
      final defaultTag = isIncrease
          ? '+Rs. ${deltaAmount.toStringAsFixed(0)}'
          : '-Rs. ${deltaAmount.toStringAsFixed(0)}';
      final tag = auditLabel?.trim() ?? defaultTag;
      final combinedNote = existingNote.isNotEmpty ? '$existingNote • $tag' : tag;

      await (update(businessContactLedgers)..where((tbl) => tbl.id.equals(ledger.id))).write(
        BusinessContactLedgersCompanion(
          currentBalance: Value(ledger.currentBalance + (newSigned - oldSigned)),
          lastTxDate: Value(now),
        ),
      );
      await (update(ledgerTransactions)..where((tbl) => tbl.id.equals(txId))).write(
        LedgerTransactionsCompanion(
          amount: Value(newAmount),
          notes: Value(combinedNote),
          createdAt: Value(now),
        ),
      );
    });
  }

  /// Marks all pending Udhaar/Supplier Bill entries for a contact settled in place and zeroes the ledger balance.
  Future<void> settleAllPendingForContact({
    required String businessId,
    required String contactId,
    String? settleNote,
  }) async {
    await transaction(() async {
      final ledger = await (select(businessContactLedgers)
            ..where((tbl) =>
                tbl.businessId.equals(businessId) & tbl.contactId.equals(contactId)))
          .getSingleOrNull();
      if (ledger == null) return;

      final txs = await (select(ledgerTransactions)
            ..where((tbl) =>
                tbl.ledgerId.equals(ledger.id) &
                (tbl.txType.equals('DEBIT') | tbl.txType.equals('SUPPLIER_BILL'))))
          .get();

      final now = DateTime.now();
      final suffix = settleNote?.trim() ?? 'Settled';
      for (final tx in txs) {
        final settledType = tx.txType == 'SUPPLIER_BILL' ? 'SETTLED_BILL' : 'SETTLED_DEBIT';
        final existingNote = tx.notes?.trim() ?? '';
        final combinedNote = existingNote.isNotEmpty ? '$existingNote • $suffix' : suffix;
        await (update(ledgerTransactions)..where((tbl) => tbl.id.equals(tx.id))).write(
          LedgerTransactionsCompanion(
            txType: Value(settledType),
            notes: Value(combinedNote),
            createdAt: Value(now),
          ),
        );
      }

      await (update(businessContactLedgers)..where((tbl) => tbl.id.equals(ledger.id))).write(
        BusinessContactLedgersCompanion(
          currentBalance: const Value(0.0),
          lastTxDate: Value(now),
        ),
      );

      await (update(hotelCustomerBills)
            ..where((tbl) =>
                tbl.businessId.equals(businessId) &
                tbl.customerId.equals(contactId) &
                tbl.paymentStatus.equals('unpaid_udhaar')))
          .write(
        HotelCustomerBillsCompanion(
          paymentStatus: const Value('paid_cash'),
          settledAt: Value(now),
        ),
      );
    });
  }

  /// Updates a Khata transaction's amount and/or notes, adjusting the contact ledger balance atomically.
  Future<void> updateLedgerTransaction({
    required String txId,
    required double newAmount,
    String? newNotes,
  }) async {
    if (newAmount <= 0) return;
    await transaction(() async {
      final oldTx =
          await (select(ledgerTransactions)..where((tbl) => tbl.id.equals(txId))).getSingle();
      final ledger = await (select(businessContactLedgers)
            ..where((tbl) => tbl.id.equals(oldTx.ledgerId)))
          .getSingle();

      final oldSigned = _signedTxDelta(oldTx.txType, oldTx.amount);
      final newSigned = _signedTxDelta(oldTx.txType, newAmount);
      final balanceDiff = newSigned - oldSigned;

      await (update(businessContactLedgers)..where((tbl) => tbl.id.equals(ledger.id))).write(
        BusinessContactLedgersCompanion(
          currentBalance: Value(ledger.currentBalance + balanceDiff),
          lastTxDate: Value(DateTime.now()),
        ),
      );

      final cleanedNote = newNotes?.trim();
      await (update(ledgerTransactions)..where((tbl) => tbl.id.equals(txId))).write(
        LedgerTransactionsCompanion(
          amount: Value(newAmount),
          notes: Value(cleanedNote != null && cleanedNote.isNotEmpty ? cleanedNote : null),
        ),
      );
    });
  }

  /// Deletes a Khata transaction and reverses its effect on the contact's ledger balance atomically.
  Future<void> deleteLedgerTransaction(String txId) async {
    await transaction(() async {
      final oldTx =
          await (select(ledgerTransactions)..where((tbl) => tbl.id.equals(txId))).getSingle();
      final ledger = await (select(businessContactLedgers)
            ..where((tbl) => tbl.id.equals(oldTx.ledgerId)))
          .getSingle();

      final oldSigned = _signedTxDelta(oldTx.txType, oldTx.amount);

      await (update(businessContactLedgers)..where((tbl) => tbl.id.equals(ledger.id))).write(
        BusinessContactLedgersCompanion(
          currentBalance: Value(ledger.currentBalance - oldSigned),
        ),
      );

      await (delete(ledgerTransactions)..where((tbl) => tbl.id.equals(txId))).go();
    });
  }

  /// Updates an existing Contact's Name and/or Pakistan Phone number
  Future<void> updateContactInfo({
    required String contactId,
    required String name,
    String? phone,
  }) async {
    final cleanedPhone = phone?.trim();
    await (update(contacts)..where((tbl) => tbl.id.equals(contactId))).write(
      ContactsCompanion(
        name: Value(name.trim()),
        phone: Value(cleanedPhone != null && cleanedPhone.isNotEmpty ? cleanedPhone : null),
      ),
    );
  }

  Stream<List<LedgerTransactionEntry>> watchContactTransactions(
    String businessId,
    String contactId,
  ) {
    return (select(ledgerTransactions)
          ..where((tbl) =>
              tbl.businessId.equals(businessId) & tbl.contactId.equals(contactId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  /// Clears transaction records older than the last 2 months for a contact while keeping
  /// the last 2 months' records and live balance intact.
  Future<int> pruneContactTransactionsKeepingLast2Months({
    required String businessId,
    required String contactId,
    DateTime? now,
  }) async {
    final ref = now ?? DateTime.now();
    final cutoff2Months = DateTime(ref.year, ref.month - 2, ref.day, ref.hour, ref.minute);
    return (delete(ledgerTransactions)
          ..where((tbl) =>
              tbl.businessId.equals(businessId) &
              tbl.contactId.equals(contactId) &
              tbl.createdAt.isSmallerThanValue(cutoff2Months)))
        .go();
  }

  Future<Map<String, double>> getAllContactsConsolidatedBalances() async {
    final allLedgers = await select(businessContactLedgers).get();
    final Map<String, double> totals = {};
    for (final l in allLedgers) {
      totals[l.contactId] = (totals[l.contactId] ?? 0.0) + l.currentBalance;
    }
    return totals;
  }

  // ==========================================
  // LIVE MULTI-KAROBAR PORTFOLIO ANALYTICS
  // ==========================================

  Future<Map<String, dynamic>> getLivePortfolioMetrics() async {
    final now = DateTime.now();
    final dateStr = now.toIso8601String().substring(0, 10);

    final allBusinesses =
        await (select(businesses)..where((tbl) => tbl.isActive.equals(true))).get();
    final todaySnapshots =
        await (select(businessDailyPnl)..where((tbl) => tbl.date.equals(dateStr))).get();
    final snapshotByBiz = {for (final s in todaySnapshots) s.businessId: s};

    double totalSales = 0.0;
    double totalGrossProfit = 0.0;
    double totalExpenses = 0.0;
    double totalNetProfit = 0.0;
    double totalRealizedCash = 0.0;
    final List<Map<String, dynamic>> branchSummaries = [];

    for (final biz in allBusinesses) {
      Map<String, double>? contributed;
      for (final entry in _portfolioContributors) {
        if (entry.matcher(biz.businessType)) {
          contributed = await entry.calculator(biz.id);
          break;
        }
      }

      final snap = snapshotByBiz[biz.id];
      final sales = contributed?['sales'] ?? snap?.totalSales ?? 0.0;
      final gross = contributed?['grossProfit'] ?? snap?.grossProfit ?? 0.0;
      final expenses = contributed?['expenses'] ??
          ((snap?.dailyExpenses ?? 0.0) +
              (snap?.rentReserve ?? 0.0) +
              (snap?.electricityReserve ?? 0.0));
      final net = contributed?['netProfit'] ?? snap?.netProfit ?? (gross - expenses);
      final realized = contributed?['realizedCashProfit'] ?? net;

      totalSales += sales;
      totalGrossProfit += gross;
      totalExpenses += expenses;
      totalNetProfit += net;
      totalRealizedCash += realized;

      branchSummaries.add({
        'business': biz,
        'sales': sales,
        'grossProfit': gross,
        'expenses': expenses,
        'netProfit': net,
        'realizedCashProfit': realized,
      });
    }

    return {
      'totalSales': totalSales,
      'totalGrossProfit': totalGrossProfit,
      'totalExpenses': totalExpenses,
      'totalNetProfit': totalNetProfit,
      'totalRealizedCash': totalRealizedCash,
      'branches': branchSummaries,
    };
  }

  /// Live daily P&L calculator registered by `ChaiHotelProvider`.
  Future<Map<String, double>> computeChaiLivePortfolioMetrics(String businessId) async {
    final now = DateTime.now();
    bool isToday(DateTime dt) =>
        dt.year == now.year && dt.month == now.month && dt.day == now.day;

    final bills = (await (select(hotelCustomerBills)
              ..where((tbl) => tbl.businessId.equals(businessId)))
            .get())
        .where((b) => isToday(b.createdAt));
    final rotis = (await (select(outsourcedRotiLedger)
              ..where((tbl) => tbl.businessId.equals(businessId)))
            .get())
        .where((r) => isToday(r.date));
    final exps = (await (select(hotelOperatingExpenses)
              ..where((tbl) => tbl.businessId.equals(businessId)))
            .get())
        .where((e) => isToday(e.date));

    double bookedRevenue = 0.0;
    double directCosts = 0.0;
    double realizedRevenue = 0.0;
    double realizedDirectCosts = 0.0;

    for (final b in bills) {
      if (b.paymentStatus == 'open_tab') continue;
      bookedRevenue += b.netAmount;
      directCosts += b.totalCost;
      if (b.paymentStatus != 'unpaid_udhaar') {
        realizedRevenue += b.netAmount;
        realizedDirectCosts += b.totalCost;
      }
    }

    double rotiCost = 0.0;
    double rotiCashPaid = 0.0;
    for (final r in rotis) {
      rotiCost += r.totalPayable;
      if (r.isPaid) rotiCashPaid += r.totalPayable;
    }

    double totalOpEx = 0.0;
    double cashOpEx = 0.0;
    for (final e in exps) {
      totalOpEx += e.amount;
      if (e.paymentMode == 'cash') cashOpEx += e.amount;
    }

    final gross = bookedRevenue - (directCosts + rotiCost);
    final net = gross - totalOpEx;
    final realized = (realizedRevenue - realizedDirectCosts) - (rotiCashPaid + cashOpEx);

    return {
      'sales': bookedRevenue,
      'grossProfit': gross,
      'expenses': totalOpEx,
      'netProfit': net,
      'realizedCashProfit': realized,
    };
  }

  /// Fetch all itemized customer bills and line items linked to a Khata contact for monthly statements
  Future<Map<String, List<HotelCustomerBillItemEntry>>> getBillItemsMapForCustomerBills(
    List<HotelCustomerBillEntry> bills,
  ) async {
    if (bills.isEmpty) return {};
    final ids = bills.map((b) => b.id).toList();
    final items = await (select(hotelCustomerBillItems)..where((tbl) => tbl.billId.isIn(ids))).get();
    final grouped = <String, List<HotelCustomerBillItemEntry>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.billId, () => []).add(item);
    }
    return grouped;
  }
}
