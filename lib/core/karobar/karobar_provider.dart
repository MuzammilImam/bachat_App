import 'dart:async';
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../database/backup/scoped_storage_vault.dart';

/// Module-agnostic live daily KPI snapshot supplied by whichever active shop
/// module is mounted (Chai Hotel, Pansari, Bookshop, etc.).
class BusinessLiveMetrics {
  final double bookedRevenue;
  final double bookedGrossProfit;
  final double totalOpEx;
  final double bookedNetProfit;
  final double realizedCashProfit;
  final double cashInDrawer;

  const BusinessLiveMetrics({
    this.bookedRevenue = 0.0,
    this.bookedGrossProfit = 0.0,
    this.totalOpEx = 0.0,
    this.bookedNetProfit = 0.0,
    this.realizedCashProfit = 0.0,
    this.cashInDrawer = 0.0,
  });
}

typedef SyncModuleMetricsReader = BusinessLiveMetrics? Function(String businessId);

/// ViewModel managing the active Karobar (Shop), multi-branch switching,
/// and reactive isolated Profit & Loss (P&L) feeds without importing any feature module.
class KarobarProvider extends ChangeNotifier {
  final AppDatabase database;

  // Registered per-module synchronous KPI readers (keyed by uppercase type prefix e.g. 'CHAI', 'GROCERY')
  final Map<String, SyncModuleMetricsReader> _syncMetricsReaders = {};

  // Active selected business (Dukan)
  BusinessEntry? _activeBusiness;
  BusinessEntry? get activeBusiness => _activeBusiness;

  // All active businesses in owner's portfolio
  List<BusinessEntry> _portfolioBusinesses = [];
  List<BusinessEntry> get portfolioBusinesses => _portfolioBusinesses;

  // Active shop's isolated P&L for today
  DailyPnlEntry? _activeDailyPnl;
  DailyPnlEntry? get activeDailyPnl => _activeDailyPnl;

  // Consolidated Portfolio P&L (All shops combined)
  Map<String, double> _consolidatedPnl = {};
  Map<String, double> get consolidatedPnl => _consolidatedPnl;

  // Live Branch Summaries across all active businesses
  List<Map<String, dynamic>> _liveBranchSummaries = [];
  List<Map<String, dynamic>> get liveBranchSummaries => _liveBranchSummaries;

  // Active Shop Live Daily Dual-Track Snapshot
  Map<String, double> _activeLivePnl = {};
  Map<String, double> get activeLivePnl => _activeLivePnl;

  // Branch-vs-Branch Comparison (Legacy Daily Close Snapshots)
  List<DailyPnlEntry> _branchComparisons = [];
  List<DailyPnlEntry> get branchComparisons => _branchComparisons;

  // Loading indicator
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  StreamSubscription<List<BusinessEntry>>? _businessesSub;
  StreamSubscription<DailyPnlEntry?>? _pnlSub;
  bool _isDisposed = false;

  KarobarProvider({required this.database}) {
    _init();
  }

  /// Allows each independent feature module to plug its live dashboard KPIs into core
  /// without creating cross-module imports.
  void registerSyncModuleMetrics(
    String businessTypePrefix,
    SyncModuleMetricsReader reader,
  ) {
    _syncMetricsReaders[businessTypePrefix.toUpperCase()] = reader;
  }

  /// Reads synchronous live metrics for a business from any registered module provider.
  BusinessLiveMetrics? readSyncModuleMetrics(BusinessEntry? biz) {
    if (biz == null) return null;
    final upper = biz.businessType.toUpperCase();
    for (final entry in _syncMetricsReaders.entries) {
      if (upper.contains(entry.key)) {
        return entry.value(biz.id);
      }
    }
    return null;
  }

  Future<void> _init() async {
    _businessesSub = database.watchActiveBusinesses().listen((businesses) {
      _portfolioBusinesses = businesses;
      if (_activeBusiness == null && businesses.isNotEmpty) {
        selectBusiness(businesses.first);
      } else if (_activeBusiness != null) {
        final updated = businesses.where((b) => b.id == _activeBusiness!.id).firstOrNull;
        if (updated != null) {
          _activeBusiness = updated;
        }
      }
      _isLoading = false;
      notifyListeners();
    });
  }

  /// Switch active business in 0.2s without reloading the app
  void selectBusiness(BusinessEntry business) {
    if (_activeBusiness?.id == business.id) return;

    _activeBusiness = business;
    notifyListeners();

    _pnlSub?.cancel();
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    _pnlSub = database.watchDailyPnl(business.id, todayStr).listen((pnl) {
      _activeDailyPnl = pnl;
      notifyListeners();
    });

    _refreshConsolidatedData(todayStr);
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _businessesSub?.cancel();
    _pnlSub?.cancel();
    super.dispose();
  }

  Future<void> _refreshConsolidatedData(String dateStr) async {
    final live = await database.getLivePortfolioMetrics();
    if (_isDisposed) return;
    _consolidatedPnl = {
      'totalSales': (live['totalSales'] as double?) ?? 0.0,
      'totalGrossProfit': (live['totalGrossProfit'] as double?) ?? 0.0,
      'totalExpenses': (live['totalExpenses'] as double?) ?? 0.0,
      'totalNetProfit': (live['totalNetProfit'] as double?) ?? 0.0,
      'totalRealizedCash': (live['totalRealizedCash'] as double?) ?? 0.0,
    };
    _liveBranchSummaries =
        (live['branches'] as List<Map<String, dynamic>>?) ?? [];
    if (_activeBusiness != null) {
      final activeRow = _liveBranchSummaries
          .where((m) => (m['business'] as BusinessEntry).id == _activeBusiness!.id)
          .firstOrNull;
      if (activeRow != null) {
        _activeLivePnl = {
          'bookedRevenue': (activeRow['sales'] as double?) ?? 0.0,
          'bookedGrossProfit': (activeRow['grossProfit'] as double?) ?? 0.0,
          'totalOpEx': (activeRow['expenses'] as double?) ?? 0.0,
          'bookedNetProfit': (activeRow['netProfit'] as double?) ?? 0.0,
          'realizedCashProfit': (activeRow['realizedCashProfit'] as double?) ?? 0.0,
        };
      }
    }
    _branchComparisons = await database.getBranchComparison(dateStr);
    if (_isDisposed) return;
    notifyListeners();
  }

  /// Public refresh trigger for Portfolio Dashboard pull-to-refresh or navigation
  Future<void> refreshLivePortfolio() async {
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    await _refreshConsolidatedData(todayStr);
  }

  /// Create a brand new shop dynamically in the owner's portfolio
  Future<BusinessEntry> createNewShop({
    required String name,
    required String businessType,
    String? address,
    String? phone,
    bool selectAfterCreate = true,
  }) async {
    final business = await database.createNewBusiness(
      name: name,
      businessType: businessType,
      address: address,
      phone: phone,
    );
    if (selectAfterCreate) {
      selectBusiness(business);
    }
    return business;
  }

  /// Delete a shop from portfolio
  Future<void> deleteShop(String id) async {
    await database.deleteBusiness(id);
    if (_activeBusiness?.id == id) {
      _activeBusiness = _portfolioBusinesses.where((b) => b.id != id).firstOrNull;
      notifyListeners();
    }
  }

  /// Trigger emergency manual database backup snapshot
  Future<String?> createManualBackup() async {
    final file = await ScopedStorageVault.createBackupSnapshot();
    return file?.path;
  }
}
