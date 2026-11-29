import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';

/// Item in the active customer order cart
class OrderCartItem {
  final ChaiMenuItemEntry menuItem;
  int quantity;

  OrderCartItem({
    required this.menuItem,
    this.quantity = 1,
  });

  double get lineTotal => quantity * menuItem.salePrice;
  double get lineCost => quantity * menuItem.vendorCostPrice;
  double get lineProfit => lineTotal - lineCost;
}

/// ViewModel for Chai Hotel & Dhaba operations
class ChaiHotelProvider extends ChangeNotifier {
  final AppDatabase _db;
  String? _businessId;

  // Stream Subscriptions (strictly cancelled in dispose to prevent memory leaks)
  StreamSubscription<List<ChaiMenuItemEntry>>? _menuSub;
  StreamSubscription<List<MilkLedgerEntry>>? _milkSub;
  StreamSubscription<List<OutsourcedRotiEntry>>? _rotiSub;
  StreamSubscription<List<HotelCustomerBillEntry>>? _billsSub;
  StreamSubscription<List<HotelStaffEntry>>? _staffSub;
  StreamSubscription<List<RawMaterialEntry>>? _rawSub;
  StreamSubscription<List<StockAuditLogEntry>>? _auditSub;
  StreamSubscription<List<HotelOperatingExpenseEntry>>? _expSub;
  StreamSubscription<List<HotelFixedAssetEntry>>? _assetsSub;

  List<ChaiMenuItemEntry> _menuItems = [];
  List<MilkLedgerEntry> _milkEntries = [];
  List<OutsourcedRotiEntry> _rotiEntries = [];
  List<HotelCustomerBillEntry> _todayBills = [];
  List<HotelStaffEntry> _staff = [];
  List<RawMaterialEntry> _rawMaterials = [];
  List<StockAuditLogEntry> _auditLogs = [];
  List<HotelOperatingExpenseEntry> _operatingExpenses = [];
  List<HotelFixedAssetEntry> _fixedAssets = [];

  String _selectedCategory = 'all';
  final Map<String, OrderCartItem> _cart = {};

  ChaiHotelProvider(this._db);

  // Getters
  String? get businessId => _businessId;
  List<ChaiMenuItemEntry> get menuItems {
    if (_selectedCategory == 'all') return _menuItems;
    return _menuItems.where((i) => i.category == _selectedCategory).toList();
  }
  List<MilkLedgerEntry> get milkEntries => _milkEntries;
  List<OutsourcedRotiEntry> get rotiEntries => _rotiEntries;
  List<HotelCustomerBillEntry> get todayBills => _todayBills;
  List<HotelStaffEntry> get staff => _staff;
  List<RawMaterialEntry> get rawMaterials => _rawMaterials;
  List<StockAuditLogEntry> get auditLogs => _auditLogs;
  List<HotelOperatingExpenseEntry> get operatingExpenses => _operatingExpenses;
  List<HotelFixedAssetEntry> get fixedAssets => _fixedAssets;
  String get selectedCategory => _selectedCategory;
  Map<String, OrderCartItem> get cart => _cart;

  /// Latest milk entry for today
  MilkLedgerEntry? get latestMilkEntry => _milkEntries.isNotEmpty ? _milkEntries.first : null;

  /// Total pending payable money to external Roti Wala
  double get totalUnpaidRotiPayable {
    double total = 0.0;
    for (final e in _rotiEntries) {
      if (!e.isPaid) total += e.totalPayable;
    }
    return total;
  }

  /// Total rotis fetched today
  int get todayRotisFetched {
    int count = 0;
    for (final e in _rotiEntries) {
      count += e.tokensFetched;
    }
    return count;
  }

  /// Active cart total
  double get cartTotal {
    double total = 0.0;
    for (final item in _cart.values) {
      total += item.lineTotal;
    }
    return total;
  }

  /// Active cart total items count
  int get cartItemCount {
    int count = 0;
    for (final item in _cart.values) {
      count += item.quantity;
    }
    return count;
  }

  /// Initialize and bind reactive streams for a given Chai Hotel
  void init(String businessId) {
    if (_businessId == businessId) return;
    _businessId = businessId;

    _disposeSubscriptions();

    _menuSub = _db.watchChaiMenuItems(businessId).listen((items) {
      _menuItems = items;
      notifyListeners();
    });

    _milkSub = _db.watchMilkLedger(businessId).listen((entries) {
      _milkEntries = entries;
      notifyListeners();
    });

    _rotiSub = _db.watchOutsourcedRotiLedger(businessId).listen((rotis) {
      _rotiEntries = rotis;
      notifyListeners();
    });

    _billsSub = _db.watchCustomerBills(businessId).listen((bills) {
      _todayBills = bills;
      notifyListeners();
    });

    _staffSub = _db.watchHotelStaff(businessId).listen((staffList) {
      _staff = staffList;
      notifyListeners();
    });

    _rawSub = _db.watchRawMaterials(businessId).listen((materials) {
      _rawMaterials = materials;
      notifyListeners();
    });

    _auditSub = _db.watchStockAuditLogs(businessId).listen((logs) {
      _auditLogs = logs;
      notifyListeners();
    });

    _expSub = _db.watchOperatingExpenses(businessId).listen((expenses) {
      _operatingExpenses = expenses;
      notifyListeners();
    });

    _assetsSub = _db.watchFixedAssets(businessId).listen((assets) {
      _fixedAssets = assets;
      notifyListeners();
    });
  }

  // ==========================================
  // LIVE COMPUTED BUSINESS STATS (DYNAMIC SQLITE)
  // ==========================================

  /// Sum of all sales recorded today
  double get todaySales {
    final now = DateTime.now();
    return _todayBills
        .where((b) => b.createdAt.year == now.year && b.createdAt.month == now.month && b.createdAt.day == now.day)
        .fold(0.0, (sum, b) => sum + b.totalAmount);
  }

  /// Sum of today's gross profit
  double get todayGrossProfit {
    final now = DateTime.now();
    return _todayBills
        .where((b) => b.createdAt.year == now.year && b.createdAt.month == now.month && b.createdAt.day == now.day)
        .fold(0.0, (sum, b) => sum + b.grossProfit);
  }

  /// Cash collected from paid bills today
  double get todayCashSales {
    final now = DateTime.now();
    return _todayBills
        .where((b) => b.createdAt.year == now.year && b.createdAt.month == now.month && b.createdAt.day == now.day && b.paymentStatus == 'paid_cash')
        .fold(0.0, (sum, b) => sum + b.totalAmount);
  }

  /// Total customer unpaid Udhaar balance
  double get totalUdhaarOutstanding {
    return _todayBills
        .where((b) => b.paymentStatus == 'unpaid_udhaar')
        .fold(0.0, (sum, b) => sum + b.totalAmount);
  }

  /// Total petty expenses logged today
  double get todayExpensesTotal {
    final now = DateTime.now();
    return _operatingExpenses
        .where((e) => e.date.year == now.year && e.date.month == now.month && e.date.day == now.day)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Add custom item to the menu catalog dynamically
  Future<void> addMenuItem({
    required String name,
    required String urduName,
    required String category,
    required double salePrice,
    required double vendorCostPrice,
    String? vendorName,
  }) async {
    if (_businessId == null) return;
    const uuid = Uuid();
    await _db.into(_db.chaiMenuItems).insert(
      ChaiMenuItemsCompanion.insert(
        id: 'item_${uuid.v4().substring(0, 8)}',
        businessId: _businessId!,
        name: name,
        urduName: urduName,
        category: category,
        itemType: category == 'outsourced_vendor' ? 'outsourced_vendor' : 'manufactured',
        salePrice: salePrice,
        vendorCostPrice: Value(vendorCostPrice),
        vendorName: Value(vendorName),
        createdAt: Value(DateTime.now()),
      ),
    );
  }

  /// Delete a menu item dynamically
  Future<void> deleteMenuItem(String itemId) async {
    await (_db.delete(_db.chaiMenuItems)..where((tbl) => tbl.id.equals(itemId))).go();
  }

  /// Seed standard starter menu items for this business
  Future<void> loadStarterMenu() async {
    if (_businessId == null) return;
    await _db.seedStarterChaiMenu(_businessId!);
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // Cart Operations
  void addToCart(ChaiMenuItemEntry item) {
    if (_cart.containsKey(item.id)) {
      _cart[item.id]!.quantity += 1;
    } else {
      _cart[item.id] = OrderCartItem(menuItem: item, quantity: 1);
    }
    notifyListeners();
  }

  void decrementFromCart(ChaiMenuItemEntry item) {
    if (_cart.containsKey(item.id)) {
      if (_cart[item.id]!.quantity > 1) {
        _cart[item.id]!.quantity -= 1;
      } else {
        _cart.remove(item.id);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  /// 1-Tap Walk-in / Dine-in Bill Checkout
  Future<void> checkoutBill({
    String paymentStatus = 'paid_cash',
    String? customerId,
    String tableOrToken = 'Counter',
  }) async {
    if (_cart.isEmpty || _businessId == null) return;

    const uuid = Uuid();
    final billId = uuid.v4();
    final billNumber = 'BILL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    double grossTotal = 0.0;
    double totalCost = 0.0;

    int outsourcedRotiCount = 0;
    double outsourcedUnitRate = 20.0;
    String? rotiVendorName;

    final cartList = _cart.values.toList();
    for (final cartItem in cartList) {
      grossTotal += cartItem.lineTotal;
      totalCost += cartItem.lineCost;

      // Check if this item is outsourced roti
      if (cartItem.menuItem.category == 'outsourced_vendor') {
        outsourcedRotiCount += cartItem.quantity;
        outsourcedUnitRate = cartItem.menuItem.vendorCostPrice > 0 ? cartItem.menuItem.vendorCostPrice : 20.0;
        rotiVendorName = cartItem.menuItem.vendorName ?? 'مدینہ تندور والا';
      }
    }

    final grossProfit = grossTotal - totalCost;

    // 1. Insert Customer Bill
    await _db.into(_db.hotelCustomerBills).insert(
      HotelCustomerBillsCompanion.insert(
        id: billId,
        businessId: _businessId!,
        billNumber: billNumber,
        customerId: Value(customerId),
        tableOrToken: Value(tableOrToken),
        totalAmount: grossTotal,
        netAmount: grossTotal,
        totalCost: Value(totalCost),
        grossProfit: Value(grossProfit),
        paymentStatus: paymentStatus,
        createdAt: Value(DateTime.now()),
        settledAt: Value(paymentStatus != 'unpaid_udhaar' ? DateTime.now() : null),
      ),
    );

    // 2. Insert Bill Items
    for (final cartItem in cartList) {
      await _db.into(_db.hotelCustomerBillItems).insert(
        HotelCustomerBillItemsCompanion.insert(
          id: uuid.v4(),
          billId: billId,
          menuItemId: cartItem.menuItem.id,
          itemNameSnapshot: cartItem.menuItem.urduName,
          quantity: cartItem.quantity,
          unitPrice: cartItem.menuItem.salePrice,
          unitCostSnapshot: cartItem.menuItem.vendorCostPrice,
          lineTotal: cartItem.lineTotal,
          lineCost: cartItem.lineCost,
          lineProfit: cartItem.lineProfit,
        ),
      );
    }

    // 3. If outsourced rotis ordered, accumulate into OutsourcedRotiLedger
    if (outsourcedRotiCount > 0) {
      await _db.into(_db.outsourcedRotiLedger).insert(
        OutsourcedRotiLedgerCompanion.insert(
          id: uuid.v4(),
          businessId: _businessId!,
          vendorId: const Value('cnt_madina_tandoor'),
          vendorName: rotiVendorName ?? 'مدینہ تندور والا',
          itemName: const Value('تندوری روٹی'),
          date: DateTime.now(),
          tokensFetched: outsourcedRotiCount,
          unitRate: outsourcedUnitRate,
          totalPayable: outsourcedRotiCount * outsourcedUnitRate,
          isPaid: const Value(false),
        ),
      );
    }

    _cart.clear();
    notifyListeners();
  }

  /// Morning Milk Entry: "Doodh Aya"
  Future<void> recordMorningMilk(double liters, double totalCost) async {
    if (_businessId == null) return;
    await _db.recordMorningMilk(
      businessId: _businessId!,
      liters: liters,
      totalCost: totalCost,
    );
  }

  /// Evening Milk Entry: "Doodh Bacha"
  Future<void> recordEveningMilk(String entryId, double leftoverLiters) async {
    await _db.recordEveningMilk(
      entryId: entryId,
      leftoverLiters: leftoverLiters,
    );
  }

  /// 1-Tap Payout Settlement: "Roti Wale Ko Ada Kiya"
  Future<void> markRotiPaid(String entryId) async {
    await _db.markOutsourcedRotiPaid(entryId);
  }

  /// Perform Physical Count Audit with Automatic Ground Truth Calibration
  Future<StockAuditLogEntry?> auditStock({
    required String materialId,
    required double actualPhysicalCount,
    required String auditedBy,
  }) async {
    if (_businessId == null) return null;
    return await _db.performPhysicalStockAudit(
      businessId: _businessId!,
      materialId: materialId,
      actualPhysicalStock: actualPhysicalCount,
      auditedBy: auditedBy,
    );
  }

  /// Record Operating Expense (Electricity, Gas, Rent, Water, Consumables)
  Future<void> recordExpense({
    required String category,
    required String urduTitle,
    required double amount,
    String paymentMode = 'cash',
    String? notes,
  }) async {
    if (_businessId == null) return;
    await _db.recordOperatingExpense(
      businessId: _businessId!,
      category: category,
      urduTitle: urduTitle,
      amount: amount,
      paymentMode: paymentMode,
      notes: notes,
    );
  }

  /// Record Asset Damage / Breakage (*Toot-Phoot*) or Welding
  Future<void> recordAssetDamage({
    required String assetId,
    required String lossType,
    required int damagedCount,
    required double expenseAmount,
    String? notes,
  }) async {
    if (_businessId == null) return;
    await _db.recordAssetLoss(
      businessId: _businessId!,
      assetId: assetId,
      lossType: lossType,
      itemsDamagedCount: damagedCount,
      expenseAmount: expenseAmount,
      notes: notes,
    );
  }

  /// Record Staff Daily Attendance
  Future<void> recordStaffAttendance({
    required String staffId,
    required String status,
    String? notes,
  }) async {
    if (_businessId == null) return;
    await _db.recordStaffAttendance(
      businessId: _businessId!,
      staffId: staffId,
      status: status,
      notes: notes,
    );
  }

  /// Record Staff Advance Loan (*Peshgi*)
  Future<void> recordStaffAdvance({
    required String staffId,
    required double amount,
    String? reason,
  }) async {
    if (_businessId == null) return;
    await _db.recordStaffAdvance(
      businessId: _businessId!,
      staffId: staffId,
      amount: amount,
      reason: reason,
    );
  }

  /// Get Staff Salary Settlement: (Days * Wage) - Peshgi Deductions
  Future<Map<String, double>> getStaffSettlement(String staffId) async {
    return await _db.calculateStaffSettlement(staffId);
  }

  /// Perform Galla Bandi Cash Drawer Reconciliation
  Future<DailyGallaBandiEntry?> reconcileGalla({
    required double morningOpeningCash,
    required double physicalCashCounted,
    String? notes,
  }) async {
    if (_businessId == null) return null;
    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    return await _db.reconcileDailyGalla(
      businessId: _businessId!,
      dateStr: dateStr,
      morningOpeningCash: morningOpeningCash,
      physicalCashCounted: physicalCashCounted,
      notes: notes,
    );
  }

  /// Calculate Dual-Track P&L (Booked Accrual vs Realized Cash)
  Future<Map<String, double>> getDualTrackPnl({String? dateStr}) async {
    if (_businessId == null) return {};
    final date = dateStr ?? DateTime.now().toIso8601String().substring(0, 10);
    return await _db.getDualTrackPnl(_businessId!, date);
  }

  void _disposeSubscriptions() {
    _menuSub?.cancel();
    _milkSub?.cancel();
    _rotiSub?.cancel();
    _billsSub?.cancel();
    _staffSub?.cancel();
    _rawSub?.cancel();
    _auditSub?.cancel();
    _expSub?.cancel();
    _assetsSub?.cancel();
  }

  @override
  void dispose() {
    _disposeSubscriptions();
    super.dispose();
  }
}
