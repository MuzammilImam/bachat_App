import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/adaptive/adaptive_navigation.dart';
import 'core/database/app_database.dart';
import 'core/karobar/karobar_provider.dart';
import 'core/localization/app_language_provider.dart';
import 'core/localization/app_strings.dart';
import 'core/navigation/app_routes.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme_provider.dart';
import 'features/multi_karobar/presentation/screens/general_karobar_screen.dart';
import 'features/multi_karobar/presentation/screens/portfolio_dashboard_screen.dart';
import 'features/chai_hotel/presentation/chai_hotel_provider.dart';
import 'features/chai_hotel/presentation/screens/chai_hotel_screen.dart';
import 'features/pansari/presentation/pansari_viewmodel.dart';
import 'features/pansari/presentation/screens/pansari_screen.dart';
import 'features/onboarding/presentation/splash_screen.dart';
import 'features/onboarding/presentation/language_selection_screen.dart';
import 'features/onboarding/presentation/shop_setup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Drift SQLite 100% Offline Core Database
  final database = AppDatabase();
  final karobarProvider = KarobarProvider(database: database);
  final chaiProvider = ChaiHotelProvider(database);
  final pansariViewModel = PansariViewModel(database);

  // Composition Root wiring (keeps all feature modules 100% decoupled)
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
  karobarProvider.registerSyncModuleMetrics(
    'GROCERY',
    (bizId) {
      if (pansariViewModel.businessId != bizId) return null;
      final sales = pansariViewModel.todayBilledSales;
      final gross = sales - pansariViewModel.todayBilledCogs;
      final opEx = pansariViewModel.todayPettyExpenses +
          pansariViewModel.todayProratedOverhead;
      return BusinessLiveMetrics(
        bookedRevenue: sales,
        bookedGrossProfit: gross,
        totalOpEx: opEx,
        bookedNetProfit: gross - opEx,
        cashInDrawer:
            pansariViewModel.todayCashSales - pansariViewModel.todayPettyExpenses,
      );
    },
  );

  AppRoutes.registerRoutes(
    portfolioBuilder: (_) => const PortfolioDashboardScreen(),
    shopSetupBuilder: (_, {bool isAdditionalShop = false}) =>
        ShopSetupScreen(isAdditionalShop: isAdditionalShop),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppThemeProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AppLanguageProvider(),
        ),
        ChangeNotifierProvider.value(
          value: karobarProvider,
        ),
        ChangeNotifierProvider.value(
          value: chaiProvider,
        ),
        ChangeNotifierProvider.value(
          value: pansariViewModel,
        ),
      ],
      child: const BachatApp(),
    ),
  );
}

class BachatApp extends StatelessWidget {
  const BachatApp({super.key});

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<AppLanguageProvider>();
    context.watch<AppThemeProvider>();

    return MaterialApp(
      title: AppStrings.appTitle(langProvider.currentLanguage),
      debugShowCheckedModeBanner: false,
      locale: langProvider.locale,
      supportedLocales: const [
        Locale('ur'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.surfaceBackground,
        cupertinoOverrideTheme: CupertinoThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.surfaceBackground,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.primaryVibrant,
          surface: AppColors.surfaceCard,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: AppColors.surfaceCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.surfaceBorder),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceBackground,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.surfaceBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.surfaceBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary, width: 1.8),
          ),
        ),
      ),
      home: const AppEntryRouter(),
    );
  }
}

/// Dynamic Router with Animated Splash Screen and State-Based Navigation
class AppEntryRouter extends StatefulWidget {
  const AppEntryRouter({super.key});

  @override
  State<AppEntryRouter> createState() => _AppEntryRouterState();
}

class _AppEntryRouterState extends State<AppEntryRouter> {
  bool _splashCompleted = false;

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<AppLanguageProvider>();
    final karobarProvider = context.watch<KarobarProvider>();

    if (!_splashCompleted) {
      return SplashScreen(
        onFinish: () {
          setState(() => _splashCompleted = true);
        },
      );
    }

    if (!langProvider.isInitialized || karobarProvider.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.surfaceBackground,
        body: Center(
          child: AdaptiveProgressIndicator(color: AppColors.primary, size: 28),
        ),
      );
    }

    if (!langProvider.isLanguageSelected) {
      return LanguageSelectionScreen(
        onLanguageSelected: () {
          setState(() {});
        },
      );
    }

    if (karobarProvider.portfolioBusinesses.isEmpty) {
      return ShopSetupScreen(
        onBackToLanguage: () => langProvider.reopenLanguageSelection(),
        onShopCreated: () {
          setState(() {});
        },
      );
    }

    final activeType = (karobarProvider.activeBusiness?.businessType ?? '').toUpperCase();
    if (activeType.contains('CHAI')) {
      return const ChaiHotelScreen();
    }
    if (activeType.contains('GROCERY') || activeType.contains('PANSARI')) {
      return const PansariScreen();
    }
    return const GeneralKarobarScreen();
  }
}
