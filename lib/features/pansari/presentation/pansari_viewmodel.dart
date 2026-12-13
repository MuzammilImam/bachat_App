import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/database/app_database.dart';
import '../data/repositories/pansari_repository_impl.dart';
import '../domain/entities/pansari_entities.dart';
import '../domain/repositories/pansari_repository.dart';
import '../domain/usecases/calculate_toal_usecase.dart';
import '../domain/usecases/daily_closing_audit_usecase.dart';
import '../domain/usecases/periodic_stock_usecase.dart';
import '../domain/usecases/resolve_variant_price_usecase.dart';
import '../domain/usecases/unpack_carton_usecase.dart';

/// MVVM ViewModel for the Pansari & Grocery Store (`GROCERY_PANSARI`) module.
/// Owns reactive Drift streams, Counter POS state (hoisted across orientation changes),
/// Domain UseCase execution, and live Portfolio KPI registration.
class PansariViewModel extends ChangeNotifier {
  final AppDatabase _db;
  late final PansariRepository _repo;

  final UnpackCartonUseCase _unpackUseCase = const UnpackCartonUseCase();
  final CalculateToalUseCase _toalUseCase = const CalculateToalUseCase();
  final ResolveVariantPriceUseCase _priceUseCase =
      const ResolveVariantPriceUseCase();
  final PeriodicStockUseCase _periodicUseCase = const PeriodicStockUseCase();
  final DailyClosingAuditUseCase _closingUseCase =
      const DailyClosingAuditUseCase();

  String? _businessId;
  String? get businessId => _businessId;

  bool _isDisposed = false;

  // Subscriptions
  StreamSubscription<List<PansariProductEntry>>? _productsSub;
  StreamSubscription<List<PansariVariantEntry>>? _variantsSub;
  StreamSubscription<List<PansariDealEntry>>? _dealsSub;
  StreamSubscription<List<PansariBundleEntry>>? _bundlesSub;
  StreamSubscription<List<PansariBundleItemEntry>>? _bundleItemsSub;
  StreamSubscription<List<PansariBillEntry>>? _billsSub;
  StreamSubscription<List<PansariBillItemEntry>>? _billItemsSub;
  StreamSubscription<List<PansariDistributorClaimEntry>>? _claimsSub;
  StreamSubscription<List<PansariBuyListItemEntry>>? _buyListSub;
  StreamSubscription<List<PansariExpenseEntry>>? _expensesSub;
  StreamSubscription<PansariOverheadConfigEntry?>? _overheadSub;
  StreamSubscription<List<PansariDailyClosingEntry>>? _closingsSub;
  StreamSubscription<List<ContactEntry>>? _contactsSub;
  StreamSubscription<List<BusinessContactLedgerEntry>>? _ledgersSub;

  // Reactive DB state
  List<PansariProductEntry> _products = [];
  List<PansariVariantEntry> _variants = [];
  List<PansariDealEntry> _deals = [];
  List<PansariBundleEntry> _bundles = [];
  List<PansariBundleItemEntry> _bundleItems = [];
  List<PansariBillEntry> _bills = [];
  List<PansariBillItemEntry> _billItems = [];
  List<PansariDistributorClaimEntry> _claims = [];
  List<PansariBuyListItemEntry> _buyListItems = [];
  List<PansariExpenseEntry> _expenses = [];
  PansariOverheadConfigEntry? _overheadConfig;
  List<PansariDailyClosingEntry> _dailyClosings = [];
  List<ContactEntry> _contacts = [];
  List<BusinessContactLedgerEntry> _shopLedgers = [];
  Map<String, double> _consolidatedBalances = {};

  // Hoisted Counter POS State (Zero-Loss on rotation / layout switch)
  final List<PansariCartItem> _cart = [];
  String? _activeParkedBillId;
  String _numpadBuffer = '';
  String _numpadMode = 'rs'; // 'rs' | 'grams' | 'kg'
  PansariCatalogItem? _selectedVariantForInput;
  String? _selectedCustomerId;
  double _cashGiven = 0.0;
  String? _lastToalGuideMessage;
  bool _hasNegativeStockWarning = false;

  // Hoisted Catalog Filter State
  String _selectedBrandFilter = 'ALL';
  String _selectedCategoryFilter = 'ALL';
  String _searchQuery = '';
  String _khataAgingFilter = 'all'; // 'all'|'30_plus'|'60_plus'|'90_plus'|'over_limit'

  PansariViewModel(this._db, {PansariRepository? repository}) {
    _repo = repository ?? PansariRepositoryImpl(_db.pansariDao);
    _db.registerPortfolioContributor(
      (t) =>
          t.toUpperCase().contains('GROCERY') ||
          t.toUpperCase().contains('PANSARI'),
      (bizId) => _repo.computeLivePortfolioMetrics(bizId),
    );
  }

  void init(String businessId) {
    if (_businessId == businessId) return;
    _businessId = businessId;
    _cancelSubscriptions();

    _cart.clear();
    _activeParkedBillId = null;
    _numpadBuffer = '';
    _numpadMode = 'rs';
    _selectedVariantForInput = null;
    _selectedCustomerId = null;
    _cashGiven = 0.0;
    _lastToalGuideMessage = null;
    _hasNegativeStockWarning = false;
    _selectedBrandFilter = 'ALL';
    _selectedCategoryFilter = 'ALL';
    _searchQuery = '';

    _productsSub = _repo.watchProducts(businessId).listen((rows) {
      _products = rows;
      _safeNotify();
    });
    _variantsSub = _repo.watchVariants(businessId).listen((rows) {
      _variants = rows;
      _safeNotify();
    });
    _dealsSub = _repo.watchDeals(businessId).listen((rows) {
      _deals = rows;
      _safeNotify();
    });
    _bundlesSub = _repo.watchBundles(businessId).listen((rows) {
      _bundles = rows;
      _safeNotify();
    });
    _bundleItemsSub = _repo.watchBundleItems(businessId).listen((rows) {
      _bundleItems = rows;
      _safeNotify();
    });
    _billsSub = _repo.watchBills(businessId).listen((rows) {
      _bills = rows;
      _safeNotify();
    });
    _billItemsSub = _repo.watchBillItemsForBusiness(businessId).listen((rows) {
      _billItems = rows;
      _safeNotify();
    });
    _claimsSub = _repo.watchDistributorClaims(businessId).listen((rows) {
      _claims = rows;
      _safeNotify();
    });
    _buyListSub = _repo.watchBuyList(businessId).listen((rows) {
      _buyListItems = rows;
      _safeNotify();
    });
    _expensesSub = _repo.watchExpenses(businessId).listen((rows) {
      _expenses = rows;
      _safeNotify();
    });
    _overheadSub = _repo.watchOverheadConfig(businessId).listen((row) {
      _overheadConfig = row;
      _safeNotify();
    });
    _closingsSub = _repo.watchDailyClosings(businessId).listen((rows) {
      _dailyClosings = rows;
      _safeNotify();
    });
    _contactsSub = _db.watchContacts().listen((rows) {
      _contacts = rows;
      _refreshConsolidated();
    });
    _ledgersSub = _db.watchShopLedgers(businessId).listen((rows) {
      _shopLedgers = rows;
      _refreshConsolidated();
    });
  }

  Future<void> _refreshConsolidated() async {
    final map = await _db.getAllContactsConsolidatedBalances();
    if (_isDisposed) return;
    _consolidatedBalances = map;
    _safeNotify();
  }

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  void _cancelSubscriptions() {
    _productsSub?.cancel();
    _variantsSub?.cancel();
    _dealsSub?.cancel();
    _bundlesSub?.cancel();
    _bundleItemsSub?.cancel();
    _billsSub?.cancel();
    _billItemsSub?.cancel();
    _claimsSub?.cancel();
    _buyListSub?.cancel();
    _expensesSub?.cancel();
    _overheadSub?.cancel();
    _closingsSub?.cancel();
    _contactsSub?.cancel();
    _ledgersSub?.cancel();
  }

  @override
  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _cancelSubscriptions();
    super.dispose();
  }

  // ==========================================
  // GETTERS: CATALOG, DEALS, BUNDLES, BILLS
  // ==========================================

  List<PansariProductEntry> get products => _products;
  List<PansariVariantEntry> get variants => _variants;
  List<PansariDealEntry> get deals => _deals;
  List<PansariBillEntry> get bills => _bills;
  List<PansariBillItemEntry> get billItems => _billItems;
  List<PansariDistributorClaimEntry> get distributorClaims => _claims;
  List<PansariBuyListItemEntry> get buyListItems => _buyListItems;
  List<PansariExpenseEntry> get expenses => _expenses;
  PansariOverheadConfigEntry? get overheadConfig => _overheadConfig;
  List<PansariDailyClosingEntry> get dailyClosings => _dailyClosings;

  List<PansariCatalogItem> get catalogItems {
    final prodById = {for (final p in _products) p.id: p};
    final result = <PansariCatalogItem>[];
    for (final v in _variants) {
      final p = prodById[v.productId];
      if (p != null) {
        result.add(PansariCatalogItem(product: p, variant: v));
      }
    }
    return result;
  }

  List<String> get brands {
    final set = _products.map((p) => p.brandName).toSet().toList()..sort();
    return set;
  }

  List<String> get categories {
    final set = _products.map((p) => p.category).toSet().toList()..sort();
    return set;
  }

  String get selectedBrandFilter => _selectedBrandFilter;
  String get selectedCategoryFilter => _selectedCategoryFilter;
  String get searchQuery => _searchQuery;
  String get khataAgingFilter => _khataAgingFilter;

  void setBrandFilter(String brand) {
    _selectedBrandFilter = brand;
    _safeNotify();
  }

  void setCategoryFilter(String category) {
    _selectedCategoryFilter = category;
    _safeNotify();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _safeNotify();
  }

  void setKhataAgingFilter(String filter) {
    _khataAgingFilter = filter;
    _safeNotify();
  }

  List<PansariCatalogItem> get filteredCatalog {
    final q = _searchQuery.trim().toLowerCase();
    return catalogItems.where((item) {
      if (_selectedBrandFilter != 'ALL' &&
          item.product.brandName != _selectedBrandFilter) {
        return false;
      }
      if (_selectedCategoryFilter != 'ALL' &&
          item.product.category != _selectedCategoryFilter) {
        return false;
      }
      if (q.isNotEmpty) {
        final matchName = item.product.productName.toLowerCase().contains(q) ||
            item.product.urduName.toLowerCase().contains(q) ||
            item.product.brandName.toLowerCase().contains(q) ||
            item.variant.variantName.toLowerCase().contains(q) ||
            item.variant.skuCode.toLowerCase().contains(q) ||
            (item.variant.barcode?.toLowerCase().contains(q) ?? false);
        if (!matchName) return false;
      }
      return true;
    }).toList();
  }

  List<PansariCatalogItem> get speedDialItems {
    final marked = catalogItems.where((i) => i.variant.isSpeedDial).toList();
    if (marked.isNotEmpty) return marked;
    return catalogItems.take(8).toList();
  }

  List<PansariCatalogItem> get sachetFastBarItems =>
      catalogItems.where((i) => i.variant.isSachetFastBar).toList();

  List<PansariCatalogItem> get keyStaples =>
      catalogItems.where((i) => i.variant.isKeyStaple).toList();

  List<PansariCatalogItem> get lowStockItems =>
      catalogItems.where((i) => i.isLowStock).toList();

  List<PansariBundleWithItems> get bundlesWithItems {
    final catByVarId = {for (final c in catalogItems) c.variant.id: c};
    return _bundles.map((b) {
      final items = _bundleItems
          .where((bi) => bi.bundleId == b.id)
          .map(
            (bi) => PansariBundleItemDetail(
              bundleItem: bi,
              catalogItem: catByVarId[bi.variantId],
            ),
          )
          .toList();
      return PansariBundleWithItems(bundle: b, items: items);
    }).toList();
  }

  List<PansariBillEntry> get parkedBills =>
      _bills.where((b) => b.paymentStatus == 'parked').toList();

  // ==========================================
  // COUNTER POS & HYBRID CASIO NUMPAD
  // ==========================================

  List<PansariCartItem> get cart => List.unmodifiable(_cart);
  String? get activeParkedBillId => _activeParkedBillId;
  String get numpadBuffer => _numpadBuffer;
  String get numpadMode => _numpadMode;
  PansariCatalogItem? get selectedVariantForInput => _selectedVariantForInput;
  String? get selectedCustomerId => _selectedCustomerId;
  double get cashGiven => _cashGiven;
  String? get lastToalGuideMessage => _lastToalGuideMessage;
  bool get hasNegativeStockWarning => _hasNegativeStockWarning;

  double get cartTotal =>
      _cart.fold<double>(0.0, (sum, item) => sum + item.lineTotal);
  double get cartCost =>
      _cart.fold<double>(0.0, (sum, item) => sum + item.lineCost);
  double get cartProfit => cartTotal - cartCost;
  double get baqaya => _cashGiven > cartTotal ? (_cashGiven - cartTotal) : 0.0;

  double get numpadNumericValue => double.tryParse(_numpadBuffer) ?? 0.0;

  /// Mode A: Price-Filtered Smart Match (typing "20" displays all Rs. 20 items)
  List<PansariCatalogItem> get priceMatchedItems {
    final val = numpadNumericValue;
    if (val <= 0 || _numpadMode != 'rs') return const [];
    return catalogItems
        .where((c) => (c.variant.salePrice - val).abs() < 0.01)
        .toList();
  }

  /// Live Toal Guide preview whenever Rs. mode + loose item + buffer > 0
  ToalCalculationResult? get liveToalPreview {
    final val = numpadNumericValue;
    final item = _selectedVariantForInput;
    if (val <= 0 || item == null) return null;
    if (_numpadMode == 'rs') {
      return _toalUseCase.fromRupees(
        customerRupees: val,
        pricePerKg: item.variant.salePrice,
        costPerKg: item.variant.purchasePrice,
      );
    } else if (_numpadMode == 'grams') {
      return _toalUseCase.fromGrams(
        grams: val,
        pricePerKg: item.variant.salePrice,
        costPerKg: item.variant.purchasePrice,
      );
    } else {
      return _toalUseCase.fromKg(
        kg: val,
        pricePerKg: item.variant.salePrice,
        costPerKg: item.variant.purchasePrice,
      );
    }
  }

  void tapNumpadDigit(String digit) {
    if (digit == '.' && _numpadBuffer.contains('.')) return;
    if (_numpadBuffer.length >= 9) return;
    _numpadBuffer = _numpadBuffer == '0' && digit != '.'
        ? digit
        : '$_numpadBuffer$digit';
    _safeNotify();
  }

  void clearNumpad() {
    _numpadBuffer = '';
    _lastToalGuideMessage = null;
    _safeNotify();
  }

  void setNumpadMode(String mode) {
    _numpadMode = mode;
    _safeNotify();
  }

  void setSelectedCustomer(String? customerId) {
    _selectedCustomerId = customerId;
    // Re-evaluate customer custom deals on cart items
    for (int i = 0; i < _cart.length; i++) {
      final line = _cart[i];
      if (line.variantId == null || line.toalGrams != null) continue;
      final catItem = catalogItems
          .where((c) => c.variant.id == line.variantId)
          .firstOrNull;
      if (catItem != null) {
        final resolved = _priceUseCase.execute(
          variant: catItem.variant,
          quantity: line.quantity,
          deals: _deals,
          customerId: customerId,
        );
        _cart[i] = line.copyWith(
          unitPrice: resolved.unitPrice,
          appliedDealLabel: resolved.appliedDealLabel,
        );
      }
    }
    _safeNotify();
  }

  void setCashGiven(double amount) {
    _cashGiven = amount < 0 ? 0.0 : amount;
    _safeNotify();
  }

  void selectCatalogItemForPos(PansariCatalogItem item) {
    final val = numpadNumericValue;
    if (val > 0) {
      _selectedVariantForInput = item;
      applyNumpadEnter();
      return;
    }

    if (item.product.inventoryType == 'loose') {
      _selectedVariantForInput = item;
      _safeNotify();
    } else {
      _selectedVariantForInput = item;
      _addVariantToCart(item: item, quantity: 1.0);
    }
  }

  void applyNumpadEnter() {
    final item = _selectedVariantForInput;
    final val = numpadNumericValue;
    if (item == null || val <= 0) return;

    if (_numpadMode == 'rs') {
      if (item.product.inventoryType == 'loose' ||
          item.variant.unit.toLowerCase() == 'kg') {
        final toal = _toalUseCase.fromRupees(
          customerRupees: val,
          pricePerKg: item.variant.salePrice,
          costPerKg: item.variant.purchasePrice,
        );
        _addToalRupeeItem(item, toal);
        _lastToalGuideMessage =
            'TOAL GUIDE: ${toal.gramsToWeigh.toStringAsFixed(0)} GRAMS (${item.product.productName})';
      } else {
        // Packaged item in Rs mode: if val matches retail price -> 1 unit; else qty = 1
        _addVariantToCart(item: item, quantity: 1.0);
      }
    } else if (_numpadMode == 'grams') {
      final kg = val / 1000.0;
      _addVariantToCart(item: item, quantity: kg);
    } else {
      _addVariantToCart(item: item, quantity: val);
    }
    _numpadBuffer = '';
    _safeNotify();
  }

  /// Weight quick-multiplier keys: 1 Paao (0.25kg), 500g (0.5kg), 1 Kg (1.0kg)
  void applyWeightMultiplier(double kgMultiplier) {
    final item = _selectedVariantForInput;
    if (item == null) return;
    final val = numpadNumericValue;
    // If user punched e.g. `1.5` then tapped `[ Kg ]`, apply `1.5 * 1.0`
    final qty = val > 0 ? val * kgMultiplier : kgMultiplier;
    _addVariantToCart(item: item, quantity: qty);
    _numpadBuffer = '';
    _safeNotify();
  }

  void _addToalRupeeItem(PansariCatalogItem item, ToalCalculationResult toal) {
    _checkLowOrNegativeStock(item, toal.quantityKg);
    _cart.add(
      PansariCartItem(
        variantId: item.variant.id,
        itemName:
            '${item.product.productName} (Rs. ${toal.totalPrice.toStringAsFixed(0)})',
        urduName:
            '${item.product.urduName} (${toal.gramsToWeigh.toStringAsFixed(0)}g)',
        unitLabel: 'kg',
        quantity: toal.quantityKg,
        unitPrice: item.variant.salePrice,
        unitCost: item.variant.purchasePrice,
        toalGrams: toal.gramsToWeigh,
        appliedDealLabel: 'Toal ${toal.gramsToWeigh.toStringAsFixed(0)}g',
      ),
    );
  }

  void _addVariantToCart({
    required PansariCatalogItem item,
    required double quantity,
  }) {
    if (quantity <= 0) return;
    final existingIdx = _cart.indexWhere(
        (c) => c.variantId == item.variant.id && c.toalGrams == null);
    final newQty =
        existingIdx >= 0 ? _cart[existingIdx].quantity + quantity : quantity;

    _checkLowOrNegativeStock(item, newQty);

    final resolved = _priceUseCase.execute(
      variant: item.variant,
      quantity: newQty,
      deals: _deals,
      customerId: _selectedCustomerId,
    );

    final cartLine = PansariCartItem(
      variantId: item.variant.id,
      itemName: '${item.product.brandName} ${item.product.productName}'.trim(),
      urduName: item.product.urduName,
      unitLabel: item.variant.unit,
      quantity: newQty,
      unitPrice: resolved.unitPrice,
      unitCost: item.variant.purchasePrice,
      appliedDealLabel: resolved.appliedDealLabel,
    );

    if (existingIdx >= 0) {
      _cart[existingIdx] = cartLine;
    } else {
      _cart.add(cartLine);
    }
    _safeNotify();
  }

  void _checkLowOrNegativeStock(PansariCatalogItem item, double qtyNeeded) {
    if (item.variant.currentStock - qtyNeeded < 0) {
      _hasNegativeStockWarning = true;
    }
  }

  /// Mode B: Casio Numpad Bypass (Unregistered / Custom Item)
  void addCasioCustomItem({String label = 'Custom Item'}) {
    final amount = numpadNumericValue;
    if (amount <= 0) return;
    _cart.add(
      PansariCartItem(
        variantId: null,
        itemName: label,
        urduName: 'متفرق / کھلا سامان',
        unitLabel: 'pcs',
        quantity: 1.0,
        unitPrice: amount,
        unitCost: 0.0,
      ),
    );
    _numpadBuffer = '';
    _safeNotify();
  }

  /// Mode C: Sachet & Hanging Strip 1-Tap Fast Bar
  void addSachetFastItem(PansariCatalogItem item) {
    _addVariantToCart(item: item, quantity: 1.0);
  }

  /// Barcode 0.5s Scanner Match
  bool scanBarcode(String code) {
    final clean = code.trim();
    if (clean.isEmpty) return false;
    final match = catalogItems
        .where((c) => c.variant.barcode == clean || c.variant.skuCode == clean)
        .firstOrNull;
    if (match == null) return false;
    _addVariantToCart(item: match, quantity: 1.0);
    return true;
  }

  /// Bachat Rashan Bundle 1-Tap Add (deducts all component items on checkout)
  void addRashanBundleToCart(PansariBundleWithItems bundleWithItems) {
    final items = bundleWithItems.items;
    if (items.isEmpty) return;

    double retailSum = 0.0;
    for (final it in items) {
      final price = it.catalogItem?.variant.salePrice ?? 0.0;
      retailSum += price * it.bundleItem.quantity;
    }
    final ratio = retailSum > 0
        ? (bundleWithItems.bundle.bundlePrice / retailSum)
        : 1.0;

    for (final it in items) {
      final cat = it.catalogItem;
      if (cat == null) continue;
      final qty = it.bundleItem.quantity;
      _checkLowOrNegativeStock(cat, qty);
      _cart.add(
        PansariCartItem(
          variantId: cat.variant.id,
          itemName: '${cat.product.productName} (${bundleWithItems.bundle.bundleName})',
          urduName: '${cat.product.urduName} (${bundleWithItems.bundle.urduName})',
          unitLabel: cat.variant.unit,
          quantity: qty,
          unitPrice: cat.variant.salePrice * ratio,
          unitCost: cat.variant.purchasePrice,
          appliedDealLabel: bundleWithItems.bundle.bundleName,
        ),
      );
    }
    _safeNotify();
  }

  void removeCartItemAt(int index) {
    if (index < 0 || index >= _cart.length) return;
    _cart.removeAt(index);
    _recomputeNegativeStockFlag();
    _safeNotify();
  }

  void clearCart() {
    _cart.clear();
    _activeParkedBillId = null;
    _cashGiven = 0.0;
    _lastToalGuideMessage = null;
    _hasNegativeStockWarning = false;
    _safeNotify();
  }

  void _recomputeNegativeStockFlag() {
    bool neg = false;
    final varMap = {for (final v in _variants) v.id: v};
    for (final line in _cart) {
      if (line.variantId != null) {
        final v = varMap[line.variantId!];
        if (v != null && (v.currentStock - line.quantity) < 0) {
          neg = true;
          break;
        }
      }
    }
    _hasNegativeStockWarning = neg;
  }

  // ==========================================
  // CHECKOUT (CASH / UDHAAR / PARK & RESUME)
  // ==========================================

  Future<String?> checkoutCash({double? cashReceived}) async {
    final bizId = _businessId;
    if (bizId == null || _cart.isEmpty) return null;
    final effectiveCash = cashReceived ?? (_cashGiven > 0 ? _cashGiven : cartTotal);
    final billId = await _repo.checkoutCart(
      businessId: bizId,
      items: List.of(_cart),
      paymentStatus: 'paid_cash',
      customerId: _selectedCustomerId,
      cashReceived: effectiveCash,
      existingParkedBillId: _activeParkedBillId,
    );
    clearCart();
    return billId;
  }

  Future<String?> checkoutUdhaar({
    required String customerId,
    double cashPaidToday = 0.0,
  }) async {
    final bizId = _businessId;
    if (bizId == null || _cart.isEmpty) return null;
    final billId = await _repo.checkoutCart(
      businessId: bizId,
      items: List.of(_cart),
      paymentStatus: 'unpaid_udhaar',
      customerId: customerId,
      cashReceived: cashPaidToday,
      existingParkedBillId: _activeParkedBillId,
    );
    if (cashPaidToday > 0) {
      await _db.recordLedgerTransaction(
        businessId: bizId,
        contactId: customerId,
        txType: 'CREDIT',
        amount: cashPaidToday,
        notes: 'Cash Paid Today on Sauda Bill',
      );
    }
    clearCart();
    return billId;
  }

  /// Mode D: Park / Hold Customer Bill
  Future<String?> parkCurrentBill({String? note}) async {
    final bizId = _businessId;
    if (bizId == null || _cart.isEmpty) return null;
    final billId = await _repo.checkoutCart(
      businessId: bizId,
      items: List.of(_cart),
      paymentStatus: 'parked',
      customerId: _selectedCustomerId,
      customerNote: note ?? 'Parked Customer',
      existingParkedBillId: _activeParkedBillId,
    );
    clearCart();
    return billId;
  }

  Future<void> resumeParkedBill(PansariBillEntry parkedBill) async {
    final items = await _repo.getBillItems(parkedBill.id);
    if (_isDisposed) return;
    _cart.clear();
    _activeParkedBillId = parkedBill.id;
    _selectedCustomerId = parkedBill.customerId;
    for (final bi in items) {
      _cart.add(
        PansariCartItem(
          variantId: bi.variantId,
          itemName: bi.itemNameSnapshot,
          urduName: bi.itemNameSnapshot,
          unitLabel: bi.unitLabel,
          quantity: bi.quantity,
          unitPrice: bi.unitPrice,
          unitCost: bi.unitCostSnapshot,
        ),
      );
    }
    _recomputeNegativeStockFlag();
    _safeNotify();
  }

  Future<void> discardParkedBill(String billId) async {
    await _repo.deleteParkedBill(billId);
  }

  // ==========================================
  // BRAND-FIRST VAN INWARD & DEALS & CATALOG
  // ==========================================

  Future<void> loadStarterCatalog() async {
    final bizId = _businessId;
    if (bizId == null) return;
    await _repo.seedStarterCatalog(bizId);
  }

  Future<String?> addProductWithVariant({
    required String brandName,
    required String category,
    required String productName,
    required String urduName,
    required String inventoryType,
    required String skuCode,
    required String variantName,
    required String sizeLabel,
    required String unit,
    String? barcode,
    required double cartonPackQty,
    required double cartonCost,
    required double purchasePrice,
    required double salePrice,
    double initialStock = 0.0,
    double minReorderLevel = 5.0,
    bool isSachetFastBar = false,
    bool isKeyStaple = false,
    bool isSpeedDial = false,
  }) async {
    final bizId = _businessId;
    if (bizId == null) return null;
    return _repo.addProductWithVariant(
      businessId: bizId,
      brandName: brandName,
      category: category,
      productName: productName,
      urduName: urduName,
      inventoryType: inventoryType,
      skuCode: skuCode,
      variantName: variantName,
      sizeLabel: sizeLabel,
      unit: unit,
      barcode: barcode,
      cartonPackQty: cartonPackQty,
      cartonCost: cartonCost,
      purchasePrice: purchasePrice,
      salePrice: salePrice,
      initialStock: initialStock,
      minReorderLevel: minReorderLevel,
      isSachetFastBar: isSachetFastBar,
      isKeyStaple: isKeyStaple,
      isSpeedDial: isSpeedDial,
    );
  }

  Future<UnpackCartonResult?> receiveVanInward({
    required PansariVariantEntry variant,
    required double cartonsReceived,
    double? overrideCartonCost,
    bool isFreeBonus = false,
    double? explicitBonusUnits,
    String? supplierId,
    String? invoiceNumber,
    int paymentCycleDays = 0,
    double cashPaidToVan = 0.0,
  }) async {
    final bizId = _businessId;
    if (bizId == null) return null;
    final effectiveCartonCost = overrideCartonCost ?? variant.cartonCost;
    final result = _unpackUseCase.execute(
      currentStock: variant.currentStock,
      currentUnitCost: variant.purchasePrice,
      cartonPackQty: variant.cartonPackQty,
      cartonCost: effectiveCartonCost,
      cartonsReceived: cartonsReceived,
      isFreeBonus: isFreeBonus,
      explicitBonusUnits: explicitBonusUnits,
    );

    await _repo.receiveVanStock(
      businessId: bizId,
      variantId: variant.id,
      cartonsReceived: cartonsReceived,
      cartonCost: effectiveCartonCost,
      newStock: result.newStock,
      newPurchasePrice: result.newWeightedUnitCost,
      unitsAdded: result.unitsAdded,
      isFreeBonus: isFreeBonus,
      supplierId: supplierId,
      invoiceNumber: invoiceNumber,
      paymentCycleDays: paymentCycleDays,
      cashPaidToVan: cashPaidToVan,
    );
    return result;
  }

  Future<void> saveDeal({
    required String variantId,
    required String dealType,
    String? contactId,
    required double minQuantity,
    required double dealUnitPrice,
    double? dealTotalPrice,
    required String label,
  }) async {
    final bizId = _businessId;
    if (bizId == null) return;
    await _repo.upsertDeal(
      businessId: bizId,
      variantId: variantId,
      dealType: dealType,
      contactId: contactId,
      minQuantity: minQuantity,
      dealUnitPrice: dealUnitPrice,
      dealTotalPrice: dealTotalPrice,
      label: label,
    );
  }

  Future<void> deleteDeal(String dealId) => _repo.deleteDeal(dealId);

  Future<void> createRashanBundle({
    required String bundleName,
    required String urduName,
    required double bundlePrice,
    required double retailTotal,
    required List<({String variantId, double quantity})> items,
  }) async {
    final bizId = _businessId;
    if (bizId == null) return;
    await _repo.createBundle(
      businessId: bizId,
      bundleName: bundleName,
      urduName: urduName,
      bundlePrice: bundlePrice,
      retailTotal: retailTotal,
      items: items,
    );
  }

  // ==========================================
  // 360° SAUDA KHATA & DISTRIBUTOR CLAIMS
  // ==========================================

  List<PansariKhataAccount> get allKhataAccounts {
    final now = DateTime.now();
    final contactById = {for (final c in _contacts) c.id: c};
    final result = <PansariKhataAccount>[];
    for (final ledger in _shopLedgers) {
      final contact = contactById[ledger.contactId];
      if (contact == null) continue;
      final days = ledger.lastTxDate != null
          ? now.difference(ledger.lastTxDate!).inDays
          : 0;
      String aging = 'current';
      if (ledger.currentBalance > 0) {
        if (days >= 90) {
          aging = '90_plus';
        } else if (days >= 60) {
          aging = '60_plus';
        } else if (days >= 30) {
          aging = '30_plus';
        }
      }
      final overLimit =
          ledger.creditLimit > 0 && ledger.currentBalance > ledger.creditLimit;
      result.add(
        PansariKhataAccount(
          contact: contact,
          ledger: ledger,
          consolidatedBalance:
              _consolidatedBalances[contact.id] ?? ledger.currentBalance,
          daysSinceLastTx: days,
          agingBucket: aging,
          isOverCreditLimit: overLimit,
        ),
      );
    }
    return result;
  }

  List<PansariKhataAccount> get customerKhataAccounts {
    final base = allKhataAccounts
        .where((a) => a.contact.contactType != 'DISTRIBUTOR')
        .toList();
    switch (_khataAgingFilter) {
      case '30_plus':
        return base
            .where((a) => a.ledger.currentBalance > 0 && a.daysSinceLastTx >= 30)
            .toList();
      case '60_plus':
        return base
            .where((a) => a.ledger.currentBalance > 0 && a.daysSinceLastTx >= 60)
            .toList();
      case '90_plus':
        return base
            .where((a) => a.ledger.currentBalance > 0 && a.daysSinceLastTx >= 90)
            .toList();
      case 'over_limit':
        return base.where((a) => a.isOverCreditLimit).toList();
      default:
        return base;
    }
  }

  List<PansariKhataAccount> get distributorKhataAccounts => allKhataAccounts
      .where((a) =>
          a.contact.contactType == 'DISTRIBUTOR' ||
          a.contact.contactType == 'BOTH')
      .toList();

  double get totalCustomerReceivable => allKhataAccounts
      .where((a) =>
          a.contact.contactType != 'DISTRIBUTOR' && a.ledger.currentBalance > 0)
      .fold(0.0, (sum, a) => sum + a.ledger.currentBalance);

  double get totalDistributorPayable => allKhataAccounts
      .where((a) => a.ledger.currentBalance < 0)
      .fold(0.0, (sum, a) => sum + a.ledger.currentBalance.abs());

  bool willCustomerExceedCreditLimit(String customerId, {double paidToday = 0.0}) {
    final acc = allKhataAccounts
        .where((a) => a.contact.id == customerId)
        .firstOrNull;
    if (acc == null || acc.ledger.creditLimit <= 0) return false;
    final projected = acc.ledger.currentBalance + cartTotal - paidToday;
    return projected > acc.ledger.creditLimit;
  }

  Future<String?> quickAddContact({
    required String name,
    required String phone,
    String contactType = 'CUSTOMER',
    String? streetAddress,
    double creditLimit = 0.0,
    double initialBalance = 0.0,
  }) async {
    final bizId = _businessId;
    if (bizId == null) return null;
    final note = streetAddress?.trim().isNotEmpty == true
        ? 'Address: ${streetAddress!.trim()}'
        : null;
    final id = await _db.createContactAndLedger(
      businessId: bizId,
      name: name.trim(),
      phone: phone.trim(),
      contactType: contactType,
      creditLimit: creditLimit,
      initialBalance: initialBalance,
      openingNotes: note,
    );
    await _refreshConsolidated();
    return id;
  }

  Future<void> recordCustomerPayment({
    required String contactId,
    required double amount,
    String? notes,
  }) async {
    final bizId = _businessId;
    if (bizId == null || amount <= 0) return;
    await _db.recordLedgerTransaction(
      businessId: bizId,
      contactId: contactId,
      txType: 'CREDIT',
      amount: amount,
      notes: notes ?? 'Khata Wasooli',
    );
    await _refreshConsolidated();
  }

  Future<void> recordDistributorPayment({
    required String supplierId,
    required double amount,
    String? notes,
  }) async {
    final bizId = _businessId;
    if (bizId == null || amount <= 0) return;
    await _db.recordLedgerTransaction(
      businessId: bizId,
      contactId: supplierId,
      txType: 'SUPPLIER_PAY',
      amount: amount,
      notes: notes ?? 'Distributor Payment',
    );
    await _repo.addExpense(
      businessId: bizId,
      category: 'van_cash_paid',
      title: notes ?? 'Distributor Payment',
      amount: amount,
      deductsFromGalla: true,
    );
    await _refreshConsolidated();
  }

  Future<void> recordDistributorInvoiceAndClaim({
    required String supplierId,
    required String invoiceNumber,
    int paymentCycleDays = 0,
    double deliveryAmount = 0.0,
    required double claimAmount,
    String? claimNotes,
  }) async {
    final bizId = _businessId;
    if (bizId == null) return;
    await _repo.recordDistributorClaim(
      businessId: bizId,
      supplierId: supplierId,
      invoiceNumber: invoiceNumber,
      paymentCycleDays: paymentCycleDays,
      deliveryAmount: deliveryAmount,
      claimAmount: claimAmount,
      claimNotes: claimNotes,
    );
    await _refreshConsolidated();
  }

  Stream<List<LedgerTransactionEntry>> watchContactTransactions(
      String contactId) {
    return _db.watchContactTransactions(_businessId ?? '', contactId);
  }

  Future<void> markTransactionSettledInPlace(
    String txId, {
    String? settleNote,
  }) async {
    await _db.markTransactionSettledInPlace(
      txId: txId,
      settleNote: settleNote,
    );
    await _refreshConsolidated();
  }

  String buildCustomerWhatsAppStatement({
    required PansariKhataAccount account,
    required String shopName,
    required bool isUrdu,
    double? todayBill,
    double? todayPaid,
  }) {
    final name = account.contact.name;
    final bal = account.ledger.currentBalance.toStringAsFixed(0);
    if (isUrdu) {
      final extra = (todayBill != null && todayBill > 0)
          ? ' تفصیل: آج کا سودا Rs. ${todayBill.toStringAsFixed(0)}, جمع Rs. ${(todayPaid ?? 0).toStringAsFixed(0)}۔'
          : '';
      return 'السلام علیکم $name! $shopName پر آپ کا کل بقایا بیلنس Rs. $bal ہے۔$extra برائے مہربانی ادائیگی فرما دیں۔ شکریہ!';
    }
    final extra = (todayBill != null && todayBill > 0)
        ? ' Details: Today Sauda Rs. ${todayBill.toStringAsFixed(0)}, Paid Rs. ${(todayPaid ?? 0).toStringAsFixed(0)}.'
        : '';
    return 'Assalam-o-Alaikum $name! Your total outstanding balance at $shopName is Rs. $bal.$extra Please settle at your convenience. Thank you!';
  }

  // ==========================================
  // SMART BUY LIST & PERIODIC STOCK AUDIT
  // ==========================================

  Future<void> addBuyListItem({
    String? variantId,
    required String itemName,
    String? supplierName,
    required String neededQtyLabel,
  }) async {
    final bizId = _businessId;
    if (bizId == null) return;
    await _repo.addBuyListItem(
      businessId: bizId,
      variantId: variantId,
      itemName: itemName,
      supplierName: supplierName,
      neededQtyLabel: neededQtyLabel,
    );
  }

  Future<void> toggleBuyListOrdered(String id, bool isOrdered) =>
      _repo.toggleBuyListOrdered(id, isOrdered);

  Future<void> deleteBuyListItem(String id) => _repo.deleteBuyListItem(id);

  String buildBuyListWhatsAppText({
    required String shopName,
    String? supplierName,
    required bool isUrdu,
  }) {
    final pending = _buyListItems.where((b) => !b.isOrdered).toList();
    final header = isUrdu
        ? 'السلام علیکم${supplierName != null ? " $supplierName" : ""}! $shopName کے لیے کل یہ مال لے کر آنا:'
        : 'Assalam-o-Alaikum${supplierName != null ? " $supplierName" : ""}! Order list for $shopName:';
    final lines = <String>[header];
    for (int i = 0; i < pending.length; i++) {
      lines.add('${i + 1}. ${pending[i].itemName} - ${pending[i].neededQtyLabel}');
    }
    lines.add(isUrdu ? 'شکریہ!' : 'Thank you!');
    return lines.join('\n');
  }

  PeriodicStockAuditResult previewPeriodicAudit({
    required double beginningStock,
    required double stockReceived,
    required double currentShelfStock,
    required double unitCost,
    required double retailSalePrice,
  }) {
    return _periodicUseCase.execute(
      beginningStock: beginningStock,
      stockReceived: stockReceived,
      currentShelfStock: currentShelfStock,
      unitCost: unitCost,
      retailSalePrice: retailSalePrice,
    );
  }

  Future<void> commitPeriodicStockCalibration(
    String variantId,
    double actualShelfStock,
  ) =>
      _repo.calibratePeriodicStock(
        variantId: variantId,
        actualShelfStock: actualShelfStock,
      );

  // ==========================================
  // OPEX & 3-MINUTE EVENING CLOSING AUDIT
  // ==========================================

  Future<void> recordPettyExpense({
    required String category,
    required String title,
    required double amount,
    bool deductsFromGalla = true,
  }) async {
    final bizId = _businessId;
    if (bizId == null || amount <= 0) return;
    await _repo.addExpense(
      businessId: bizId,
      category: category,
      title: title,
      amount: amount,
      deductsFromGalla: deductsFromGalla,
    );
  }

  Future<void> saveOverheadConfig({
    required double monthlyRent,
    required double monthlyElectricity,
    required double monthlyCommitteeAndEquip,
  }) async {
    final bizId = _businessId;
    if (bizId == null) return;
    await _repo.saveOverheadConfig(
      businessId: bizId,
      monthlyRent: monthlyRent,
      monthlyElectricity: monthlyElectricity,
      monthlyCommitteeAndEquip: monthlyCommitteeAndEquip,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  double get todayCashSales {
    final now = DateTime.now();
    return _bills
        .where((b) => _isSameDay(b.createdAt, now) && b.paymentStatus == 'paid_cash')
        .fold(0.0, (s, b) => s + b.totalAmount);
  }

  double get todayUdhaarGiven {
    final now = DateTime.now();
    return _bills
        .where((b) =>
            _isSameDay(b.createdAt, now) && b.paymentStatus == 'unpaid_udhaar')
        .fold(0.0, (s, b) => s + b.totalAmount);
  }

  double get todayBilledSales {
    final now = DateTime.now();
    return _bills
        .where((b) => _isSameDay(b.createdAt, now) && b.paymentStatus != 'parked')
        .fold(0.0, (s, b) => s + b.totalAmount);
  }

  double get todayBilledCogs {
    final now = DateTime.now();
    return _bills
        .where((b) => _isSameDay(b.createdAt, now) && b.paymentStatus != 'parked')
        .fold(0.0, (s, b) => s + b.totalCost);
  }

  double get todayPettyExpenses {
    final now = DateTime.now();
    return _expenses
        .where(
            (e) => _isSameDay(e.createdAt, now) && e.category != 'van_cash_paid')
        .fold(0.0, (s, e) => s + e.amount);
  }

  double get todayCashPaidToVans {
    final now = DateTime.now();
    return _expenses
        .where(
            (e) => _isSameDay(e.createdAt, now) && e.category == 'van_cash_paid')
        .fold(0.0, (s, e) => s + e.amount);
  }

  double get todayProratedOverhead {
    final ovh = _overheadConfig;
    if (ovh == null) return 0.0;
    return (ovh.monthlyRent +
            ovh.monthlyElectricity +
            ovh.monthlyCommitteeAndEquip) /
        30.0;
  }

  bool _isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  double get monthlyBilledSales {
    final now = DateTime.now();
    return _bills
        .where(
            (b) => _isSameMonth(b.createdAt, now) && b.paymentStatus != 'parked')
        .fold(0.0, (s, b) => s + b.totalAmount);
  }

  double get monthlyBilledCogs {
    final now = DateTime.now();
    return _bills
        .where(
            (b) => _isSameMonth(b.createdAt, now) && b.paymentStatus != 'parked')
        .fold(0.0, (s, b) => s + b.totalCost);
  }

  double get monthlyGrossProfit => monthlyBilledSales - monthlyBilledCogs;

  double get monthlyPettyExpenses {
    final now = DateTime.now();
    return _expenses
        .where((e) =>
            _isSameMonth(e.createdAt, now) && e.category != 'van_cash_paid')
        .fold(0.0, (s, e) => s + e.amount);
  }

  double get monthlyOverheadCost {
    final ovh = _overheadConfig;
    if (ovh == null) return 0.0;
    return ovh.monthlyRent +
        ovh.monthlyElectricity +
        ovh.monthlyCommitteeAndEquip;
  }

  double get monthlyNetOperatingProfit =>
      monthlyGrossProfit - (monthlyPettyExpenses + monthlyOverheadCost);

  DailyClosingAuditResult previewDailyClosing({
    required double openingGalla,
    required double physicalCashCounted,
    double khataRecoveriesToday = 0.0,
    Map<String, double> stapleClosingCounts = const {},
    bool includeStapleAuditInPnl = false,
  }) {
    final prodById = {for (final p in _products) p.id: p};
    final stapleInputs = <KeyStapleAuditInput>[];
    for (final v in _variants.where((v) => v.isKeyStaple)) {
      if (!stapleClosingCounts.containsKey(v.id)) continue;
      final p = prodById[v.productId];
      stapleInputs.add(
        KeyStapleAuditInput(
          variantId: v.id,
          itemName: p?.productName ?? v.variantName,
          unit: v.unit,
          openingCount: v.beginningStock,
          receivedToday: v.stockReceivedInPeriod,
          closingCount: stapleClosingCounts[v.id] ?? v.currentStock,
          minReorderLevel: v.minReorderLevel,
          unitCost: v.purchasePrice,
          salePrice: v.salePrice,
        ),
      );
    }

    return _closingUseCase.execute(
      openingGalla: openingGalla,
      cashSales: todayCashSales,
      khataRecoveries: khataRecoveriesToday,
      dailyPettyExpenses: todayPettyExpenses,
      cashPaidToVans: todayCashPaidToVans,
      physicalCashCounted: physicalCashCounted,
      billedSalesTotal: todayBilledSales,
      billedCogsTotal: todayBilledCogs,
      monthlyRent: _overheadConfig?.monthlyRent ?? 0.0,
      monthlyElectricity: _overheadConfig?.monthlyElectricity ?? 0.0,
      monthlyCommitteeAndEquip:
          _overheadConfig?.monthlyCommitteeAndEquip ?? 0.0,
      keyStaples: stapleInputs,
      includeStapleAuditInPnl: includeStapleAuditInPnl,
    );
  }

  Future<DailyClosingAuditResult?> lockDailyClosing({
    required double openingGalla,
    required double physicalCashCounted,
    double khataRecoveriesToday = 0.0,
    Map<String, double> stapleClosingCounts = const {},
    bool includeStapleAuditInPnl = false,
  }) async {
    final bizId = _businessId;
    if (bizId == null) return null;

    final result = previewDailyClosing(
      openingGalla: openingGalla,
      physicalCashCounted: physicalCashCounted,
      khataRecoveriesToday: khataRecoveriesToday,
      stapleClosingCounts: stapleClosingCounts,
      includeStapleAuditInPnl: includeStapleAuditInPnl,
    );

    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    await _repo.saveDailyClosing(
      businessId: bizId,
      dateStr: dateStr,
      openingGalla: openingGalla,
      closingPhysicalCash: physicalCashCounted,
      expectedCash: result.expectedCash,
      variance: result.gallaVariance,
      totalSales: result.totalSales,
      totalCogs: result.totalCogs,
      pettyOpEx: result.pettyOpEx,
      proratedOverhead: result.totalProratedOverhead,
      netProfit: result.netOperatingProfit,
      rentReserve: result.proratedRent,
      electricityReserve: result.proratedElectricity,
      isLocked: true,
    );

    // Calibrate audited key staples & auto-populate Tomorrow's Mandi Buy List
    for (final s in result.stapleResults) {
      await _repo.calibratePeriodicStock(
        variantId: s.variantId,
        actualShelfStock: s.closingCount,
      );
      if (s.needsBuyList) {
        await _repo.addBuyListItem(
          businessId: bizId,
          variantId: s.variantId,
          itemName: s.itemName,
          neededQtyLabel:
              '${s.reorderNeededQty.toStringAsFixed(0)} ${s.unit}',
        );
      }
    }

    return result;
  }

  String buildDailyAuditWhatsAppSlip(
    DailyClosingAuditResult audit, {
    required String shopName,
    required bool isUrdu,
    double khataRecoveriesToday = 0.0,
  }) {
    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    final mandiList = audit.stapleResults
        .where((s) => s.needsBuyList)
        .map((s) => '${s.itemName} (${s.reorderNeededQty.toStringAsFixed(0)} ${s.unit})')
        .join(', ');

    if (isUrdu) {
      final statusWord = audit.gallaStatus == 'matched'
          ? 'بالکل ٹھیک'
          : 'فرق: Rs. ${audit.gallaVariance.toStringAsFixed(0)}';
      return '📊 $shopName — روزانہ آڈٹ رپورٹ ($dateStr):\n'
          '• کل بکری: Rs. ${audit.totalSales.toStringAsFixed(0)}\n'
          '• آج کا ادھار دیا: Rs. ${todayUdhaarGiven.toStringAsFixed(0)} | وصول ہوا: Rs. ${khataRecoveriesToday.toStringAsFixed(0)}\n'
          '• آج کے اخراجات: Rs. ${audit.pettyOpEx.toStringAsFixed(0)}\n'
          '• گلے میں نقد: Rs. ${audit.physicalCashCounted.toStringAsFixed(0)} ($statusWord)\n'
          '• آج کا خالص منافع: Rs. ${audit.netOperatingProfit.toStringAsFixed(0)}'
          '${mandiList.isNotEmpty ? '\n• کل منڈی سے لانا ہے: $mandiList' : ''}';
    }
    final statusWord = audit.gallaStatus == 'matched'
        ? 'Matched'
        : 'Variance: Rs. ${audit.gallaVariance.toStringAsFixed(0)}';
    return '📊 $shopName — Daily Audit Report ($dateStr):\n'
        '• Total Sales: Rs. ${audit.totalSales.toStringAsFixed(0)}\n'
        '• Udhaar Issued: Rs. ${todayUdhaarGiven.toStringAsFixed(0)} | Recovered: Rs. ${khataRecoveriesToday.toStringAsFixed(0)}\n'
        '• Daily Expenses: Rs. ${audit.pettyOpEx.toStringAsFixed(0)}\n'
        '• Drawer Cash: Rs. ${audit.physicalCashCounted.toStringAsFixed(0)} ($statusWord)\n'
        '• Net Take-Home Profit: Rs. ${audit.netOperatingProfit.toStringAsFixed(0)}'
        '${mandiList.isNotEmpty ? '\n• Tomorrow Mandi Buy List: $mandiList' : ''}';
  }
}
