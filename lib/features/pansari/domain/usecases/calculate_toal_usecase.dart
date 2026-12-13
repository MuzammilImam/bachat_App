/// Result of Toal (Rupee -> Grams or Grams -> Price) loose commodity calculation.
class ToalCalculationResult {
  final double gramsToWeigh;
  final double quantityKg;
  final double totalPrice;
  final double cogs;
  final double profit;

  const ToalCalculationResult({
    required this.gramsToWeigh,
    required this.quantityKg,
    required this.totalPrice,
    required this.cogs,
    required this.profit,
  });
}

/// Domain UseCase (§3.2):
/// Calculates exact Toal grams from Customer Rupees: `(Rs / PricePerKg) * 1000`
/// and computes Price, Stock Kg deduction, and COGS/Profit from Grams or Kg.
class CalculateToalUseCase {
  const CalculateToalUseCase();

  /// Rupee-First Toal Guide: e.g. Rs. 40 Kalonji @ Rs. 2,000/kg -> 20g (0.020 kg), COGS Rs. 32, Profit Rs. 8
  ToalCalculationResult fromRupees({
    required double customerRupees,
    required double pricePerKg,
    required double costPerKg,
  }) {
    if (customerRupees <= 0 || pricePerKg <= 0) {
      return const ToalCalculationResult(
        gramsToWeigh: 0,
        quantityKg: 0,
        totalPrice: 0,
        cogs: 0,
        profit: 0,
      );
    }
    final grams = (customerRupees / pricePerKg) * 1000.0;
    final kg = grams / 1000.0;
    final cogs = kg * costPerKg;
    final profit = customerRupees - cogs;
    return ToalCalculationResult(
      gramsToWeigh: grams,
      quantityKg: kg,
      totalPrice: customerRupees,
      cogs: cogs,
      profit: profit,
    );
  }

  /// Weight-First (Grams mode): e.g. 65g Kalonji @ Rs. 2,000/kg -> Rs. 130.00
  ToalCalculationResult fromGrams({
    required double grams,
    required double pricePerKg,
    required double costPerKg,
  }) {
    if (grams <= 0 || pricePerKg < 0) {
      return const ToalCalculationResult(
        gramsToWeigh: 0,
        quantityKg: 0,
        totalPrice: 0,
        cogs: 0,
        profit: 0,
      );
    }
    final kg = grams / 1000.0;
    final totalPrice = kg * pricePerKg;
    final cogs = kg * costPerKg;
    return ToalCalculationResult(
      gramsToWeigh: grams,
      quantityKg: kg,
      totalPrice: totalPrice,
      cogs: cogs,
      profit: totalPrice - cogs,
    );
  }

  /// Weight-First (Kg mode): e.g. 1.5 kg Ghee @ Rs. 520/kg -> Rs. 780.00
  ToalCalculationResult fromKg({
    required double kg,
    required double pricePerKg,
    required double costPerKg,
  }) {
    return fromGrams(
      grams: kg * 1000.0,
      pricePerKg: pricePerKg,
      costPerKg: costPerKg,
    );
  }
}
