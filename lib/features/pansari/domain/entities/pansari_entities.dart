import '../../../../core/database/app_database.dart';

/// Combined Product + Variant view for clean UI & Domain usage
class PansariCatalogItem {
  final PansariProductEntry product;
  final PansariVariantEntry variant;

  const PansariCatalogItem({
    required this.product,
    required this.variant,
  });

  String displayName(bool isUrdu) =>
      isUrdu && product.urduName.trim().isNotEmpty
          ? '${product.urduName} (${variant.sizeLabel})'
          : '${product.brandName} ${product.productName} ${variant.sizeLabel}'.trim();

  double get unitProfit => variant.salePrice - variant.purchasePrice;
  double get marginPct =>
      variant.salePrice > 0 ? (unitProfit / variant.salePrice) * 100.0 : 0.0;
  bool get isLowStock => variant.currentStock <= variant.minReorderLevel;
}

/// Active item in the Counter POS cart
class PansariCartItem {
  final String? variantId;
  final String itemName;
  final String urduName;
  final String unitLabel;
  final double quantity; // units or kg
  final double unitPrice;
  final double unitCost;
  final double? toalGrams; // Non-null when entered via Rupee-First Toal Guide
  final String? appliedDealLabel;

  const PansariCartItem({
    this.variantId,
    required this.itemName,
    required this.urduName,
    required this.unitLabel,
    required this.quantity,
    required this.unitPrice,
    required this.unitCost,
    this.toalGrams,
    this.appliedDealLabel,
  });

  double get lineTotal => quantity * unitPrice;
  double get lineCost => quantity * unitCost;
  double get lineProfit => lineTotal - lineCost;

  PansariCartItem copyWith({
    double? quantity,
    double? unitPrice,
    double? unitCost,
    double? toalGrams,
    String? appliedDealLabel,
  }) {
    return PansariCartItem(
      variantId: variantId,
      itemName: itemName,
      urduName: urduName,
      unitLabel: unitLabel,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCost: unitCost ?? this.unitCost,
      toalGrams: toalGrams ?? this.toalGrams,
      appliedDealLabel: appliedDealLabel ?? this.appliedDealLabel,
    );
  }
}

/// Bundle with its resolved component items
class PansariBundleWithItems {
  final PansariBundleEntry bundle;
  final List<PansariBundleItemDetail> items;

  const PansariBundleWithItems({
    required this.bundle,
    required this.items,
  });

  double get bundleSavings =>
      (bundle.retailTotal - bundle.bundlePrice).clamp(0.0, double.infinity);
}

class PansariBundleItemDetail {
  final PansariBundleItemEntry bundleItem;
  final PansariCatalogItem? catalogItem;

  const PansariBundleItemDetail({
    required this.bundleItem,
    this.catalogItem,
  });
}

/// Customer / Distributor Khata View with Aging & Credit Limit flags
class PansariKhataAccount {
  final ContactEntry contact;
  final BusinessContactLedgerEntry ledger;
  final double consolidatedBalance;
  final int daysSinceLastTx;
  final String agingBucket; // 'current' | '30_plus' | '60_plus' | '90_plus'
  final bool isOverCreditLimit;

  const PansariKhataAccount({
    required this.contact,
    required this.ledger,
    required this.consolidatedBalance,
    required this.daysSinceLastTx,
    required this.agingBucket,
    required this.isOverCreditLimit,
  });
}

/// Preset Tier-1 Petty Cash Expense Categories (§9.2)
class PansariExpensePreset {
  final String key;
  final String urduLabel;
  final String englishLabel;

  const PansariExpensePreset({
    required this.key,
    required this.urduLabel,
    required this.englishLabel,
  });

  static const List<PansariExpensePreset> presets = [
    PansariExpensePreset(
      key: 'chai_khana',
      urduLabel: 'چائے / کھانا',
      englishLabel: 'Chai / Khana',
    ),
    PansariExpensePreset(
      key: 'helper_dihari',
      urduLabel: 'ہیلپر دیہاڑی',
      englishLabel: 'Helper Dihari',
    ),
    PansariExpensePreset(
      key: 'shopper_bags',
      urduLabel: 'شاپر بیگز',
      englishLabel: 'Shopper Bags',
    ),
    PansariExpensePreset(
      key: 'rickshaw_fare',
      urduLabel: 'رکشہ کرایہ',
      englishLabel: 'Rickshaw Fare',
    ),
    PansariExpensePreset(
      key: 'shop_cleaning',
      urduLabel: 'دکان صفائی',
      englishLabel: 'Shop Cleaning',
    ),
    PansariExpensePreset(
      key: 'misc_petty',
      urduLabel: 'متفرق خرچہ',
      englishLabel: 'Misc Petty Cash',
    ),
    PansariExpensePreset(
      key: 'damaged_writeoff',
      urduLabel: 'خراب / ایکسپائرڈ نقصان',
      englishLabel: 'Damaged / Expired Write-off',
    ),
  ];
}
