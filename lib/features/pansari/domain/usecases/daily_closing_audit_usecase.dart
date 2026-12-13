class KeyStapleAuditInput {
  final String variantId;
  final String itemName;
  final String unit;
  final double openingCount;
  final double receivedToday;
  final double closingCount;
  final double minReorderLevel;
  final double unitCost;
  final double salePrice;

  const KeyStapleAuditInput({
    required this.variantId,
    required this.itemName,
    required this.unit,
    required this.openingCount,
    required this.receivedToday,
    required this.closingCount,
    required this.minReorderLevel,
    required this.unitCost,
    required this.salePrice,
  });
}

class KeyStapleAuditOutput {
  final String variantId;
  final String itemName;
  final String unit;
  final double soldUnits;
  final double revenue;
  final double cogs;
  final double closingCount;
  final double reorderNeededQty;

  const KeyStapleAuditOutput({
    required this.variantId,
    required this.itemName,
    required this.unit,
    required this.soldUnits,
    required this.revenue,
    required this.cogs,
    required this.closingCount,
    required this.reorderNeededQty,
  });

  bool get needsBuyList => reorderNeededQty > 0;
}

class DailyClosingAuditResult {
  // Step 1: Galla Cash Reconciliation
  final double expectedCash;
  final double physicalCashCounted;
  final double gallaVariance;
  final String gallaStatus; // 'matched' | 'shortage' | 'surplus'

  // Step 2: Top Key Staples Audit
  final List<KeyStapleAuditOutput> stapleResults;
  final double stapleRevenue;
  final double stapleCogs;

  // Step 3: 3-Level P&L & Net Operating Profit
  final double totalSales;
  final double totalCogs;
  final double grossProfit;
  final double grossMarginPct;
  final double pettyOpEx;
  final double proratedRent;
  final double proratedElectricity;
  final double proratedCommitteeAndEquip;
  final double totalProratedOverhead;
  final double netOperatingProfit;
  final double netMarginPct;

  const DailyClosingAuditResult({
    required this.expectedCash,
    required this.physicalCashCounted,
    required this.gallaVariance,
    required this.gallaStatus,
    required this.stapleResults,
    required this.stapleRevenue,
    required this.stapleCogs,
    required this.totalSales,
    required this.totalCogs,
    required this.grossProfit,
    required this.grossMarginPct,
    required this.pettyOpEx,
    required this.proratedRent,
    required this.proratedElectricity,
    required this.proratedCommitteeAndEquip,
    required this.totalProratedOverhead,
    required this.netOperatingProfit,
    required this.netMarginPct,
  });
}

/// Domain UseCase (§9.3, §9.4, §10):
/// Executes the 3-Minute Evening Closing Audit (Galla Bandi, Key Staples + Tomorrow Buy List, 3-Level P&L).
class DailyClosingAuditUseCase {
  const DailyClosingAuditUseCase();

  DailyClosingAuditResult execute({
    required double openingGalla,
    required double cashSales,
    required double khataRecoveries,
    required double dailyPettyExpenses,
    required double cashPaidToVans,
    required double physicalCashCounted,
    required double billedSalesTotal,
    required double billedCogsTotal,
    required double monthlyRent,
    required double monthlyElectricity,
    required double monthlyCommitteeAndEquip,
    List<KeyStapleAuditInput> keyStaples = const [],
    bool includeStapleAuditInPnl = true,
  }) {
    // Step 1: Galla Cash Check
    final expectedCash = openingGalla +
        cashSales +
        khataRecoveries -
        dailyPettyExpenses -
        cashPaidToVans;
    final variance = physicalCashCounted - expectedCash;
    final String gallaStatus;
    if (variance.abs() <= 10.0) {
      gallaStatus = 'matched';
    } else if (variance < 0) {
      gallaStatus = 'shortage';
    } else {
      gallaStatus = 'surplus';
    }

    // Step 2: Key Staples Audit + Auto Tomorrow Buy List
    final List<KeyStapleAuditOutput> stapleOutputs = [];
    double stapleRevenue = 0.0;
    double stapleCogs = 0.0;

    for (final s in keyStaples) {
      final sold = (s.openingCount + s.receivedToday - s.closingCount)
          .clamp(0.0, double.infinity);
      final rev = sold * s.salePrice;
      final cogs = sold * s.unitCost;
      stapleRevenue += rev;
      stapleCogs += cogs;

      double reorderQty = 0.0;
      if (s.closingCount < s.minReorderLevel) {
        reorderQty = s.minReorderLevel - s.closingCount;
      } else if (s.closingCount <= s.minReorderLevel && s.minReorderLevel > 0) {
        reorderQty = 0.0;
      }

      stapleOutputs.add(
        KeyStapleAuditOutput(
          variantId: s.variantId,
          itemName: s.itemName,
          unit: s.unit,
          soldUnits: sold,
          revenue: rev,
          cogs: cogs,
          closingCount: s.closingCount,
          reorderNeededQty: reorderQty,
        ),
      );
    }

    // Step 3: 3-Level P&L
    final totalSales =
        billedSalesTotal + (includeStapleAuditInPnl ? stapleRevenue : 0.0);
    final totalCogs =
        billedCogsTotal + (includeStapleAuditInPnl ? stapleCogs : 0.0);
    final grossProfit = totalSales - totalCogs;
    final grossMarginPct =
        totalSales > 0 ? (grossProfit / totalSales) * 100.0 : 0.0;

    final proratedRent = monthlyRent / 30.0;
    final proratedElectricity = monthlyElectricity / 30.0;
    final proratedCommittee = monthlyCommitteeAndEquip / 30.0;
    final totalProrated =
        proratedRent + proratedElectricity + proratedCommittee;

    final netOperatingProfit =
        grossProfit - (dailyPettyExpenses + totalProrated);
    final netMarginPct =
        totalSales > 0 ? (netOperatingProfit / totalSales) * 100.0 : 0.0;

    return DailyClosingAuditResult(
      expectedCash: expectedCash,
      physicalCashCounted: physicalCashCounted,
      gallaVariance: variance,
      gallaStatus: gallaStatus,
      stapleResults: stapleOutputs,
      stapleRevenue: stapleRevenue,
      stapleCogs: stapleCogs,
      totalSales: totalSales,
      totalCogs: totalCogs,
      grossProfit: grossProfit,
      grossMarginPct: grossMarginPct,
      pettyOpEx: dailyPettyExpenses,
      proratedRent: proratedRent,
      proratedElectricity: proratedElectricity,
      proratedCommitteeAndEquip: proratedCommittee,
      totalProratedOverhead: totalProrated,
      netOperatingProfit: netOperatingProfit,
      netMarginPct: netMarginPct,
    );
  }
}
