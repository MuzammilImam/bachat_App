import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../localization/app_language_provider.dart';
import 'app_colors.dart';

/// Available fresh modern UI themes for Bachat App.
enum AppThemeId {
  oceanBlue,
  saffronSlate,
  royalOrchid,
}

/// Immutable color token set for an app theme preset.
class AppThemePalette {
  final AppThemeId id;
  final String storageKey;
  final String nameEn;
  final String nameUr;
  final Color primary;
  final Color primaryVibrant;
  final Color primaryLight;
  final Color primaryDark;
  final Color warmAmber;
  final Color warmAmberLight;

  const AppThemePalette({
    required this.id,
    required this.storageKey,
    required this.nameEn,
    required this.nameUr,
    required this.primary,
    required this.primaryVibrant,
    required this.primaryLight,
    required this.primaryDark,
    required this.warmAmber,
    required this.warmAmberLight,
  });

  String label(AppLanguage lang) => lang == AppLanguage.english ? nameEn : nameUr;
}

/// Dynamic, persisted Theme Controller allowing instant live palette switching.
class AppThemeProvider extends ChangeNotifier {
  static const String _prefKey = 'selected_app_theme_id';

  static const List<AppThemePalette> presets = [
    AppThemePalette(
      id: AppThemeId.oceanBlue,
      storageKey: 'ocean_blue',
      nameEn: 'Clean Ocean Blue',
      nameUr: 'اوشن بلیو (نیلا)',
      primary: Color(0xFF0F62FE),
      primaryVibrant: Color(0xFF2563EB),
      primaryLight: Color(0xFFEBF3FF),
      primaryDark: Color(0xFF1E3A8A),
      warmAmber: Color(0xFFD97706),
      warmAmberLight: Color(0xFFFEF3C7),
    ),
    AppThemePalette(
      id: AppThemeId.saffronSlate,
      storageKey: 'saffron_slate',
      nameEn: 'Warm Saffron Slate',
      nameUr: 'زعفرانی سلیٹ',
      primary: Color(0xFFC2410C),
      primaryVibrant: Color(0xFFEA580C),
      primaryLight: Color(0xFFFFF3ED),
      primaryDark: Color(0xFF7C2D12),
      warmAmber: Color(0xFFB45309),
      warmAmberLight: Color(0xFFFEF3C7),
    ),
    AppThemePalette(
      id: AppThemeId.royalOrchid,
      storageKey: 'royal_orchid',
      nameEn: 'Royal Orchid',
      nameUr: 'شاہی آرکڈ',
      primary: Color(0xFF7C3AED),
      primaryVibrant: Color(0xFF8B5CF6),
      primaryLight: Color(0xFFF3EEFF),
      primaryDark: Color(0xFF4C1D95),
      warmAmber: Color(0xFFD97706),
      warmAmberLight: Color(0xFFFEF3C7),
    ),
  ];

  AppThemeId _currentThemeId = AppThemeId.oceanBlue;
  bool _isInitialized = false;

  AppThemeProvider() {
    AppColors.applyPalette(currentPalette);
    _loadSavedTheme();
  }

  AppThemeId get currentThemeId => _currentThemeId;
  bool get isInitialized => _isInitialized;

  AppThemePalette get currentPalette => presets.firstWhere(
        (p) => p.id == _currentThemeId,
        orElse: () => presets.first,
      );

  Future<void> _loadSavedTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedKey = prefs.getString(_prefKey);
      if (savedKey != null) {
        final match = presets.where((p) => p.storageKey == savedKey);
        if (match.isNotEmpty) {
          _currentThemeId = match.first.id;
        }
      }
    } catch (_) {
      // Fall back to default palette cleanly in headless/test environments.
    } finally {
      AppColors.applyPalette(currentPalette);
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Applies a theme immediately across AppColors and persists the selection.
  Future<void> setTheme(AppThemeId themeId) async {
    if (_currentThemeId == themeId) return;
    _currentThemeId = themeId;
    AppColors.applyPalette(currentPalette);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, currentPalette.storageKey);
    } catch (_) {}
  }

  /// Cycles to the next theme preset.
  Future<void> cycleTheme() async {
    final nextIndex = (_currentThemeId.index + 1) % presets.length;
    await setTheme(AppThemeId.values[nextIndex]);
  }
}
