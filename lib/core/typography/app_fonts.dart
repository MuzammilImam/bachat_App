import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Font style mode selected by merchant
enum AppFontStyle {
  traditionalNastaliq,
  modernDigitalSans,
}

/// Central Typography Engine for Bachat App
/// Supports:
/// 1. Urdu Calligraphy (Noto Nastaliq Urdu)
/// 2. Modern Compact Urdu/Arabic Sans (Noto Sans Arabic)
/// 3. Numbers & Currency (Tabular Figures Roboto/Inter)
class AppFonts {
  AppFonts._();

  /// Whether to bypass dynamic font downloads and use system fonts (e.g. during tests or offline)
  static bool useSystemFonts = false;

  // Active merchant font preference (default: Traditional Nastaliq)
  static AppFontStyle activeStyle = AppFontStyle.traditionalNastaliq;

  /// Primary Urdu Calligraphic Font Family
  static TextStyle get nastaliq => useSystemFonts
      ? const TextStyle(fontFamily: 'sans-serif')
      : GoogleFonts.notoNastaliqUrdu();

  /// Modern Compact Arabic/Urdu Sans-Serif Font Family
  static TextStyle get arabicSans => useSystemFonts
      ? const TextStyle(fontFamily: 'sans-serif')
      : GoogleFonts.notoSansArabic();

  /// English & Numeric Tabular Font Family
  static TextStyle get numericTabular => useSystemFonts
      ? const TextStyle(fontFamily: 'monospace')
      : GoogleFonts.roboto(
          fontFeatures: const [FontFeature.tabularFigures()],
        );

  /// Resolves the primary localized text style based on active merchant preference
  static TextStyle get primaryStyle {
    switch (activeStyle) {
      case AppFontStyle.traditionalNastaliq:
        return nastaliq;
      case AppFontStyle.modernDigitalSans:
        return arabicSans;
    }
  }

  /// Clamped dynamic font size utility to prevent clipping on small 4.5" screens
  /// and microscopic text on 12.4" 2K tablets.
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

  /// Large Screen / Countertop Title (e.g. Shop Name)
  static TextStyle headline(BuildContext context, {Color? color}) {
    return primaryStyle.copyWith(
      fontSize: clamp(context, 22.0, min: 18.0, max: 28.0),
      fontWeight: FontWeight.bold,
      color: color ?? const Color(0xFF0F172A),
      height: 1.4,
    );
  }

  /// Card Headers & Major Metric Titles
  static TextStyle title(BuildContext context, {Color? color, FontWeight? weight}) {
    return primaryStyle.copyWith(
      fontSize: clamp(context, 16.0, min: 14.0, max: 20.0),
      fontWeight: weight ?? FontWeight.w600,
      color: color ?? const Color(0xFF0F172A),
      height: 1.3,
    );
  }

  /// Body Text & Descriptions
  static TextStyle body(BuildContext context, {Color? color}) {
    return primaryStyle.copyWith(
      fontSize: clamp(context, 14.0, min: 12.0, max: 16.0),
      fontWeight: FontWeight.normal,
      color: color ?? const Color(0xFF475569),
      height: 1.3,
    );
  }

  /// Currency & Price Display (Tabular Digits: Never Jitters)
  static TextStyle currency(
    BuildContext context, {
    Color? color,
    double baseSize = 18.0,
    FontWeight weight = FontWeight.bold,
  }) {
    return numericTabular.copyWith(
      fontSize: clamp(context, baseSize, min: 14.0, max: 32.0),
      fontWeight: weight,
      color: color ?? const Color(0xFF0F172A),
    );
  }

  /// Static Context-Free Helpers
  static TextStyle urduTitle({double fontSize = 16.0, FontWeight weight = FontWeight.w600, Color? color}) {
    return primaryStyle.copyWith(
      fontSize: fontSize,
      fontWeight: weight,
      color: color ?? const Color(0xFF0F172A),
    );
  }

  static TextStyle urduBody({double fontSize = 14.0, FontWeight weight = FontWeight.normal, Color? color}) {
    return primaryStyle.copyWith(
      fontSize: fontSize,
      fontWeight: weight,
      color: color ?? const Color(0xFF475569),
    );
  }

  static TextStyle tabularFigures({double fontSize = 16.0, FontWeight weight = FontWeight.bold, Color? color}) {
    return numericTabular.copyWith(
      fontSize: fontSize,
      fontWeight: weight,
      color: color ?? const Color(0xFF0F172A),
    );
  }

  static TextStyle englishBody({double fontSize = 12.0, FontWeight weight = FontWeight.normal, Color? color}) {
    return GoogleFonts.roboto(
      fontSize: fontSize,
      fontWeight: weight,
      color: color ?? const Color(0xFF64748B),
    );
  }
}
