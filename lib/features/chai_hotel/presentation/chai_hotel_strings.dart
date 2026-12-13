import '../../../core/localization/app_language_provider.dart';

/// Module-scoped strings specific to `chai_hotel` so updating Chai Hotel
/// never creates merge conflicts or coupling in shared `core/localization/app_strings.dart`.
class ChaiHotelStrings {
  ChaiHotelStrings._();

  static String lowStockCounterWarning(AppLanguage lang, String namesSummary) =>
      lang == AppLanguage.urdu
          ? 'اسٹاک کم ہے: $namesSummary'
          : 'Low Stock Alert: $namesSummary';

  static String marginErosionWarning(
    AppLanguage lang, {
    required String itemName,
    required double oldMarginPct,
    required double newMarginPct,
    required double suggestedPrice,
    required double wfiPct,
  }) =>
      lang == AppLanguage.urdu
          ? 'مہنگائی انڈیکس +${wfiPct.toStringAsFixed(1)}% کی وجہ سے $itemName کا منافع ${oldMarginPct.toStringAsFixed(1)}% سے کم ہو کر ${newMarginPct.toStringAsFixed(1)}% رہ گیا ہے۔ تجویز کردہ نئی قیمت: Rs. ${suggestedPrice.toStringAsFixed(0)}'
          : 'Food Inflation +${wfiPct.toStringAsFixed(1)}% cut $itemName margin (${oldMarginPct.toStringAsFixed(1)}% -> ${newMarginPct.toStringAsFixed(1)}%). Suggested Price: Rs. ${suggestedPrice.toStringAsFixed(0)}';

  static String windowInflationSummary(
    AppLanguage lang, {
    required double d15,
    required double d30,
    required double d90,
  }) =>
      lang == AppLanguage.urdu
          ? '15دن: ${_fmtPct(d15)} • 30دن: ${_fmtPct(d30)} • 90دن: ${_fmtPct(d90)}'
          : '15d: ${_fmtPct(d15)} • 30d: ${_fmtPct(d30)} • 90d: ${_fmtPct(d90)}';

  static String _fmtPct(double v) =>
      '${v >= 0 ? '+' : ''}${v.toStringAsFixed(1)}%';
}
