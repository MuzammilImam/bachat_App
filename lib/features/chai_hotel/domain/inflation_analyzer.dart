import '../../../core/database/app_database.dart';

/// 15 / 30 / 90 day inflation breakdown for a single raw material (§5.5).
class MaterialInflationWindow {
  final String materialId;
  final double currentPrice;
  final double delta15DaysPct;
  final double delta30DaysPct;
  final double delta90DaysPct;

  const MaterialInflationWindow({
    required this.materialId,
    required this.currentPrice,
    required this.delta15DaysPct,
    required this.delta30DaysPct,
    required this.delta90DaysPct,
  });
}

/// Weighted inflation & beverage margin erosion summary with price suggestion (§5.5).
class ChaiInflationReport {
  final double weightedInflationIndexPct;
  final String? topInflatedMaterialName;
  final double topInflationPct;
  final ChaiMenuItemEntry? erodedBeverage;
  final double oldMarginPct;
  final double newMarginPct;
  final double suggestedSellingPrice;

  const ChaiInflationReport({
    this.weightedInflationIndexPct = 0.0,
    this.topInflatedMaterialName,
    this.topInflationPct = 0.0,
    this.erodedBeverage,
    this.oldMarginPct = 0.0,
    this.newMarginPct = 0.0,
    this.suggestedSellingPrice = 0.0,
  });

  bool get hasErosionAlert => erodedBeverage != null && suggestedSellingPrice > 0;
}

/// Pure domain analyzer computing 15d/30d/90d price trends, Weighted Food Cost
/// Inflation Index (WFI), and beverage selling-price suggestions (§5.5).
class InflationAnalyzer {
  InflationAnalyzer._();

  static MaterialInflationWindow computeWindow({
    required RawMaterialEntry material,
    required List<PriceHistoryEntry> entriesDesc,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final forMat = entriesDesc
        .where((e) => e.materialId == material.id && e.pricePerUnit > 0)
        .toList()
      ..sort((a, b) {
        final cmp = b.purchaseDate.compareTo(a.purchaseDate);
        if (cmp != 0) return cmp;
        if (a.pricePerUnit == material.latestPurchasePrice &&
            b.pricePerUnit != material.latestPurchasePrice) {
          return -1;
        }
        if (b.pricePerUnit == material.latestPurchasePrice &&
            a.pricePerUnit != material.latestPurchasePrice) {
          return 1;
        }
        return b.inflationDeltaPct.compareTo(a.inflationDeltaPct);
      });

    final current = forMat.isNotEmpty
        ? forMat.first.pricePerUnit
        : material.latestPurchasePrice;

    double deltaForDays(int days) {
      if (forMat.length < 2 || current <= 0) return 0.0;
      final cutoff = ref.subtract(Duration(days: days));
      // Pick earliest record within the window, or closest prior record before cutoff
      PriceHistoryEntry? baseline;
      for (final e in forMat) {
        if (!e.purchaseDate.isBefore(cutoff)) {
          baseline = e;
        }
      }
      baseline ??= forMat.last;
      if (baseline.pricePerUnit <= 0) return 0.0;
      return ((current - baseline.pricePerUnit) / baseline.pricePerUnit) * 100.0;
    }

    return MaterialInflationWindow(
      materialId: material.id,
      currentPrice: current,
      delta15DaysPct: deltaForDays(15),
      delta30DaysPct: deltaForDays(30),
      delta90DaysPct: deltaForDays(90),
    );
  }

  static ChaiInflationReport analyze({
    required List<RawMaterialEntry> materials,
    required List<PriceHistoryEntry> priceHistoryDesc,
    required List<ChaiMenuItemEntry> menuItems,
    required bool isUrdu,
    DateTime? now,
  }) {
    if (materials.isEmpty || priceHistoryDesc.isEmpty) {
      return const ChaiInflationReport();
    }

    double totalSpendWeight = 0.0;
    double weightedSum = 0.0;
    RawMaterialEntry? topMat;
    double topPct = 0.0;

    for (final mat in materials) {
      final hist = priceHistoryDesc.where((e) => e.materialId == mat.id).toList();
      if (hist.isEmpty) continue;
      hist.sort((a, b) {
        final cmp = b.purchaseDate.compareTo(a.purchaseDate);
        if (cmp != 0) return cmp;
        return b.inflationDeltaPct.compareTo(a.inflationDeltaPct);
      });
      final latestDelta = hist.first.inflationDeltaPct;
      final weight = (mat.latestPurchasePrice > 0 ? mat.latestPurchasePrice : 1.0) *
          (mat.currentStock > 0 ? mat.currentStock : 1.0);
      totalSpendWeight += weight;
      weightedSum += latestDelta * weight;

      if (latestDelta > topPct) {
        topPct = latestDelta;
        topMat = mat;
      }
    }

    final wfi = totalSpendWeight > 0 ? (weightedSum / totalSpendWeight) : 0.0;

    ChaiMenuItemEntry? eroded;
    double oldMargin = 0.0;
    double newMargin = 0.0;
    double suggestedPrice = 0.0;

    if (wfi > 2.0 || topPct > 2.0) {
      final beverages = menuItems
          .where((m) => m.isActive && m.category == 'beverage' && m.salePrice > 0)
          .toList();
      if (beverages.isNotEmpty) {
        final target = beverages.first;
        final baseCost = target.vendorCostPrice > 0
            ? target.vendorCostPrice
            : target.salePrice * 0.55;
        final inflFactor = 1.0 + ((wfi > 0 ? wfi : topPct) / 100.0);
        final inflatedCost = baseCost * inflFactor;
        oldMargin = ((target.salePrice - baseCost) / target.salePrice) * 100.0;
        newMargin = ((target.salePrice - inflatedCost) / target.salePrice) * 100.0;

        if (newMargin < oldMargin - 1.5) {
          final rawTargetPrice =
              oldMargin > 0 ? (inflatedCost / (1.0 - (oldMargin / 100.0))) : target.salePrice * inflFactor;
          // Round up cleanly to nearest Rs. 5 increment for chai counter pricing
          final rounded5 = ((rawTargetPrice / 5.0).ceil()) * 5.0;
          suggestedPrice = rounded5 > target.salePrice ? rounded5 : target.salePrice + 5.0;
          eroded = target;
        }
      }
    }

    return ChaiInflationReport(
      weightedInflationIndexPct: wfi,
      topInflatedMaterialName: topMat == null ? null : (isUrdu ? topMat.urduName : topMat.name),
      topInflationPct: topPct,
      erodedBeverage: eroded,
      oldMarginPct: oldMargin,
      newMarginPct: newMargin,
      suggestedSellingPrice: suggestedPrice,
    );
  }
}
