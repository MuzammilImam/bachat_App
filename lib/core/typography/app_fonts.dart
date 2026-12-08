import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

/// Font style mode selected by merchant
enum AppFontStyle {
  traditionalNastaliq,
  modernDigitalSans,
}

/// Central Bilingual Typography Engine for Bachat App
/// Automatically selects crisp Latin typography in English mode and Nastaliq/Arabic in Urdu mode.
class AppFonts {
  AppFonts._();

  /// Whether to bypass dynamic font downloads and use system fonts (e.g. during tests or offline)
  static bool useSystemFonts = false;

  /// Active language flag synced by AppLanguageProvider
  static bool isUrdu = true;

  /// Active merchant Urdu font preference
  static AppFontStyle activeStyle = AppFontStyle.traditionalNastaliq;

  static TextStyle get nastaliq => useSystemFonts
      ? const TextStyle(fontFamily: 'sans-serif')
      : GoogleFonts.notoNastaliqUrdu();

  static TextStyle get arabicSans => useSystemFonts
      ? const TextStyle(fontFamily: 'sans-serif')
      : GoogleFonts.notoSansArabic();

  static TextStyle get latinSans => useSystemFonts
      ? const TextStyle(fontFamily: 'sans-serif')
      : GoogleFonts.inter();

  static TextStyle get numericTabular => useSystemFonts
      ? const TextStyle(fontFamily: 'monospace')
      : GoogleFonts.roboto(
          fontFeatures: const [FontFeature.tabularFigures()],
        );

  /// Primary style resolved automatically from active language & preference
  static TextStyle get primaryStyle {
    if (!isUrdu) return latinSans;
    switch (activeStyle) {
      case AppFontStyle.traditionalNastaliq:
        return nastaliq;
      case AppFontStyle.modernDigitalSans:
        return arabicSans;
    }
  }

  static double clamp(
    BuildContext context,
    double baseSize, {
    double min = 12.0,
    double max = 28.0,
  }) {
    final double textScaleFactor = MediaQuery.textScalerOf(context).scale(1.0);
    final double computed = baseSize * textScaleFactor;
    return computed.clamp(min, max);
  }

  static TextStyle headline(BuildContext context, {Color? color}) {
    return primaryStyle.copyWith(
      fontSize: clamp(context, 22.0, min: 18.0, max: 28.0),
      fontWeight: FontWeight.bold,
      color: color ?? AppColors.textPrimary,
      height: isUrdu ? 1.45 : 1.25,
    );
  }

  static TextStyle title(BuildContext context, {Color? color, FontWeight? weight}) {
    return primaryStyle.copyWith(
      fontSize: clamp(context, 16.0, min: 14.0, max: 20.0),
      fontWeight: weight ?? FontWeight.w600,
      color: color ?? AppColors.textPrimary,
      height: isUrdu ? 1.35 : 1.25,
    );
  }

  static TextStyle body(BuildContext context, {Color? color}) {
    return primaryStyle.copyWith(
      fontSize: clamp(context, 14.0, min: 12.0, max: 16.0),
      fontWeight: FontWeight.normal,
      color: color ?? AppColors.textSecondary,
      height: isUrdu ? 1.35 : 1.3,
    );
  }

  static TextStyle currency(
    BuildContext context, {
    Color? color,
    double baseSize = 18.0,
    FontWeight weight = FontWeight.bold,
  }) {
    return numericTabular.copyWith(
      fontSize: clamp(context, baseSize, min: 14.0, max: 32.0),
      fontWeight: weight,
      color: color ?? AppColors.textPrimary,
    );
  }

  static TextStyle urduTitle({double fontSize = 16.0, FontWeight weight = FontWeight.w600, Color? color}) {
    return primaryStyle.copyWith(
      fontSize: fontSize,
      fontWeight: weight,
      color: color ?? AppColors.textPrimary,
    );
  }

  static TextStyle urduBody({double fontSize = 14.0, FontWeight weight = FontWeight.normal, Color? color}) {
    return primaryStyle.copyWith(
      fontSize: fontSize,
      fontWeight: weight,
      color: color ?? AppColors.textSecondary,
    );
  }

  static TextStyle tabularFigures({double fontSize = 16.0, FontWeight weight = FontWeight.bold, Color? color}) {
    return numericTabular.copyWith(
      fontSize: fontSize,
      fontWeight: weight,
      color: color ?? AppColors.textPrimary,
    );
  }

  static TextStyle englishBody({double fontSize = 12.0, FontWeight weight = FontWeight.normal, Color? color}) {
    return latinSans.copyWith(
      fontSize: fontSize,
      fontWeight: weight,
      color: color ?? AppColors.textSecondary,
    );
  }
}
