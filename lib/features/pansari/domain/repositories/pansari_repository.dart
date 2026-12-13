import '../../../../core/database/app_database.dart';
import '../entities/pansari_entities.dart';

/// Clean Architecture Repository Contract for the Pansari & Grocery Store module.
abstract class PansariRepository {
  Stream<List<PansariProductEntry>> watchProducts(String businessId);
  Stream<List<PansariVariantEntry>> watchVariants(String businessId);
  Stream<List<PansariDealEntry>> watchDeals(String businessId);
  Stream<List<PansariBundleEntry>> watchBundles(String businessId);
  Stream<List<PansariBundleItemEntry>> watchBundleItems(String businessId);
  Stream<List<PansariBillEntry>> watchBills(String businessId);
  Stream<List<PansariBillItemEntry>> watchBillItemsForBusiness(
      String businessId);
  Stream<List<PansariDistributorClaimEntry>> watchDistributorClaims(
      String businessId);
  Stream<List<PansariBuyListItemEntry>> watchBuyList(String businessId);
  Stream<List<PansariExpenseEntry>> watchExpenses(String businessId);
  Stream<PansariOverheadConfigEntry?> watchOverheadConfig(String businessId);
  Stream<List<PansariDailyClosingEntry>> watchDailyClosings(String businessId);

  Future<void> seedStarterCatalog(String businessId);

  Future<String> addProductWithVariant({
    required String businessId,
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
  });

  Future<void> receiveVanStock({
    required String businessId,
    required String variantId,
    required double cartonsReceived,
    required double cartonCost,
    required double newStock,
    required double newPurchasePrice,
    required double unitsAdded,
    bool isFreeBonus = false,
    String? supplierId,
    String? invoiceNumber,
    int paymentCycleDays = 0,
    double cashPaidToVan = 0.0,
  });

  Future<void> upsertDeal({
    required String businessId,
    required String variantId,
    required String dealType,
    String? contactId,
    required double minQuantity,
    required double dealUnitPrice,
    double? dealTotalPrice,
    required String label,
  });

  Future<void> deleteDeal(String dealId);

  Future<String> createBundle({
    required String businessId,
    required String bundleName,
    required String urduName,
    required double bundlePrice,
    required double retailTotal,
    required List<({String variantId, double quantity})> items,
  });

  Future<void> deleteBundle(String bundleId);

  Future<String> checkoutCart({
    required String businessId,
    required List<PansariCartItem> items,
    required String paymentStatus,
    String? customerId,
    String? customerNote,
    double cashReceived = 0.0,
    String? existingParkedBillId,
  });

  Future<List<PansariBillItemEntry>> getBillItems(String billId);
  Future<void> deleteParkedBill(String billId);

  Future<void> recordDistributorClaim({
    required String businessId,
    required String supplierId,
    required String invoiceNumber,
    int paymentCycleDays = 0,
    double deliveryAmount = 0.0,
    required double claimAmount,
    String? claimNotes,
  });

  Future<void> addBuyListItem({
    required String businessId,
    String? variantId,
    required String itemName,
    String? supplierName,
    required String neededQtyLabel,
  });

  Future<void> toggleBuyListOrdered(String id, bool isOrdered);
  Future<void> deleteBuyListItem(String id);

  Future<void> calibratePeriodicStock({
    required String variantId,
    required double actualShelfStock,
  });

  Future<void> addExpense({
    required String businessId,
    required String category,
    required String title,
    required double amount,
    bool deductsFromGalla = true,
  });

  Future<void> saveOverheadConfig({
    required String businessId,
    required double monthlyRent,
    required double monthlyElectricity,
    required double monthlyCommitteeAndEquip,
  });

  Future<void> saveDailyClosing({
    required String businessId,
    required String dateStr,
    required double openingGalla,
    required double closingPhysicalCash,
    required double expectedCash,
    required double variance,
    required double totalSales,
    required double totalCogs,
    required double pettyOpEx,
    required double proratedOverhead,
    required double netProfit,
    required double rentReserve,
    required double electricityReserve,
    required bool isLocked,
  });

  Future<void> updateContactCreditLimit({
    required String businessId,
    required String contactId,
    required double creditLimit,
  });

  Future<Map<String, double>> computeLivePortfolioMetrics(String businessId);
}
