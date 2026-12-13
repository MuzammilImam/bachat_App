import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/localization/app_language_provider.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/bilingual_translator.dart';
import '../domain/inflation_analyzer.dart';

/// Editable draft line item for updating an existing order (add / +/- qty / remove)
class EditableOrderLine {
  final String menuItemId;
  final String itemName;
  final double unitPrice;
  final double unitCost;
  int quantity;

  EditableOrderLine({
    required this.menuItemId,
    required this.itemName,
    required this.unitPrice,
    required this.unitCost,
    required this.quantity,
  });

  double get lineTotal => quantity * unitPrice;
  double get lineCost => quantity * unitCost;
  double get lineProfit => lineTotal - lineCost;
}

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

class SmartBuySuggestion {
  final RawMaterialEntry material;
  final double suggestedQty;
  final double estimatedCash;

  const SmartBuySuggestion({
    required this.material,
    required this.suggestedQty,
    required this.estimatedCash,
  });
}

class ProductMarginStat {
  final String itemName;
  final int qtySold;
  final double revenue;
  final double profit;
  double get marginPct => revenue > 0 ? (profit / revenue) * 100.0 : 0.0;

  const ProductMarginStat({
    required this.itemName,
    required this.qtySold,
    required this.revenue,
    required this.profit,
  });
}

class KhataAccountView {
  final ContactEntry contact;
  final BusinessContactLedgerEntry ledger;
  final double consolidatedBalance;
  final int daysSinceLastTx;
  final bool isOverdue20Days;
  final bool isDormantRisk;

  const KhataAccountView({
    required this.contact,
    required this.ledger,
    required this.consolidatedBalance,
    required this.daysSinceLastTx,
    required this.isOverdue20Days,
    required this.isDormantRisk,
  });
}

/// Consolidated Monthly Khata Statement & Shareable Text (§10.2 & §15.6)
class MonthlyStatementReport {
  final int year;
  final int month;
  final double openingBalance;
  final double monthBilled;
  final double monthPaid;
  final double closingBalance;
  final List<LedgerTransactionEntry> monthTransactions;
  final List<HotelCustomerBillEntry> monthBills;
  final String formattedText;

  const MonthlyStatementReport({
    required this.year,
    required this.month,
    required this.openingBalance,
    required this.monthBilled,
    required this.monthPaid,
    required this.closingBalance,
    required this.monthTransactions,
    required this.monthBills,
    required this.formattedText,
  });
}

/// Synchronous salary breakdown summary per employee (attendance units + advances + net due)
class StaffSalaryBreakdown {
  final double totalDaysWorked;
  final int presentDays;
  final int halfDays;
  final int paidLeaveDays;
  final int absentDays;
  final double grossEarned;
  final double pendingPeshgi;
  final double netPayable;

  const StaffSalaryBreakdown({
    required this.totalDaysWorked,
    required this.presentDays,
    required this.halfDays,
    required this.paidLeaveDays,
    required this.absentDays,
    required this.grossEarned,
    required this.pendingPeshgi,
    required this.netPayable,
  });
}

/// Dynamic Category definition for Kitchen Ingredients & Daily Cost Calculation
class IngredientCategoryMeta {
  final String id;
  final String name;
  final String urduName;
  final bool isCustom;

  const IngredientCategoryMeta({
    required this.id,
    required this.name,
    required this.urduName,
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'urduName': urduName,
        'isCustom': isCustom,
      };

  factory IngredientCategoryMeta.fromJson(Map<String, dynamic> json) => IngredientCategoryMeta(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        urduName: json['urduName']?.toString() ?? '',
        isCustom: json['isCustom'] == true,
      );
}

/// Milk-style Daily In/Left/Spoiled/Consumed Ledger Record for ANY Kitchen Ingredient
class IngredientDailyRecord {
  final String materialId;
  final double morningInQty;
  final double morningInCost;
  final double eveningLeftQty;
  final double spoiledQty;
  final double spoilageLossAmount;
  final double consumedQty;
  final double actualConsumedCost;
  final bool hasEveningClosing;

  const IngredientDailyRecord({
    required this.materialId,
    required this.morningInQty,
    required this.morningInCost,
    this.eveningLeftQty = 0.0,
    this.spoiledQty = 0.0,
    this.spoilageLossAmount = 0.0,
    this.consumedQty = 0.0,
    this.actualConsumedCost = 0.0,
    this.hasEveningClosing = false,
  });

  double get ratePerUnit => morningInQty > 0 ? (morningInCost / morningInQty) : 0.0;

  Map<String, dynamic> toJson() => {
        'materialId': materialId,
        'morningInQty': morningInQty,
        'morningInCost': morningInCost,
        'eveningLeftQty': eveningLeftQty,
        'spoiledQty': spoiledQty,
        'spoilageLossAmount': spoilageLossAmount,
        'consumedQty': consumedQty,
        'actualConsumedCost': actualConsumedCost,
        'hasEveningClosing': hasEveningClosing,
      };

  factory IngredientDailyRecord.fromJson(Map<String, dynamic> json) => IngredientDailyRecord(
        materialId: json['materialId']?.toString() ?? '',
        morningInQty: (json['morningInQty'] as num?)?.toDouble() ?? 0.0,
        morningInCost: (json['morningInCost'] as num?)?.toDouble() ?? 0.0,
        eveningLeftQty: (json['eveningLeftQty'] as num?)?.toDouble() ?? 0.0,
        spoiledQty: (json['spoiledQty'] as num?)?.toDouble() ?? 0.0,
        spoilageLossAmount: (json['spoilageLossAmount'] as num?)?.toDouble() ?? 0.0,
        consumedQty: (json['consumedQty'] as num?)?.toDouble() ?? 0.0,
        actualConsumedCost: (json['actualConsumedCost'] as num?)?.toDouble() ?? 0.0,
        hasEveningClosing: json['hasEveningClosing'] == true,
      );
}

/// ViewModel for Chai Hotel & Dhaba operations (100% Dynamic & Spec-Compliant)
class ChaiHotelProvider extends ChangeNotifier {
  final AppDatabase _db;
  String? _businessId;

  StreamSubscription<List<ChaiMenuItemEntry>>? _menuSub;
  StreamSubscription<List<MilkLedgerEntry>>? _milkSub;
  StreamSubscription<List<OutsourcedRotiEntry>>? _rotiSub;
  StreamSubscription<List<HotelCustomerBillEntry>>? _billsSub;
  StreamSubscription<List<HotelCustomerBillItemEntry>>? _billItemsSub;
  StreamSubscription<List<HotelStaffEntry>>? _staffSub;
  StreamSubscription<List<HotelStaffAttendanceEntry>>? _staffAttendanceSub;
  StreamSubscription<List<HotelStaffAdvanceEntry>>? _staffAdvancesSub;
  StreamSubscription<List<RawMaterialEntry>>? _rawSub;
  StreamSubscription<List<StockAuditLogEntry>>? _auditSub;
  StreamSubscription<List<PriceHistoryEntry>>? _priceHistSub;
  StreamSubscription<List<HotelOperatingExpenseEntry>>? _expSub;
  StreamSubscription<List<HotelFixedAssetEntry>>? _assetsSub;
  StreamSubscription<DailyGallaBandiEntry?>? _gallaSub;
  StreamSubscription<List<AssetLossLogEntry>>? _assetLossSub;
  StreamSubscription<List<ContactEntry>>? _contactsSub;
  StreamSubscription<List<BusinessContactLedgerEntry>>? _ledgersSub;

  List<ChaiMenuItemEntry> _menuItems = [];
  List<MilkLedgerEntry> _milkEntries = [];
  List<OutsourcedRotiEntry> _rotiEntries = [];
  List<HotelCustomerBillEntry> _todayBills = [];
  List<HotelCustomerBillItemEntry> _allBillItems = [];
  List<HotelStaffEntry> _staff = [];
  List<HotelStaffAttendanceEntry> _staffAttendance = [];
  List<HotelStaffAdvanceEntry> _staffAdvances = [];
  bool _autoPresentAttendanceEnabled = true;
  List<RawMaterialEntry> _rawMaterials = [];
  List<StockAuditLogEntry> _auditLogs = [];
  List<PriceHistoryEntry> _priceHistory = [];
  List<HotelOperatingExpenseEntry> _operatingExpenses = [];
  List<HotelFixedAssetEntry> _fixedAssets = [];
  List<AssetLossLogEntry> _assetLossLogs = [];
  DailyGallaBandiEntry? _todayGalla;
  List<ContactEntry> _contacts = [];
  List<BusinessContactLedgerEntry> _shopLedgers = [];
  Map<String, double> _consolidatedBalances = {};
  int _counterCupsPoured = 0;
  int? _totalTables;

  // Optional Advanced Recipe Settings (§3.3 — tucked in Drawer, zero-math defaults active)
  static const double defaultMilkMlPerCup = 150.0;
  static const double defaultPattiGramsPerCup = 4.0;
  static const double defaultSugarGramsPerCup = 12.0;
  static const int defaultPateelaCupsBatch = 20;

  bool _hasCustomRecipe = false;
  double _milkMlPerCup = defaultMilkMlPerCup;
  double _pattiGramsPerCup = defaultPattiGramsPerCup;
  double _sugarGramsPerCup = defaultSugarGramsPerCup;
  int _pateelaCupsBatch = defaultPateelaCupsBatch;

  // Dynamic Ingredient Categories & Material->Category Mapping (persisted per business)
  static const List<IngredientCategoryMeta> defaultIngredientCategories = [
    IngredientCategoryMeta(id: 'paratha', name: 'Paratha (Atta & Oil)', urduName: 'پراٹھا (آٹا و آئل)'),
    IngredientCategoryMeta(id: 'tea_making', name: 'Tea & Sugar', urduName: 'چائے سامان'),
    IngredientCategoryMeta(id: 'salan_kitchen', name: 'Kitchen & Salan', urduName: 'سالن و کچن'),
  ];
  List<IngredientCategoryMeta> _customIngredientCategories = [];
  Map<String, String> _materialCategoryMap = {};
  Map<String, IngredientDailyRecord> _ingredientDailyRecords = {};
  Set<String> _archivedMaterialIds = {};
  Set<String> _archivedCategoryIds = {};
  Map<String, int> _materialPackSizes = {};

  final Set<String> _selectedCategories = <String>{};
  String _searchQuery = '';
  bool _showUnavailable = false;
  bool _outsourcedRotiEnabled = false;
  HotelCustomerBillEntry? _targetOrder;
  final Map<String, OrderCartItem> _cart = {};

  ChaiHotelProvider(this._db) {
    _db.registerPortfolioContributor(
      (type) => type.toUpperCase().contains('CHAI'),
      _db.computeChaiLivePortfolioMetrics,
    );
  }
  bool _isDisposed = false;

  // Getters
  String? get businessId => _businessId;
  Set<String> get selectedCategories => Set.unmodifiable(_selectedCategories);
  String get selectedCategory => _selectedCategories.isEmpty ? 'all' : _selectedCategories.first;
  bool isCategorySelected(String cat) => cat == 'all' ? _selectedCategories.isEmpty : _selectedCategories.contains(cat);
  String get searchQuery => _searchQuery;
  bool get showUnavailable => _showUnavailable;
  bool get outsourcedRotiEnabled => _outsourcedRotiEnabled;
  HotelCustomerBillEntry? get targetOrder => _targetOrder;
  Map<String, OrderCartItem> get cart => _cart;

  List<ChaiMenuItemEntry> get allMenuItems => List.unmodifiable(_menuItems);

  List<ChaiMenuItemEntry> get menuItems {
    Iterable<ChaiMenuItemEntry> filtered = _menuItems;
    if (!_showUnavailable) {
      filtered = filtered.where((i) => i.isActive);
    }
    if (!_outsourcedRotiEnabled) {
      filtered = filtered.where((i) => i.category != 'outsourced_vendor');
    }
    if (_selectedCategories.isNotEmpty) {
      filtered = filtered.where((i) {
        if (_selectedCategories.contains(i.category)) return true;
        if (_selectedCategories.contains('kitchen') && i.category == 'food') return true;
        return false;
      });
    }
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      filtered = filtered.where(
        (i) => i.name.toLowerCase().contains(q) || i.urduName.toLowerCase().contains(q),
      );
    }
    return filtered.toList();
  }

  List<MilkLedgerEntry> get milkEntries => _milkEntries;
  List<OutsourcedRotiEntry> get rotiEntries => _rotiEntries;
  List<HotelCustomerBillEntry> get todayBills => _todayBills;
  List<HotelStaffEntry> get staff => _staff;
  List<HotelStaffAttendanceEntry> get staffAttendance => _staffAttendance;
  List<HotelStaffAdvanceEntry> get staffAdvances => _staffAdvances;
  bool get autoPresentAttendanceEnabled => _autoPresentAttendanceEnabled;
  List<RawMaterialEntry> get allRawMaterialsIncludingArchived => _rawMaterials;
  List<RawMaterialEntry> get rawMaterials =>
      _rawMaterials.where((m) => !_archivedMaterialIds.contains(m.id)).toList();
  List<RawMaterialEntry> get archivedRawMaterials =>
      _rawMaterials.where((m) => _archivedMaterialIds.contains(m.id)).toList();

  bool isMaterialArchived(String materialId) => _archivedMaterialIds.contains(materialId);

  RawMaterialEntry? materialByIdAny(String materialId) {
    for (final m in _rawMaterials) {
      if (m.id == materialId) return m;
    }
    return null;
  }

  int packSizeForMaterial(String materialId, String unit) {
    final stored = _materialPackSizes[materialId];
    if (stored != null && stored > 0) return stored;
    final clean = unit.trim().toLowerCase();
    if (clean == 'dozen') return 12;
    if (clean == 'tray') return 30;
    if (clean == 'carton' || clean == 'crates' || clean == 'crate' || clean == 'peti') return 180;
    return 1;
  }
  List<StockAuditLogEntry> get auditLogs => _auditLogs;
  List<PriceHistoryEntry> get priceHistory => _priceHistory;
  List<HotelOperatingExpenseEntry> get operatingExpenses => _operatingExpenses;
  List<HotelFixedAssetEntry> get fixedAssets => _fixedAssets;
  List<AssetLossLogEntry> get assetLossLogs => _assetLossLogs;
  DailyGallaBandiEntry? get todayGalla => _todayGalla;
  int get counterCupsPoured => _counterCupsPoured;
  int? get totalTables => _totalTables;
  bool get hasConfiguredTotalTables => _totalTables != null && _totalTables! > 0;

  // Optional Advanced Recipe getters (§3.3)
  bool get hasCustomRecipe => _hasCustomRecipe;
  double get milkMlPerCup => _milkMlPerCup;
  double get pattiGramsPerCup => _pattiGramsPerCup;
  double get sugarGramsPerCup => _sugarGramsPerCup;
  int get pateelaCupsBatch => _pateelaCupsBatch;
  double get effectiveCupsPerLiter => _hasCustomRecipe && _milkMlPerCup > 0 ? (1000.0 / _milkMlPerCup) : 6.5;

  /// Synchronous 3-Way Production Reconciliation (§10.5): Milk Yield vs Counter Tally vs Billed Cups
  Map<String, int> get threeWayReconciliation {
    final now = DateTime.now();
    bool isToday(DateTime dt) =>
        dt.year == now.year && dt.month == now.month && dt.day == now.day;

    final milkYieldCups = _milkEntries
        .where((m) => isToday(m.entryDate))
        .fold<int>(
          0,
          (sum, m) => sum + (_hasCustomRecipe ? (m.consumedLiters * effectiveCupsPerLiter).round() : m.estimatedCups),
        );

    final closedTodayBillIds = _todayBills
        .where((b) => isToday(b.createdAt) && b.paymentStatus != 'open_tab')
        .map((b) => b.id)
        .toSet();

    final teaMenuIds = _menuItems
        .where((m) => m.category == 'tea')
        .map((m) => m.id)
        .toSet();

    int billedTeaCups = 0;
    for (final line in _allBillItems) {
      if (!closedTodayBillIds.contains(line.billId)) continue;
      final lower = line.itemNameSnapshot.toLowerCase();
      if (teaMenuIds.contains(line.menuItemId) ||
          lower.contains('chai') ||
          lower.contains('tea') ||
          line.itemNameSnapshot.contains('چائے')) {
        billedTeaCups += line.quantity;
      }
    }

    final baseline = _counterCupsPoured > 0 ? _counterCupsPoured : milkYieldCups;
    final unbilledGap = baseline - billedTeaCups;
    return {
      'milkYieldCups': milkYieldCups,
      'counterCupsPoured': _counterCupsPoured,
      'billedTeaCups': billedTeaCups,
      'unbilledGap': unbilledGap,
    };
  }

  /// 360° Customer & Supplier Khata merged with cross-shop balance & >45d Dormant Risk (§9 & §13)
  List<KhataAccountView> get khataAccounts {
    final contactById = {for (final c in _contacts) c.id: c};
    final now = DateTime.now();
    final List<KhataAccountView> views = [];

    for (final ledger in _shopLedgers) {
      final contact = contactById[ledger.contactId];
      if (contact == null) continue;
      final txDays = ledger.lastTxDate != null
          ? now.difference(ledger.lastTxDate!).inDays
          : 0;
      int oldestBillDays = 0;
      for (final b in _todayBills) {
        if (b.customerId == contact.id && b.paymentStatus == 'unpaid_udhaar') {
          final bDays = now.difference(b.createdAt).inDays;
          if (bDays > oldestBillDays) oldestBillDays = bDays;
        }
      }
      final effectiveDays = txDays > oldestBillDays ? txDays : oldestBillDays;
      final overdue20 = ledger.currentBalance > 0 && effectiveDays >= 20;
      final dormant = ledger.currentBalance.abs() > 0 && effectiveDays >= 45;
      views.add(
        KhataAccountView(
          contact: contact,
          ledger: ledger,
          consolidatedBalance: _consolidatedBalances[contact.id] ?? ledger.currentBalance,
          daysSinceLastTx: effectiveDays,
          isOverdue20Days: overdue20,
          isDormantRisk: dormant,
        ),
      );
    }

    views.sort((a, b) => b.ledger.currentBalance.abs().compareTo(a.ledger.currentBalance.abs()));
    return views;
  }

  int get overdue20UdhaarCount => customerKhataAccounts.where((v) => v.isOverdue20Days).length;

  List<KhataAccountView> get udhaarCustomersWithDue =>
      customerKhataAccounts.where((v) => v.ledger.currentBalance > 0).toList();

  List<KhataAccountView> get customerKhataAccounts => khataAccounts
      .where((v) => v.contact.contactType != 'DISTRIBUTOR')
      .toList();

  ContactEntry? getContactById(String? contactId) {
    if (contactId == null || contactId.isEmpty) return null;
    for (final c in _contacts) {
      if (c.id == contactId) return c;
    }
    return null;
  }

  List<KhataAccountView> get supplierKhataAccounts => khataAccounts
      .where((v) => v.contact.contactType == 'DISTRIBUTOR' || v.contact.contactType == 'BOTH')
      .toList();

  double get totalShopReceivables => khataAccounts
      .where((v) => v.ledger.currentBalance > 0)
      .fold<double>(0.0, (s, v) => s + v.ledger.currentBalance);

  double get totalShopPayables => khataAccounts
      .where((v) => v.ledger.currentBalance < 0)
      .fold<double>(0.0, (s, v) => s + v.ledger.currentBalance.abs());

  int get dormantKhataCount => khataAccounts.where((v) => v.isDormantRisk).length;

  MilkLedgerEntry? get latestMilkEntry => _milkEntries.isNotEmpty ? _milkEntries.first : null;

  List<HotelCustomerBillEntry> get openTableTabs =>
      _todayBills.where((b) => b.paymentStatus == 'open_tab').toList();

  /// Numeric-only Table ID validator: accepts digits 1..999 (max 3 digits, no letters),
  /// and validates against shop's configured `maxTables` when set (e.g. 30 blocks 100).
  static final RegExp validTableCodeRegex = RegExp(r'^[0-9]{1,3}$');

  static bool isValidTableCode(String rawCode, {int? maxTables}) {
    final trimmed = rawCode.trim();
    if (trimmed.isEmpty || trimmed.length > 3) return false;
    if (!validTableCodeRegex.hasMatch(trimmed)) return false;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 1) return false;
    if (maxTables != null && maxTables > 0 && parsed > maxTables) return false;
    return true;
  }

  /// True when a Dine-In Table currently has an uncompleted active (`open_tab`) order.
  bool isTableReserved(String tableIdentity) {
    final normalized = tableIdentity.trim().toLowerCase();
    if (normalized.isEmpty || normalized == 'counter' || normalized.startsWith('takeaway')) {
      return false;
    }
    return _todayBills.any(
      (b) => b.paymentStatus == 'open_tab' && b.tableOrToken.trim().toLowerCase() == normalized,
    );
  }

  double get totalUnpaidRotiPayable {
    double total = 0.0;
    for (final e in _rotiEntries) {
      if (!e.isPaid) total += e.totalPayable;
    }
    return total;
  }

  int get todayRotisFetched {
    int count = 0;
    for (final e in _rotiEntries) {
      count += e.tokensFetched;
    }
    return count;
  }

  double get cartTotal {
    double total = 0.0;
    for (final item in _cart.values) {
      total += item.lineTotal;
    }
    return total;
  }

  int get cartItemCount {
    int count = 0;
    for (final item in _cart.values) {
      count += item.quantity;
    }
    return count;
  }

  /// Low-stock raw materials & Smart Buy List (§5.4)
  List<RawMaterialEntry> get lowStockMaterials =>
      rawMaterials.where((m) => m.currentStock <= m.minThreshold).toList();

  List<SmartBuySuggestion> get smartBuyList {
    return lowStockMaterials.map((m) {
      final target = (m.minThreshold * 2.0) > 1.0 ? (m.minThreshold * 2.0) : 2.0;
      final needed = (target - m.currentStock).clamp(1.0, double.infinity);
      return SmartBuySuggestion(
        material: m,
        suggestedQty: needed,
        estimatedCash: needed * m.latestPurchasePrice,
      );
    }).toList();
  }

  /// Latest inflation % delta per material (§5.5)
  Map<String, PriceHistoryEntry> get latestPriceHistoryByMaterial {
    final map = <String, PriceHistoryEntry>{};
    for (final entry in _priceHistory) {
      map.putIfAbsent(entry.materialId, () => entry);
    }
    return map;
  }

  /// Computes 15d / 30d / 90d historical price delta for a material (§5.5).
  MaterialInflationWindow inflationWindowFor(RawMaterialEntry mat) =>
      InflationAnalyzer.computeWindow(material: mat, entriesDesc: _priceHistory);

  /// Computes Weighted Food Cost Inflation Index & beverage margin erosion alert (§5.5).
  ChaiInflationReport analyzeInflation({required bool isUrdu}) =>
      InflationAnalyzer.analyze(
        materials: rawMaterials,
        priceHistoryDesc: _priceHistory,
        menuItems: _menuItems,
        isUrdu: isUrdu,
      );

  /// Product Margin Leaderboard & Average Ticket (§10.4)
  List<ProductMarginStat> get productLeaderboard {
    final Map<String, List<HotelCustomerBillItemEntry>> grouped = {};
    for (final item in _allBillItems) {
      grouped.putIfAbsent(item.itemNameSnapshot, () => []).add(item);
    }
    final stats = grouped.entries.map((entry) {
      int qty = 0;
      double rev = 0.0;
      double prof = 0.0;
      for (final line in entry.value) {
        qty += line.quantity;
        rev += line.lineTotal;
        prof += line.lineProfit;
      }
      return ProductMarginStat(
        itemName: entry.key,
        qtySold: qty,
        revenue: rev,
        profit: prof,
      );
    }).toList();
    stats.sort((a, b) => b.profit.compareTo(a.profit));
    return stats;
  }

  double get avgTicketSize {
    final closed = _todayBills.where((b) => b.paymentStatus != 'open_tab').toList();
    if (closed.isEmpty) return 0.0;
    final sum = closed.fold<double>(0.0, (s, b) => s + b.netAmount);
    return sum / closed.length;
  }

  double get avgTicketProfit {
    final closed = _todayBills.where((b) => b.paymentStatus != 'open_tab').toList();
    if (closed.isEmpty) return 0.0;
    final sum = closed.fold<double>(0.0, (s, b) => s + b.grossProfit);
    return sum / closed.length;
  }

  /// Initialize and bind reactive streams for a given Chai Hotel
  void init(String businessId) {
    if (_businessId == businessId) return;
    _businessId = businessId;
    _cart.clear();
    _selectedCategories.clear();
    _searchQuery = '';
    _outsourcedRotiEnabled = false;
    _totalTables = null;
    _targetOrder = null;
    _customIngredientCategories = [];
    _materialCategoryMap = {};
    _ingredientDailyRecords = {};
    _archivedMaterialIds = {};
    _archivedCategoryIds = {};
    _materialPackSizes = {};

    _disposeSubscriptions();
    _loadRotiPreference(businessId);
    _loadAutoPresentPreference(businessId);
    _loadCounterTally(businessId);
    _loadTotalTables(businessId);
    _loadRecipeSettings(businessId);
    _loadIngredientCategories(businessId);
    _loadIngredientDailyRecords(businessId);
    _loadArchivedAndPackPrefs(businessId);

    _contactsSub = _db.watchContacts().listen((rows) {
      _contacts = rows;
      notifyListeners();
    });

    _ledgersSub = _db.watchShopLedgers(businessId).listen((ledgers) async {
      _shopLedgers = ledgers;
      notifyListeners();
      _consolidatedBalances = await _db.getAllContactsConsolidatedBalances();
      if (_isDisposed) return;
      notifyListeners();
    });

    _menuSub = _db.watchAllChaiMenuItems(businessId).listen((items) {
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

    _billItemsSub = _db.watchBillItemsForBusiness(businessId).listen((lines) {
      _allBillItems = lines;
      notifyListeners();
    });

    _staffSub = _db.watchHotelStaff(businessId).listen((staffList) {
      _staff = staffList;
      notifyListeners();
    });

    _staffAttendanceSub = _db.watchStaffAttendance(businessId).listen((entries) {
      _staffAttendance = entries;
      notifyListeners();
    });

    _staffAdvancesSub = _db.watchStaffAdvances(businessId).listen((entries) {
      _staffAdvances = entries;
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

    _priceHistSub = _db.watchRawMaterialPriceHistory(businessId).listen((hist) {
      _priceHistory = hist;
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

    _assetLossSub = _db.watchAssetLossLogs(businessId).listen((logs) {
      _assetLossLogs = logs;
      notifyListeners();
    });

    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    _gallaSub = _db.watchDailyGalla(businessId, todayStr).listen((galla) {
      _todayGalla = galla;
      notifyListeners();
    });
  }

  Future<void> _loadRotiPreference(String businessId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final val = prefs.getBool('roti_enabled_$businessId');
      if (val != null && _businessId == businessId) {
        _outsourcedRotiEnabled = val;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _loadTotalTables(String businessId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final val = prefs.getInt('chai_total_tables_$businessId');
      if (val != null && val > 0 && _businessId == businessId) {
        _totalTables = val;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setTotalTables(int count) async {
    if (_businessId == null || count < 1 || count > 999) return;
    _totalTables = count;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('chai_total_tables_${_businessId!}', count);
    } catch (_) {}
  }

  Future<void> setOutsourcedRotiEnabled(bool enabled) async {
    _outsourcedRotiEnabled = enabled;
    if (!enabled) {
      _selectedCategories.remove('outsourced_vendor');
    }
    notifyListeners();
    if (_businessId != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('roti_enabled_${_businessId!}', enabled);
      } catch (_) {}
    }
  }

  Future<void> _loadAutoPresentPreference(String businessId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final val = prefs.getBool('staff_auto_present_$businessId') ?? true;
      if (_isDisposed || _businessId != businessId) return;
      _autoPresentAttendanceEnabled = val;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setAutoPresentAttendanceEnabled(bool enabled) async {
    _autoPresentAttendanceEnabled = enabled;
    notifyListeners();
    if (_businessId != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('staff_auto_present_${_businessId!}', enabled);
      } catch (_) {}
    }
  }

  // ==========================================
  // LIVE COMPUTED STATS (DYNAMIC SQLITE)
  // ==========================================

  List<HotelCustomerBillEntry> get filteredTodayBills {
    final now = DateTime.now();
    return _todayBills
        .where((b) =>
            b.createdAt.year == now.year &&
            b.createdAt.month == now.month &&
            b.createdAt.day == now.day &&
            b.paymentStatus != 'open_tab')
        .toList();
  }

  List<HotelOperatingExpenseEntry> get filteredTodayExpenses {
    final now = DateTime.now();
    return _operatingExpenses
        .where((e) => e.date.year == now.year && e.date.month == now.month && e.date.day == now.day)
        .toList();
  }

  double get todaySales =>
      filteredTodayBills.fold(0.0, (sum, b) => sum + b.totalAmount);

  double get todayGrossProfit =>
      filteredTodayBills.fold(0.0, (sum, b) => sum + b.grossProfit);

  double get todayCashSales => filteredTodayBills
      .where((b) => b.paymentStatus == 'paid_cash' || b.paymentStatus == 'paid_digital')
      .fold(0.0, (sum, b) => sum + b.totalAmount);

  double get totalUdhaarOutstanding => _todayBills
      .where((b) => b.paymentStatus == 'unpaid_udhaar')
      .fold(0.0, (sum, b) => sum + b.totalAmount);

  double get todayExpensesTotal =>
      filteredTodayExpenses.fold(0.0, (sum, e) => sum + e.amount);

  // ==========================================
  // MENU CRUD, AVAILABILITY & SEARCH
  // ==========================================

  Future<void> addMenuItem({
    required String name,
    required String urduName,
    required String category,
    required double salePrice,
    required double vendorCostPrice,
    String? vendorName,
    bool isOutsourced = false,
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
        itemType: (isOutsourced || category == 'outsourced_vendor') ? 'outsourced_vendor' : 'manufactured',
        salePrice: salePrice,
        vendorCostPrice: Value(vendorCostPrice),
        vendorName: Value(vendorName),
        createdAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> updateMenuItem({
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
    await _db.updateChaiMenuItem(
      itemId: itemId,
      name: name,
      urduName: urduName,
      category: category,
      salePrice: salePrice,
      vendorCostPrice: vendorCostPrice,
      vendorName: vendorName,
      isOutsourced: isOutsourced,
      isActive: isActive,
    );
  }

  Future<void> toggleMenuItemActive(String itemId, bool isActive) async {
    if (!isActive) _cart.remove(itemId);
    await _db.toggleMenuItemActive(itemId, isActive);
  }

  Future<void> deleteMenuItem(String itemId) async {
    _cart.remove(itemId);
    await (_db.delete(_db.chaiMenuItems)..where((tbl) => tbl.id.equals(itemId))).go();
    notifyListeners();
  }

  Future<void> loadStarterMenu({bool isUrdu = true}) async {
    if (_businessId == null) return;
    await _db.seedStarterChaiMenu(_businessId!, isUrdu: isUrdu);
  }

  void toggleCategory(String category) {
    if (category == 'all') {
      _selectedCategories.clear();
    } else if (_selectedCategories.contains(category)) {
      _selectedCategories.remove(category);
    } else {
      _selectedCategories.add(category);
    }
    notifyListeners();
  }

  void setCategory(String category) => toggleCategory(category);

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setShowUnavailable(bool value) {
    _showUnavailable = value;
    notifyListeners();
  }

  // ==========================================
  // CART, BILLING & RUNNING TABLE TABS
  // ==========================================

  void addToCart(ChaiMenuItemEntry item) {
    if (!item.isActive) return;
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

  void startNewOrderMode() {
    _targetOrder = null;
    _cart.clear();
    notifyListeners();
  }

  void startAddingItemsToOrder(HotelCustomerBillEntry order) {
    _targetOrder = order;
    _cart.clear();
    notifyListeners();
  }

  void clearTargetOrder() {
    if (_targetOrder == null) return;
    _targetOrder = null;
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<void> checkoutBill({
    String paymentStatus = 'paid_cash',
    String? customerId,
    String tableOrToken = 'Counter',
    String defaultVendorLabel = 'Tandoor Vendor',
  }) async {
    if (_cart.isEmpty || _businessId == null) return;
    if (tableOrToken.startsWith('Table ')) {
      final code = tableOrToken.substring('Table '.length).trim();
      if (!isValidTableCode(code, maxTables: _totalTables)) {
        throw StateError('INVALID_TABLE:$tableOrToken');
      }
    }
    if (isTableReserved(tableOrToken)) {
      throw StateError('TABLE_RESERVED:$tableOrToken');
    }

    const uuid = Uuid();
    final billId = uuid.v4();
    final billNumber = 'BILL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    double grossTotal = 0.0;
    double totalCost = 0.0;

    final cartList = _cart.values.toList();
    for (final cartItem in cartList) {
      grossTotal += cartItem.lineTotal;
      totalCost += cartItem.lineCost;
    }

    final grossProfit = grossTotal - totalCost;
    final settled = (paymentStatus == 'paid_cash' || paymentStatus == 'paid_digital')
        ? DateTime.now()
        : null;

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
        settledAt: Value(settled),
      ),
    );

    for (final cartItem in cartList) {
      await _db.into(_db.hotelCustomerBillItems).insert(
        HotelCustomerBillItemsCompanion.insert(
          id: uuid.v4(),
          billId: billId,
          menuItemId: cartItem.menuItem.id,
          itemNameSnapshot: cartItem.menuItem.name,
          quantity: cartItem.quantity,
          unitPrice: cartItem.menuItem.salePrice,
          unitCostSnapshot: cartItem.menuItem.vendorCostPrice,
          lineTotal: cartItem.lineTotal,
          lineCost: cartItem.lineCost,
          lineProfit: cartItem.lineProfit,
        ),
      );
    }

    await _recordOutsourcedBatches(cartList, defaultVendorLabel: defaultVendorLabel);

    _cart.clear();
    _targetOrder = null;
    notifyListeners();
  }

  /// Groups outsourced items by (vendorName, itemName, unitRate) so multiple external
  /// vendor items in a single bill log accurate independent payables instead of overwriting.
  Future<void> _recordOutsourcedBatches(
    List<OrderCartItem> cartList, {
    required String defaultVendorLabel,
  }) async {
    if (_businessId == null) return;
    final grouped = <String, ({String vendor, String item, double rate, int count})>{};
    for (final cartItem in cartList) {
      if (cartItem.menuItem.itemType != 'outsourced_vendor' &&
          cartItem.menuItem.category != 'outsourced_vendor') {
        continue;
      }
      final unitRate = cartItem.menuItem.vendorCostPrice > 0
          ? cartItem.menuItem.vendorCostPrice
          : cartItem.menuItem.salePrice;
      final vendorName = cartItem.menuItem.vendorName?.trim().isNotEmpty == true
          ? cartItem.menuItem.vendorName!.trim()
          : defaultVendorLabel;
      final itemName = cartItem.menuItem.name;
      final key = '${vendorName.toLowerCase()}|${itemName.toLowerCase()}|${unitRate.toStringAsFixed(2)}';
      final prev = grouped[key];
      grouped[key] = (
        vendor: vendorName,
        item: itemName,
        rate: unitRate,
        count: (prev?.count ?? 0) + cartItem.quantity,
      );
    }
    if (grouped.isEmpty) return;
    const uuid = Uuid();
    final now = DateTime.now();
    for (final entry in grouped.values) {
      await _db.into(_db.outsourcedRotiLedger).insert(
        OutsourcedRotiLedgerCompanion.insert(
          id: uuid.v4(),
          businessId: _businessId!,
          vendorId: Value('vendor_${entry.vendor.toLowerCase()}'),
          vendorName: entry.vendor,
          itemName: Value(entry.item),
          date: now,
          tokensFetched: entry.count,
          unitRate: entry.rate,
          totalPayable: entry.count * entry.rate,
          isPaid: const Value(false),
        ),
      );
    }
  }

  /// Append current cart as a new round to an existing open Table/Charpai tab, or create one
  Future<void> addToRunningTab({
    String? existingBillId,
    required String tableOrToken,
    String defaultVendorLabel = 'Tandoor Vendor',
  }) async {
    if (_cart.isEmpty || _businessId == null) return;

    if (existingBillId == null) {
      await checkoutBill(
        paymentStatus: 'open_tab',
        tableOrToken: tableOrToken,
        defaultVendorLabel: defaultVendorLabel,
      );
      return;
    }

    const uuid = Uuid();
    double addedAmount = 0.0;
    double addedCost = 0.0;

    final cartList = _cart.values.toList();
    final lineCompanions = <HotelCustomerBillItemsCompanion>[];

    for (final cartItem in cartList) {
      addedAmount += cartItem.lineTotal;
      addedCost += cartItem.lineCost;
      lineCompanions.add(
        HotelCustomerBillItemsCompanion.insert(
          id: uuid.v4(),
          billId: existingBillId,
          menuItemId: cartItem.menuItem.id,
          itemNameSnapshot: cartItem.menuItem.name,
          quantity: cartItem.quantity,
          unitPrice: cartItem.menuItem.salePrice,
          unitCostSnapshot: cartItem.menuItem.vendorCostPrice,
          lineTotal: cartItem.lineTotal,
          lineCost: cartItem.lineCost,
          lineProfit: cartItem.lineProfit,
        ),
      );
    }

    await _db.appendRoundToOpenTab(
      billId: existingBillId,
      addedAmount: addedAmount,
      addedCost: addedCost,
      lineItems: lineCompanions,
    );

    await _recordOutsourcedBatches(cartList, defaultVendorLabel: defaultVendorLabel);

    _cart.clear();
    _targetOrder = null;
    notifyListeners();
  }

  Future<void> settleCustomerBill(String billId, {String paymentStatus = 'paid_cash'}) async {
    await _db.settleCustomerBill(billId, paymentStatus: paymentStatus);
  }

  Future<String?> assignOrderToUdhaar({
    required String billId,
    required String customerName,
    required String phone,
    String? address,
  }) async {
    if (_businessId == null) return null;
    return _db.assignBillToUdhaar(
      billId: billId,
      businessId: _businessId!,
      customerName: customerName,
      phone: phone,
      address: address,
    );
  }

  Future<void> payPartialUdhaar({
    required String contactId,
    required double amount,
    String paymentStatus = 'paid_cash',
    String? notes,
  }) async {
    if (_businessId == null) return;
    await _db.payUdhaarAmount(
      businessId: _businessId!,
      contactId: contactId,
      amount: amount,
      paymentStatus: paymentStatus,
      notes: notes,
    );
  }

  Future<void> addMoreUdhaar({
    required String contactId,
    required double amount,
    String? notes,
  }) async {
    await addKhataTransaction(
      contactId: contactId,
      txType: 'DEBIT',
      amount: amount,
      notes: notes,
    );
  }

  /// Atomically saves edited/added/deleted line items for an existing order.
  Future<void> saveUpdatedOrderLines({
    required String billId,
    required List<EditableOrderLine> lines,
  }) async {
    if (lines.isEmpty) return;
    const uuid = Uuid();
    double newTotal = 0.0;
    double newCost = 0.0;
    final companions = <HotelCustomerBillItemsCompanion>[];

    for (final line in lines) {
      if (line.quantity <= 0) continue;
      newTotal += line.lineTotal;
      newCost += line.lineCost;
      companions.add(
        HotelCustomerBillItemsCompanion.insert(
          id: uuid.v4(),
          billId: billId,
          menuItemId: line.menuItemId,
          itemNameSnapshot: line.itemName,
          quantity: line.quantity,
          unitPrice: line.unitPrice,
          unitCostSnapshot: line.unitCost,
          lineTotal: line.lineTotal,
          lineCost: line.lineCost,
          lineProfit: line.lineProfit,
        ),
      );
    }

    await _db.replaceOrderLineItems(
      billId: billId,
      newTotalAmount: newTotal,
      newTotalCost: newCost,
      lineItems: companions,
    );
  }

  Future<List<HotelCustomerBillItemEntry>> getBillItems(String billId) {
    return _db.getBillItems(billId);
  }

  // ==========================================
  // MILK, SPOILAGE & OUTSOURCED ROTI
  // ==========================================

  Future<void> recordMorningMilk(double liters, double totalCost) async {
    if (_businessId == null) return;
    await _db.recordMorningMilk(
      businessId: _businessId!,
      liters: liters,
      totalCost: totalCost,
    );
  }

  Future<void> recordEveningMilk(String entryId, double leftoverLiters) async {
    await _db.recordEveningMilk(
      entryId: entryId,
      leftoverLiters: leftoverLiters,
      cupsPerLiter: effectiveCupsPerLiter,
    );
  }

  Future<void> recordMilkSpoilage({
    required double spoiledLiters,
    required String expenseTitle,
    double? explicitLossAmount,
  }) async {
    if (_businessId == null) return;
    await _db.recordMilkSpoilage(
      businessId: _businessId!,
      spoiledLiters: spoiledLiters,
      expenseTitle: expenseTitle,
      explicitLossAmount: explicitLossAmount,
    );
  }

  Future<void> recordRotiBatch({
    required String vendorName,
    required int tokensFetched,
    required double unitRate,
  }) async {
    if (_businessId == null) return;
    await _db.recordOutsourcedRotiBatch(
      businessId: _businessId!,
      vendorName: vendorName,
      tokensFetched: tokensFetched,
      unitRate: unitRate,
    );
  }

  Future<void> markRotiPaid(String entryId) async {
    await _db.markOutsourcedRotiPaid(entryId);
  }

  // ==========================================
  // STOCK, PURCHASE INFLATION, EXPENSES, ASSETS & STAFF
  // ==========================================

  Future<void> addRawMaterial({
    required String name,
    required String urduName,
    required String unit,
    required double currentStock,
    required double pricePerUnit,
    double minThreshold = 2.0,
  }) async {
    if (_businessId == null) return;
    await _db.addRawMaterial(
      businessId: _businessId!,
      name: name,
      urduName: urduName,
      unit: unit,
      currentStock: currentStock,
      latestPurchasePrice: pricePerUnit,
      minThreshold: minThreshold,
    );
  }

  Future<double> recordMaterialPurchase({
    required String materialId,
    required double quantityBought,
    required double pricePerUnit,
  }) async {
    if (_businessId == null) return 0.0;
    return await _db.recordMaterialPurchase(
      businessId: _businessId!,
      materialId: materialId,
      quantityBought: quantityBought,
      pricePerUnit: pricePerUnit,
    );
  }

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

  Future<void> addFixedAsset({
    required String name,
    required String urduName,
    required String category,
    required int quantity,
    required double purchaseCost,
  }) async {
    if (_businessId == null) return;
    await _db.addFixedAsset(
      businessId: _businessId!,
      name: name,
      urduName: urduName,
      category: category,
      quantity: quantity,
      purchaseCost: purchaseCost,
    );
  }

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

  Future<void> addStaffMember({
    required String name,
    required String role,
    required double wageRate,
    String? phone,
  }) async {
    if (_businessId == null) return;
    await _db.addStaffMember(
      businessId: _businessId!,
      name: name,
      role: role,
      wageRate: wageRate,
      phone: phone,
    );
  }

  Future<void> updateStaffMember({
    required String staffId,
    required String name,
    required String role,
    required double wageRate,
    String? phone,
  }) async {
    await _db.updateStaffMember(
      staffId: staffId,
      name: name,
      role: role,
      wageRate: wageRate,
      phone: phone,
    );
  }

  Future<void> deleteStaffMember(String staffId) async {
    await _db.deleteStaffMember(staffId);
  }

  /// Legacy append attendance API (preserved for compatibility)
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

  /// Upsert attendance for a calendar date. When Absent-Only / Auto-Present mode
  /// is enabled and an exception (absent/half_day/paid_leave/leave) is recorded,
  /// all remaining unmarked active staff for that date are automatically marked Present.
  Future<void> markDailyStaffAttendance({
    required String staffId,
    required String status,
    DateTime? date,
    String? notes,
  }) async {
    if (_businessId == null) return;
    final targetDate = date ?? DateTime.now();
    await _db.recordStaffAttendance(
      businessId: _businessId!,
      staffId: staffId,
      status: status,
      notes: notes,
      date: targetDate,
      upsertSameDay: true,
    );
    if (_autoPresentAttendanceEnabled &&
        (status == 'absent' || status == 'leave' || status == 'half_day' || status == 'paid_leave')) {
      await _db.markRemainingStaffPresentForDate(
        businessId: _businessId!,
        date: targetDate,
      );
    }
  }

  Future<int> markRemainingStaffPresent({DateTime? date}) async {
    if (_businessId == null) return 0;
    return _db.markRemainingStaffPresentForDate(
      businessId: _businessId!,
      date: date ?? DateTime.now(),
    );
  }

  bool _sameCalendarDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  HotelStaffAttendanceEntry? staffAttendanceForDate(String staffId, DateTime date) {
    for (final entry in _staffAttendance) {
      if (entry.staffId == staffId && _sameCalendarDay(entry.date, date)) {
        return entry;
      }
    }
    return null;
  }

  HotelStaffAttendanceEntry? todayAttendanceFor(String staffId) =>
      staffAttendanceForDate(staffId, DateTime.now());

  bool isAttendanceMarkedForDate(String staffId, DateTime date) =>
      staffAttendanceForDate(staffId, date) != null;

  int markedStaffCountForDate(DateTime date) =>
      _staff.where((s) => isAttendanceMarkedForDate(s.id, date)).length;

  List<HotelStaffAttendanceEntry> attendanceHistoryForStaff(String staffId) =>
      _staffAttendance.where((a) => a.staffId == staffId).toList();

  List<HotelStaffAdvanceEntry> advancesForStaff(String staffId) =>
      _staffAdvances.where((a) => a.staffId == staffId).toList();

  StaffSalaryBreakdown salaryBreakdownFor(HotelStaffEntry member) {
    final logs = attendanceHistoryForStaff(member.id);
    double totalDays = 0.0;
    int presentDays = 0;
    int halfDays = 0;
    int paidLeaveDays = 0;
    int absentDays = 0;

    for (final att in logs) {
      totalDays += att.units;
      if (att.status == 'present') {
        presentDays++;
      } else if (att.status == 'half_day') {
        halfDays++;
      } else if (att.status == 'paid_leave') {
        paidLeaveDays++;
      } else if (att.status == 'absent' || att.status == 'leave') {
        absentDays++;
      }
    }

    final pendingPeshgi = advancesForStaff(member.id)
        .where((adv) => !adv.isDeducted)
        .fold<double>(0.0, (sum, adv) => sum + adv.amount);

    final grossEarned = totalDays * member.wageRate;
    final netPayable = (grossEarned - pendingPeshgi).clamp(0.0, double.infinity);

    return StaffSalaryBreakdown(
      totalDaysWorked: totalDays,
      presentDays: presentDays,
      halfDays: halfDays,
      paidLeaveDays: paidLeaveDays,
      absentDays: absentDays,
      grossEarned: grossEarned,
      pendingPeshgi: pendingPeshgi,
      netPayable: netPayable,
    );
  }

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

  Future<Map<String, double>> getStaffSettlement(String staffId) async {
    return await _db.calculateStaffSettlement(staffId);
  }

  Future<double> settleAndClearStaffSalary({
    required String staffId,
    required String staffName,
  }) async {
    if (_businessId == null) return 0.0;
    return await _db.settleAndClearStaffSalary(
      businessId: _businessId!,
      staffId: staffId,
      staffName: staffName,
    );
  }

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

  Future<Map<String, double>> getDualTrackPnl({String? dateStr}) async {
    if (_businessId == null) return {};
    final date = dateStr ?? DateTime.now().toIso8601String().substring(0, 10);
    return await _db.getDualTrackPnl(_businessId!, date);
  }

  Future<Map<String, double>> getPeriodDualTrackPnl({required String period}) async {
    if (_businessId == null) return {};
    return await _db.getPeriodDualTrackPnl(_businessId!, period: period);
  }

  /// Synchronous 0ms Dual-Track P&L computed directly from live Drift reactive streams (zero build() queries)
  Map<String, double> computePeriodDualTrackPnl(String period) {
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

    double bookedRevenue = 0.0;
    double directCosts = 0.0;
    double realizedRevenue = 0.0;
    double realizedDirectCosts = 0.0;

    for (final b in _todayBills) {
      if (!inPeriod(b.createdAt) || b.paymentStatus == 'open_tab') continue;
      bookedRevenue += b.netAmount;
      directCosts += b.totalCost;
      if (b.paymentStatus != 'unpaid_udhaar') {
        realizedRevenue += b.netAmount;
        realizedDirectCosts += b.totalCost;
      }
    }

    double rotiCost = 0.0;
    double rotiCashPaid = 0.0;
    for (final r in _rotiEntries) {
      if (!inPeriod(r.date)) continue;
      rotiCost += r.totalPayable;
      if (r.isPaid) rotiCashPaid += r.totalPayable;
    }

    double totalOpEx = 0.0;
    double cashOpEx = 0.0;
    for (final e in _operatingExpenses) {
      if (!inPeriod(e.date)) continue;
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
    };
  }

  Future<void> _loadCounterTally(String businessId) async {
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    _counterCupsPoured = 0;
    try {
      final prefs = await SharedPreferences.getInstance();
      final val = prefs.getInt('counter_cups_${businessId}_$todayStr');
      if (val != null && _businessId == businessId) {
        _counterCupsPoured = val;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setCounterCupsPoured(int cups) async {
    final clamped = cups < 0 ? 0 : cups;
    _counterCupsPoured = clamped;
    notifyListeners();
    if (_businessId != null) {
      try {
        final todayStr = DateTime.now().toIso8601String().substring(0, 10);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('counter_cups_${_businessId}_$todayStr', clamped);
      } catch (_) {}
    }
  }

  Future<void> addKhataContact({
    required String name,
    String? phone,
    required String contactType,
    double creditLimit = 5000.0,
    double initialBalance = 0.0,
    String? openingNotes,
  }) async {
    if (_businessId == null) return;
    await _db.createContactAndLedger(
      businessId: _businessId!,
      name: name,
      phone: phone,
      contactType: contactType,
      creditLimit: creditLimit,
      initialBalance: initialBalance,
      openingNotes: openingNotes,
    );
  }

  Future<void> addKhataTransaction({
    required String contactId,
    required String txType,
    required double amount,
    String? notes,
  }) async {
    if (_businessId == null) return;
    await _db.recordLedgerTransaction(
      businessId: _businessId!,
      contactId: contactId,
      txType: txType,
      amount: amount,
      notes: notes,
    );
  }

  Future<void> updateKhataTransaction({
    required String txId,
    required double newAmount,
    String? newNotes,
  }) async {
    await _db.updateLedgerTransaction(
      txId: txId,
      newAmount: newAmount,
      newNotes: newNotes,
    );
  }

  Future<void> deleteKhataTransaction(String txId) async {
    await _db.deleteLedgerTransaction(txId);
  }

  Future<void> updateKhataContact({
    required String contactId,
    required String name,
    String? phone,
  }) async {
    await _db.updateContactInfo(contactId: contactId, name: name, phone: phone);
  }

  /// Marks a single Udhaar / Supplier Bill transaction settled IN PLACE with updated DateTime.
  Future<void> markKhataTxSettledInPlace(String txId, {String? settleNote}) async {
    await _db.markTransactionSettledInPlace(txId: txId, settleNote: settleNote);
  }

  /// Increases or decreases an existing active Udhaar entry IN PLACE with DateTime tracking.
  Future<void> adjustKhataUdhaarInPlace({
    required String txId,
    required double deltaAmount,
    required bool isIncrease,
    String? auditLabel,
  }) async {
    await _db.adjustUdhaarTransactionInPlace(
      txId: txId,
      deltaAmount: deltaAmount,
      isIncrease: isIncrease,
      auditLabel: auditLabel,
    );
  }

  /// Settles all pending Udhaar entries for a contact in place and zeroes the contact balance.
  Future<void> settleAllKhataPendingForContact(String contactId, {String? settleNote}) async {
    if (_businessId == null) return;
    await _db.settleAllPendingForContact(
      businessId: _businessId!,
      contactId: contactId,
      settleNote: settleNote,
    );
  }

  /// Calculates today's daily ingredient consumption & cost per materialId (from Daily Ledger or StockAuditLogs).
  Map<String, Map<String, double>> get todayIngredientUsageByMaterial {
    final now = DateTime.now();
    final result = <String, Map<String, double>>{};
    for (final entry in _ingredientDailyRecords.entries) {
      if (entry.value.hasEveningClosing || entry.value.consumedQty > 0) {
        result[entry.key] = {
          'consumed': entry.value.consumedQty,
          'cost': entry.value.actualConsumedCost,
        };
      }
    }
    for (final log in _auditLogs) {
      if (log.auditTimestamp.year != now.year ||
          log.auditTimestamp.month != now.month ||
          log.auditTimestamp.day != now.day) {
        continue;
      }
      if (log.varianceQuantity >= 0) continue;
      if (_ingredientDailyRecords.containsKey(log.materialId)) continue;
      final existing = result.putIfAbsent(log.materialId, () => {'consumed': 0.0, 'cost': 0.0});
      existing['consumed'] = (existing['consumed'] ?? 0.0) + log.varianceQuantity.abs();
      existing['cost'] = (existing['cost'] ?? 0.0) + log.varianceLossAmount;
    }
    return result;
  }

  /// Returns today's Milk-style Daily Ledger snapshot for any ingredient (falling back cleanly to inventory).
  IngredientDailyRecord dailyRecordForMaterial(RawMaterialEntry mat) {
    final rec = _ingredientDailyRecords[mat.id];
    if (rec != null) return rec;
    final usage = todayIngredientUsageByMaterial[mat.id];
    final used = usage?['consumed'] ?? 0.0;
    final cost = usage?['cost'] ?? 0.0;
    final impliedIn = mat.currentStock + used;
    final unitPrice = mat.latestPurchasePrice;
    return IngredientDailyRecord(
      materialId: mat.id,
      morningInQty: impliedIn,
      morningInCost: impliedIn * unitPrice,
      eveningLeftQty: used > 0 ? mat.currentStock : 0.0,
      consumedQty: used,
      actualConsumedCost: cost,
      hasEveningClosing: used > 0,
    );
  }

  /// Combined Category Daily Summary (same structure as Milk: Morning In, Left, Spoiled, Consumed Cost).
  Map<String, double> getCategoryDailySummary(String categoryId) {
    double totalInCost = 0.0;
    double totalLeftValue = 0.0;
    double totalSpoiledLoss = 0.0;
    double totalConsumedCost = 0.0;

    for (final mat in rawMaterials) {
      if (categoryId != 'all' && categoryIdForMaterial(mat.id) != categoryId) continue;
      final rec = dailyRecordForMaterial(mat);
      final rate = rec.ratePerUnit > 0 ? rec.ratePerUnit : mat.latestPurchasePrice;
      totalInCost += rec.morningInCost;
      totalSpoiledLoss += rec.spoilageLossAmount;
      if (rec.hasEveningClosing) {
        totalLeftValue += rec.eveningLeftQty * rate;
        totalConsumedCost += rec.actualConsumedCost;
      } else {
        totalLeftValue += mat.currentStock * rate;
      }
    }
    return {
      'morningInCost': totalInCost,
      'leftValue': totalLeftValue,
      'spoiledLoss': totalSpoiledLoss,
      'consumedCost': totalConsumedCost,
    };
  }

  Future<void> _loadIngredientDailyRecords(String businessId) async {
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('ing_daily_${businessId}_$todayStr');
      final loaded = <String, IngredientDailyRecord>{};
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          loaded[k] = IngredientDailyRecord.fromJson(Map<String, dynamic>.from(v as Map));
        });
      }
      if (_businessId == businessId) {
        _ingredientDailyRecords = {
          ...loaded,
          ..._ingredientDailyRecords,
        };
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveIngredientDailyRecords() async {
    if (_businessId == null) return;
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _ingredientDailyRecords.map((k, v) => MapEntry(k, v.toJson())),
      );
      await prefs.setString('ing_daily_${_businessId!}_$todayStr', encoded);
    } catch (_) {}
  }

  /// Milk-style Morning Inward entry for any kitchen ingredient (adds Qty + Total Cost, computes Rate/Unit).
  Future<void> recordIngredientMorningIn({
    required String materialId,
    required double qty,
    required double totalCost,
    bool updateInventoryStock = true,
  }) async {
    if (qty <= 0 || totalCost <= 0) return;
    final mat = _rawMaterials.where((m) => m.id == materialId).firstOrNull;
    final prev = _ingredientDailyRecords[materialId] ??
        (mat != null
            ? IngredientDailyRecord(
                materialId: materialId,
                morningInQty: 0.0,
                morningInCost: 0.0,
              )
            : IngredientDailyRecord(materialId: materialId, morningInQty: 0.0, morningInCost: 0.0));

    final updated = IngredientDailyRecord(
      materialId: materialId,
      morningInQty: prev.morningInQty + qty,
      morningInCost: prev.morningInCost + totalCost,
      eveningLeftQty: prev.eveningLeftQty,
      spoiledQty: prev.spoiledQty,
      spoilageLossAmount: prev.spoilageLossAmount,
      consumedQty: prev.consumedQty,
      actualConsumedCost: prev.actualConsumedCost,
      hasEveningClosing: prev.hasEveningClosing,
    );
    _ingredientDailyRecords[materialId] = updated;
    notifyListeners();
    await _saveIngredientDailyRecords();

    if (updateInventoryStock) {
      await recordMaterialPurchase(
        materialId: materialId,
        quantityBought: qty,
        pricePerUnit: totalCost / qty,
      );
    }
  }

  /// Milk-style Spoilage / Wastage entry for any ingredient:
  /// auto-calculates rupee loss from today's unit price & deducts proportionally.
  Future<double> recordIngredientSpoilage({
    required String materialId,
    required double spoiledQty,
    String? titlePrefix,
  }) async {
    if (spoiledQty <= 0) return 0.0;
    final mat = _rawMaterials.where((m) => m.id == materialId).firstOrNull;
    final base = _ingredientDailyRecords[materialId] ??
        (mat != null ? dailyRecordForMaterial(mat) : null);
    if (base == null && mat == null) return 0.0;

    final currentInQty = base?.morningInQty ?? mat!.currentStock;
    final rate = (base != null && base.ratePerUnit > 0)
        ? base.ratePerUnit
        : (mat?.latestPurchasePrice ?? 0.0);
    final effectiveSpoiled = spoiledQty.clamp(0.0, currentInQty > 0 ? currentInQty : spoiledQty);
    final loss = effectiveSpoiled * rate;

    final updatedInQty = (currentInQty - effectiveSpoiled).clamp(0.0, double.infinity);
    final updatedInCost = ((base?.morningInCost ?? (currentInQty * rate)) - loss).clamp(0.0, double.infinity);
    final left = (base?.eveningLeftQty ?? 0.0).clamp(0.0, updatedInQty);
    final hasClosed = base?.hasEveningClosing ?? false;
    final updatedConsumed = hasClosed ? (updatedInQty - left).clamp(0.0, updatedInQty) : 0.0;

    _ingredientDailyRecords[materialId] = IngredientDailyRecord(
      materialId: materialId,
      morningInQty: updatedInQty,
      morningInCost: updatedInCost,
      eveningLeftQty: left,
      spoiledQty: (base?.spoiledQty ?? 0.0) + effectiveSpoiled,
      spoilageLossAmount: (base?.spoilageLossAmount ?? 0.0) + loss,
      consumedQty: updatedConsumed,
      actualConsumedCost: updatedConsumed * rate,
      hasEveningClosing: hasClosed,
    );
    notifyListeners();
    await _saveIngredientDailyRecords();

    if (mat != null) {
      final newStock = (mat.currentStock - effectiveSpoiled).clamp(0.0, double.infinity);
      await auditStock(
        materialId: materialId,
        actualPhysicalCount: newStock,
        auditedBy: 'Ingredient Spoilage',
      );
    }

    if (loss > 0 && _businessId != null) {
      final label = titlePrefix ?? mat?.name ?? 'Ingredient Spoiled';
      final unit = mat?.unit ?? 'kg';
      await recordExpense(
        category: 'ingredient_spoilage',
        urduTitle: '$label (${effectiveSpoiled.toStringAsFixed(1)} $unit)',
        amount: loss,
        paymentMode: 'spoilage_loss',
      );
    }
    return loss;
  }

  /// Dynamic list of active built-in + owner-created Ingredient Categories
  List<IngredientCategoryMeta> get ingredientCategories => [
        ...defaultIngredientCategories,
        ..._customIngredientCategories,
      ].where((c) => !_archivedCategoryIds.contains(c.id)).toList();

  Future<void> _loadArchivedAndPackPrefs(String businessId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final archivedMats = prefs.getStringList('archived_mats_$businessId') ?? const <String>[];
      final archivedCats = prefs.getStringList('archived_ing_cats_$businessId') ?? const <String>[];
      final rawPackSizes = prefs.getString('ing_pack_sizes_$businessId');
      final loadedPacks = <String, int>{};
      if (rawPackSizes != null && rawPackSizes.isNotEmpty) {
        final decoded = jsonDecode(rawPackSizes) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          final parsed = int.tryParse(v.toString());
          if (parsed != null && parsed > 0) loadedPacks[k] = parsed;
        });
      }
      if (_isDisposed || _businessId != businessId) return;
      _archivedMaterialIds = {...archivedMats, ..._archivedMaterialIds};
      _archivedCategoryIds = {...archivedCats, ..._archivedCategoryIds};
      _materialPackSizes = {...loadedPacks, ..._materialPackSizes};
      notifyListeners();
    } catch (_) {}
  }

  /// Soft-delete (archive) a raw material / kitchen ingredient from active lists while
  /// preserving all SQLite purchase history, audit logs, and daily expense records.
  Future<void> archiveRawMaterial(String materialId) async {
    _archivedMaterialIds = {..._archivedMaterialIds, materialId};
    notifyListeners();
    if (_businessId != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('archived_mats_${_businessId!}', _archivedMaterialIds.toList());
      } catch (_) {}
    }
  }

  /// Restore an archived raw material back to active lists.
  Future<void> restoreRawMaterial(String materialId) async {
    _archivedMaterialIds = _archivedMaterialIds.where((id) => id != materialId).toSet();
    notifyListeners();
    if (_businessId != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('archived_mats_${_businessId!}', _archivedMaterialIds.toList());
      } catch (_) {}
    }
  }

  /// Delete an ingredient category from active chips while preserving all ingredients,
  /// historical expenses, audits, and price history records.
  Future<void> deleteIngredientCategory(String categoryId) async {
    _archivedCategoryIds = {..._archivedCategoryIds, categoryId};
    _customIngredientCategories = _customIngredientCategories.where((c) => c.id != categoryId).toList();
    notifyListeners();
    if (_businessId != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('archived_ing_cats_${_businessId!}', _archivedCategoryIds.toList());
        await prefs.setString(
          'ing_cats_${_businessId!}',
          jsonEncode(_customIngredientCategories.map((c) => c.toJson()).toList()),
        );
      } catch (_) {}
    }
  }

  Future<void> setMaterialPackSize(String materialId, int packSize) async {
    if (packSize <= 0) return;
    _materialPackSizes = {..._materialPackSizes, materialId: packSize};
    notifyListeners();
    if (_businessId != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('ing_pack_sizes_${_businessId!}', jsonEncode(_materialPackSizes));
      } catch (_) {}
    }
  }

  /// Resolves the category id assigned to a material (falling back cleanly by name keywords)
  String categoryIdForMaterial(String materialId) {
    final mapped = _materialCategoryMap[materialId];
    if (mapped != null && mapped.isNotEmpty) return mapped;
    final mat = _rawMaterials.where((m) => m.id == materialId).firstOrNull;
    if (mat != null) {
      final lower = '${mat.name} ${mat.urduName}'.toLowerCase();
      if (lower.contains('atta') ||
          lower.contains('flour') ||
          lower.contains('oil') ||
          lower.contains('ghee') ||
          lower.contains('paratha') ||
          mat.urduName.contains('آٹا') ||
          mat.urduName.contains('آئل') ||
          mat.urduName.contains('گھی')) {
        return 'paratha';
      }
      if (lower.contains('patti') ||
          lower.contains('tea') ||
          lower.contains('sugar') ||
          mat.urduName.contains('پتی') ||
          mat.urduName.contains('چینی')) {
        return 'tea_making';
      }
    }
    return 'salan_kitchen';
  }

  /// Calculates today's total daily ingredient expense grouped by categoryId
  Map<String, double> get todayIngredientExpenseByCategory {
    final usage = todayIngredientUsageByMaterial;
    final totals = <String, double>{};
    for (final entry in usage.entries) {
      final catId = categoryIdForMaterial(entry.key);
      totals[catId] = (totals[catId] ?? 0.0) + (entry.value['cost'] ?? 0.0);
    }
    return totals;
  }

  Future<void> _loadIngredientCategories(String businessId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawCats = prefs.getString('ing_cats_$businessId');
      final rawMap = prefs.getString('ing_mat_cat_$businessId');
      final loadedCats = <IngredientCategoryMeta>[];
      if (rawCats != null && rawCats.isNotEmpty) {
        final list = jsonDecode(rawCats) as List<dynamic>;
        for (final e in list) {
          loadedCats.add(IngredientCategoryMeta.fromJson(Map<String, dynamic>.from(e as Map)));
        }
      }
      final loadedMap = <String, String>{};
      if (rawMap != null && rawMap.isNotEmpty) {
        final decoded = jsonDecode(rawMap) as Map<String, dynamic>;
        decoded.forEach((k, v) => loadedMap[k] = v.toString());
      }
      if (_businessId == businessId) {
        final inMemIds = _customIngredientCategories.map((c) => c.id).toSet();
        _customIngredientCategories = [
          ...loadedCats.where((c) => !inMemIds.contains(c.id)),
          ..._customIngredientCategories,
        ];
        _materialCategoryMap = {
          ...loadedMap,
          ..._materialCategoryMap,
        };
        notifyListeners();
      }
    } catch (_) {}
  }

  /// Creates and persists a custom owner-defined Kitchen Ingredient Category (auto-bilingual via BilingualTranslator)
  Future<IngredientCategoryMeta> addCustomIngredientCategory(String rawName) async {
    final trimmed = rawName.trim();
    final id = 'cat_${const Uuid().v4().substring(0, 8)}';
    final cat = IngredientCategoryMeta(
      id: id,
      name: BilingualTranslator.toEnglish(trimmed),
      urduName: BilingualTranslator.toUrdu(trimmed),
      isCustom: true,
    );
    _customIngredientCategories = [..._customIngredientCategories, cat];
    notifyListeners();
    if (_businessId != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'ing_cats_${_businessId!}',
          jsonEncode(_customIngredientCategories.map((c) => c.toJson()).toList()),
        );
      } catch (_) {}
    }
    return cat;
  }

  Future<void> setMaterialCategory(String materialId, String categoryId) async {
    _materialCategoryMap[materialId] = categoryId;
    notifyListeners();
    if (_businessId != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('ing_mat_cat_${_businessId!}', jsonEncode(_materialCategoryMap));
      } catch (_) {}
    }
  }

  /// Logs evening remaining quantity for any daily kitchen ingredient (Atta, Oil, Patti, Sugar, or custom)
  /// using the exact same formula as Milk (Morning In - Evening Left = Consumed Qty & Cost).
  /// When [logAsExpense] is true, also records the consumed rupee cost under today's Expenses.
  Future<StockAuditLogEntry?> recordIngredientClosing({
    required String materialId,
    required double eveningLeftoverQty,
    bool logAsExpense = false,
    String? materialLabel,
  }) async {
    final mat = _rawMaterials.where((m) => m.id == materialId).firstOrNull;
    final rec = mat != null ? dailyRecordForMaterial(mat) : _ingredientDailyRecords[materialId];
    final opening = (rec != null && rec.morningInQty > 0) ? rec.morningInQty : (mat?.currentStock ?? eveningLeftoverQty);
    final rate = (rec != null && rec.ratePerUnit > 0) ? rec.ratePerUnit : (mat?.latestPurchasePrice ?? 0.0);
    final clampedLeft = eveningLeftoverQty.clamp(0.0, opening);
    final consumed = (opening - clampedLeft).clamp(0.0, opening);
    final consumedCost = consumed * rate;

    _ingredientDailyRecords[materialId] = IngredientDailyRecord(
      materialId: materialId,
      morningInQty: opening,
      morningInCost: opening * rate,
      eveningLeftQty: clampedLeft,
      spoiledQty: rec?.spoiledQty ?? 0.0,
      spoilageLossAmount: rec?.spoilageLossAmount ?? 0.0,
      consumedQty: consumed,
      actualConsumedCost: consumedCost,
      hasEveningClosing: true,
    );
    notifyListeners();
    await _saveIngredientDailyRecords();

    final log = await auditStock(
      materialId: materialId,
      actualPhysicalCount: clampedLeft,
      auditedBy: 'Daily Closing',
    );

    if (logAsExpense && consumedCost > 0 && _businessId != null) {
      final catId = categoryIdForMaterial(materialId);
      final label = materialLabel ?? mat?.name ?? 'Ingredient';
      final unit = mat?.unit ?? 'kg';
      await recordExpense(
        category: 'ingredient_$catId',
        urduTitle: '$label (${consumed.toStringAsFixed(1)} $unit)',
        amount: consumedCost,
        paymentMode: 'cash',
      );
    }
    return log;
  }

  Stream<List<LedgerTransactionEntry>> watchContactHistory(String contactId) {
    if (_businessId == null) return const Stream.empty();
    return _db.watchContactTransactions(_businessId!, contactId);
  }

  static bool isOlderThan8Months(DateTime date, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final cutoff8Months = DateTime(ref.year, ref.month - 8, ref.day, ref.hour, ref.minute);
    return !date.isAfter(cutoff8Months) || ref.difference(date).inDays >= 240;
  }

  static DateTime twoMonthsCutoff({DateTime? now}) {
    final ref = now ?? DateTime.now();
    return DateTime(ref.year, ref.month - 2, ref.day, ref.hour, ref.minute);
  }

  Future<int> clearOldKhataRecordsKeepLast2Months(String contactId) async {
    if (_businessId == null) return 0;
    return _db.pruneContactTransactionsKeepingLast2Months(
      businessId: _businessId!,
      contactId: contactId,
    );
  }

  // ==========================================
  // OPTIONAL ADVANCED RECIPE SETTINGS (§3.3 & §15.2)
  // ==========================================

  Future<void> _loadRecipeSettings(String businessId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final custom = prefs.getBool('recipe_custom_$businessId') ?? false;
      final milkMl = prefs.getDouble('recipe_milk_ml_$businessId') ?? defaultMilkMlPerCup;
      final pattiG = prefs.getDouble('recipe_patti_g_$businessId') ?? defaultPattiGramsPerCup;
      final sugarG = prefs.getDouble('recipe_sugar_g_$businessId') ?? defaultSugarGramsPerCup;
      final batchCups = prefs.getInt('recipe_pateela_cups_$businessId') ?? defaultPateelaCupsBatch;
      if (_businessId == businessId) {
        _hasCustomRecipe = custom;
        _milkMlPerCup = milkMl > 0 ? milkMl : defaultMilkMlPerCup;
        _pattiGramsPerCup = pattiG > 0 ? pattiG : defaultPattiGramsPerCup;
        _sugarGramsPerCup = sugarG > 0 ? sugarG : defaultSugarGramsPerCup;
        _pateelaCupsBatch = batchCups > 0 ? batchCups : defaultPateelaCupsBatch;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> setAdvancedRecipeSettings({
    required double milkMlPerCup,
    required double pattiGramsPerCup,
    required double sugarGramsPerCup,
    required int pateelaCupsBatch,
  }) async {
    _hasCustomRecipe = true;
    _milkMlPerCup = milkMlPerCup.clamp(50.0, 500.0);
    _pattiGramsPerCup = pattiGramsPerCup.clamp(0.5, 50.0);
    _sugarGramsPerCup = sugarGramsPerCup.clamp(0.0, 100.0);
    _pateelaCupsBatch = pateelaCupsBatch.clamp(1, 500);
    notifyListeners();
    if (_businessId != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('recipe_custom_${_businessId!}', true);
        await prefs.setDouble('recipe_milk_ml_${_businessId!}', _milkMlPerCup);
        await prefs.setDouble('recipe_patti_g_${_businessId!}', _pattiGramsPerCup);
        await prefs.setDouble('recipe_sugar_g_${_businessId!}', _sugarGramsPerCup);
        await prefs.setInt('recipe_pateela_cups_${_businessId!}', _pateelaCupsBatch);
      } catch (_) {}
    }
  }

  Future<void> resetAdvancedRecipeSettings() async {
    _hasCustomRecipe = false;
    _milkMlPerCup = defaultMilkMlPerCup;
    _pattiGramsPerCup = defaultPattiGramsPerCup;
    _sugarGramsPerCup = defaultSugarGramsPerCup;
    _pateelaCupsBatch = defaultPateelaCupsBatch;
    notifyListeners();
    if (_businessId != null) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('recipe_custom_${_businessId!}');
        await prefs.remove('recipe_milk_ml_${_businessId!}');
        await prefs.remove('recipe_patti_g_${_businessId!}');
        await prefs.remove('recipe_sugar_g_${_businessId!}');
        await prefs.remove('recipe_pateela_cups_${_businessId!}');
      } catch (_) {}
    }
  }

  // ==========================================
  // MONTHLY STATEMENT & WHATSAPP REMINDER (§10.2, §15.6, §15.8)
  // ==========================================

  double _signedLedgerDelta(LedgerTransactionEntry tx) {
    if (tx.txType == 'SETTLED_DEBIT' || tx.txType == 'SETTLED_BILL') return 0.0;
    final isPositive = tx.txType == 'DEBIT' || tx.txType == 'SUPPLIER_PAY';
    return isPositive ? tx.amount : -tx.amount;
  }

  /// Builds an itemized monthly Khata statement & WhatsApp-ready summary for a Customer or Supplier.
  MonthlyStatementReport buildMonthlyStatement({
    required ContactEntry contact,
    required List<LedgerTransactionEntry> allContactTxs,
    required int year,
    required int month,
    required AppLanguage lang,
    String? shopName,
  }) {
    final isSupplier = contact.contactType == 'DISTRIBUTOR' || contact.contactType == 'BOTH';
    final acct = khataAccounts.where((k) => k.contact.id == contact.id).firstOrNull;
    final currentBalance = acct?.ledger.currentBalance ?? 0.0;

    final monthStart = DateTime(year, month, 1);
    final nextMonthStart = DateTime(year, month + 1, 1);

    final afterMonthDelta = allContactTxs
        .where((t) => !t.createdAt.isBefore(nextMonthStart))
        .fold<double>(0.0, (s, t) => s + _signedLedgerDelta(t));

    final monthTxs = allContactTxs
        .where((t) => !t.createdAt.isBefore(monthStart) && t.createdAt.isBefore(nextMonthStart))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final monthDelta = monthTxs.fold<double>(0.0, (s, t) => s + _signedLedgerDelta(t));
    final closingBalance = currentBalance - afterMonthDelta;
    final openingBalance = closingBalance - monthDelta;

    double monthBilled = 0.0;
    double monthPaid = 0.0;
    for (final tx in monthTxs) {
      if (tx.txType == 'SETTLED_DEBIT' || tx.txType == 'SETTLED_BILL') {
        monthBilled += tx.amount;
        monthPaid += tx.amount;
        continue;
      }
      if (isSupplier) {
        if (tx.txType == 'SUPPLIER_BILL' || tx.txType == 'CREDIT') {
          monthBilled += tx.amount;
        } else {
          monthPaid += tx.amount;
        }
      } else {
        if (tx.txType == 'DEBIT' || tx.txType == 'SUPPLIER_PAY') {
          monthBilled += tx.amount;
        } else {
          monthPaid += tx.amount;
        }
      }
    }

    final monthBills = _todayBills
        .where((b) =>
            b.customerId == contact.id &&
            !b.createdAt.isBefore(monthStart) &&
            b.createdAt.isBefore(nextMonthStart))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final billItemsByBillId = <String, List<HotelCustomerBillItemEntry>>{};
    for (final item in _allBillItems) {
      billItemsByBillId.putIfAbsent(item.billId, () => []).add(item);
    }

    final isUrdu = lang == AppLanguage.urdu;
    final monthStr = '$year-${month.toString().padLeft(2, '0')}';
    final buf = StringBuffer();
    if (shopName != null && shopName.trim().isNotEmpty) {
      buf.writeln('*${shopName.trim()}*');
    }
    buf.writeln(
      isUrdu ? 'ماہانہ کھاتہ اسٹیٹمنٹ ($monthStr)' : 'Monthly Account Statement ($monthStr)',
    );
    buf.writeln(
      isUrdu ? 'نام: ${contact.name}' : 'Account: ${contact.name}',
    );
    if (contact.phone != null && contact.phone!.isNotEmpty) {
      buf.writeln(isUrdu ? 'فون: ${contact.phone}' : 'Phone: ${contact.phone}');
    }
    buf.writeln('------------------------');
    buf.writeln(
      '${AppStrings.statementOpeningLabel(lang)}: Rs. ${openingBalance.abs().toStringAsFixed(0)}',
    );
    buf.writeln(
      '${AppStrings.statementBilledLabel(lang)}: Rs. ${monthBilled.toStringAsFixed(0)}',
    );
    buf.writeln(
      '${AppStrings.statementPaidLabel(lang)}: Rs. ${monthPaid.toStringAsFixed(0)}',
    );
    buf.writeln(
      '${AppStrings.statementClosingLabel(lang)}: Rs. ${closingBalance.abs().toStringAsFixed(0)}',
    );
    buf.writeln('------------------------');

    if (monthBills.isNotEmpty) {
      buf.writeln(isUrdu ? 'آرڈر تفصیل:' : 'Itemized Orders:');
      for (final b in monthBills) {
        final d = AppStrings.formatOrderDateTime(b.createdAt);
        final lines = billItemsByBillId[b.id] ?? [];
        final summary = lines.map((l) => '${l.quantity}x ${l.itemNameSnapshot}').join(', ');
        buf.writeln('• [$d] ${b.billNumber}: Rs. ${b.netAmount.toStringAsFixed(0)}${summary.isNotEmpty ? ' ($summary)' : ''}');
      }
      buf.writeln('------------------------');
    }

    if (monthTxs.isNotEmpty) {
      buf.writeln(isUrdu ? 'کھاتہ انٹریاں:' : 'Ledger Entries:');
      for (final tx in monthTxs) {
        final d = AppStrings.formatOrderDateTime(tx.createdAt);
        final note = (tx.notes != null && tx.notes!.trim().isNotEmpty) ? ' - ${tx.notes!.trim()}' : '';
        final sign = (tx.txType == 'SETTLED_DEBIT' || tx.txType == 'SETTLED_BILL')
            ? '✓'
            : ((tx.txType == 'DEBIT' || tx.txType == 'SUPPLIER_PAY') ? '+' : '-');
        buf.writeln('• $d | $sign Rs. ${tx.amount.toStringAsFixed(0)}$note');
      }
    }

    return MonthlyStatementReport(
      year: year,
      month: month,
      openingBalance: openingBalance,
      monthBilled: monthBilled,
      monthPaid: monthPaid,
      closingBalance: closingBalance,
      monthTransactions: monthTxs,
      monthBills: monthBills,
      formattedText: buf.toString().trim(),
    );
  }

  /// Generates a polite Urdu/English WhatsApp payment reminder for a Customer Khata account (§15.8).
  String buildWhatsappReminderText({
    required KhataAccountView account,
    required AppLanguage lang,
    String? shopName,
  }) {
    final bal = account.ledger.currentBalance.abs();
    final isUrdu = lang == AppLanguage.urdu;
    final shop = (shopName != null && shopName.trim().isNotEmpty)
        ? shopName.trim()
        : AppStrings.catChaiHotel(lang);
    if (isUrdu) {
      final overdueNote = account.isOverdue20Days
          ? '\nنوٹ: یہ بل ${account.daysSinceLastTx} دن سے واجب الادا ہے۔'
          : '';
      return 'السلام علیکم ${account.contact.name}،\n'
          '$shop کی طرف سے یاددہانی ہے کہ آپ کے کھاتے میں کل Rs. ${bal.toStringAsFixed(0)} بقایا ہیں۔$overdueNote\n'
          'براہ کرم ادائیگی جلد کر دیں۔ شکریہ!';
    }
    final overdueNote = account.isOverdue20Days
        ? '\nNote: This balance has been pending for ${account.daysSinceLastTx} days.'
        : '';
    return 'Assalam-o-Alaikum ${account.contact.name},\n'
        'Friendly reminder from $shop: your pending Khata balance is Rs. ${bal.toStringAsFixed(0)}.$overdueNote\n'
        'Kindly arrange payment at your earliest convenience. Thank you!';
  }

  void _disposeSubscriptions() {
    _menuSub?.cancel();
    _milkSub?.cancel();
    _rotiSub?.cancel();
    _billsSub?.cancel();
    _billItemsSub?.cancel();
    _staffSub?.cancel();
    _staffAttendanceSub?.cancel();
    _staffAdvancesSub?.cancel();
    _rawSub?.cancel();
    _auditSub?.cancel();
    _priceHistSub?.cancel();
    _expSub?.cancel();
    _assetsSub?.cancel();
    _gallaSub?.cancel();
    _assetLossSub?.cancel();
    _contactsSub?.cancel();
    _ledgersSub?.cancel();
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _disposeSubscriptions();
    super.dispose();
  }
}
