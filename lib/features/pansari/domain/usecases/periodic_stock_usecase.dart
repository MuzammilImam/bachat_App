/// Result of Periodic Stock Audit (Beginning + Bought - Remaining = Sold).
class PeriodicStockAuditResult {
  final double beginningStock;
  final double stockReceived;
  final double totalAvailable;
  final double currentShelfStock;
  final double unitsSold;
  final double cogs;
  final double salesRevenue;
  final double grossProfit;
  final double marginPct;

  const PeriodicStockAuditResult({
    required this.beginningStock,
    required this.stockReceived,
    required this.totalAvailable,
    required this.currentShelfStock,
    required this.unitsSold,
    required this.cogs,
    required this.salesRevenue,
    required this.grossProfit,
    required this.marginPct,
  });
}

/// Domain UseCase (§8.3):
/// Beginning Stock + Stock Received - Current Shelf Stock = Units Sold, COGS, Revenue, Gross Profit.
class PeriodicStockUseCase {
  const PeriodicStockUseCase();

  PeriodicStockAuditResult execute({
    required double beginningStock,
    required double stockReceived,
    required double currentShelfStock,
    required double unitCost,
    required double retailSalePrice,
  }) {
    final totalAvailable = beginningStock + stockReceived;
    final unitsSold =
        (totalAvailable - currentShelfStock).clamp(0.0, double.infinity);
    final cogs = unitsSold * unitCost;
    final salesRevenue = unitsSold * retailSalePrice;
    final grossProfit = salesRevenue - cogs;
    final marginPct =
        salesRevenue > 0 ? (grossProfit / salesRevenue) * 100.0 : 0.0;

    return PeriodicStockAuditResult(
      beginningStock: beginningStock,
      stockReceived: stockReceived,
      totalAvailable: totalAvailable,
      currentShelfStock: currentShelfStock,
      unitsSold: unitsSold,
      cogs: cogs,
      salesRevenue: salesRevenue,
      grossProfit: grossProfit,
      marginPct: marginPct,
    );
  }
}
