import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';
import 'package:bachat_app/core/database/app_database.dart';
import 'package:bachat_app/core/localization/app_language_provider.dart';
import 'package:bachat_app/core/localization/app_strings.dart';
import 'package:bachat_app/features/multi_karobar/presentation/karobar_provider.dart';
import 'package:bachat_app/features/chai_hotel/presentation/chai_hotel_provider.dart';
import 'package:bachat_app/features/chai_hotel/presentation/screens/chai_hotel_screen.dart';
import 'package:bachat_app/features/onboarding/presentation/language_selection_screen.dart';
import 'package:bachat_app/features/onboarding/presentation/shop_setup_screen.dart';
import 'package:bachat_app/core/typography/app_fonts.dart';
import 'package:bachat_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late KarobarProvider karobarProvider;
  late AppLanguageProvider langProvider;
  late ChaiHotelProvider chaiProvider;

  setUp(() async {
    AppFonts.useSystemFonts = true;
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    karobarProvider = KarobarProvider(database: db);
    langProvider = AppLanguageProvider();
    chaiProvider = ChaiHotelProvider(db);
    await Future.delayed(const Duration(milliseconds: 30));
  });

  tearDown(() async {
    AppFonts.useSystemFonts = false;
    karobarProvider.dispose();
    chaiProvider.dispose();
    await db.close();
  });

  Widget createTestWidget(Widget child) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: langProvider),
        ChangeNotifierProvider.value(value: karobarProvider),
        ChangeNotifierProvider.value(value: chaiProvider),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  testWidgets('1. App mounts cleanly and displays BachatApp', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: langProvider),
          ChangeNotifierProvider.value(value: karobarProvider),
          ChangeNotifierProvider.value(value: chaiProvider),
        ],
        child: const BachatApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(BachatApp), findsOneWidget);

    // Drain remaining splash timer
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('2. Language Selection Screen switches Urdu and English dynamically', (WidgetTester tester) async {
    bool selected = false;

    await tester.pumpWidget(
      createTestWidget(
        LanguageSelectionScreen(
          onLanguageSelected: () => selected = true,
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Urdu option is shown
    expect(find.text(AppStrings.urduTitle(AppLanguage.urdu)), findsOneWidget);
    expect(find.text(AppStrings.englishTitle(AppLanguage.urdu)), findsOneWidget);

    // Tap English option
    await tester.tap(find.text(AppStrings.englishTitle(AppLanguage.urdu)));
    await tester.pumpAndSettle();

    // Verify language changed to English
    expect(langProvider.isEnglish, true);

    // Tap Continue
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(selected, true);
  });

  testWidgets('3. Shop Setup Wizard: Multi-step category and portfolio selection', (WidgetTester tester) async {
    bool created = false;

    await tester.pumpWidget(
      createTestWidget(
        ShopSetupScreen(
          onShopCreated: () => created = true,
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Step 1: Business Type Selection
    expect(find.text(AppStrings.step1Title(langProvider.currentLanguage)), findsOneWidget);

    // Tap Next Step (default is Chai Hotel)
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    // Step 2: How many shops do you have?
    expect(find.text(AppStrings.step2Title(langProvider.currentLanguage)), findsOneWidget);

    // Select 2 shops
    await tester.tap(find.text(AppStrings.twoShops(langProvider.currentLanguage)));
    await tester.pumpAndSettle();

    // Tap Next Step
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    // Step 3: Same category branches vs different businesses
    expect(find.text(AppStrings.step3Title(langProvider.currentLanguage)), findsOneWidget);

    // Tap Next Step
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    // Step 4: Shop Name & Details
    expect(find.text(AppStrings.step4Title(langProvider.currentLanguage)), findsOneWidget);

    // Explicitly enter shop name to guarantee validator passes
    await tester.enterText(find.byType(TextFormField).first, 'المدینہ چائے ہوٹل');
    await tester.pump();

    // Submit and finish setup
    await tester.tap(find.text(AppStrings.createShopBtn(langProvider.currentLanguage)));
    await tester.pump();

    // Interleave real host FFI event loop and Flutter widget frame pumps
    for (int i = 0; i < 50 && !created; i++) {
      await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }

    expect(created, true);

    // Verify 2 shops were created in SQLite directly
    final shops = await (db.select(db.businesses)..where((t) => t.isActive.equals(true))).get();
    expect(shops.length, 2);

    // Drain pending microtasks and zero-duration stream timers
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets('4. Chai Hotel Screen: 4-Tab Navigation operates smoothly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // Seed a shop first in host isolate
    late final BusinessEntry shop;
    await tester.runAsync(() async {
      shop = await db.createNewBusiness(
        name: 'ٹیسٹ چائے ہوٹل',
        businessType: 'CHAI_HOTEL',
      );
      await db.seedStarterChaiMenu(shop.id);
    });
    karobarProvider.selectBusiness(shop);
    chaiProvider.init(shop.id);

    await tester.pumpWidget(
      createTestWidget(const ChaiHotelScreen()),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Verify NavigationBar exists
    expect(find.byType(NavigationBar), findsOneWidget);

    // Tap destinations by index
    final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navBar.destinations.length, 4);

    // Tap each tab via NavigationDestination
    await tester.tap(find.byType(NavigationDestination).at(1));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byType(NavigationDestination).at(2));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byType(NavigationDestination).at(3));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byType(NavigationDestination).at(0));
    await tester.pump(const Duration(milliseconds: 100));

    // Drain pending animations
    await tester.pump(const Duration(milliseconds: 50));
  });
}
