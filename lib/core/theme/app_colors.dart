import 'package:flutter/material.dart';

/// Sara's Peaceful, High-Contrast Material Design 3 Design Tokens for Bachat App
/// Designed to eliminate visual fatigue, clutter, and merchant anxiety.
class AppColors {
  AppColors._();

  // Primary Brand Identity (Calm, Grounded Persian Forest Green)
  static const Color calmGreen = Color(0xFF0A5C36);
  static const Color calmGreenLight = Color(0xFFE8F5E9);
  static const Color calmGreenDark = Color(0xFF063B23);
  
  // Legacy Aliases for Backward Compatibility
  static const Color emeraldPrimary = calmGreen;
  static const Color emeraldContainer = calmGreenLight;
  static const Color onEmeraldPrimary = Colors.white;

  // Secondary Warm Accent (Chai Gold / Amber)
  static const Color warmAmber = Color(0xFFD97706);
  static const Color warmAmberLight = Color(0xFFFEF3C7);
  static const Color varianceAmber = warmAmber;

  // Financial Semantics (High-Contrast Retail Indicators)
  static const Color jamaGreen = Color(0xFF15803D);         // Cash In, Payment Received
  static const Color udhaarRed = Color(0xFFDC2626);         // Credit Issued, Unpaid Debt
  static const Color expenseRedLight = Color(0xFFFEE2E2);   // Soft red container

  // Surface & Neutral System (Glare-Reducing Anti-Fatigue Tones)
  static const Color surfaceBackground = Color(0xFFF8FAF8);  // Glare-free off-white base
  static const Color surfaceBase = surfaceBackground;       // Legacy alias
  static const Color surfaceCard = Color(0xFFFFFFFF);       // Elevated crisp white card
  static const Color surfaceMuted = Color(0xFFF1F5F2);      // Subtle containers/dividers
  static const Color surfaceBorder = Color(0xFFE5E7EB);     // Clean 1px card boundary

  // Typography Contrast Levels
  static const Color textPrimary = Color(0xFF111827);       // Deep Charcoal Slate
  static const Color textSecondary = Color(0xFF4B5563);     // Neutral Slate Subtitles
  static const Color textDisabled = Color(0xFF9CA3AF);      // Inactive actions
  static const Color textSuccess = Color(0xFF166534);       // Positive text highlight
}
