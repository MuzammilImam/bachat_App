import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/tables/businesses_table.dart';
import '../../../../core/database/tables/contacts_table.dart';
import '../../../../core/database/tables/ledgers_table.dart';
import '../../../../core/database/tables/pnl_table.dart';
import '../domain/entities/pansari_entities.dart';
import 'tables/pansari_tables.dart';

part 'pansari_dao.g.dart';

@DriftAccessor(tables: [
  Businesses,
  BusinessDailyPnl,
  Contacts,
  BusinessContactLedgers,
  LedgerTransactions,
  PansariProducts,
  PansariProductVariants,
  PansariDeals,
  PansariBundles,
  PansariBundleItems,
  PansariBills,
  PansariBillItems,
  PansariDistributorClaims,
  PansariBuyListItems,
  PansariExpenses,
  PansariOverheadConfig,
  PansariDailyClosings,
])
class PansariDao extends DatabaseAccessor<AppDatabase> with _$PansariDaoMixin {
  PansariDao(super.db);

  static const _uuid = Uuid();

  // ==========================================
  // REACTIVE STREAMS (STRICTLY SCOPED BY businessId)
  // ==========================================

  Stream<List<PansariProductEntry>> watchProducts(String businessId) {
    return (select(pansariProducts)
          ..where((t) => t.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.asc(t.brandName)]))
        .watch();
  }

  Stream<List<PansariVariantEntry>> watchVariants(String businessId) {
    return (select(pansariProductVariants)
          ..where((t) => t.businessId.equals(businessId)))
        .watch();
  }

  Stream<List<PansariDealEntry>> watchDeals(String businessId) {
    return (select(pansariDeals)..where((t) => t.businessId.equals(businessId)))
        .watch();
  }

  Stream<List<PansariBundleEntry>> watchBundles(String businessId) {
    return (select(pansariBundles)
          ..where(
              (t) => t.businessId.equals(businessId) & t.isActive.equals(true)))
        .watch();
  }

  Stream<List<PansariBundleItemEntry>> watchBundleItems(String businessId) {
    final query = select(pansariBundleItems).join([
      innerJoin(
          pansariBundles, pansariBundles.id.equalsExp(pansariBundleItems.bundleId)),
    ])
      ..where(pansariBundles.businessId.equals(businessId));
    return query
        .watch()
        .map((rows) => rows.map((r) => r.readTable(pansariBundleItems)).toList());
  }

  Stream<List<PansariBillEntry>> watchBills(String businessId) {
    return (select(pansariBills)
          ..where((t) => t.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<List<PansariBillItemEntry>> watchBillItemsForBusiness(
      String businessId) {
    final query = select(pansariBillItems).join([
      innerJoin(pansariBills, pansariBills.id.equalsExp(pansariBillItems.billId)),
    ])
      ..where(pansariBills.businessId.equals(businessId));
    return query
        .watch()
        .map((rows) => rows.map((r) => r.readTable(pansariBillItems)).toList());
  }

  Stream<List<PansariDistributorClaimEntry>> watchDistributorClaims(
      String businessId) {
    return (select(pansariDistributorClaims)
          ..where((t) => t.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<List<PansariBuyListItemEntry>> watchBuyList(String businessId) {
    return (select(pansariBuyListItems)
          ..where((t) => t.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<List<PansariExpenseEntry>> watchExpenses(String businessId) {
    return (select(pansariExpenses)
          ..where((t) => t.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<PansariOverheadConfigEntry?> watchOverheadConfig(String businessId) {
    return (select(pansariOverheadConfig)
          ..where((t) => t.businessId.equals(businessId)))
        .watchSingleOrNull();
  }

  Stream<List<PansariDailyClosingEntry>> watchDailyClosings(
      String businessId) {
    return (select(pansariDailyClosings)
          ..where((t) => t.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.dateStr)]))
        .watch();
  }

  // ==========================================
  // CATALOG & PAKISTANI STARTER SEED
  // ==========================================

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
  }) async {
    final productId = 'prd_${_uuid.v4().substring(0, 8)}';
    final variantId = 'var_${_uuid.v4().substring(0, 8)}';

    await attachedDatabase.transaction(() async {
      await into(pansariProducts).insert(
        PansariProductsCompanion.insert(
          id: productId,
          businessId: businessId,
          brandName: brandName.trim(),
          category: category.trim(),
          productName: productName.trim(),
          urduName: urduName.trim(),
          inventoryType: Value(inventoryType),
        ),
      );
      await into(pansariProductVariants).insert(
        PansariProductVariantsCompanion.insert(
          id: variantId,
          productId: productId,
          businessId: businessId,
          skuCode: skuCode.trim(),
          variantName: variantName.trim(),
          sizeLabel: sizeLabel.trim(),
          unit: unit.trim(),
          barcode: Value(barcode?.trim().isNotEmpty == true ? barcode!.trim() : null),
          cartonPackQty: Value(cartonPackQty),
          cartonCost: Value(cartonCost),
          purchasePrice: Value(purchasePrice),
          salePrice: Value(salePrice),
          currentStock: Value(initialStock),
          beginningStock: Value(initialStock),
          minReorderLevel: Value(minReorderLevel),
          isSachetFastBar: Value(isSachetFastBar),
          isKeyStaple: Value(isKeyStaple),
          isSpeedDial: Value(isSpeedDial),
        ),
      );
    });

    return variantId;
  }

  Future<void> seedStarterCatalog(String businessId) async {
    final existing = await (select(pansariProducts)
          ..where((t) => t.businessId.equals(businessId)))
        .get();
    if (existing.isNotEmpty) return;

    await attachedDatabase.transaction(() async {
      final prodRows = <PansariProductsCompanion>[];
      final varRows = <PansariProductVariantsCompanion>[];
      final dealRows = <PansariDealsCompanion>[];

      String addProd({
        required String key,
        required String brand,
        required String cat,
        required String name,
        required String urdu,
        String invType = 'packaged',
      }) {
        final pid = '${businessId}_$key';
        prodRows.add(
          PansariProductsCompanion.insert(
            id: pid,
            businessId: businessId,
            brandName: brand,
            category: cat,
            productName: name,
            urduName: urdu,
            inventoryType: Value(invType),
          ),
        );
        return pid;
      }

      String addVar({
        required String key,
        required String productId,
        required String sku,
        required String name,
        required String size,
        required String unit,
        String? barcode,
        required double packQty,
        required double ctnCost,
        required double cost,
        required double price,
        required double stock,
        double reorder = 5.0,
        bool sachet = false,
        bool staple = false,
        bool speedDial = false,
      }) {
        final vid = '${businessId}_v_$key';
        varRows.add(
          PansariProductVariantsCompanion.insert(
            id: vid,
            productId: productId,
            businessId: businessId,
            skuCode: sku,
            variantName: name,
            sizeLabel: size,
            unit: unit,
            barcode: Value(barcode),
            cartonPackQty: Value(packQty),
            cartonCost: Value(ctnCost),
            purchasePrice: Value(cost),
            salePrice: Value(price),
            currentStock: Value(stock),
            beginningStock: Value(stock),
            minReorderLevel: Value(reorder),
            isSachetFastBar: Value(sachet),
            isKeyStaple: Value(staple),
            isSpeedDial: Value(speedDial),
          ),
        );
        return vid;
      }

      // 1. National Foods Multi-Category Brand Matrix (§2.1)
      final pBiryani = addProd(
        key: 'nat_biryani',
        brand: 'National',
        cat: 'Spices',
        name: 'Biryani Masala',
        urdu: 'نیشنل بریانی مصالحہ',
      );
      addVar(
        key: 'nat_biryani_50',
        productId: pBiryani,
        sku: 'NAT-BRY-50',
        name: '50g Box',
        size: '50g Box',
        unit: 'box',
        barcode: '896100300011',
        packQty: 48,
        ctnCost: 4320,
        cost: 90,
        price: 110,
        stock: 48,
      );
      addVar(
        key: 'nat_biryani_100',
        productId: pBiryani,
        sku: 'NAT-BRY-100',
        name: '100g Double',
        size: '100g Double',
        unit: 'pack',
        barcode: '896100300012',
        packQty: 24,
        ctnCost: 4320,
        cost: 180,
        price: 210,
        stock: 24,
      );

      final pKetchup = addProd(
        key: 'nat_ketchup',
        brand: 'National',
        cat: 'Sauces',
        name: 'Tomato Ketchup',
        urdu: 'نیشنل ٹماٹو کیچپ',
      );
      addVar(
        key: 'nat_ketchup_100',
        productId: pKetchup,
        sku: 'NAT-KTC-100',
        name: '100g Pouch',
        size: '100g Pouch',
        unit: 'pouch',
        packQty: 48,
        ctnCost: 2160,
        cost: 45,
        price: 60,
        stock: 48,
      );
      addVar(
        key: 'nat_ketchup_500',
        productId: pKetchup,
        sku: 'NAT-KTC-500',
        name: '500g Bottle',
        size: '500g Bottle',
        unit: 'bottle',
        barcode: '896100300022',
        packQty: 12,
        ctnCost: 2880,
        cost: 240,
        price: 290,
        stock: 12,
      );
      addVar(
        key: 'nat_ketchup_1k',
        productId: pKetchup,
        sku: 'NAT-KTC-1K',
        name: '1kg Family',
        size: '1kg Family',
        unit: 'pouch',
        packQty: 6,
        ctnCost: 2700,
        cost: 450,
        price: 540,
        stock: 6,
      );

      final pAchar = addProd(
        key: 'nat_achar',
        brand: 'National',
        cat: 'Pickles',
        name: 'Mixed Achar',
        urdu: 'نیشنل مکس اچار',
      );
      addVar(
        key: 'nat_achar_320',
        productId: pAchar,
        sku: 'NAT-ACH-320',
        name: '320g Jar',
        size: '320g Jar',
        unit: 'jar',
        packQty: 12,
        ctnCost: 2400,
        cost: 200,
        price: 250,
        stock: 12,
      );
      addVar(
        key: 'nat_achar_1k',
        productId: pAchar,
        sku: 'NAT-ACH-1K',
        name: '1kg Jar',
        size: '1kg Jar',
        unit: 'jar',
        packQty: 6,
        ctnCost: 2880,
        cost: 480,
        price: 580,
        stock: 6,
      );

      final pKheer = addProd(
        key: 'nat_kheer',
        brand: 'National',
        cat: 'Desserts',
        name: 'Kheer Mix',
        urdu: 'نیشنل کھیر مکس',
      );
      addVar(
        key: 'nat_kheer_150',
        productId: pKheer,
        sku: 'NAT-KHR-150',
        name: '150g Box',
        size: '150g Box',
        unit: 'box',
        packQty: 24,
        ctnCost: 2880,
        cost: 120,
        price: 150,
        stock: 24,
      );

      // 2. Unilever & P&G Personal Care / Tea / Laundry (§2.1 & §6)
      final pSunsilk = addProd(
        key: 'uni_sunsilk',
        brand: 'Unilever',
        cat: 'Hair Care',
        name: 'Sunsilk Black',
        urdu: 'سن سلک بلیک شیمپو',
      );
      addVar(
        key: 'uni_sunsilk_10',
        productId: pSunsilk,
        sku: 'UNI-SUN-10',
        name: '10ml Sachet',
        size: '10ml',
        unit: 'sachet',
        packQty: 24,
        ctnCost: 360,
        cost: 15,
        price: 20,
        stock: 48,
        sachet: true,
      );
      addVar(
        key: 'uni_sunsilk_180',
        productId: pSunsilk,
        sku: 'UNI-SUN-180',
        name: '180ml Bottle',
        size: '180ml',
        unit: 'bottle',
        packQty: 24,
        ctnCost: 7680,
        cost: 320,
        price: 380,
        stock: 18,
      );

      final pPantene = addProd(
        key: 'pg_pantene',
        brand: 'Pantene',
        cat: 'Hair Care',
        name: 'Pantene Hair Fall',
        urdu: 'پینٹین ہیئر فال شیمپو',
      );
      addVar(
        key: 'pg_pantene_10',
        productId: pPantene,
        sku: 'PNT-10',
        name: '10ml Sachet',
        size: '10ml',
        unit: 'sachet',
        packQty: 24,
        ctnCost: 360,
        cost: 15,
        price: 20,
        stock: 48,
        sachet: true,
      );
      addVar(
        key: 'pg_pantene_180',
        productId: pPantene,
        sku: 'PNT-180',
        name: '180ml Bottle',
        size: '180ml',
        unit: 'bottle',
        packQty: 24,
        ctnCost: 7680,
        cost: 320,
        price: 380,
        stock: 12,
        speedDial: true,
      );

      final pLipton = addProd(
        key: 'uni_lipton',
        brand: 'Unilever',
        cat: 'Tea',
        name: 'Lipton Yellow Label',
        urdu: 'لپٹن یلو لیبل پتی',
      );
      final vLipton475 = addVar(
        key: 'uni_lipton_475',
        productId: pLipton,
        sku: 'UNI-LIP-475',
        name: '475g Box',
        size: '475g Box',
        unit: 'box',
        packQty: 12,
        ctnCost: 9000,
        cost: 750,
        price: 850,
        stock: 12,
      );

      final pSurf = addProd(
        key: 'uni_surf',
        brand: 'Unilever',
        cat: 'Laundry',
        name: 'Surf Excel',
        urdu: 'سرف ایکسل',
      );
      addVar(
        key: 'uni_surf_1k',
        productId: pSurf,
        sku: 'UNI-SRF-1K',
        name: '1kg Pouch',
        size: '1kg Pouch',
        unit: 'pouch',
        packQty: 12,
        ctnCost: 6600,
        cost: 550,
        price: 640,
        stock: 12,
      );

      final pLifebuoy = addProd(
        key: 'uni_lifebuoy',
        brand: 'Unilever',
        cat: 'Soaps',
        name: 'Lifebuoy Soap',
        urdu: 'لائف بوائے صابن',
      );
      addVar(
        key: 'uni_lifebuoy_std',
        productId: pLifebuoy,
        sku: 'UNI-LFB-1',
        name: 'Standard Bar',
        size: '115g Bar',
        unit: 'pcs',
        packQty: 24,
        ctnCost: 1200,
        cost: 50,
        price: 65,
        stock: 24,
        sachet: true,
      );

      final pMatch = addProd(
        key: 'khy_match',
        brand: 'Khyber',
        cat: 'Daily Misc',
        name: 'Matchbox',
        urdu: 'ماچس',
      );
      addVar(
        key: 'khy_match_1',
        productId: pMatch,
        sku: 'KHY-MCH-1',
        name: 'Single Box',
        size: '1 Box',
        unit: 'pcs',
        packQty: 50,
        ctnCost: 150,
        cost: 3,
        price: 5,
        stock: 50,
        sachet: true,
      );

      // 3. Key Staples & Loose Commodities (Cheeni, Atta, Ghee, Daal, Chawal, Spices)
      final pSugar = addProd(
        key: 'st_sugar',
        brand: 'Mandi',
        cat: 'Staples',
        name: 'White Sugar (Cheeni)',
        urdu: 'چینی',
        invType: 'loose',
      );
      final vSugar = addVar(
        key: 'st_sugar_kg',
        productId: pSugar,
        sku: 'STP-SGR-KG',
        name: 'Loose / Bori',
        size: '1 Kg',
        unit: 'kg',
        packQty: 50,
        ctnCost: 6750,
        cost: 135,
        price: 150,
        stock: 100,
        reorder: 25,
        staple: true,
        speedDial: true,
      );
      dealRows.add(
        PansariDealsCompanion.insert(
          id: '${businessId}_deal_sugar_50',
          businessId: businessId,
          variantId: vSugar,
          dealType: 'quantity_tier',
          minQuantity: const Value(50.0),
          dealUnitPrice: 140.0,
          dealTotalPrice: const Value(7000.0),
          label: '50kg Bori Deal',
        ),
      );

      final pAtta = addProd(
        key: 'st_atta',
        brand: 'Flour Mill',
        cat: 'Staples',
        name: 'Wheat Flour (Atta)',
        urdu: 'آٹا',
        invType: 'loose',
      );
      final vAtta = addVar(
        key: 'st_atta_kg',
        productId: pAtta,
        sku: 'STP-ATT-KG',
        name: 'Loose / Bag',
        size: '1 Kg',
        unit: 'kg',
        packQty: 20,
        ctnCost: 2300,
        cost: 115,
        price: 130,
        stock: 200,
        reorder: 40,
        staple: true,
        speedDial: true,
      );

      final pGhee = addProd(
        key: 'dld_ghee',
        brand: 'Dalda',
        cat: 'Ghee & Oil',
        name: 'Dalda Banaspati Ghee',
        urdu: 'ڈالڈا بناسپتی گھی',
        invType: 'loose',
      );
      final vGhee = addVar(
        key: 'dld_ghee_kg',
        productId: pGhee,
        sku: 'DLD-GHE-KG',
        name: '1 Kg / 16kg Tin',
        size: '1 Kg',
        unit: 'kg',
        packQty: 16,
        ctnCost: 7360,
        cost: 460,
        price: 520,
        stock: 48,
        reorder: 16,
        staple: true,
        speedDial: true,
      );
      dealRows.add(
        PansariDealsCompanion.insert(
          id: '${businessId}_deal_ghee_16',
          businessId: businessId,
          variantId: vGhee,
          dealType: 'quantity_tier',
          minQuantity: const Value(16.0),
          dealUnitPrice: 480.0,
          dealTotalPrice: const Value(7680.0),
          label: '16kg Sealed Tin Deal',
        ),
      );

      final pDaal = addProd(
        key: 'st_daal',
        brand: 'Mandi',
        cat: 'Pulses',
        name: 'Daal Chana',
        urdu: 'دال چنا',
        invType: 'loose',
      );
      final vDaal = addVar(
        key: 'st_daal_kg',
        productId: pDaal,
        sku: 'STP-DAL-KG',
        name: 'Loose Kg',
        size: '1 Kg',
        unit: 'kg',
        packQty: 50,
        ctnCost: 13500,
        cost: 270,
        price: 320,
        stock: 50,
        reorder: 10,
        staple: true,
        speedDial: true,
      );

      final pChawal = addProd(
        key: 'st_chawal',
        brand: 'Mandi',
        cat: 'Rice',
        name: 'Super Basmati Chawal',
        urdu: 'باسمتی چاول',
        invType: 'loose',
      );
      addVar(
        key: 'st_chawal_kg',
        productId: pChawal,
        sku: 'STP-CHW-KG',
        name: 'Loose Kg',
        size: '1 Kg',
        unit: 'kg',
        packQty: 50,
        ctnCost: 15000,
        cost: 300,
        price: 360,
        stock: 50,
        reorder: 10,
        staple: true,
        speedDial: true,
      );

      final pZeera = addProd(
        key: 'sp_zeera',
        brand: 'Pansari',
        cat: 'Loose Spices',
        name: 'Safaid Zeera',
        urdu: 'سفید زیرہ',
        invType: 'loose',
      );
      addVar(
        key: 'sp_zeera_kg',
        productId: pZeera,
        sku: 'PNS-ZER-KG',
        name: 'Loose Spice',
        size: '1 Kg',
        unit: 'kg',
        packQty: 10,
        ctnCost: 20000,
        cost: 2000,
        price: 2400,
        stock: 10,
        reorder: 2,
        speedDial: true,
      );

      final pKalonji = addProd(
        key: 'sp_kalonji',
        brand: 'Pansari',
        cat: 'Loose Spices',
        name: 'Kalonji (Nigella)',
        urdu: 'کلونجی',
        invType: 'loose',
      );
      addVar(
        key: 'sp_kalonji_kg',
        productId: pKalonji,
        sku: 'PNS-KLJ-KG',
        name: 'Loose Spice',
        size: '1 Kg',
        unit: 'kg',
        packQty: 10,
        ctnCost: 16000,
        cost: 1600,
        price: 2000,
        stock: 8,
        reorder: 2,
        speedDial: true,
      );

      final pMilkPak = addProd(
        key: 'nst_milkpak',
        brand: 'Nestle',
        cat: 'Dairy',
        name: 'MilkPak 1L',
        urdu: 'ملک پیک 1 لیٹر',
      );
      addVar(
        key: 'nst_milkpak_1l',
        productId: pMilkPak,
        sku: 'NST-MLK-1L',
        name: '1 Litre Pack',
        size: '1L Pack',
        unit: 'pcs',
        packQty: 12,
        ctnCost: 3000,
        cost: 250,
        price: 290,
        stock: 24,
        reorder: 8,
        staple: true,
      );

      await batch((b) {
        b.insertAll(pansariProducts, prodRows);
        b.insertAll(pansariProductVariants, varRows);
        b.insertAll(pansariDeals, dealRows);
      });

      // Starter Bachat Rashan Package #1 (§2.3 #4)
      final bundleId = '${businessId}_bundle_rashan_1';
      await into(pansariBundles).insert(
        PansariBundlesCompanion.insert(
          id: bundleId,
          businessId: businessId,
          bundleName: 'Bachat Rashan Package #1',
          urduName: 'بچت راشن پیکج #1',
          bundlePrice: 2850.0,
          retailTotal: 3120.0,
        ),
      );
      await batch((b) {
        b.insertAll(pansariBundleItems, [
          PansariBundleItemsCompanion.insert(
            id: '${bundleId}_1',
            bundleId: bundleId,
            variantId: vAtta,
            quantity: 10.0,
          ),
          PansariBundleItemsCompanion.insert(
            id: '${bundleId}_2',
            bundleId: bundleId,
            variantId: vGhee,
            quantity: 2.0,
          ),
          PansariBundleItemsCompanion.insert(
            id: '${bundleId}_3',
            bundleId: bundleId,
            variantId: vSugar,
            quantity: 2.0,
          ),
          PansariBundleItemsCompanion.insert(
            id: '${bundleId}_4',
            bundleId: bundleId,
            variantId: vDaal,
            quantity: 1.0,
          ),
          PansariBundleItemsCompanion.insert(
            id: '${bundleId}_5',
            bundleId: bundleId,
            variantId: vLipton475,
            quantity: 1.0,
          ),
        ]);
      });
    });
  }

  // ==========================================
  // VAN INWARD & UNPACKING
  // ==========================================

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
  }) async {
    await attachedDatabase.transaction(() async {
      final existing = await (select(pansariProductVariants)
            ..where((t) => t.id.equals(variantId)))
          .getSingle();

      await (update(pansariProductVariants)
            ..where((t) => t.id.equals(variantId)))
          .write(
        PansariProductVariantsCompanion(
          currentStock: Value(newStock),
          stockReceivedInPeriod:
              Value(existing.stockReceivedInPeriod + unitsAdded),
          purchasePrice: Value(newPurchasePrice),
          cartonCost: isFreeBonus ? const Value.absent() : Value(cartonCost),
        ),
      );

      final totalCost = isFreeBonus ? 0.0 : (cartonsReceived * cartonCost);
      if (supplierId != null && supplierId.isNotEmpty) {
        final invNo = invoiceNumber?.trim().isNotEmpty == true
            ? invoiceNumber!.trim()
            : 'VAN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
        if (totalCost > 0) {
          await attachedDatabase.recordLedgerTransaction(
            businessId: businessId,
            contactId: supplierId,
            txType: 'SUPPLIER_BILL',
            amount: totalCost,
            notes: 'Van Invoice #$invNo (${unitsAdded.toStringAsFixed(0)} ${existing.unit})',
          );
          await into(pansariDistributorClaims).insert(
            PansariDistributorClaimsCompanion.insert(
              id: 'clm_${_uuid.v4().substring(0, 8)}',
              businessId: businessId,
              supplierId: supplierId,
              invoiceNumber: invNo,
              paymentCycleDays: Value(paymentCycleDays),
              deliveryAmount: Value(totalCost),
              claimAmount: const Value(0.0),
              claimNotes: Value(
                  isFreeBonus ? 'Free Scheme Stock' : 'Van Delivery Inward'),
            ),
          );
        }
        if (cashPaidToVan > 0) {
          await attachedDatabase.recordLedgerTransaction(
            businessId: businessId,
            contactId: supplierId,
            txType: 'SUPPLIER_PAY',
            amount: cashPaidToVan,
            notes: 'Cash Paid to Van #$invNo',
          );
          await into(pansariExpenses).insert(
            PansariExpensesCompanion.insert(
              id: 'exp_${_uuid.v4().substring(0, 8)}',
              businessId: businessId,
              category: 'van_cash_paid',
              title: 'Van Payment #$invNo',
              amount: cashPaidToVan,
              deductsFromGalla: const Value(true),
            ),
          );
        }
      }
    });
  }

  // ==========================================
  // DEALS & BACHAT RASHAN BUNDLES
  // ==========================================

  Future<void> upsertDeal({
    required String businessId,
    required String variantId,
    required String dealType,
    String? contactId,
    required double minQuantity,
    required double dealUnitPrice,
    double? dealTotalPrice,
    required String label,
  }) async {
    await into(pansariDeals).insertOnConflictUpdate(
      PansariDealsCompanion.insert(
        id: 'dl_${_uuid.v4().substring(0, 8)}',
        businessId: businessId,
        variantId: variantId,
        dealType: dealType,
        contactId: Value(contactId),
        minQuantity: Value(minQuantity),
        dealUnitPrice: dealUnitPrice,
        dealTotalPrice: Value(dealTotalPrice),
        label: label.trim(),
      ),
    );
  }

  Future<void> deleteDeal(String dealId) async {
    await (delete(pansariDeals)..where((t) => t.id.equals(dealId))).go();
  }

  Future<String> createBundle({
    required String businessId,
    required String bundleName,
    required String urduName,
    required double bundlePrice,
    required double retailTotal,
    required List<({String variantId, double quantity})> items,
  }) async {
    final bundleId = 'bnd_${_uuid.v4().substring(0, 8)}';
    await attachedDatabase.transaction(() async {
      await into(pansariBundles).insert(
        PansariBundlesCompanion.insert(
          id: bundleId,
          businessId: businessId,
          bundleName: bundleName.trim(),
          urduName: urduName.trim(),
          bundlePrice: bundlePrice,
          retailTotal: retailTotal,
        ),
      );
      if (items.isNotEmpty) {
        await batch((b) {
          b.insertAll(
            pansariBundleItems,
            items
                .map(
                  (it) => PansariBundleItemsCompanion.insert(
                    id: 'bi_${_uuid.v4().substring(0, 8)}',
                    bundleId: bundleId,
                    variantId: it.variantId,
                    quantity: it.quantity,
                  ),
                )
                .toList(),
          );
        });
      }
    });
    return bundleId;
  }

  Future<void> deleteBundle(String bundleId) async {
    await attachedDatabase.transaction(() async {
      await (delete(pansariBundleItems)..where((t) => t.bundleId.equals(bundleId)))
          .go();
      await (delete(pansariBundles)..where((t) => t.id.equals(bundleId))).go();
    });
  }

  // ==========================================
  // COUNTER CHECKOUT & PARK / HOLD BILLS
  // ==========================================

  Future<String> checkoutCart({
    required String businessId,
    required List<PansariCartItem> items,
    required String paymentStatus,
    String? customerId,
    String? customerNote,
    double cashReceived = 0.0,
    String? existingParkedBillId,
  }) async {
    if (items.isEmpty) {
      throw StateError('EMPTY_CART');
    }

    double totalAmount = 0.0;
    double totalCost = 0.0;
    for (final item in items) {
      totalAmount += item.lineTotal;
      totalCost += item.lineCost;
    }
    final grossProfit = totalAmount - totalCost;
    final changeReturned =
        cashReceived > totalAmount ? (cashReceived - totalAmount) : 0.0;

    late final String billId;

    await attachedDatabase.transaction(() async {
      final countRow = await (select(pansariBills)
            ..where((t) => t.businessId.equals(businessId)))
          .get();
      final billNo = '#${850 + countRow.length}';
      final now = DateTime.now();

      if (existingParkedBillId != null) {
        billId = existingParkedBillId;
        await (delete(pansariBillItems)
              ..where((t) => t.billId.equals(existingParkedBillId)))
            .go();
        await (update(pansariBills)
              ..where((t) => t.id.equals(existingParkedBillId)))
            .write(
          PansariBillsCompanion(
            customerId: Value(customerId),
            customerNote: Value(customerNote),
            totalAmount: Value(totalAmount),
            totalCost: Value(totalCost),
            grossProfit: Value(grossProfit),
            paymentStatus: Value(paymentStatus),
            cashReceived: Value(cashReceived),
            changeReturned: Value(changeReturned),
            settledAt: Value(paymentStatus == 'paid_cash' ? now : null),
          ),
        );
      } else {
        billId = 'pb_${_uuid.v4().substring(0, 8)}';
        await into(pansariBills).insert(
          PansariBillsCompanion.insert(
            id: billId,
            businessId: businessId,
            billNumber: billNo,
            customerId: Value(customerId),
            customerNote: Value(customerNote),
            totalAmount: Value(totalAmount),
            totalCost: Value(totalCost),
            grossProfit: Value(grossProfit),
            paymentStatus: Value(paymentStatus),
            cashReceived: Value(cashReceived),
            changeReturned: Value(changeReturned),
            settledAt: Value(paymentStatus == 'paid_cash' ? now : null),
          ),
        );
      }

      await batch((b) {
        b.insertAll(
          pansariBillItems,
          items
              .map(
                (it) => PansariBillItemsCompanion.insert(
                  id: 'pbi_${_uuid.v4().substring(0, 8)}',
                  billId: billId,
                  variantId: Value(it.variantId),
                  itemNameSnapshot: it.itemName,
                  quantity: it.quantity,
                  unitLabel: it.unitLabel,
                  unitCostSnapshot: it.unitCost,
                  unitPrice: it.unitPrice,
                  lineTotal: it.lineTotal,
                  lineProfit: it.lineProfit,
                ),
              )
              .toList(),
        );
      });

      // Deduct stock and update Udhaar ledger only when NOT parked
      if (paymentStatus != 'parked') {
        for (final it in items) {
          if (it.variantId == null) continue;
          final variant = await (select(pansariProductVariants)
                ..where((t) => t.id.equals(it.variantId!)))
              .getSingleOrNull();
          if (variant != null) {
            await (update(pansariProductVariants)
                  ..where((t) => t.id.equals(variant.id)))
                .write(
              PansariProductVariantsCompanion(
                currentStock: Value(variant.currentStock - it.quantity),
              ),
            );
          }
        }

        if (paymentStatus == 'unpaid_udhaar' && customerId != null) {
          await attachedDatabase.recordLedgerTransaction(
            businessId: businessId,
            contactId: customerId,
            txType: 'DEBIT',
            amount: totalAmount,
            notes: 'Pansari Bill $billNo (${items.length} items)',
          );
        }
      }
    });

    return billId;
  }

  Future<List<PansariBillItemEntry>> getBillItems(String billId) {
    return (select(pansariBillItems)..where((t) => t.billId.equals(billId)))
        .get();
  }

  Future<void> deleteParkedBill(String billId) async {
    await attachedDatabase.transaction(() async {
      await (delete(pansariBillItems)..where((t) => t.billId.equals(billId)))
          .go();
      await (delete(pansariBills)..where((t) => t.id.equals(billId))).go();
    });
  }

  // ==========================================
  // DISTRIBUTOR INVOICES & EXPIRY / DAMAGE CLAIMS
  // ==========================================

  Future<void> recordDistributorClaim({
    required String businessId,
    required String supplierId,
    required String invoiceNumber,
    int paymentCycleDays = 0,
    double deliveryAmount = 0.0,
    required double claimAmount,
    String? claimNotes,
  }) async {
    await attachedDatabase.transaction(() async {
      await into(pansariDistributorClaims).insert(
        PansariDistributorClaimsCompanion.insert(
          id: 'clm_${_uuid.v4().substring(0, 8)}',
          businessId: businessId,
          supplierId: supplierId,
          invoiceNumber: invoiceNumber.trim(),
          paymentCycleDays: Value(paymentCycleDays),
          deliveryAmount: Value(deliveryAmount),
          claimAmount: Value(claimAmount),
          claimNotes: Value(claimNotes?.trim()),
        ),
      );

      if (deliveryAmount > 0) {
        await attachedDatabase.recordLedgerTransaction(
          businessId: businessId,
          contactId: supplierId,
          txType: 'SUPPLIER_BILL',
          amount: deliveryAmount,
          notes: 'Invoice #$invoiceNumber (${paymentCycleDays}d cycle)',
        );
      }

      if (claimAmount > 0) {
        await attachedDatabase.recordLedgerTransaction(
          businessId: businessId,
          contactId: supplierId,
          txType: 'SUPPLIER_PAY',
          amount: claimAmount,
          notes: 'Wapsi/Claim Inv#$invoiceNumber: ${claimNotes ?? ""}'.trim(),
        );
      }
    });
  }

  // ==========================================
  // SMART BUY LIST & PERIODIC STOCK CALIBRATION
  // ==========================================

  Future<void> addBuyListItem({
    required String businessId,
    String? variantId,
    required String itemName,
    String? supplierName,
    required String neededQtyLabel,
  }) async {
    await into(pansariBuyListItems).insert(
      PansariBuyListItemsCompanion.insert(
        id: 'buy_${_uuid.v4().substring(0, 8)}',
        businessId: businessId,
        variantId: Value(variantId),
        itemName: itemName.trim(),
        supplierName: Value(supplierName?.trim()),
        neededQtyLabel: neededQtyLabel.trim(),
      ),
    );
  }

  Future<void> toggleBuyListOrdered(String id, bool isOrdered) async {
    await (update(pansariBuyListItems)..where((t) => t.id.equals(id)))
        .write(PansariBuyListItemsCompanion(isOrdered: Value(isOrdered)));
  }

  Future<void> deleteBuyListItem(String id) async {
    await (delete(pansariBuyListItems)..where((t) => t.id.equals(id))).go();
  }

  Future<void> calibratePeriodicStock({
    required String variantId,
    required double actualShelfStock,
  }) async {
    await (update(pansariProductVariants)
          ..where((t) => t.id.equals(variantId)))
        .write(
      PansariProductVariantsCompanion(
        currentStock: Value(actualShelfStock),
        beginningStock: Value(actualShelfStock),
        stockReceivedInPeriod: const Value(0.0),
      ),
    );
  }

  // ==========================================
  // OPEX & 3-MINUTE EVENING CLOSING AUDIT
  // ==========================================

  Future<void> addExpense({
    required String businessId,
    required String category,
    required String title,
    required double amount,
    bool deductsFromGalla = true,
  }) async {
    if (amount <= 0) return;
    await into(pansariExpenses).insert(
      PansariExpensesCompanion.insert(
        id: 'pexp_${_uuid.v4().substring(0, 8)}',
        businessId: businessId,
        category: category,
        title: title.trim(),
        amount: amount,
        deductsFromGalla: Value(deductsFromGalla),
      ),
    );
  }

  Future<void> saveOverheadConfig({
    required String businessId,
    required double monthlyRent,
    required double monthlyElectricity,
    required double monthlyCommitteeAndEquip,
  }) async {
    final existing = await (select(pansariOverheadConfig)
          ..where((t) => t.businessId.equals(businessId)))
        .getSingleOrNull();
    if (existing != null) {
      await (update(pansariOverheadConfig)
            ..where((t) => t.id.equals(existing.id)))
          .write(
        PansariOverheadConfigCompanion(
          monthlyRent: Value(monthlyRent),
          monthlyElectricity: Value(monthlyElectricity),
          monthlyCommitteeAndEquip: Value(monthlyCommitteeAndEquip),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } else {
      await into(pansariOverheadConfig).insert(
        PansariOverheadConfigCompanion.insert(
          id: 'ovh_${_uuid.v4().substring(0, 8)}',
          businessId: businessId,
          monthlyRent: Value(monthlyRent),
          monthlyElectricity: Value(monthlyElectricity),
          monthlyCommitteeAndEquip: Value(monthlyCommitteeAndEquip),
        ),
      );
    }
  }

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
  }) async {
    await attachedDatabase.transaction(() async {
      await into(pansariDailyClosings).insertOnConflictUpdate(
        PansariDailyClosingsCompanion.insert(
          id: 'pcls_${businessId}_$dateStr',
          businessId: businessId,
          dateStr: dateStr,
          openingGalla: Value(openingGalla),
          closingPhysicalCash: Value(closingPhysicalCash),
          expectedCash: Value(expectedCash),
          variance: Value(variance),
          totalSales: Value(totalSales),
          totalCogs: Value(totalCogs),
          pettyOpEx: Value(pettyOpEx),
          proratedOverhead: Value(proratedOverhead),
          netProfit: Value(netProfit),
          isLocked: Value(isLocked),
        ),
      );

      await into(businessDailyPnl).insertOnConflictUpdate(
        BusinessDailyPnlCompanion.insert(
          id: 'pnl_${businessId}_$dateStr',
          businessId: businessId,
          date: dateStr,
          openingGalla: Value(openingGalla),
          totalSales: Value(totalSales),
          totalCogs: Value(totalCogs),
          grossProfit: Value(totalSales - totalCogs),
          dailyExpenses: Value(pettyOpEx),
          rentReserve: Value(rentReserve),
          electricityReserve: Value(electricityReserve),
          netProfit: Value(netProfit),
          closingGalla: Value(closingPhysicalCash),
          gallaVariance: Value(variance),
          auditStatus: Value(isLocked ? 'COMPLETED' : 'PENDING'),
        ),
      );
    });
  }

  Future<void> updateContactCreditLimit({
    required String businessId,
    required String contactId,
    required double creditLimit,
  }) async {
    await (update(businessContactLedgers)
          ..where((t) =>
              t.businessId.equals(businessId) & t.contactId.equals(contactId)))
        .write(BusinessContactLedgersCompanion(creditLimit: Value(creditLimit)));
  }

  // ==========================================
  // LIVE PORTFOLIO CONTRIBUTOR METRICS
  // ==========================================

  Future<Map<String, double>> computeLivePortfolioMetrics(
      String businessId) async {
    final now = DateTime.now();
    bool isToday(DateTime dt) =>
        dt.year == now.year && dt.month == now.month && dt.day == now.day;

    final bills = (await (select(pansariBills)
              ..where((t) => t.businessId.equals(businessId)))
            .get())
        .where((b) => isToday(b.createdAt) && b.paymentStatus != 'parked');

    double totalSales = 0.0;
    double totalCost = 0.0;
    double cashSales = 0.0;
    double cashCost = 0.0;

    for (final b in bills) {
      totalSales += b.totalAmount;
      totalCost += b.totalCost;
      if (b.paymentStatus == 'paid_cash') {
        cashSales += b.totalAmount;
        cashCost += b.totalCost;
      }
    }

    final exps = (await (select(pansariExpenses)
              ..where((t) => t.businessId.equals(businessId)))
            .get())
        .where((e) => isToday(e.createdAt));

    double pettyOpEx = 0.0;
    double cashGallaOut = 0.0;
    for (final e in exps) {
      if (e.category == 'van_cash_paid') {
        cashGallaOut += e.amount;
      } else {
        pettyOpEx += e.amount;
        if (e.deductsFromGalla) {
          cashGallaOut += e.amount;
        }
      }
    }

    final overhead = await (select(pansariOverheadConfig)
          ..where((t) => t.businessId.equals(businessId)))
        .getSingleOrNull();
    final proratedDaily = overhead != null
        ? (overhead.monthlyRent +
                overhead.monthlyElectricity +
                overhead.monthlyCommitteeAndEquip) /
            30.0
        : 0.0;

    final grossProfit = totalSales - totalCost;
    final totalExpenses = pettyOpEx + proratedDaily;
    final netProfit = grossProfit - totalExpenses;
    final realizedCashProfit = (cashSales - cashCost) - cashGallaOut;

    return {
      'sales': totalSales,
      'grossProfit': grossProfit,
      'expenses': totalExpenses,
      'netProfit': netProfit,
      'realizedCashProfit': realizedCashProfit,
    };
  }
}
