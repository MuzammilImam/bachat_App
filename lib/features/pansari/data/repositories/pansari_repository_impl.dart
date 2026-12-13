import '../../../../core/database/app_database.dart';
import '../../domain/entities/pansari_entities.dart';
import '../../domain/repositories/pansari_repository.dart';
import '../pansari_dao.dart';

class PansariRepositoryImpl implements PansariRepository {
  final PansariDao _dao;

  PansariRepositoryImpl(this._dao);

  @override
  Stream<List<PansariProductEntry>> watchProducts(String businessId) =>
      _dao.watchProducts(businessId);

  @override
  Stream<List<PansariVariantEntry>> watchVariants(String businessId) =>
      _dao.watchVariants(businessId);

  @override
  Stream<List<PansariDealEntry>> watchDeals(String businessId) =>
      _dao.watchDeals(businessId);

  @override
  Stream<List<PansariBundleEntry>> watchBundles(String businessId) =>
      _dao.watchBundles(businessId);

  @override
  Stream<List<PansariBundleItemEntry>> watchBundleItems(String businessId) =>
      _dao.watchBundleItems(businessId);

  @override
  Stream<List<PansariBillEntry>> watchBills(String businessId) =>
      _dao.watchBills(businessId);

  @override
  Stream<List<PansariBillItemEntry>> watchBillItemsForBusiness(
          String businessId) =>
      _dao.watchBillItemsForBusiness(businessId);

  @override
  Stream<List<PansariDistributorClaimEntry>> watchDistributorClaims(
          String businessId) =>
      _dao.watchDistributorClaims(businessId);

  @override
  Stream<List<PansariBuyListItemEntry>> watchBuyList(String businessId) =>
      _dao.watchBuyList(businessId);

  @override
  Stream<List<PansariExpenseEntry>> watchExpenses(String businessId) =>
      _dao.watchExpenses(businessId);

  @override
  Stream<PansariOverheadConfigEntry?> watchOverheadConfig(
          String businessId) =>
      _dao.watchOverheadConfig(businessId);

  @override
  Stream<List<PansariDailyClosingEntry>> watchDailyClosings(
          String businessId) =>
      _dao.watchDailyClosings(businessId);

  @override
  Future<void> seedStarterCatalog(String businessId) =>
      _dao.seedStarterCatalog(businessId);

  @override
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
  }) =>
      _dao.addProductWithVariant(
        businessId: businessId,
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

  @override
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
  }) =>
      _dao.receiveVanStock(
        businessId: businessId,
        variantId: variantId,
        cartonsReceived: cartonsReceived,
        cartonCost: cartonCost,
        newStock: newStock,
        newPurchasePrice: newPurchasePrice,
        unitsAdded: unitsAdded,
        isFreeBonus: isFreeBonus,
        supplierId: supplierId,
        invoiceNumber: invoiceNumber,
        paymentCycleDays: paymentCycleDays,
        cashPaidToVan: cashPaidToVan,
      );

  @override
  Future<void> upsertDeal({
    required String businessId,
    required String variantId,
    required String dealType,
    String? contactId,
    required double minQuantity,
    required double dealUnitPrice,
    double? dealTotalPrice,
    required String label,
  }) =>
      _dao.upsertDeal(
        businessId: businessId,
        variantId: variantId,
        dealType: dealType,
        contactId: contactId,
        minQuantity: minQuantity,
        dealUnitPrice: dealUnitPrice,
        dealTotalPrice: dealTotalPrice,
        label: label,
      );

  @override
  Future<void> deleteDeal(String dealId) => _dao.deleteDeal(dealId);

  @override
  Future<String> createBundle({
    required String businessId,
    required String bundleName,
    required String urduName,
    required double bundlePrice,
    required double retailTotal,
    required List<({String variantId, double quantity})> items,
  }) =>
      _dao.createBundle(
        businessId: businessId,
        bundleName: bundleName,
        urduName: urduName,
        bundlePrice: bundlePrice,
        retailTotal: retailTotal,
        items: items,
      );

  @override
  Future<void> deleteBundle(String bundleId) => _dao.deleteBundle(bundleId);

  @override
  Future<String> checkoutCart({
    required String businessId,
    required List<PansariCartItem> items,
    required String paymentStatus,
    String? customerId,
    String? customerNote,
    double cashReceived = 0.0,
    String? existingParkedBillId,
  }) =>
      _dao.checkoutCart(
        businessId: businessId,
        items: items,
        paymentStatus: paymentStatus,
        customerId: customerId,
        customerNote: customerNote,
        cashReceived: cashReceived,
        existingParkedBillId: existingParkedBillId,
      );

  @override
  Future<List<PansariBillItemEntry>> getBillItems(String billId) =>
      _dao.getBillItems(billId);

  @override
  Future<void> deleteParkedBill(String billId) => _dao.deleteParkedBill(billId);

  @override
  Future<void> recordDistributorClaim({
    required String businessId,
    required String supplierId,
    required String invoiceNumber,
    int paymentCycleDays = 0,
    double deliveryAmount = 0.0,
    required double claimAmount,
    String? claimNotes,
  }) =>
      _dao.recordDistributorClaim(
        businessId: businessId,
        supplierId: supplierId,
        invoiceNumber: invoiceNumber,
        paymentCycleDays: paymentCycleDays,
        deliveryAmount: deliveryAmount,
        claimAmount: claimAmount,
        claimNotes: claimNotes,
      );

  @override
  Future<void> addBuyListItem({
    required String businessId,
    String? variantId,
    required String itemName,
    String? supplierName,
    required String neededQtyLabel,
  }) =>
      _dao.addBuyListItem(
        businessId: businessId,
        variantId: variantId,
        itemName: itemName,
        supplierName: supplierName,
        neededQtyLabel: neededQtyLabel,
      );

  @override
  Future<void> toggleBuyListOrdered(String id, bool isOrdered) =>
      _dao.toggleBuyListOrdered(id, isOrdered);

  @override
  Future<void> deleteBuyListItem(String id) => _dao.deleteBuyListItem(id);

  @override
  Future<void> calibratePeriodicStock({
    required String variantId,
    required double actualShelfStock,
  }) =>
      _dao.calibratePeriodicStock(
        variantId: variantId,
        actualShelfStock: actualShelfStock,
      );

  @override
  Future<void> addExpense({
    required String businessId,
    required String category,
    required String title,
    required double amount,
    bool deductsFromGalla = true,
  }) =>
      _dao.addExpense(
        businessId: businessId,
        category: category,
        title: title,
        amount: amount,
        deductsFromGalla: deductsFromGalla,
      );

  @override
  Future<void> saveOverheadConfig({
    required String businessId,
    required double monthlyRent,
    required double monthlyElectricity,
    required double monthlyCommitteeAndEquip,
  }) =>
      _dao.saveOverheadConfig(
        businessId: businessId,
        monthlyRent: monthlyRent,
        monthlyElectricity: monthlyElectricity,
        monthlyCommitteeAndEquip: monthlyCommitteeAndEquip,
      );

  @override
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
  }) =>
      _dao.saveDailyClosing(
        businessId: businessId,
        dateStr: dateStr,
        openingGalla: openingGalla,
        closingPhysicalCash: closingPhysicalCash,
        expectedCash: expectedCash,
        variance: variance,
        totalSales: totalSales,
        totalCogs: totalCogs,
        pettyOpEx: pettyOpEx,
        proratedOverhead: proratedOverhead,
        netProfit: netProfit,
        rentReserve: rentReserve,
        electricityReserve: electricityReserve,
        isLocked: isLocked,
      );

  @override
  Future<void> updateContactCreditLimit({
    required String businessId,
    required String contactId,
    required double creditLimit,
  }) =>
      _dao.updateContactCreditLimit(
        businessId: businessId,
        contactId: contactId,
        creditLimit: creditLimit,
      );

  @override
  Future<Map<String, double>> computeLivePortfolioMetrics(
          String businessId) =>
      _dao.computeLivePortfolioMetrics(businessId);
}
