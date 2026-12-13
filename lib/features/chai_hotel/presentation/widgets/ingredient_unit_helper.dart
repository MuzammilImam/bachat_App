import 'package:flutter/services.dart';
import '../../../../core/localization/app_language_provider.dart';

/// Canonical unit specification & measurement verification for Chai Hotel ingredients/stock.
class IngredientUnitSpec {
  final String code;
  final String enLabel;
  final String urLabel;
  final String baseUnitEn;
  final String baseUnitUr;
  final double defaultBaseMultiplier;

  const IngredientUnitSpec({
    required this.code,
    required this.enLabel,
    required this.urLabel,
    required this.baseUnitEn,
    required this.baseUnitUr,
    required this.defaultBaseMultiplier,
  });
}

class IngredientUnitHelper {
  IngredientUnitHelper._();

  static final TextInputFormatter decimalInputFormatter =
      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'));
  static final TextInputFormatter integerInputFormatter =
      FilteringTextInputFormatter.digitsOnly;

  static const List<IngredientUnitSpec> supportedUnits = [
    IngredientUnitSpec(
      code: 'kg',
      enLabel: 'Kilogram (kg)',
      urLabel: 'کلوگرام (kg)',
      baseUnitEn: 'g',
      baseUnitUr: 'گرام',
      defaultBaseMultiplier: 1000.0,
    ),
    IngredientUnitSpec(
      code: 'g',
      enLabel: 'Gram (g)',
      urLabel: 'گرام (g)',
      baseUnitEn: 'kg',
      baseUnitUr: 'کلو',
      defaultBaseMultiplier: 0.001,
    ),
    IngredientUnitSpec(
      code: 'liters',
      enLabel: 'Liter (L)',
      urLabel: 'لیٹر (L)',
      baseUnitEn: 'ml',
      baseUnitUr: 'ملی لیٹر',
      defaultBaseMultiplier: 1000.0,
    ),
    IngredientUnitSpec(
      code: 'ml',
      enLabel: 'Milliliter (ml)',
      urLabel: 'ملی لیٹر (ml)',
      baseUnitEn: 'L',
      baseUnitUr: 'لیٹر',
      defaultBaseMultiplier: 0.001,
    ),
    IngredientUnitSpec(
      code: 'dozen',
      enLabel: 'Dozen (12 pcs)',
      urLabel: 'درجن (12 عدد)',
      baseUnitEn: 'pcs',
      baseUnitUr: 'عدد',
      defaultBaseMultiplier: 12.0,
    ),
    IngredientUnitSpec(
      code: 'tray',
      enLabel: 'Egg Tray (30 pcs)',
      urLabel: 'انڈے ٹرے (30 عدد)',
      baseUnitEn: 'pcs',
      baseUnitUr: 'عدد',
      defaultBaseMultiplier: 30.0,
    ),
    IngredientUnitSpec(
      code: 'carton',
      enLabel: 'Carton / Peti',
      urLabel: 'کارٹن / پیٹی',
      baseUnitEn: 'pcs',
      baseUnitUr: 'عدد',
      defaultBaseMultiplier: 180.0,
    ),
    IngredientUnitSpec(
      code: 'piece',
      enLabel: 'Piece (Adad)',
      urLabel: 'عدد (پیس)',
      baseUnitEn: 'pcs',
      baseUnitUr: 'عدد',
      defaultBaseMultiplier: 1.0,
    ),
    IngredientUnitSpec(
      code: 'pack',
      enLabel: 'Pack / Bag',
      urLabel: 'پیکٹ / بوری',
      baseUnitEn: 'pack',
      baseUnitUr: 'پیکٹ',
      defaultBaseMultiplier: 1.0,
    ),
  ];

  static final Map<String, IngredientUnitSpec> _byCode = {
    for (final s in supportedUnits) s.code: s,
  };

  /// Normalizes common unit spelling variants into canonical unit codes; returns null if unrecognized.
  static String? tryNormalizeUnit(String raw) {
    final clean = raw.trim().toLowerCase();
    if (_byCode.containsKey(clean)) return clean;
    switch (clean) {
      case 'liter':
      case 'litre':
      case 'litres':
      case 'ltr':
      case 'l':
        return 'liters';
      case 'kilo':
      case 'kilogram':
      case 'kilograms':
      case 'kgs':
        return 'kg';
      case 'gram':
      case 'grams':
      case 'gm':
      case 'gms':
        return 'g';
      case 'milliliter':
      case 'milliliters':
      case 'millilitre':
        return 'ml';
      case 'doz':
      case 'dozens':
      case 'darjan':
        return 'dozen';
      case 'trays':
        return 'tray';
      case 'cartons':
      case 'crate':
      case 'crates':
      case 'peti':
      case 'box':
        return 'carton';
      case 'pc':
      case 'pcs':
      case 'pieces':
      case 'adad':
        return 'piece';
      case 'packs':
      case 'packet':
      case 'packets':
      case 'bag':
      case 'tins':
      case 'tin':
      case 'cylinders':
        return 'pack';
      default:
        return null;
    }
  }

  static bool isValidUnit(String raw) => tryNormalizeUnit(raw) != null;

  static int defaultPackSizeForUnit(String unit) {
    final norm = tryNormalizeUnit(unit);
    if (norm == 'dozen') return 12;
    if (norm == 'tray') return 30;
    if (norm == 'carton') return 180;
    return 1;
  }

  static String dropdownLabel(AppLanguage lang, IngredientUnitSpec spec) =>
      lang == AppLanguage.urdu ? spec.urLabel : spec.enLabel;

  /// Strictly parses a positive (> 0) numeric string; rejects strings containing letters/symbols.
  static double? parseStrictPositiveDouble(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final val = double.tryParse(trimmed);
    if (val == null || val.isNaN || val.isInfinite || val <= 0) return null;
    return val;
  }

  /// Strictly parses a non-negative (>= 0) numeric string; rejects non-numeric text.
  static double? parseStrictNonNegativeDouble(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final val = double.tryParse(trimmed);
    if (val == null || val.isNaN || val.isInfinite || val < 0) return null;
    return val;
  }

  /// Strictly parses a positive integer (>= 1).
  static int? parseStrictPositiveInt(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final val = int.tryParse(trimmed);
    if (val == null || val <= 0) return null;
    return val;
  }

  /// Human-readable unit verification & conversion summary for kg, liter, dozen, tray, carton, etc.
  static String verificationSummary(
    AppLanguage lang, {
    required String unit,
    double qty = 1.0,
    double totalCost = 0.0,
    int? customPackSize,
  }) {
    final norm = tryNormalizeUnit(unit) ?? unit;
    final isUrdu = lang == AppLanguage.urdu;
    final effectiveQty = qty > 0 ? qty : 1.0;
    final unitRate = totalCost > 0 ? totalCost / effectiveQty : 0.0;
    final packSize = (customPackSize != null && customPackSize > 0)
        ? customPackSize
        : defaultPackSizeForUnit(norm);

    String conversionPart;
    double? subUnitRate;
    String subUnitLabel = '';

    switch (norm) {
      case 'kg':
        final grams = effectiveQty * 1000.0;
        conversionPart = isUrdu
            ? '${_fmtNum(effectiveQty)} کلو = ${_fmtNum(grams)} گرام'
            : '${_fmtNum(effectiveQty)} kg = ${_fmtNum(grams)} g';
        if (unitRate > 0) {
          subUnitRate = unitRate / 1000.0;
          subUnitLabel = isUrdu ? 'گرام' : 'g';
        }
        break;
      case 'g':
        final kgs = effectiveQty / 1000.0;
        conversionPart = isUrdu
            ? '${_fmtNum(effectiveQty)} گرام = ${kgs.toStringAsFixed(2)} کلو'
            : '${_fmtNum(effectiveQty)} g = ${kgs.toStringAsFixed(2)} kg';
        if (unitRate > 0) {
          subUnitRate = unitRate * 1000.0;
          subUnitLabel = isUrdu ? 'کلو' : 'kg';
        }
        break;
      case 'liters':
        final mls = effectiveQty * 1000.0;
        conversionPart = isUrdu
            ? '${_fmtNum(effectiveQty)} لیٹر = ${_fmtNum(mls)} ملی لیٹر'
            : '${_fmtNum(effectiveQty)} L = ${_fmtNum(mls)} ml';
        if (unitRate > 0) {
          subUnitRate = unitRate / 1000.0;
          subUnitLabel = 'ml';
        }
        break;
      case 'ml':
        final ltrs = effectiveQty / 1000.0;
        conversionPart = isUrdu
            ? '${_fmtNum(effectiveQty)} ml = ${ltrs.toStringAsFixed(2)} لیٹر'
            : '${_fmtNum(effectiveQty)} ml = ${ltrs.toStringAsFixed(2)} L';
        if (unitRate > 0) {
          subUnitRate = unitRate * 1000.0;
          subUnitLabel = isUrdu ? 'لیٹر' : 'L';
        }
        break;
      case 'dozen':
        final pcs = effectiveQty * 12.0;
        conversionPart = isUrdu
            ? '${_fmtNum(effectiveQty)} درجن = ${_fmtNum(pcs)} عدد'
            : '${_fmtNum(effectiveQty)} dozen = ${_fmtNum(pcs)} pcs';
        if (unitRate > 0) {
          subUnitRate = unitRate / 12.0;
          subUnitLabel = isUrdu ? 'عدد' : 'pc';
        }
        break;
      case 'tray':
        final pcs = effectiveQty * 30.0;
        final dozens = pcs / 12.0;
        conversionPart = isUrdu
            ? '${_fmtNum(effectiveQty)} ٹرے = ${_fmtNum(pcs)} عدد (${dozens.toStringAsFixed(1)} درجن)'
            : '${_fmtNum(effectiveQty)} tray = ${_fmtNum(pcs)} pcs (${dozens.toStringAsFixed(1)} dozen)';
        if (unitRate > 0) {
          subUnitRate = unitRate / 30.0;
          subUnitLabel = isUrdu ? 'انڈا/عدد' : 'pc';
        }
        break;
      case 'carton':
        final pcs = effectiveQty * packSize;
        final dozens = pcs / 12.0;
        final trays = pcs / 30.0;
        conversionPart = isUrdu
            ? '${_fmtNum(effectiveQty)} کارٹن = ${_fmtNum(pcs)} عدد (${dozens.toStringAsFixed(1)} درجن • ${trays.toStringAsFixed(1)} ٹرے)'
            : '${_fmtNum(effectiveQty)} carton = ${_fmtNum(pcs)} pcs (${dozens.toStringAsFixed(1)} doz • ${trays.toStringAsFixed(1)} trays)';
        if (unitRate > 0 && packSize > 0) {
          subUnitRate = unitRate / packSize;
          subUnitLabel = isUrdu ? 'عدد' : 'pc';
        }
        break;
      default:
        conversionPart = '${_fmtNum(effectiveQty)} $norm';
    }

    if (unitRate <= 0) return conversionPart;
    final perSub = (subUnitRate != null && subUnitLabel.isNotEmpty)
        ? ' (Rs. ${subUnitRate >= 1 ? subUnitRate.toStringAsFixed(1) : subUnitRate.toStringAsFixed(2)}/$subUnitLabel)'
        : '';
    return '$conversionPart • Rs. ${unitRate.toStringAsFixed(0)}/$norm$perSub';
  }

  static String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
