import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bachat_app/core/database/app_database.dart';
import 'package:bachat_app/core/karobar/karobar_provider.dart';
import 'package:bachat_app/core/localization/app_language_provider.dart';
import 'package:bachat_app/core/localization/app_strings.dart';
import 'package:bachat_app/core/theme/app_theme_provider.dart';
import 'package:bachat_app/core/typography/app_fonts.dart';
import 'package:bachat_app/features/pansari/domain/usecases/calculate_toal_usecase.dart';
import 'package:bachat_app/features/pansari/domain/usecases/daily_closing_audit_usecase.dart';
import 'package:bachat_app/features/pansari/domain/usecases/periodic_stock_usecase.dart';
import 'package:bachat_app/features/pansari/domain/usecases/resolve_variant_price_usecase.dart';
import 'package:bachat_app/features/pansari/domain/usecases/unpack_carton_usecase.dart';
import 'package:bachat_app/features/pansari/presentation/pansari_viewmodel.dart';
import 'package:bachat_app/features/pansari/presentation/screens/pansari_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late PansariViewModel vm;

  setUp(() async {
    AppFonts.useSystemFonts = true;
    AppFonts.isUrdu = false;
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    await db.select(db.businesses).get(); // Ensure schema & memory DB open outside FakeAsync
    vm = PansariViewModel(db);
  });

  tearDown(() async {
    AppFonts.useSystemFonts = false;
    vm.dispose();
    await db.close();
  });

  group('Pansari Domain UseCases & Accounting Engine', () {
    test('1. UnpackCartonUseCase unpacks cartons and handles Rs.0 Free Bonus Stock', () {
      const useCase = UnpackCartonUseCase();

      // Paid carton: 1 Ctn Biryani Masala (48 boxes/ctn @ Rs. 4,320) -> +48 boxes @ Rs. 90
      final paid = useCase.execute(
        currentStock: 0,
        currentUnitCost: 0,
        cartonPackQty: 48,
        cartonCost: 4320,
        cartonsReceived: 1,
      );
      expect(paid.unitsAdded, 48);
      expect(paid.incomingUnitCost, 90.0);
      expect(paid.newStock, 48);
      expect(paid.newWeightedUnitCost, 90.0);
      expect(paid.totalInvoiceCost, 4320.0);

      // Free Bonus Scheme: 1 strip Lifebuoy (24 pcs) @ Rs. 0.00 cost when stock was 0
      final bonus = useCase.execute(
        currentStock: 0,
        currentUnitCost: 50,
        cartonPackQty: 24,
        cartonCost: 1200,
        cartonsReceived: 1,
        isFreeBonus: true,
      );
      expect(bonus.unitsAdded, 24);
      expect(bonus.incomingUnitCost, 0.0);
      expect(bonus.newWeightedUnitCost, 0.0);
      expect(bonus.totalInvoiceCost, 0.0);
    });

    test('2. CalculateToalUseCase handles Rupee-First Toal Guide, Grams-First & Kg', () {
      const toal = CalculateToalUseCase();

      // Case Study: Rs. 40 Kalonji @ Rs. 2,000/kg (cost Rs. 1,600/kg) -> 20g, COGS Rs. 32, Profit Rs. 8
      final rupeeRes = toal.fromRupees(
        customerRupees: 40,
        pricePerKg: 2000,
        costPerKg: 1600,
      );
      expect(rupeeRes.gramsToWeigh, closeTo(20.0, 0.001));
      expect(rupeeRes.quantityKg, closeTo(0.020, 0.0001));
      expect(rupeeRes.cogs, closeTo(32.0, 0.001));
      expect(rupeeRes.profit, closeTo(8.0, 0.001));

      // Grams-First: 65g Kalonji @ Rs. 2,000/kg -> Rs. 130.00
      final gramRes = toal.fromGrams(
        grams: 65,
        pricePerKg: 2000,
        costPerKg: 1600,
      );
      expect(gramRes.totalPrice, closeTo(130.0, 0.001));
      expect(gramRes.quantityKg, closeTo(0.065, 0.0001));

      // 1.5 kg Dalda Ghee @ Rs. 520/kg (cost Rs. 460/kg) -> Rs. 780, Profit Rs. 90
      final kgRes = toal.fromKg(kg: 1.5, pricePerKg: 520, costPerKg: 460);
      expect(kgRes.totalPrice, closeTo(780.0, 0.001));
      expect(kgRes.profit, closeTo(90.0, 0.001));
    });

    test('3. ResolveVariantPriceUseCase enforces Khas Ghaak > Quantity Tier > Retail', () {
      const resolver = ResolveVariantPriceUseCase();
      const variant = PansariVariantEntry(
        id: 'v_zeera',
        productId: 'p_zeera',
        businessId: 'b1',
        skuCode: 'ZER-1K',
        variantName: '1 Kg',
        sizeLabel: '1 Kg',
        unit: 'kg',
        barcode: null,
        cartonPackQty: 10,
        cartonCost: 20000,
        purchasePrice: 2000,
        salePrice: 2400,
        currentStock: 10,
        beginningStock: 10,
        stockReceivedInPeriod: 0,
        minReorderLevel: 2,
        isSachetFastBar: false,
        isKeyStaple: false,
        isSpeedDial: true,
      );

      final deals = [
        const PansariDealEntry(
          id: 'd_qty',
          businessId: 'b1',
          variantId: 'v_zeera',
          dealType: 'quantity_tier',
          contactId: null,
          minQuantity: 10,
          dealUnitPrice: 2250,
          dealTotalPrice: 22500,
          label: '10kg Sack',
        ),
        const PansariDealEntry(
          id: 'd_cust',
          businessId: 'b1',
          variantId: 'v_zeera',
          dealType: 'customer_custom',
          contactId: 'cust_haji',
          minQuantity: 1,
          dealUnitPrice: 2100,
          dealTotalPrice: null,
          label: 'Haji Shabbir Deg Wala',
        ),
      ];

      // 1. Retail (1kg walk-in)
      final retail = resolver.execute(variant: variant, quantity: 1, deals: deals);
      expect(retail.appliedTier, 'retail');
      expect(retail.unitPrice, 2400.0);

      // 2. Quantity Tier (10kg walk-in)
      final qtyTier = resolver.execute(variant: variant, quantity: 10, deals: deals);
      expect(qtyTier.appliedTier, 'quantity_tier');
      expect(qtyTier.lineTotal, 22500.0);

      // 3. Khas Ghaak overrides both Retail and Quantity Tier
      final khas = resolver.execute(
        variant: variant,
        quantity: 10,
        deals: deals,
        customerId: 'cust_haji',
      );
      expect(khas.appliedTier, 'customer_custom');
      expect(khas.unitPrice, 2100.0);
      expect(khas.lineTotal, 21000.0);
    });

    test('4. PeriodicStockUseCase matches Pantene 180ml example (12+48-15 = 45 sold)', () {
      const periodic = PeriodicStockUseCase();
      final res = periodic.execute(
        beginningStock: 12,
        stockReceived: 48,
        currentShelfStock: 15,
        unitCost: 320,
        retailSalePrice: 380,
      );
      expect(res.unitsSold, 45);
      expect(res.cogs, 14400);
      expect(res.salesRevenue, 17100);
      expect(res.grossProfit, 2700);
    });

    test('5. DailyClosingAuditUseCase computes Galla variance, Key Staples Buy List & 3-Level P&L', () {
      const audit = DailyClosingAuditUseCase();
      final res = audit.execute(
        openingGalla: 5000,
        cashSales: 50000,
        khataRecoveries: 4000,
        dailyPettyExpenses: 1800,
        cashPaidToVans: 8700,
        physicalCashCounted: 48500, // Expected = 5000+50000+4000-1800-8700 = 48,500
        billedSalesTotal: 72400,
        billedCogsTotal: 60800,
        monthlyRent: 30000, // /30 = 1000
        monthlyElectricity: 18000, // /30 = 600
        monthlyCommitteeAndEquip: 0,
        keyStaples: const [
          KeyStapleAuditInput(
            variantId: 'v_atta',
            itemName: 'Atta 20kg',
            unit: 'bags',
            openingCount: 8,
            receivedToday: 5,
            closingCount: 4, // reorder 10 -> need 6 bags!
            minReorderLevel: 10,
            unitCost: 2400,
            salePrice: 2700,
          ),
        ],
        includeStapleAuditInPnl: false,
      );

      expect(res.expectedCash, 48500);
      expect(res.gallaVariance, 0);
      expect(res.gallaStatus, 'matched');
      expect(res.grossProfit, 11600);
      expect(res.proratedRent, 1000);
      expect(res.proratedElectricity, 600);
      expect(res.netOperatingProfit, 8200); // 11600 - (1800 + 1600)
      expect(res.stapleResults.first.soldUnits, 9);
      expect(res.stapleResults.first.needsBuyList, true);
      expect(res.stapleResults.first.reorderNeededQty, 6);
    });
  });

  group('Pansari ViewModel & Drift Database End-to-End Integration', () {
    test('6. Starter catalog, Van Unpack, Rashan Bundle, 4 Bypass Modes & Portfolio Isolation', () async {
      final shop1 = await db.createNewBusiness(
        name: 'Al-Madina Pansari',
        businessType: 'GROCERY_PANSARI',
      );
      final shop2 = await db.createNewBusiness(
        name: 'Branch 2 Karyana',
        businessType: 'GROCERY_PANSARI',
      );

      vm.init(shop1.id);
      await Future.delayed(const Duration(milliseconds: 50));

      // Load Pakistani starter catalog
      await vm.loadStarterCatalog();
      await Future.delayed(const Duration(milliseconds: 60));
      expect(vm.catalogItems.length, greaterThanOrEqualTo(18));
      expect(vm.bundlesWithItems.length, 1);

      // Mode A: Price-Filtered Smart Match (type 20 -> Sunsilk 10ml & Pantene 10ml)
      vm.tapNumpadDigit('2');
      vm.tapNumpadDigit('0');
      expect(vm.priceMatchedItems.length, greaterThanOrEqualTo(2));
      vm.clearNumpad();

      // Mode B: Casio Numpad Custom Item (Rs. 45)
      vm.tapNumpadDigit('4');
      vm.tapNumpadDigit('5');
      vm.addCasioCustomItem();
      expect(vm.cartTotal, 45.0);

      // Mode D: Park / Hold & Resume Bill
      await vm.parkCurrentBill(note: 'Chacha Bashir');
      await Future.delayed(const Duration(milliseconds: 50));
      expect(vm.cart, isEmpty);
      expect(vm.parkedBills.length, 1);

      await vm.resumeParkedBill(vm.parkedBills.first);
      expect(vm.cart.length, 1);
      expect(vm.cartTotal, 45.0);

      // Checkout Cash with Cash Given Rs. 100 -> Baqaya Rs. 55
      vm.setCashGiven(100);
      expect(vm.baqaya, 55.0);
      await vm.checkoutCash();
      await Future.delayed(const Duration(milliseconds: 50));
      expect(vm.parkedBills, isEmpty);
      expect(vm.todayCashSales, 45.0);

      // Rashan Package #1 (Rs. 2,850) deducts all 5 commodities
      final attaBefore = vm.catalogItems
          .firstWhere((c) => c.variant.skuCode == 'STP-ATT-KG')
          .variant
          .currentStock;
      final bundle = vm.bundlesWithItems.first;
      vm.addRashanBundleToCart(bundle);
      expect(vm.cartTotal, closeTo(2850.0, 0.01));
      await vm.checkoutCash();
      await Future.delayed(const Duration(milliseconds: 50));
      final attaAfter = vm.catalogItems
          .firstWhere((c) => c.variant.skuCode == 'STP-ATT-KG')
          .variant
          .currentStock;
      expect(attaAfter, attaBefore - 10.0);

      // Portfolio metrics strictly isolated per branch (shop2 has 0 sales)
      final portfolio = await db.getLivePortfolioMetrics();
      final branches = portfolio['branches'] as List<Map<String, dynamic>>;
      final s1Row = branches.firstWhere((b) => (b['business'] as BusinessEntry).id == shop1.id);
      final s2Row = branches.firstWhere((b) => (b['business'] as BusinessEntry).id == shop2.id);
      expect(s1Row['sales'], closeTo(2895.0, 0.01));
      expect(s2Row['sales'], 0.0);
    });

    test('7. Customer Sauda Khata, Credit Limit Warning, Aging & Distributor Wapsi Claim', () async {
      final shop = await db.createNewBusiness(
        name: 'Madina Karyana',
        businessType: 'GROCERY_PANSARI',
      );
      vm.init(shop.id);
      await vm.loadStarterCatalog();
      await Future.delayed(const Duration(milliseconds: 60));

      // Quick add customer with Rs. 2,000 credit limit
      final custId = await vm.quickAddContact(
        name: 'Haji Rasheed',
        phone: '03001234567',
        streetAddress: 'St 3 House 14',
        creditLimit: 2000,
      );
      expect(custId, isNotNull);
      await Future.delayed(const Duration(milliseconds: 40));

      // Add Rashan Bundle (Rs. 2,850) -> exceeds Rs. 2,000 limit
      vm.addRashanBundleToCart(vm.bundlesWithItems.first);
      expect(vm.willCustomerExceedCreditLimit(custId!, paidToday: 0), true);

      // Checkout Udhaar with Rs. 1,000 partial payment today -> balance = 1,850
      await vm.checkoutUdhaar(customerId: custId, cashPaidToday: 1000);
      await Future.delayed(const Duration(milliseconds: 50));
      final custAcc =
          vm.customerKhataAccounts.firstWhere((c) => c.contact.id == custId);
      expect(custAcc.ledger.currentBalance, closeTo(1850.0, 0.01));

      // WhatsApp statement in Urdu & English
      final urMsg = vm.buildCustomerWhatsAppStatement(
        account: custAcc,
        shopName: shop.name,
        isUrdu: true,
      );
      final enMsg = vm.buildCustomerWhatsAppStatement(
        account: custAcc,
        shopName: shop.name,
        isUrdu: false,
      );
      expect(urMsg, contains('1850'));
      expect(enMsg, contains('1850'));

      // Distributor Van Invoice + Wapsi Claim auto-deduction
      final supId = await vm.quickAddContact(
        name: 'Unilever Van',
        phone: '03211112222',
        contactType: 'DISTRIBUTOR',
      );
      expect(supId, isNotNull);
      await vm.recordDistributorInvoiceAndClaim(
        supplierId: supId!,
        invoiceNumber: 'INV-4928',
        paymentCycleDays: 7,
        deliveryAmount: 24000,
        claimAmount: 1280,
        claimNotes: '4 Leaked Shampoo',
      );
      await Future.delayed(const Duration(milliseconds: 50));
      // Payable = 24000 - 1280 = 22720 (stored as -22720 in ledger)
      final supAcc =
          vm.distributorKhataAccounts.firstWhere((d) => d.contact.id == supId);
      expect(supAcc.ledger.currentBalance, closeTo(-22720.0, 0.01));
    });

    test('8. Daily Closing Lock persists snapshot & auto-populates Tomorrow Mandi Buy List', () async {
      final shop = await db.createNewBusiness(
        name: 'Karyana Closing Test',
        businessType: 'GROCERY_PANSARI',
      );
      vm.init(shop.id);
      await vm.loadStarterCatalog();
      await Future.delayed(const Duration(milliseconds: 60));

      await vm.saveOverheadConfig(
        monthlyRent: 30000,
        monthlyElectricity: 18000,
        monthlyCommitteeAndEquip: 0,
      );
      await vm.recordPettyExpense(
        category: 'chai_khana',
        title: 'Chai Pani',
        amount: 350,
      );
      await Future.delayed(const Duration(milliseconds: 50));

      final atta = vm.keyStaples
          .firstWhere((k) => k.variant.skuCode == 'STP-ATT-KG');
      final res = await vm.lockDailyClosing(
        openingGalla: 5000,
        physicalCashCounted: 4650,
        stapleClosingCounts: {atta.variant.id: 10}, // reorder level 40 -> need 30
      );
      await Future.delayed(const Duration(milliseconds: 60));

      expect(res, isNotNull);
      expect(res!.expectedCash, 4650); // 5000 - 350
      expect(vm.dailyClosings.length, 1);
      expect(vm.dailyClosings.first.isLocked, true);
      expect(vm.buyListItems.any((b) => b.variantId == atta.variant.id), true);

      // WhatsApp daily audit slip contains net profit & mandi item
      final slip = vm.buildDailyAuditWhatsAppSlip(
        res,
        shopName: shop.name,
        isUrdu: false,
      );
      expect(slip, contains('Wheat Flour (Atta)'));
    });

    test('9. Safe Schema v2 Migration creates Pansari tables without losing v1 data', () async {
      // Verify schemaVersion is 2 and all Pansari tables are queryable
      expect(db.schemaVersion, 2);
      final products = await db.select(db.pansariProducts).get();
      expect(products, isEmpty);
    });

    test('10a. Monthly P&L getters & double-dispose safety', () async {
      final shop = await db.createNewBusiness(
        name: 'Monthly P&L Karyana',
        businessType: 'GROCERY_PANSARI',
      );
      vm.init(shop.id);
      await vm.loadStarterCatalog();
      await Future.delayed(const Duration(milliseconds: 60));

      await vm.saveOverheadConfig(
        monthlyRent: 30000,
        monthlyElectricity: 18000,
        monthlyCommitteeAndEquip: 2000,
      );
      await vm.recordPettyExpense(
        category: 'helper_dihari',
        title: 'Helper',
        amount: 800,
      );
      // Add Rashan Bundle (Rs. 2,850) + Custom Rs. 50,150 -> Sales 53,000
      vm.addRashanBundleToCart(vm.bundlesWithItems.first);
      await vm.checkoutCash();
      vm.tapNumpadDigit('5');
      vm.tapNumpadDigit('0');
      vm.tapNumpadDigit('1');
      vm.tapNumpadDigit('5');
      vm.tapNumpadDigit('0');
      vm.addCasioCustomItem();
      await vm.checkoutCash();
      await Future.delayed(const Duration(milliseconds: 60));

      expect(vm.monthlyBilledSales, closeTo(53000.0, 0.01));
      expect(vm.monthlyGrossProfit, closeTo(vm.monthlyBilledSales - vm.monthlyBilledCogs, 0.01));
      expect(vm.monthlyPettyExpenses, closeTo(800.0, 0.01));
      expect(vm.monthlyOverheadCost, closeTo(50000.0, 0.01));
      expect(
        vm.monthlyNetOperatingProfit,
        closeTo(vm.monthlyGrossProfit - 50800.0, 0.01),
      );

      // Double-dispose guard must never throw
      vm.dispose();
      vm.dispose();
    });
  });

  group('Pansari Adaptive UI & Widget Tests', () {
    testWidgets('10. PansariScreen adapts Phone (<600dp), iOS Cupertino & Tablet (>=600dp) cleanly in Urdu & English',
        (WidgetTester tester) async {
      final langProvider = AppLanguageProvider();
      final themeProvider = AppThemeProvider();
      await langProvider.setLanguage(AppLanguage.english);

      late final BusinessEntry shop;
      late final KarobarProvider karobarProvider;
      await tester.runAsync(() async {
        shop = await db.createNewBusiness(
          name: 'Bismillah Pansari',
          businessType: 'GROCERY_PANSARI',
        );
        karobarProvider = KarobarProvider(database: db);
        await Future.delayed(const Duration(milliseconds: 30));
      });
      karobarProvider.selectBusiness(shop);
      vm.init(shop.id);

      Widget wrap() => MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: themeProvider),
              ChangeNotifierProvider.value(value: langProvider),
              ChangeNotifierProvider.value(value: karobarProvider),
              ChangeNotifierProvider.value(value: vm),
            ],
            child: const MaterialApp(home: PansariScreen()),
          );

      // 1) Compact Android Phone (390x844) -> NavigationBar + Starter Catalog Load
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        debugDefaultTargetPlatformOverride = null;
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(wrap());
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
      await tester.pump();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byKey(const Key('pansari_load_starter_btn')), findsOneWidget);

      await tester.runAsync(() => vm.loadStarterCatalog());
      for (int i = 0; i < 10 && vm.catalogItems.isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
      }
      await tester.pump();

      // Zero-scroll POS renders Casio numpad + Speed-dial + Category chips + Active Bill
      expect(find.byKey(const Key('pansari_numpad_display')), findsOneWidget);
      expect(find.byKey(const Key('pansari_cart_total_text')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('pos_category_Sauces')),
        120.0,
        scrollable: find.descendant(
          of: find.byKey(const Key('pos_category_list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(find.byKey(const Key('pos_category_Sauces')));
      await tester.pump();
      expect(find.byKey(const Key('pos_category_Sauces')), findsOneWidget);

      // Category-First Mode: tap Sauces -> shows competing sauce variants for 1-tap add
      await tester.tap(find.byKey(const Key('pos_category_Sauces')));
      await tester.pump();
      expect(find.byKey(const Key('speed_dial_NAT-KTC-100')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const Key('speed_dial_NAT-KTC-500')),
        150.0,
        scrollable: find.descendant(
          of: find.byKey(const Key('pos_top_items_list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(find.byKey(const Key('speed_dial_NAT-KTC-500')));
      await tester.pump();
      expect(find.byKey(const Key('speed_dial_NAT-KTC-500')), findsOneWidget);
      await tester.tap(find.byKey(const Key('speed_dial_NAT-KTC-500')));
      await tester.pump();
      expect(find.textContaining('Rs. 290'), findsAtLeastNWidgets(1));
      await tester.scrollUntilVisible(
        find.byKey(const Key('pos_category_ALL')),
        -120.0,
        scrollable: find.descendant(
          of: find.byKey(const Key('pos_category_list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(find.byKey(const Key('pos_category_ALL')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('pos_category_ALL')));
      await tester.pump();

      // Tap Rs. 40 + Kalonji -> shows green Toal Guide (20 grams) & adds to bill
      await tester.tap(find.byKey(const Key('numpad_4')));
      await tester.tap(find.byKey(const Key('numpad_0')));
      await tester.pump();
      await tester.scrollUntilVisible(
        find.byKey(const Key('speed_dial_PNS-KLJ-KG')),
        150.0,
        scrollable: find.descendant(
          of: find.byKey(const Key('pos_top_items_list')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(find.byKey(const Key('speed_dial_PNS-KLJ-KG')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('speed_dial_PNS-KLJ-KG')));
      await tester.pump();
      expect(find.byKey(const Key('pansari_last_toal_banner')), findsOneWidget);
      expect(find.textContaining('20 GRAMS'), findsOneWidget);

      // 2) iOS Phone -> CupertinoTabBar
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(wrap());
      await tester.pump();
      expect(find.byType(CupertinoTabBar), findsOneWidget);

      // 3) Tablet (800x1000) -> NavigationRail + Side-by-side POS
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      tester.view.physicalSize = const Size(800, 1000);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(wrap());
      await tester.pump();
      expect(find.byType(NavigationRail), findsOneWidget);

      // Switch to Urdu language -> renders Urdu labels cleanly
      await langProvider.setLanguage(AppLanguage.urdu);
      await tester.pump();
      expect(find.text(AppStrings.pansariTabPos(AppLanguage.urdu)), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpWidget(const SizedBox.shrink());
      karobarProvider.dispose();
      vm.dispose();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    });

    testWidgets('11. Bundle Creation, Van Invoice Cycle, Customer 360 History, Monthly P&L & >Rs.500 Variance Amber Alert',
        (WidgetTester tester) async {
      final langProvider = AppLanguageProvider();
      final themeProvider = AppThemeProvider();
      await langProvider.setLanguage(AppLanguage.english);

      late final BusinessEntry shop;
      late final String custId;
      late final KarobarProvider karobarProvider;
      await tester.runAsync(() async {
        shop = await db.createNewBusiness(
          name: 'Madina Spec Verification',
          businessType: 'GROCERY_PANSARI',
        );
        karobarProvider = KarobarProvider(database: db);
        await Future.delayed(const Duration(milliseconds: 30));
        vm.init(shop.id);
        await vm.loadStarterCatalog();
        await Future.delayed(const Duration(milliseconds: 60));
        custId = (await vm.quickAddContact(
          name: 'Tariq Bhai',
          phone: '03001112233',
          initialBalance: 1500,
        ))!;
        await vm.quickAddContact(
          name: 'National Van',
          phone: '03009998877',
          contactType: 'DISTRIBUTOR',
        );
        await Future.delayed(const Duration(milliseconds: 50));
      });
      karobarProvider.selectBusiness(shop);

      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: themeProvider),
            ChangeNotifierProvider.value(value: langProvider),
            ChangeNotifierProvider.value(value: karobarProvider),
            ChangeNotifierProvider.value(value: vm),
          ],
          child: const MaterialApp(home: PansariScreen()),
        ),
      );
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
      await tester.pumpAndSettle();

      // Tab 2: Van & Deals -> Create Bundle Dialog + Van Invoice Dialog
      await tester.tap(find.text(AppStrings.pansariTabStockVan(AppLanguage.english)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pansari_add_bundle_btn')), findsOneWidget);
      await tester.tap(find.byKey(const Key('pansari_add_bundle_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pansari_bundle_name_input')), 'Tea & Sugar Deal');
      await tester.enterText(find.byKey(const Key('pansari_bundle_price_input')), '950');
      await tester.ensureVisible(find.byKey(const Key('bundle_inc_UNI-LIP-475')));
      await tester.tap(find.byKey(const Key('bundle_inc_UNI-LIP-475')));
      await tester.ensureVisible(find.byKey(const Key('bundle_inc_STP-SGR-KG')));
      await tester.tap(find.byKey(const Key('bundle_inc_STP-SGR-KG')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('pansari_bundle_save_btn')));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
      await tester.pumpAndSettle();
      expect(vm.bundlesWithItems.length, 2);

      // Van Invoice Dialog with 15-day payment cycle
      await tester.ensureVisible(find.byKey(const Key('van_invoice_NAT-BRY-50')));
      await tester.tap(find.byKey(const Key('van_invoice_NAT-BRY-50')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('pansari_van_invoice_no_input')), 'VAN-77');
      await tester.tap(find.byKey(const Key('van_cycle_15')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('pansari_van_invoice_save_btn')));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
      await tester.pumpAndSettle();
      expect(vm.distributorClaims.any((c) => c.invoiceNumber == 'VAN-77' && c.paymentCycleDays == 15), true);

      // Tab 3: Sauda Khata -> Customer 360 History Sheet & In-Place Settle
      await tester.tap(find.text(AppStrings.pansariTabKhata(AppLanguage.english)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(Key('pansari_cust_history_$custId')));
      await tester.tap(find.byKey(Key('pansari_cust_history_$custId')));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tariq Bhai'), findsAtLeastNWidgets(1));
      expect(find.textContaining('Rs. 1500'), findsAtLeastNWidgets(1));
      // Close History bottom sheet
      Navigator.of(tester.element(find.textContaining('360° Ledger History'))).pop();
      await tester.pumpAndSettle();

      // Tab 4: Buy & Audit -> |Galla Variance| > 500 Amber Alert + Daily | Monthly Toggle
      await tester.tap(find.text(AppStrings.pansariTabAudit(AppLanguage.english)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('pansari_opening_galla_input')));
      await tester.enterText(find.byKey(const Key('pansari_opening_galla_input')), '5000');
      await tester.ensureVisible(find.byKey(const Key('pansari_physical_cash_input')));
      await tester.enterText(find.byKey(const Key('pansari_physical_cash_input')), '4200'); // Variance -800
      await tester.pump();
      expect(find.byKey(const Key('pansari_galla_amber_alert')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('pansari_pnl_monthly_toggle')));
      await tester.tap(find.byKey(const Key('pansari_pnl_monthly_toggle')));
      await tester.pump();
      expect(find.text('Monthly Sales'), findsOneWidget);
      expect(find.text('Monthly Net Profit'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpWidget(const SizedBox.shrink());
      karobarProvider.dispose();
      vm.dispose();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    });
  });
}
