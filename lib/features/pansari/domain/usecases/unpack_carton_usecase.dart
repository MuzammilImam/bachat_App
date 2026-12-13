/// Result of unpacking cartons or bonus strips into retail shelf units.
class UnpackCartonResult {
  final double unitsAdded;
  final double incomingUnitCost;
  final double newStock;
  final double newWeightedUnitCost;
  final double totalInvoiceCost;

  const UnpackCartonResult({
    required this.unitsAdded,
    required this.incomingUnitCost,
    required this.newStock,
    required this.newWeightedUnitCost,
    required this.totalInvoiceCost,
  });
}

/// Domain UseCase (§2.2 & §2.3 #3):
/// Unpacks wholesale cartons into shelf units and handles Rs. 0.00 Free Bonus Stock.
class UnpackCartonUseCase {
  const UnpackCartonUseCase();

  UnpackCartonResult execute({
    required double currentStock,
    required double currentUnitCost,
    required double cartonPackQty,
    required double cartonCost,
    required double cartonsReceived,
    bool isFreeBonus = false,
    double? explicitBonusUnits,
  }) {
    final effectivePack = cartonPackQty > 0 ? cartonPackQty : 1.0;
    final unitsAdded = isFreeBonus && explicitBonusUnits != null
        ? explicitBonusUnits
        : cartonsReceived * effectivePack;

    final double incomingUnitCost = isFreeBonus
        ? 0.0
        : (effectivePack > 0 ? cartonCost / effectivePack : cartonCost);
    final double totalInvoiceCost =
        isFreeBonus ? 0.0 : cartonsReceived * cartonCost;

    final safeCurrentStock = currentStock > 0 ? currentStock : 0.0;
    final newStock = safeCurrentStock + unitsAdded;

    final double newWeightedUnitCost;
    if (newStock <= 0) {
      newWeightedUnitCost = incomingUnitCost;
    } else if (safeCurrentStock <= 0) {
      newWeightedUnitCost = incomingUnitCost;
    } else {
      newWeightedUnitCost = ((safeCurrentStock * currentUnitCost) +
              (unitsAdded * incomingUnitCost)) /
          newStock;
    }

    return UnpackCartonResult(
      unitsAdded: unitsAdded,
      incomingUnitCost: incomingUnitCost,
      newStock: newStock,
      newWeightedUnitCost: newWeightedUnitCost,
      totalInvoiceCost: totalInvoiceCost,
    );
  }
}
