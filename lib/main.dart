import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/database/app_database.dart';
import 'core/localization/app_language_provider.dart';
import 'core/theme/app_colors.dart';
import 'features/multi_karobar/presentation/karobar_provider.dart';
import 'features/chai_hotel/presentation/chai_hotel_provider.dart';
import 'features/chai_hotel/presentation/screens/chai_hotel_screen.dart';
import 'features/onboarding/presentation/splash_screen.dart';
import 'features/onboarding/presentation/language_selection_screen.dart';
import 'features/onboarding/presentation/shop_setup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Drift SQLite 100% Offline Core Database
  final database = AppDatabase();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppLanguageProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => KarobarProvider(database: database),
        ),
        ChangeNotifierProvider(
          create: (_) => ChaiHotelProvider(database),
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

    return MaterialApp(
      title: langProvider.isUrdu ? 'بچت ایپ' : 'Bachat App',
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.calmGreen,
          primary: AppColors.calmGreen,
          surface: AppColors.surfaceCard,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.calmGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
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

    // 1. Initial Splash Screen
    if (!_splashCompleted) {
      return SplashScreen(
        onFinish: () {
          setState(() => _splashCompleted = true);
        },
      );
    }

    // 2. Wait until database & language preferences are ready
    if (!langProvider.isInitialized || karobarProvider.isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.surfaceBackground,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.calmGreen),
        ),
      );
    }

    // 3. First launch: User selects preferred language (Urdu vs English)
    if (!langProvider.isLanguageSelected) {
      return LanguageSelectionScreen(
        onLanguageSelected: () {
          setState(() {});
        },
      );
    }

    // 4. Portfolio Setup: User sets up their business portfolio (1, 2, 3+ shops)
    if (karobarProvider.portfolioBusinesses.isEmpty) {
      return ShopSetupScreen(
        onShopCreated: () {
          setState(() {});
        },
      );
    }

    // 5. Active Shop Screen (Chai Hotel / Active Shop Hub)
    return const ChaiHotelScreen();
  }
}
