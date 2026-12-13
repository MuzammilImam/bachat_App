import '../../../../core/database/app_database.dart';

class ResolvedVariantPrice {
  final double unitPrice;
  final double lineTotal;
  final String? appliedDealLabel;
  final String appliedTier; // 'customer_custom' | 'quantity_tier' | 'retail'

  const ResolvedVariantPrice({
    required this.unitPrice,
    required this.lineTotal,
    this.appliedDealLabel,
    required this.appliedTier,
  });
}

/// Domain UseCase (§2.3):
/// Resolves effective selling price in strict priority:
/// 1. Khas Ghaak (Customer Custom Deal)
/// 2. Wholesale Quantity Tier Deal (e.g. 50kg Sugar Bori, 16kg Ghee Tin)
/// 3. Standard Retail Price
class ResolveVariantPriceUseCase {
  const ResolveVariantPriceUseCase();

  ResolvedVariantPrice execute({
    required PansariVariantEntry variant,
    required double quantity,
    required List<PansariDealEntry> deals,
    String? customerId,
  }) {
    final variantDeals =
        deals.where((d) => d.variantId == variant.id).toList();

    // 1. Khas Ghaak / Customer Custom Deal override
    if (customerId != null && customerId.isNotEmpty) {
      final customerDeals = variantDeals
          .where((d) =>
              d.dealType == 'customer_custom' &&
              d.contactId == customerId &&
              quantity >= d.minQuantity)
          .toList()
        ..sort((a, b) => b.minQuantity.compareTo(a.minQuantity));
      if (customerDeals.isNotEmpty) {
        final deal = customerDeals.first;
        final total = _computeTotal(quantity, deal);
        return ResolvedVariantPrice(
          unitPrice: deal.dealUnitPrice,
          lineTotal: total,
          appliedDealLabel: deal.label,
          appliedTier: 'customer_custom',
        );
      }
    }

    // 2. Wholesale Quantity Tier Deal
    final qtyDeals = variantDeals
        .where((d) =>
            d.dealType == 'quantity_tier' && quantity >= d.minQuantity)
        .toList()
      ..sort((a, b) => b.minQuantity.compareTo(a.minQuantity));

    if (qtyDeals.isNotEmpty) {
      final deal = qtyDeals.first;
      final total = _computeTotal(quantity, deal);
      return ResolvedVariantPrice(
        unitPrice: deal.dealUnitPrice,
        lineTotal: total,
        appliedDealLabel: deal.label,
        appliedTier: 'quantity_tier',
      );
    }

    // 3. Standard Retail Rate
    return ResolvedVariantPrice(
      unitPrice: variant.salePrice,
      lineTotal: quantity * variant.salePrice,
      appliedDealLabel: null,
      appliedTier: 'retail',
    );
  }

  double _computeTotal(double quantity, PansariDealEntry deal) {
    if (deal.dealTotalPrice != null &&
        deal.minQuantity > 0 &&
        (quantity - deal.minQuantity).abs() < 0.0001) {
      return deal.dealTotalPrice!;
    }
    return quantity * deal.dealUnitPrice;
  }
}
