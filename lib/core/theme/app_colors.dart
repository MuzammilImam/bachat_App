import 'package:flutter/material.dart';
import 'app_theme_provider.dart';

/// Dynamic semantic design color tokens backed by the active AppThemeProvider palette.
class AppColors {
  AppColors._();

  static AppThemePalette _active = AppThemeProvider.presets.first;

  /// Updates the active palette synchronously before UI rebuilds.
  static void applyPalette(AppThemePalette palette) {
    _active = palette;
  }

  // Primary Brand Palette (Dynamic per selected theme)
  static Color get primary => _active.primary;
  static Color get primaryVibrant => _active.primaryVibrant;
  static Color get primaryLight => _active.primaryLight;
  static Color get primaryDark => _active.primaryDark;

  // Warm Accent Palette (Dynamic per selected theme)
  static Color get warmAmber => _active.warmAmber;
  static Color get warmAmberLight => _active.warmAmberLight;

  // Functional Profit & Loss Indicators (Clean crisp Mint-Teal & Coral-Rose)
  static const Color positive = Color(0xFF0D9488);
  static const Color positiveLight = Color(0xFFCCFBF1);
  static const Color negative = Color(0xFFE11D48);
  static const Color negativeLight = Color(0xFFFFE4E6);
  static const Color info = Color(0xFF0284C7);
  static const Color infoLight = Color(0xFFE0F2FE);

  // Neutral Airy Surfaces
  static const Color surfaceBackground = Color(0xFFF4F6FA);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEFF3F8);
  static const Color surfaceBorder = Color(0xFFE2E8F0);

  // Typography Contrast Palette
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textDisabled = Color(0xFF94A3B8);
}
