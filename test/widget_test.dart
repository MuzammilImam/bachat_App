import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:bachat_app/core/database/app_database.dart';
import 'package:bachat_app/core/localization/app_language_provider.dart';
import 'package:bachat_app/core/localization/app_strings.dart';
import 'package:bachat_app/core/services/voice_input_service.dart';
import 'package:bachat_app/core/theme/app_colors.dart';
import 'package:bachat_app/core/theme/app_theme_provider.dart';
import 'package:bachat_app/core/typography/app_fonts.dart';
import 'package:bachat_app/core/karobar/karobar_provider.dart';
import 'package:bachat_app/core/navigation/app_routes.dart';
import 'package:bachat_app/features/multi_karobar/presentation/screens/general_karobar_screen.dart';
import 'package:bachat_app/features/multi_karobar/presentation/screens/portfolio_dashboard_screen.dart';
import 'package:bachat_app/features/chai_hotel/presentation/chai_hotel_provider.dart';
import 'package:bachat_app/features/chai_hotel/presentation/screens/chai_hotel_screen.dart';
import 'package:bachat_app/features/chai_hotel/presentation/screens/staff_attendance_screen.dart';
import 'package:bachat_app/features/chai_hotel/presentation/screens/staff_detail_screen.dart';
import 'package:bachat_app/features/chai_hotel/presentation/screens/staff_list_screen.dart';
import 'package:bachat_app/features/chai_hotel/presentation/screens/udhaar_list_screen.dart';
import 'package:bachat_app/features/chai_hotel/presentation/widgets/daily_ingredients_card.dart';
import 'package:bachat_app/features/chai_hotel/presentation/widgets/overdue_blink_badge.dart';
import 'package:bachat_app/features/onboarding/presentation/language_selection_screen.dart';
import 'package:bachat_app/features/onboarding/presentation/shop_setup_screen.dart';
import 'package:bachat_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late KarobarProvider karobarProvider;
  late AppLanguageProvider langProvider;
  late AppThemeProvider themeProvider;
  late ChaiHotelProvider chaiProvider;

  setUp(() async {
    AppFonts.useSystemFonts = true;
    AppFonts.isUrdu = true;
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    karobarProvider = KarobarProvider(database: db);
    langProvider = AppLanguageProvider();
    themeProvider = AppThemeProvider();
    chaiProvider = ChaiHotelProvider(db);
    karobarProvider.registerSyncModuleMetrics(
      'CHAI',
      (bizId) {
        if (chaiProvider.businessId != bizId) return null;
        final expenses = chaiProvider.todayExpensesTotal;
        return BusinessLiveMetrics(
          bookedRevenue: chaiProvider.todaySales,
          bookedGrossProfit: chaiProvider.todayGrossProfit,
          totalOpEx: expenses,
          bookedNetProfit: chaiProvider.todayGrossProfit - expenses,
          cashInDrawer: chaiProvider.todayCashSales - expenses,
        );
      },
    );
    AppRoutes.registerRoutes(
      portfolioBuilder: (_) => const PortfolioDashboardScreen(),
      shopSetupBuilder: (_, {bool isAdditionalShop = false}) =>
          ShopSetupScreen(isAdditionalShop: isAdditionalShop),
    );
    await Future.delayed(const Duration(milliseconds: 30));
  });

  tearDown(() async {
    AppFonts.useSystemFonts = false;
    karobarProvider.dispose();
    chaiProvider.dispose();
    await db.close();
  });

  Future<void> cleanupTestTree(WidgetTester tester) async {
    for (int i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 30)));
    }
    await tester.pumpWidget(const SizedBox.shrink());
    karobarProvider.dispose();
    chaiProvider.dispose();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
  }

  Widget createTestWidget(Widget child) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: langProvider),
        ChangeNotifierProvider.value(value: karobarProvider),
        ChangeNotifierProvider.value(value: chaiProvider),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  testWidgets('1. App mounts cleanly with Ocean Blue Theme & supports live palette switching',
      (WidgetTester tester) async {
    expect(AppColors.primary, const Color(0xFF0F62FE));

    await themeProvider.setTheme(AppThemeId.royalOrchid);
    expect(AppColors.primary, const Color(0xFF7C3AED));
    await themeProvider.setTheme(AppThemeId.oceanBlue);
    expect(AppColors.primary, const Color(0xFF0F62FE));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: themeProvider),
          ChangeNotifierProvider.value(value: langProvider),
          ChangeNotifierProvider.value(value: karobarProvider),
          ChangeNotifierProvider.value(value: chaiProvider),
        ],
        child: const BachatApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(BachatApp), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('2. Language Selection switches Urdu <-> English cleanly', (WidgetTester tester) async {
    bool selected = false;

    await tester.pumpWidget(
      createTestWidget(
        LanguageSelectionScreen(
          onLanguageSelected: () => selected = true,
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.englishTitle(AppLanguage.urdu)));
    await tester.pumpAndSettle();

    // Selecting a language previews UI in that language but waits for Continue click
    expect(langProvider.isLanguageSelected, false);
    expect(selected, false);
    expect(AppFonts.isUrdu, false);

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(langProvider.isEnglish, true);
    expect(langProvider.isLanguageSelected, true);
    expect(selected, true);
  });

  testWidgets('3. Onboarding asks Count -> Same/Different -> Zero-Prefill Categories & Names for N shops',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    bool created = false;
    bool backToLanguageCalled = false;
    await langProvider.setLanguage(AppLanguage.english);

    await tester.pumpWidget(
      createTestWidget(
        ShopSetupScreen(
          onShopCreated: () => created = true,
          onBackToLanguage: () => backToLanguageCalled = true,
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Step 1: Back button to Language Selection must be present and work cleanly
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(backToLanguageCalled, true);

    // Step 1: Ask Number of Karobar first -> Select 3
    expect(find.text(AppStrings.howManyKarobar(AppLanguage.english)), findsOneWidget);
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    // Step 2: Same vs Different Categories -> ONLY top back arrow exists (no bottom Back button)
    expect(find.text(AppStrings.sameOrDifferentTitle(AppLanguage.english)), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    expect(find.text(AppStrings.backBtn(AppLanguage.english)), findsNothing);
    await tester.tap(find.text(AppStrings.differentCategoryTitle(AppLanguage.english)));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    // Step 3: Verify ALL 3 name fields are completely blank (no static pre-fills)
    for (int i = 0; i < 3; i++) {
      final field = tester.widget<TextFormField>(find.byKey(Key('shop_name_input_$i')));
      expect(field.controller?.text, isEmpty);
    }

    // Set Shop 2 category to Grocery/Pansari and Shop 3 to Bookshop
    final shop2Grocery = find.text(AppStrings.catGrocery(AppLanguage.english)).at(1);
    await tester.ensureVisible(shop2Grocery);
    await tester.tap(shop2Grocery);
    await tester.pumpAndSettle();

    final shop3Bookshop = find.text(AppStrings.catBookshop(AppLanguage.english)).at(2);
    await tester.ensureVisible(shop3Bookshop);
    await tester.tap(shop3Bookshop);
    await tester.pumpAndSettle();

    // Enter dynamic names + Business #1 phone/address, then use "Same as Business #1" on Shop #2
    await tester.ensureVisible(find.byKey(const Key('shop_name_input_0')));
    await tester.enterText(find.byKey(const Key('shop_name_input_0')), 'Lahori Chai Point');
    await tester.enterText(find.byType(TextFormField).at(1), '03009998877');
    await tester.enterText(find.byType(TextFormField).at(2), 'Main Liberty Market');

    final copyCheckboxShop2 = find.byType(CheckboxListTile).first;
    await tester.ensureVisible(copyCheckboxShop2);
    await tester.tap(copyCheckboxShop2);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.copiedFromFirstShop(AppLanguage.english)), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('shop_name_input_1')));
    await tester.enterText(find.byKey(const Key('shop_name_input_1')), 'Madina Pansari Store');
    await tester.ensureVisible(find.byKey(const Key('shop_name_input_2')));
    await tester.enterText(find.byKey(const Key('shop_name_input_2')), 'Ilmi Book Depot');
    await tester.pump();

    await tester.tap(find.text(AppStrings.setupAllShopsBtn(AppLanguage.english, 3)));
    await tester.pump();

    for (int i = 0; i < 60 && !created; i++) {
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }

    expect(created, true);

    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));

    late List<BusinessEntry> shops;
    await tester.runAsync(() async {
      shops = await (db.select(db.businesses)..where((t) => t.isActive.equals(true))).get();
    });
    expect(shops.length, 3);
    expect(shops.map((s) => s.name), containsAll(['Lahori Chai Point', 'Madina Pansari Store', 'Ilmi Book Depot']));
    expect(shops.firstWhere((s) => s.name == 'Madina Pansari Store').businessType, 'GROCERY_PANSARI');
    expect(shops.firstWhere((s) => s.name == 'Madina Pansari Store').address, 'Main Liberty Market');
    expect(shops.firstWhere((s) => s.name == 'Ilmi Book Depot').businessType, 'BOOKSHOP_UNIFORM');

    // Unmount widget tree and cancel all provider streams while FakeAsync is still pumping
    await cleanupTestTree(tester);
  });

  testWidgets('4. English mode renders ZERO hardcoded Urdu across all 4 Chai Hotel tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await langProvider.setLanguage(AppLanguage.english);

    late final BusinessEntry shop;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(
        name: 'Royal Chai Point',
        businessType: 'CHAI_HOTEL',
      );
      await db.seedStarterChaiMenu(shop.id, isUrdu: false);
    });
    karobarProvider.selectBusiness(shop);
    chaiProvider.init(shop.id);

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();

    // First-time launch asks owner for Total Tables -> enter 30 and Save
    expect(find.byKey(const Key('first_time_total_tables_input')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('first_time_total_tables_input')), '30');
    await tester.tap(find.byKey(const Key('first_time_save_tables_btn')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 100));

    final urduRegex = RegExp(r'[\u0600-\u06FF]');

    // Check all 4 tabs in English mode for zero Urdu leaks (allowing only 'اردو' toggle button text)
    for (int tabIndex = 0; tabIndex < 4; tabIndex++) {
      await tester.tap(find.byType(NavigationDestination).at(tabIndex));
      await tester.pump(const Duration(milliseconds: 100));

      final textWidgets = tester.widgetList<Text>(find.byType(Text));
      for (final widget in textWidgets) {
        final content = widget.data ?? '';
        // Ignore the language switcher label itself ('اردو') and non-visible secondary item subtitles only if intentionally bilingual
        if (content == 'اردو') continue;
        // UI chrome/buttons/labels/tabs must never leak Urdu in English mode
        final isCatalogSecondarySubtitle = widget.style?.fontSize == 11;
        if (!isCatalogSecondarySubtitle) {
          expect(
            urduRegex.hasMatch(content),
            false,
            reason: 'Found Urdu text "$content" on tab $tabIndex while English mode is active',
          );
        }
      }
    }

    // Verify 1-tap toggle switches live to Urdu cleanly
    await tester.tap(find.text('اردو'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(langProvider.isUrdu, true);
    expect(find.text(AppStrings.tabCounter(AppLanguage.urdu)), findsOneWidget);

    // Unmount widget tree and cancel all provider streams while FakeAsync is still pumping
    await cleanupTestTree(tester);
  });

  testWidgets('5. Counter Menu Kitchen Filter + Dynamic Add/Billing works end-to-end',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await langProvider.setLanguage(AppLanguage.english);

    late final BusinessEntry shop;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(
        name: 'Express Chai Hub',
        businessType: 'CHAI_HOTEL',
      );
      await db.seedStarterChaiMenu(shop.id, isUrdu: false);
    });
    karobarProvider.selectBusiness(shop);
    chaiProvider.init(shop.id);

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();

    // First-time launch asks owner for Total Tables -> enter 30 and Save
    expect(find.byKey(const Key('first_time_total_tables_input')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('first_time_total_tables_input')), '30');
    await tester.tap(find.byKey(const Key('first_time_save_tables_btn')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    // Open Navigation Drawer -> Add New Order opens dedicated Order Builder page showing Menu Catalog
    final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.drawerAddNewOrder(AppLanguage.english)));
    await tester.pumpAndSettle();

    // Multi-select Kitchen + Beverages -> verify both Sada Paratha & Karak Chai appear together!
    await tester.tap(find.text(AppStrings.catKitchen(AppLanguage.english)));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Sada Paratha'), findsOneWidget);
    expect(find.text('Single Omelette'), findsOneWidget);
    expect(find.text('Karak Chai'), findsNothing);

    await tester.tap(find.text(AppStrings.catBeverages(AppLanguage.english)));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Sada Paratha'), findsOneWidget);
    expect(find.text('Karak Chai'), findsOneWidget);

    // Tap Sada Paratha to add to cart
    await tester.tap(find.text('Sada Paratha'));
    await tester.pump(const Duration(milliseconds: 100));

    // Order creation bottom bar shows ONLY Place Order (NO Cash Bill / Digital / Udhaar payment clutter!)
    expect(find.byKey(const Key('place_order_submit_btn')), findsOneWidget);
    expect(find.text(AppStrings.billCashBtn(AppLanguage.english)), findsNothing);
    expect(find.text(AppStrings.billDigitalBtn(AppLanguage.english)), findsNothing);
    expect(find.text(AppStrings.billUdhaarBtn(AppLanguage.english)), findsNothing);

    // Place Order -> creates Active/Pending order cleanly and returns to Counter Orders List
    await tester.tap(find.byKey(const Key('place_order_submit_btn')));
    for (int i = 0; i < 8 && chaiProvider.todayBills.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(chaiProvider.todayBills.length, 1);
    expect(chaiProvider.todayBills.first.paymentStatus, 'open_tab');
    expect(find.text('Table 1'), findsOneWidget);

    // Mark Paid on Counter Orders List opens payment chooser (Paid Cash / Paid Digital / Udhaar)
    await tester.tap(find.text(AppStrings.markPaidBtn(AppLanguage.english)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settle_option_cash')), findsOneWidget);
    expect(find.byKey(const Key('settle_option_digital')), findsOneWidget);
    expect(find.byKey(const Key('settle_option_udhaar')), findsOneWidget);

    await tester.tap(find.byKey(const Key('settle_option_cash')));
    for (int i = 0; i < 8 && chaiProvider.filteredTodayBills.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();

    expect(chaiProvider.filteredTodayBills.length, 1);
    expect(chaiProvider.todaySales, 60.0);
    expect(find.text(AppStrings.markPaidBtn(AppLanguage.english)), findsNothing);
    expect(find.text(AppStrings.updateOrderBtn(AppLanguage.english)), findsNothing);

    // Unmount widget tree and cancel all provider streams while FakeAsync is still pumping
    await cleanupTestTree(tester);
  });

  testWidgets('6. Native Platform Adaptation: iOS uses CupertinoTabBar & Tablet uses NavigationRail',
      (WidgetTester tester) async {
    await langProvider.setLanguage(AppLanguage.english);

    late final BusinessEntry shop;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(
        name: 'Native Test Chai',
        businessType: 'CHAI_HOTEL',
      );
    });
    karobarProvider.selectBusiness(shop);
    chaiProvider.init(shop.id);

    // 1) iOS Phone (< 600dp width) -> CupertinoTabBar
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0; // 390dp logical width
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      tester.view.resetPhysicalSize();
    });

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CupertinoTabBar), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text(AppStrings.loadStarterMenu(AppLanguage.english)), findsNothing);
    // Counter screen no longer shows "Add New Menu" or "New Menu Item" inline clutter — only Orders List
    expect(find.text(AppStrings.manageMenuBtn(AppLanguage.english)), findsNothing);
    expect(find.text(AppStrings.drawerAddNewOrder(AppLanguage.english)), findsNothing);
    expect(find.text(AppStrings.emptyOrdersGuide(AppLanguage.english)), findsOneWidget);

    // 2) Tablet (>= 600dp width) -> NavigationRail
    tester.view.physicalSize = const Size(1600, 2000);
    tester.view.devicePixelRatio = 2.0; // 800dp logical width
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(CupertinoTabBar), findsNothing);

    debugDefaultTargetPlatformOverride = null;
    // Unmount widget tree and cancel all provider streams while FakeAsync is still pumping
    await cleanupTestTree(tester);
  });

  testWidgets('7. Category-Aware UI Routing switches dynamically between ChaiHotelScreen and GeneralKarobarScreen',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await langProvider.setLanguage(AppLanguage.english);
    await langProvider.setLanguage(AppLanguage.english);

    late final BusinessEntry chaiShop;
    late final BusinessEntry pansariShop;
    await tester.runAsync(() async {
      chaiShop = await db.createNewBusiness(name: 'Chai Junction', businessType: 'CHAI_HOTEL');
      pansariShop = await db.createNewBusiness(name: 'Bismillah Pansari', businessType: 'GROCERY_PANSARI');
    });

    karobarProvider.selectBusiness(chaiShop);
    await tester.pumpWidget(createTestWidget(const AppEntryRouter()));
    await tester.pump(const Duration(milliseconds: 1700)); // Finish splash
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();

    expect(find.byType(ChaiHotelScreen), findsOneWidget);
    expect(find.byType(GeneralKarobarScreen), findsNothing);

    // Switch dynamically to Grocery / Pansari shop -> routes to GeneralKarobarScreen!
    karobarProvider.selectBusiness(pansariShop);
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();

    expect(find.byType(GeneralKarobarScreen), findsOneWidget);
    expect(find.byType(ChaiHotelScreen), findsNothing);
    expect(find.text('Bismillah Pansari'), findsAtLeastNWidgets(1));

    // Navigate to PortfolioDashboardScreen -> shows both shops cleanly
    await tester.pumpWidget(createTestWidget(const PortfolioDashboardScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();
    expect(find.text('Chai Junction'), findsAtLeastNWidgets(1));
    expect(find.text('Bismillah Pansari'), findsAtLeastNWidgets(1));

    // Unmount widget tree and cancel all provider streams while FakeAsync is still pumping
    await cleanupTestTree(tester);
  });

  testWidgets('8. Responsive compatibility across small phone (320dp), standard phone (390dp) & tablets (600dp, 1024dp)',
      (WidgetTester tester) async {
    await langProvider.setLanguage(AppLanguage.english);
    late final BusinessEntry chaiShop;
    await tester.runAsync(() async {
      chaiShop = await db.createNewBusiness(name: 'Responsive Chai Corner', businessType: 'CHAI_HOTEL');
      await db.seedStarterChaiMenu(chaiShop.id, isUrdu: false);
    });
    karobarProvider.selectBusiness(chaiShop);
    chaiProvider.init(chaiShop.id);

    final viewports = <Size>[
      const Size(320, 568),   // Small Android / iPhone SE
      const Size(390, 844),   // Modern Phone
      const Size(600, 960),   // Portrait Tablet (NavigationRail + 3-col menu)
      const Size(1024, 768),  // Landscape Tablet / Foldable (NavigationRail + 4-col menu)
    ];

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    for (final size in viewports) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
      await tester.pump();
      expect(find.byType(ChaiHotelScreen), findsOneWidget);

      await tester.pumpWidget(createTestWidget(const PortfolioDashboardScreen()));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
      await tester.pump();
      expect(find.byType(PortfolioDashboardScreen), findsOneWidget);

      await tester.pumpWidget(createTestWidget(const GeneralKarobarScreen()));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 60)));
      await tester.pump();
      expect(find.byType(GeneralKarobarScreen), findsOneWidget);

      await tester.pumpWidget(createTestWidget(const ShopSetupScreen()));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
      await tester.pump();
      expect(find.byType(ShopSetupScreen), findsOneWidget);
    }

    await cleanupTestTree(tester);
  });

  testWidgets('9. Streamlined Menu Item uses 1 Name + 1 Price + Voice Input + Optional Outsourced Toggle',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      VoiceInputService.testHandler = null;
      tester.view.resetPhysicalSize();
    });

    await langProvider.setLanguage(AppLanguage.english);
    late final BusinessEntry shop;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(name: 'Voice Chai Dhaba', businessType: 'CHAI_HOTEL');
    });
    karobarProvider.selectBusiness(shop);
    chaiProvider.init(shop.id);

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();

    // First-time launch asks owner for Total Tables -> enter 30 and Save
    expect(find.byKey(const Key('first_time_total_tables_input')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('first_time_total_tables_input')), '30');
    await tester.tap(find.byKey(const Key('first_time_save_tables_btn')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    // Counter Home keeps menu creation out -> open Navigation Drawer -> Add New Menu
    expect(find.text(AppStrings.manageMenuBtn(AppLanguage.english)), findsNothing);
    expect(find.text(AppStrings.drawerAddNewMenu(AppLanguage.english)), findsNothing);

    final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.drawerAddNewMenu(AppLanguage.english)));
    await tester.pumpAndSettle();

    // Per §4 spec: outsourced category is OFF & hidden by default
    expect(chaiProvider.outsourcedRotiEnabled, false);
    expect(find.text(AppStrings.catRoti(AppLanguage.english)), findsNothing);

    // Only ONE Add New Menu control exists on MenuManagementScreen: the FAB (no AppBar button or duplicate empty button!)
    expect(find.byKey(const Key('add_menu_fab')), findsOneWidget);
    expect(find.text(AppStrings.drawerAddNewMenu(AppLanguage.english)), findsOneWidget);

    // Tap Add New Menu FAB -> opens streamlined dialog
    await tester.tap(find.byKey(const Key('add_menu_fab')));
    await tester.pumpAndSettle();

    // Only 1 Name field and 1 Price field (cost price hidden for normal items), plus generic External toggle (no Roti label)
    expect(find.byKey(const Key('menu_item_name_input')), findsOneWidget);
    expect(find.byKey(const Key('menu_item_price_input')), findsOneWidget);
    expect(find.byKey(const Key('menu_item_external_switch')), findsOneWidget);
    expect(find.text(AppStrings.catRoti(AppLanguage.english)), findsNothing);
    expect(find.text(AppStrings.costPriceLabel(AppLanguage.english)), findsNothing);
    expect(find.text(AppStrings.itemSecondaryName(AppLanguage.english)), findsNothing);

    // Speak name via mic button -> auto-fills "Kashmiri Chai"
    VoiceInputService.testHandler = (_, __) async => 'Kashmiri Chai';
    await tester.tap(find.byIcon(Icons.mic_rounded));
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextField>(find.byKey(const Key('menu_item_name_input')));
    expect(nameField.controller?.text, 'Kashmiri Chai');

    await tester.enterText(find.byKey(const Key('menu_item_price_input')), '90');
    await tester.pump();
    await tester.tap(find.text(AppStrings.save(AppLanguage.english)));
    for (int i = 0; i < 8 && chaiProvider.menuItems.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();

    expect(find.text('Kashmiri Chai'), findsOneWidget);
    expect(find.textContaining('Rs. 90'), findsOneWidget);

    await cleanupTestTree(tester);
  });

  testWidgets('10. Table ID limit, Reserved Table lock, Update Order Dialog (add/delete items) & Takeaway Mark Paid',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await langProvider.setLanguage(AppLanguage.english);
    late final BusinessEntry shop;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(name: 'Drawer Chai Hub', businessType: 'CHAI_HOTEL');
      await db.seedStarterChaiMenu(shop.id, isUrdu: false);
    });
    karobarProvider.selectBusiness(shop);
    chaiProvider.init(shop.id);

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump();

    // 0. Verify Counter Home shows ONLY Orders List (NO inline New Menu / New Order controls or menu grid!)
    expect(find.text('Karak Chai'), findsNothing);
    expect(find.text(AppStrings.drawerAddNewOrder(AppLanguage.english)), findsNothing);

    // 1. First-time shop prompts for Total Tables -> enter 30 and save
    expect(find.byKey(const Key('first_time_total_tables_input')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('first_time_total_tables_input')), '30');
    await tester.tap(find.byKey(const Key('first_time_save_tables_btn')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    // Open Navigation Drawer -> Add New Order for Dine-In Table
    final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.drawerAddNewOrder(AppLanguage.english)));
    await tester.pumpAndSettle();

    // Letters stripped ("1d" -> "1"); typing "100" when totalTables is 30 shows limit error & blocks checkout!
    await tester.enterText(find.byKey(const Key('order_identity_input')), '1d');
    await tester.pump();
    final tableField = tester.widget<TextField>(find.byKey(const Key('order_identity_input')));
    expect(tableField.controller!.text, '1');

    await tester.enterText(find.byKey(const Key('order_identity_input')), '100');
    await tester.pump();
    expect(find.textContaining('30'), findsWidgets);

    await tester.enterText(find.byKey(const Key('order_identity_input')), '2');
    await tester.pump();

    // Place an Open Order on Table 2 (2x Karak Chai = Rs. 100) using single Place Order CTA
    await tester.tap(find.text('Karak Chai'));
    await tester.tap(find.text('Karak Chai'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const Key('place_order_submit_btn')));
    for (int i = 0; i < 8 && chaiProvider.todayBills.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    // Order card shows Table 2, NO "Edit Identity" button, "Update Order" & "Mark Paid"
    expect(find.text('Table 2'), findsOneWidget);
    expect(find.text(AppStrings.editIdentityBtn(AppLanguage.english)), findsNothing);
    expect(find.text(AppStrings.updateOrderBtn(AppLanguage.english)), findsOneWidget);
    expect(find.text(AppStrings.markPaidBtn(AppLanguage.english)), findsOneWidget);

    // 2. Trying to create another order on Table 2 shows Reserved message & blocks creation!
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.drawerAddNewOrder(AppLanguage.english)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('order_identity_input')), '2');
    await tester.pump();
    expect(find.textContaining('Reserved'), findsOneWidget);

    // Attempt to Place Order on reserved Table 2 -> blocked cleanly!
    await tester.tap(find.text('Karak Chai'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('place_order_submit_btn')));
    await tester.pump(const Duration(milliseconds: 80));
    expect(chaiProvider.todayBills.length, 1);

    // Also entering Table 100 (exceeds totalTables=30) blocks Place Order!
    await tester.enterText(find.byKey(const Key('order_identity_input')), '100');
    await tester.pump();
    await tester.tap(find.byKey(const Key('place_order_submit_btn')));
    await tester.pump(const Duration(milliseconds: 80));
    expect(chaiProvider.todayBills.length, 1);

    // Switch same New Order page to Takeaway ("Hamza") & Place Order -> works & returns!
    await tester.tap(find.text(AppStrings.orderTypeTakeaway(AppLanguage.english)));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('order_identity_input')), 'Hamza');
    await tester.pump();
    await tester.tap(find.byKey(const Key('place_order_submit_btn')));
    for (int i = 0; i < 8 && chaiProvider.todayBills.length < 2; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    // Counter Orders List shows BOTH Table 2 AND Takeaway: Hamza with Status menu (Paid Cash/Digital/Udhaar) & Mark Paid!
    expect(find.text('Takeaway: Hamza'), findsOneWidget);
    expect(find.text(AppStrings.markPaidBtn(AppLanguage.english)), findsNWidgets(2));

    // Verify Status selector on Takeaway: Hamza offers Paid Cash, Paid Digital & Udhaar -> selecting Udhaar asks Name, Phone & Address (Optional)!
    final hamzaOrder = chaiProvider.todayBills.firstWhere((b) => b.tableOrToken == 'Takeaway: Hamza');
    await tester.tap(find.byKey(Key('order_status_btn_${hamzaOrder.id}')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.statusPaidCashLabel(AppLanguage.english)), findsOneWidget);
    expect(find.text(AppStrings.statusPaidDigitalLabel(AppLanguage.english)), findsOneWidget);
    await tester.tap(find.text(AppStrings.statusUdhaarLabel(AppLanguage.english)));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('udhaar_name_input')), findsOneWidget);
    expect(find.byKey(const Key('udhaar_phone_input')), findsOneWidget);
    expect(find.byKey(const Key('udhaar_address_input')), findsOneWidget);
    final udhaarNameField = tester.widget<TextField>(find.byKey(const Key('udhaar_name_input')));
    expect(udhaarNameField.controller?.text, 'Hamza'); // Auto-prefilled from Takeaway: Hamza
    // Exceeding 11 digits is truncated cleanly to 11 digits by Pakistani phone input limiter
    await tester.enterText(find.byKey(const Key('udhaar_phone_input')), '0300123456789');
    final udhaarPhoneField = tester.widget<TextField>(find.byKey(const Key('udhaar_phone_input')));
    expect(udhaarPhoneField.controller?.text, '03001234567');
    await tester.enterText(find.byKey(const Key('udhaar_address_input')), 'Main Market');
    await tester.tap(find.byKey(const Key('udhaar_save_btn')));
    for (int i = 0; i < 8 && chaiProvider.todayBills.firstWhere((b) => b.id == hamzaOrder.id).paymentStatus != 'unpaid_udhaar'; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('Hamza • 03001234567'), findsOneWidget);
    expect(chaiProvider.totalShopReceivables, 50.0);

    // 3. Tap "Update Order" on Table 2 -> opens Update Order Dialog where we add Special Doodh Patti (80) & delete Karak Chai (100)!
    await tester.tap(find.text(AppStrings.updateOrderBtn(AppLanguage.english)));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.updateOrderTitle(AppLanguage.english)), findsOneWidget);
    expect(find.textContaining('Karak Chai'), findsWidgets);

    await tester.tap(find.textContaining('Special Doodh Patti'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('update_order_del_0'))); // Remove Karak Chai
    await tester.pump();
    await tester.tap(find.text(AppStrings.save(AppLanguage.english)));
    for (int i = 0; i < 8 && chaiProvider.todayBills.firstWhere((b) => b.tableOrToken == 'Table 2').netAmount != 80.0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    // Table 2 netAmount updated from Rs. 100 -> Rs. 80 cleanly!
    final table2 = chaiProvider.todayBills.firstWhere((b) => b.tableOrToken == 'Table 2');
    expect(table2.netAmount, 80.0);

    // 4. Tap "Mark Paid" on Udhaar Takeaway: Hamza -> opens chooser (Cash / Digital QR) & settles to Paid (Digital), clearing Khata!
    await tester.tap(find.byKey(Key('order_mark_paid_btn_${hamzaOrder.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settle_option_cash')), findsOneWidget);
    expect(find.byKey(const Key('settle_option_digital')), findsOneWidget);
    expect(find.byKey(const Key('settle_option_udhaar')), findsNothing);
    await tester.tap(find.byKey(const Key('settle_option_digital')));
    for (int i = 0; i < 8 && chaiProvider.todayBills.where((b) => b.paymentStatus == 'paid_digital').isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    expect(chaiProvider.totalShopReceivables, 0.0);

    // Tap "Mark Paid" on Table 2 -> chooses Paid (Cash), frees Table 2 reservation & locks both!
    await tester.tap(find.text(AppStrings.markPaidBtn(AppLanguage.english)).first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settle_option_udhaar')), findsOneWidget);
    await tester.tap(find.byKey(const Key('settle_option_cash')));
    for (int i = 0; i < 8 && chaiProvider.openTableTabs.isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();

    expect(chaiProvider.isTableReserved('Table 2'), false);
    expect(chaiProvider.openTableTabs.length, 0);
    // Paid orders are locked: no Mark Paid, no Update Order, and no Status dropdown arrow!
    expect(find.text(AppStrings.markPaidBtn(AppLanguage.english)), findsNothing);
    expect(find.text(AppStrings.updateOrderBtn(AppLanguage.english)), findsNothing);
    expect(find.byIcon(Icons.arrow_drop_down_rounded), findsNothing);

    await cleanupTestTree(tester);
  });

  testWidgets('11. Order Date/Time visible, Udhaar List via Drawer, 20-Day Overdue Red Blink, Partial Due Pay & Add More Udhaar',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await langProvider.setLanguage(AppLanguage.english);
    late final BusinessEntry shop;
    late final String contactId;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(name: 'Udhaar Tracker Cafe', businessType: 'CHAI_HOTEL');
      await db.seedStarterChaiMenu(shop.id, isUrdu: false);
      chaiProvider.init(shop.id);
      await chaiProvider.setTotalTables(20);
      await Future.delayed(const Duration(milliseconds: 30));

      final chai = chaiProvider.menuItems.firstWhere((m) => m.name == 'Karak Chai');
      for (int i = 0; i < 6; i++) {
        chaiProvider.addToCart(chai); // Rs. 300
      }
      await chaiProvider.checkoutBill(paymentStatus: 'open_tab', tableOrToken: 'Takeaway: Usman');
      await Future.delayed(const Duration(milliseconds: 20));
      final bill = chaiProvider.todayBills.first;
      contactId = (await chaiProvider.assignOrderToUdhaar(
        billId: bill.id,
        customerName: 'Usman',
        phone: '03219876543',
      ))!;

      // Backdate 24 days so 20+ day overdue red blink is triggered!
      final backdated = DateTime.now().subtract(const Duration(days: 24));
      await (db.update(db.businessContactLedgers)
            ..where((t) => t.contactId.equals(contactId)))
          .write(BusinessContactLedgersCompanion(lastTxDate: Value(backdated)));
      await (db.update(db.hotelCustomerBills)
            ..where((t) => t.id.equals(bill.id)))
          .write(HotelCustomerBillsCompanion(createdAt: Value(backdated)));

      // Also add a Settled customer ("Settled Ali") with 0 balance to verify Due Only hides settled accounts cleanly!
      await db.createContactAndLedger(
        businessId: shop.id,
        name: 'Settled Ali',
        phone: '03004445556',
        contactType: 'CUSTOMER',
        initialBalance: 0.0,
      );
      await Future.delayed(const Duration(milliseconds: 30));
    });
    karobarProvider.selectBusiness(shop);

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pump(const Duration(milliseconds: 100));

    // Order timestamp (AM/PM date format) & Overdue red blink badge render cleanly on Counter Card!
    final bill = chaiProvider.todayBills.first;
    expect(find.textContaining(AppStrings.formatOrderDateTime(bill.createdAt)), findsOneWidget);
    expect(find.byType(OverdueBlinkBadge), findsAtLeastNWidgets(1));

    // Open Drawer -> Udhaar List
    final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(AppStrings.drawerUdhaarList(AppLanguage.english)), findsOneWidget);

    await tester.tap(find.text(AppStrings.drawerUdhaarList(AppLanguage.english)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(AppStrings.udhaarListPageTitle(AppLanguage.english)), findsOneWidget);
    // Default filter is `Due Only`: Usman (Rs. 300 due) shows, Settled Ali (Rs. 0) is hidden cleanly!
    expect(find.text('Usman'), findsOneWidget);
    expect(find.text('Settled Ali'), findsNothing);
    expect(find.text('03219876543'), findsOneWidget);

    // Switch to Settled filter -> Settled Ali shows! Switch back to Due Only + test search
    await tester.tap(find.byKey(const Key('udhaar_filter_settled')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Settled Ali'), findsOneWidget);
    expect(find.text('Usman'), findsNothing);

    await tester.tap(find.byKey(const Key('udhaar_filter_pending')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byKey(const Key('udhaar_search_input')), '03219876543');
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Usman'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('udhaar_search_input')), '');
    await tester.pump(const Duration(milliseconds: 150));
    expect(
      find.descendant(
        of: find.byType(UdhaarListScreen),
        matching: find.byType(OverdueRedBlinkCard),
      ),
      findsOneWidget,
    );

    // Pay Partial Amount Rs. 100 in Due -> remaining becomes Rs. 200
    await tester.tap(find.byKey(Key('udhaar_pay_due_$contactId')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byKey(const Key('udhaar_partial_pay_amount_input')), '100');
    await tester.tap(find.byKey(const Key('udhaar_partial_mode_digital')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('udhaar_partial_save_btn')));
    for (int i = 0; i < 8 && chaiProvider.totalShopReceivables != 200.0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pump(const Duration(milliseconds: 200));
    expect(chaiProvider.totalShopReceivables, 200.0);

    // Add More Udhaar Rs. 50 -> balance becomes Rs. 250
    await tester.tap(find.byKey(Key('udhaar_add_more_$contactId')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byKey(const Key('udhaar_add_more_amount_input')), '50');
    await tester.enterText(find.byKey(const Key('udhaar_add_more_notes_input')), 'Evening Samosa');
    await tester.tap(find.byKey(const Key('udhaar_add_more_save_btn')));
    for (int i = 0; i < 8 && chaiProvider.totalShopReceivables != 250.0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pump(const Duration(milliseconds: 200));
    expect(chaiProvider.totalShopReceivables, 250.0);

    await cleanupTestTree(tester);
  });

  testWidgets('12. 360 Khata Detail Page shows Date/Time + Notes & 8-Month Archive Option (Keep Last 2 Months)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await langProvider.setLanguage(AppLanguage.english);
    late final BusinessEntry shop;
    late final String supplierId;
    late final String recentId;
    final now = DateTime.now();
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(name: 'Khata Detail Cafe', businessType: 'CHAI_HOTEL');
      chaiProvider.init(shop.id);
      await chaiProvider.setTotalTables(10);
      supplierId = await db.createContactAndLedger(
        businessId: shop.id,
        name: 'Bilal Suppliers',
        phone: '03007778889',
        contactType: 'DISTRIBUTOR',
      );
      await chaiProvider.addKhataTransaction(
        contactId: supplierId,
        txType: 'SUPPLIER_BILL',
        amount: 900.0,
        notes: 'Old Flour Bag',
      );
      await chaiProvider.addKhataTransaction(
        contactId: supplierId,
        txType: 'SUPPLIER_BILL',
        amount: 450.0,
        notes: '50 Fresh Samosas',
      );
      final txs = await chaiProvider.watchContactHistory(supplierId).first;
      final oldId = txs.firstWhere((t) => t.notes == 'Old Flour Bag').id;
      recentId = txs.firstWhere((t) => t.notes == '50 Fresh Samosas').id;
      await (db.update(db.ledgerTransactions)..where((t) => t.id.equals(oldId)))
          .write(LedgerTransactionsCompanion(createdAt: Value(now.subtract(const Duration(days: 265)))));
      await (db.update(db.ledgerTransactions)..where((t) => t.id.equals(recentId)))
          .write(LedgerTransactionsCompanion(createdAt: Value(now.subtract(const Duration(days: 10)))));
      await Future.delayed(const Duration(milliseconds: 30));
    });
    karobarProvider.selectBusiness(shop);

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pumpAndSettle();

    // Open Drawer -> 360 Khata -> Suppliers Tab
    final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.khataTitle(AppLanguage.english)).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.suppliersTab(AppLanguage.english)));
    await tester.pumpAndSettle();
    expect(find.text('Bilal Suppliers'), findsOneWidget);

    // Open Full Customer/Supplier Detail Page
    await tester.tap(find.byKey(Key('khata_history_btn_$supplierId')));
    await tester.pumpAndSettle();

    expect(find.text('50 Fresh Samosas'), findsOneWidget);
    expect(find.text('Old Flour Bag'), findsOneWidget);
    expect(find.textContaining(AppStrings.formatOrderDateTime(now.subtract(const Duration(days: 10)))), findsOneWidget);
    expect(find.byKey(const Key('khata_prune_8m_btn')), findsOneWidget);

    // Clear records older than last 2 months -> confirms & keeps only "50 Fresh Samosas" + Rs. 1350 balance!
    await tester.tap(find.byKey(const Key('khata_prune_8m_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('khata_prune_confirm_btn')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('Old Flour Bag'), findsNothing);
    expect(find.text('50 Fresh Samosas'), findsOneWidget);
    expect(chaiProvider.totalShopPayables, 1350.0);

    // Edit existing Supplier entry & notes -> Rs. 450 -> Rs. 550 & "60 Fresh Samosas" -> Payables becomes Rs. 1450!
    await tester.tap(find.byKey(Key('khata_tx_edit_$recentId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('khata_detail_amount_input')), '550');
    await tester.enterText(find.byKey(const Key('khata_detail_notes_input')), '60 Fresh Samosas');
    await tester.tap(find.byKey(const Key('khata_detail_save_tx_btn')));
    for (int i = 0; i < 8 && chaiProvider.totalShopPayables != 1450.0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('60 Fresh Samosas'), findsOneWidget);
    expect(chaiProvider.totalShopPayables, 1450.0);

    // Monthly Statement bottom sheet opens cleanly for Supplier/Customer
    await tester.tap(find.byKey(const Key('khata_monthly_statement_btn')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bilal Suppliers'), findsWidgets);
    expect(find.byKey(const Key('statement_copy_btn')), findsOneWidget);
    expect(find.byKey(const Key('statement_whatsapp_btn')), findsOneWidget);
    Navigator.of(tester.element(find.byKey(const Key('statement_copy_btn')))).pop();
    await tester.pumpAndSettle();

    await cleanupTestTree(tester);
  });

  testWidgets('13. Bhatta/Tax & Security Expense Dialog + Optional Drawer Advanced Recipe Tools',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    late BusinessEntry shop;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(name: 'Test Hotel Recipe', businessType: 'CHAI_HOTEL');
      chaiProvider.init(shop.id);
      await chaiProvider.setTotalTables(10);
      await Future.delayed(const Duration(milliseconds: 40));
    });
    karobarProvider.selectBusiness(shop);

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pumpAndSettle();

    // 1. Open Drawer -> Advanced Recipe Tools
    final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('drawer_advanced_recipe_tile')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('recipe_milk_ml_input')), '200');
    await tester.tap(find.byKey(const Key('recipe_save_btn')));
    await tester.pumpAndSettle();
    expect(chaiProvider.milkMlPerCup, 200.0);
    expect(chaiProvider.hasCustomRecipe, true);

    // 2. Navigate to Cash & P&L tab -> Add Expense with Committee / Bhatta / Challan / Tax
    await tester.tap(find.text(AppStrings.tabBachat(AppLanguage.urdu)));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.recordExpenseBtn(AppLanguage.urdu)));
    await tester.pumpAndSettle();

    // Select Bhatta / Challan / Tax dropdown category
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.expMunicipal(AppLanguage.urdu)).last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('expense_title_input')), 'Baldia Bhatta');
    await tester.enterText(find.byKey(const Key('expense_amount_input')), '600');
    await tester.tap(find.byKey(const Key('expense_save_btn')));
    for (int i = 0; i < 8 && chaiProvider.operatingExpenses.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    // Urdu mode converts English input automatically to Urdu, and toggling to English converts it back!
    expect(find.text('بلدیہ بھتہ'), findsOneWidget);
    expect(find.textContaining(AppStrings.expMunicipal(AppLanguage.urdu)), findsOneWidget);
    await langProvider.setLanguage(AppLanguage.english);
    await tester.pumpAndSettle();
    expect(find.text('Baldia Bhatta'), findsOneWidget);

    await cleanupTestTree(tester);
  });

  testWidgets('14. Outsourced Voice, Urdu-to-English Auto-Translate, List-First 360 + Settle, Auto Milk Loss & Daily Ingredients',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    late BusinessEntry shop;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(name: 'Dhaba Master', businessType: 'CHAI_HOTEL');
      chaiProvider.init(shop.id);
      await chaiProvider.setTotalTables(10);
      await chaiProvider.recordMorningMilk(20.0, 4000.0); // Rs. 200/L
      await Future.delayed(const Duration(milliseconds: 40));
    });
    karobarProvider.selectBusiness(shop);

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pumpAndSettle();

    // 1. Add Menu in Urdu -> toggle external supplier -> verify Vendor Name ALSO has Voice Mic -> switch to English -> translated!
    final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.drawerAddNewMenu(AppLanguage.urdu)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_menu_fab')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('menu_item_name_input')), 'کڑک چائے');
    await tester.tap(find.byKey(const Key('menu_item_external_switch')));
    await tester.pumpAndSettle();
    // Both Item Name and External Supplier Name have Voice Mic icons!
    expect(find.byKey(const Key('menu_item_vendor_input')), findsOneWidget);
    expect(find.byIcon(Icons.mic_rounded), findsNWidgets(2));
    await tester.enterText(find.byKey(const Key('menu_item_price_input')), '80');
    await tester.tap(find.text(AppStrings.save(AppLanguage.urdu)));
    for (int i = 0; i < 8 && chaiProvider.allMenuItems.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();

    // Switch language live to English -> item now shows translated "Karak Chai"!
    await langProvider.setLanguage(AppLanguage.english);
    await tester.pumpAndSettle();
    expect(find.text('Karak Chai'), findsOneWidget);

    Navigator.of(tester.element(find.text('Karak Chai'))).pop();
    await tester.pumpAndSettle();

    // 2. Milk & Roti tab: Auto-calculated Spoilage (no manual loss input!) & Daily Ingredients Calculator
    await tester.tap(find.text(AppStrings.tabSupplies(AppLanguage.english)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('milk_spoilage_btn')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('milk_spoilage_liters_input')), '2');
    await tester.pumpAndSettle();
    // Auto-loss preview Rs. 400 (@ Rs. 200/L) shown; manual rupee input NOT shown!
    expect(find.text('Auto Loss (@ Rs. 200/L): Rs. 400'), findsOneWidget);
    expect(find.byKey(const Key('milk_spoilage_manual_loss_input')), findsNothing);
    await tester.tap(find.byKey(const Key('milk_spoilage_save_btn')));
    for (int i = 0; i < 8 && chaiProvider.operatingExpenses.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    // Add Paratha Atta via Daily Kitchen Ingredients card on same page
    await tester.ensureVisible(find.byKey(const Key('daily_ingredient_add_btn')));
    await tester.tap(find.byKey(const Key('daily_ingredient_add_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.parathaAttaPreset(AppLanguage.english)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('ingredient_qty_input')), '10');
    await tester.enterText(find.byKey(const Key('ingredient_total_cost_input')), '1500');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ingredient_save_btn')));
    for (int i = 0; i < 8 && chaiProvider.rawMaterials.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('Rs. 150/kg'), findsOneWidget);
    expect(find.textContaining('10.0 kg'), findsWidgets);

    // Owner creates custom Ingredient Category dynamically ("Salan Masala") and logs Paratha Atta Evening Leftover
    await tester.ensureVisible(find.byKey(const Key('daily_ingredient_add_cat_btn')));
    await tester.tap(find.byKey(const Key('daily_ingredient_add_cat_btn')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('ingredient_custom_cat_input')), 'Salan Masala');
    await tester.tap(find.byKey(const Key('ingredient_custom_cat_save_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Salan Masala'), findsOneWidget);

    // Close Atta evening leftover (4 kg left of 10 kg -> 6 kg used @ Rs. 150/kg = Rs. 900 category expense!)
    await tester.tap(find.byKey(const Key('ing_cat_chip_all')));
    await tester.pumpAndSettle();
    final attaId = chaiProvider.rawMaterials.first.id;
    await tester.ensureVisible(find.byKey(Key('ingredient_leftover_$attaId')));
    await tester.tap(find.byKey(Key('ingredient_leftover_$attaId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(Key('ingredient_left_input_$attaId')), '4');
    await tester.tap(find.byKey(Key('ingredient_left_save_$attaId')));
    for (int i = 0; i < 8 && (chaiProvider.auditLogs.isEmpty || chaiProvider.operatingExpenses.length < 2); i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('Rs. 900'), findsWidgets);

    // 3. Customer 360 List-First Creation + Add Credit + 1-Tap Mark Settled
    final scaffold2 = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffold2.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.khataTitle(AppLanguage.english)).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.addContactBtn(AppLanguage.english)));
    await tester.pumpAndSettle();
    // List-first dialog: ONLY Name + formatted Phone (no opening credit clutter)
    await tester.enterText(find.byKey(const Key('khata_add_name_input')), 'Usman');
    await tester.enterText(find.byKey(const Key('khata_add_phone_input')), '+92 300-1234567');
    await tester.pump();
    await tester.tap(find.byKey(const Key('khata_add_save_btn')));
    for (int i = 0; i < 8 && chaiProvider.khataAccounts.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('Usman'), findsOneWidget);

    // Open Detail Page -> Add Credit -> Mark Full Balance Settled!
    final usmanId = chaiProvider.khataAccounts.first.contact.id;
    await tester.tap(find.byKey(Key('khata_history_btn_$usmanId')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('khata_detail_add_entry_btn')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('khata_detail_amount_input')), '500');
    await tester.tap(find.byKey(const Key('khata_detail_save_tx_btn')));
    for (int i = 0; i < 8 && chaiProvider.totalShopReceivables != 500.0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    expect(chaiProvider.totalShopReceivables, 500.0);

    await tester.ensureVisible(find.byKey(const Key('khata_settle_full_btn')));
    await tester.tap(find.byKey(const Key('khata_settle_full_btn')));
    for (int i = 0; i < 8 && chaiProvider.totalShopReceivables != 0.0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    expect(chaiProvider.totalShopReceivables, 0.0);

    await cleanupTestTree(tester);
  });

  testWidgets('15. Khata In-Place Lifecycle (Settled/New Udhaar/Increase/Decrease/Settle) & Milk-Style Ingredients',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    late BusinessEntry shop;
    late String contactId;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(name: 'InPlace Chai Point', businessType: 'CHAI_HOTEL');
      chaiProvider.init(shop.id);
      await chaiProvider.setTotalTables(6);
      contactId = await db.createContactAndLedger(
        businessId: shop.id,
        name: 'Bilal',
        phone: '03001112233',
        contactType: 'CUSTOMER',
      );
      await Future.delayed(const Duration(milliseconds: 50));
    });
    karobarProvider.selectBusiness(shop);
    await langProvider.setLanguage(AppLanguage.english);

    await tester.pumpWidget(createTestWidget(const ChaiHotelScreen()));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pumpAndSettle();

    // 1. Open Khata -> Bilal Detail -> Insert Paid / Settled (Rs. 300) -> receivables stay 0
    final scaffoldState = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.khataTitle(AppLanguage.english)).last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('khata_history_btn_$contactId')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('khata_detail_add_entry_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('khata_mode_settled_chip')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('khata_detail_amount_input')), '300');
    await tester.tap(find.byKey(const Key('khata_detail_save_tx_btn')));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pumpAndSettle();
    expect(chaiProvider.totalShopReceivables, 0.0);

    // 2. Tap dedicated + New Udhaar (Rs. 500) -> receivables == 500
    await tester.tap(find.byKey(const Key('khata_detail_new_udhaar_btn')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('khata_detail_amount_input')), '500');
    await tester.tap(find.byKey(const Key('khata_detail_save_tx_btn')));
    for (int i = 0; i < 8 && chaiProvider.totalShopReceivables != 500.0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    expect(chaiProvider.totalShopReceivables, 500.0);

    var txs = await tester.runAsync(() => db.watchContactTransactions(shop.id, contactId).first);
    final udhaarTxId = txs!.firstWhere((t) => t.txType == 'DEBIT').id;

    // 3. Inline + Increase (+200 -> 700)
    await tester.ensureVisible(find.byKey(Key('khata_tx_inc_$udhaarTxId')));
    await tester.tap(find.byKey(Key('khata_tx_inc_$udhaarTxId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('khata_adjust_amount_input')), '200');
    await tester.tap(find.byKey(const Key('khata_adjust_save_btn')));
    for (int i = 0; i < 8 && chaiProvider.totalShopReceivables != 700.0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    expect(chaiProvider.totalShopReceivables, 700.0);

    // 4. Inline - Decrease (-300 -> 400)
    await tester.ensureVisible(find.byKey(Key('khata_tx_dec_$udhaarTxId')));
    await tester.tap(find.byKey(Key('khata_tx_dec_$udhaarTxId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('khata_adjust_amount_input')), '300');
    await tester.tap(find.byKey(const Key('khata_adjust_save_btn')));
    for (int i = 0; i < 8 && chaiProvider.totalShopReceivables != 400.0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    expect(chaiProvider.totalShopReceivables, 400.0);

    // 5. Inline Mark Settled -> flips SAME row in place (count still 2!) & balance = 0
    await tester.ensureVisible(find.byKey(Key('khata_tx_settle_$udhaarTxId')));
    await tester.tap(find.byKey(Key('khata_tx_settle_$udhaarTxId')));
    for (int i = 0; i < 8 && chaiProvider.totalShopReceivables != 0.0; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    txs = await tester.runAsync(() => db.watchContactTransactions(shop.id, contactId).first);
    expect(txs!.length, 2);
    expect(txs.firstWhere((t) => t.id == udhaarTxId).txType, 'SETTLED_DEBIT');
    expect(chaiProvider.totalShopReceivables, 0.0);

    // Navigate back to ChaiHotelScreen -> Milk & Roti Tab -> Milk-Style Cooking Oil Spoilage + Closing
    Navigator.of(tester.element(find.byKey(const Key('khata_detail_add_entry_btn')))).pop();
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.textContaining('Bilal'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.tabSupplies(AppLanguage.english)));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('daily_ingredient_add_btn')));
    await tester.tap(find.byKey(const Key('daily_ingredient_add_btn')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('ingredient_name_input')), 'Cooking Oil');
    await tester.enterText(find.byKey(const Key('ingredient_qty_input')), '10');
    await tester.enterText(find.byKey(const Key('ingredient_total_cost_input')), '5000');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ingredient_save_btn')));
    for (int i = 0; i < 8 && chaiProvider.rawMaterials.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();

    final oilId = chaiProvider.rawMaterials.first.id;
    await tester.ensureVisible(find.byKey(Key('ingredient_spoilage_$oilId')));
    await tester.tap(find.byKey(Key('ingredient_spoilage_$oilId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(Key('ingredient_spoilage_qty_$oilId')), '1');
    await tester.pumpAndSettle();
    expect(find.textContaining('Rs. 500'), findsWidgets);
    await tester.tap(find.byKey(Key('ingredient_spoilage_save_$oilId')));
    for (int i = 0; i < 8 && chaiProvider.operatingExpenses.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    await tester.ensureVisible(find.byKey(Key('ingredient_leftover_$oilId')));
    await tester.tap(find.byKey(Key('ingredient_leftover_$oilId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(Key('ingredient_left_input_$oilId')), '3');
    await tester.tap(find.byKey(Key('ingredient_left_save_$oilId')));
    await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 80)));
    await tester.pumpAndSettle();
    final oilMat = chaiProvider.rawMaterials.first;
    expect(chaiProvider.dailyRecordForMaterial(oilMat).spoilageLossAmount, 500.0);
    expect(chaiProvider.dailyRecordForMaterial(oilMat).eveningLeftQty, 3.0);

    await cleanupTestTree(tester);
  });

  testWidgets('16. Staff List, Daily Attendance Auto-Present, Employee Detail Salary & Delete flow',
      (tester) async {
    await langProvider.setLanguage(AppLanguage.english);
    late BusinessEntry shop;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(
        name: 'Quetta Chai Hub',
        businessType: 'CHAI_HOTEL',
      );
      chaiProvider.init(shop.id);
      await chaiProvider.addStaffMember(name: 'Kamran', role: 'karigar', wageRate: 1500.0);
      await chaiProvider.addStaffMember(name: 'Nadeem', role: 'helper', wageRate: 1000.0);
      await Future.delayed(const Duration(milliseconds: 60));
    });
    karobarProvider.selectBusiness(shop);

    await tester.pumpWidget(createTestWidget(const StaffListScreen()));
    await tester.pumpAndSettle();

    // Verify list renders both employees and shows "Not Marked" initially
    expect(find.text('Kamran'), findsOneWidget);
    expect(find.text('Nadeem'), findsOneWidget);
    expect(find.textContaining('Not Marked'), findsNWidgets(2));
    expect(find.textContaining('Marked: 0 / 2'), findsOneWidget);

    // Open Attendance page
    await tester.tap(find.text('Attendance'));
    await tester.pumpAndSettle();
    expect(find.byType(StaffAttendanceScreen), findsOneWidget);

    // Mark Kamran Absent -> Nadeem auto-marked Present
    await tester.tap(find.text('Absent').first);
    for (int i = 0; i < 10 && chaiProvider.markedStaffCountForDate(DateTime.now()) < 2; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));

    expect(find.textContaining('Marked: 2 / 2'), findsOneWidget);
    expect(find.text('Marked: Absent (0.0)'), findsOneWidget);
    expect(find.textContaining('Marked: Present (1.0)'), findsOneWidget);

    // Return to Staff List and open Nadeem's Detail & Salary screen
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nadeem'));
    await tester.pumpAndSettle();
    expect(find.byType(StaffDetailScreen), findsOneWidget);
    expect(find.textContaining('Salary Breakdown'), findsOneWidget);
    expect(find.textContaining('Rs. 1000'), findsWidgets);

    // Delete Nadeem via confirmation dialog
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Delete Employee?'), findsOneWidget);
    await tester.tap(find.text('Delete Employee'));
    for (int i = 0; i < 10 && chaiProvider.staff.length > 1; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.byType(StaffListScreen), findsOneWidget);
    expect(find.text('Nadeem'), findsNothing);
    expect(chaiProvider.staff.length, 1);

    await cleanupTestTree(tester);
  });

  testWidgets('17. Daily Ingredients Egg Carton Preset, Unit Verification, Soft-Delete & Record Preservation UI',
      (tester) async {
    await langProvider.setLanguage(AppLanguage.english);
    late BusinessEntry shop;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(
        name: 'Egg Carton Test Chai',
        businessType: 'CHAI_HOTEL',
      );
      chaiProvider.init(shop.id);
      await Future.delayed(const Duration(milliseconds: 40));
    });
    karobarProvider.selectBusiness(shop);

    await tester.pumpWidget(
      createTestWidget(
        const Scaffold(
          body: SingleChildScrollView(child: DailyIngredientsCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open Add Ingredient Dialog
    await tester.tap(find.byKey(const Key('daily_ingredient_add_btn')));
    await tester.pumpAndSettle();

    // Attempt invalid save without numeric inputs -> rejected with error message
    await tester.enterText(find.byKey(const Key('ingredient_name_input')), 'Eggs');
    await tester.tap(find.byKey(const Key('ingredient_save_btn')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Please enter valid numbers'),
      findsOneWidget,
    );
    expect(chaiProvider.rawMaterials, isEmpty);

    // Select Eggs (Carton) preset -> reveals Pieces per Carton (180) + unit verification text
    await tester.tap(find.text('Eggs (Carton)'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ingredient_carton_pcs_input')), findsOneWidget);
    expect(find.textContaining('1 carton = 180 pcs'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('ingredient_qty_input')), '1');
    await tester.enterText(find.byKey(const Key('ingredient_total_cost_input')), '5400');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ingredient_save_btn')));

    for (int i = 0; i < 10 && chaiProvider.rawMaterials.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 40)));
    }
    await tester.pumpAndSettle();

    expect(chaiProvider.rawMaterials.length, 1);
    final eggsId = chaiProvider.rawMaterials.first.id;
    expect(find.textContaining('1 carton = 180 pcs'), findsOneWidget);

    // Soft-delete Eggs ingredient -> removed from active list, preserved in Archived
    await tester.tap(find.byKey(Key('ingredient_delete_$eggsId')));
    await tester.pumpAndSettle();
    expect(find.text('Remove Ingredient?'), findsOneWidget);
    await tester.tap(find.text('Delete Ingredient'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));

    expect(chaiProvider.rawMaterials, isEmpty);
    expect(chaiProvider.archivedRawMaterials.length, 1);
    expect(find.byKey(const Key('daily_ingredient_archived_btn')), findsOneWidget);

    // Open Archived sheet and restore Eggs cleanly
    await tester.tap(find.byKey(const Key('daily_ingredient_archived_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('restore_archived_$eggsId')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    expect(chaiProvider.rawMaterials.length, 1);

    await cleanupTestTree(tester);
  });
}
