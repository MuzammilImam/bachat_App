import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_navigation.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/typography/app_fonts.dart';
import '../../../chai_hotel/presentation/chai_hotel_provider.dart';
import '../../../chai_hotel/presentation/widgets/khata_360_sheet.dart';
import '../karobar_provider.dart';
import '../screens/portfolio_dashboard_screen.dart';
import '../widgets/karobar_header_bar.dart';
import '../widgets/karobar_switcher_modal.dart';

/// Category-Aware Workspace for non-Chai businesses (Grocery/Pansari, Bookshop, Tandoor, Custom)
/// Prevents leaking Chai/Milk UI while letting owners track shop profit, expenses, Khata & switch shops.
class GeneralKarobarScreen extends StatefulWidget {
  const GeneralKarobarScreen({super.key});

  @override
  State<GeneralKarobarScreen> createState() => _GeneralKarobarScreenState();
}

class _GeneralKarobarScreenState extends State<GeneralKarobarScreen> {
  String? _syncedBusinessId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final activeBiz = context.watch<KarobarProvider>().activeBusiness;
    if (activeBiz != null && activeBiz.id != _syncedBusinessId) {
      _syncedBusinessId = activeBiz.id;
      context.read<ChaiHotelProvider>().init(activeBiz.id);
    }
  }

  String _categoryLabel(String businessType, AppLanguage lang) {
    final upper = businessType.toUpperCase();
    if (upper.contains('GROCERY')) return AppStrings.catGrocery(lang);
    if (upper.contains('BOOK')) return AppStrings.catBookshop(lang);
    if (upper.contains('TANDOOR')) return AppStrings.catTandoor(lang);
    return AppStrings.catCustom(lang);
  }

  IconData _categoryIcon(String businessType) {
    final upper = businessType.toUpperCase();
    if (upper.contains('GROCERY')) return Icons.shopping_basket_rounded;
    if (upper.contains('BOOK')) return Icons.menu_book_rounded;
    if (upper.contains('TANDOOR')) return Icons.bakery_dining_rounded;
    return Icons.storefront_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final karobarProvider = context.watch<KarobarProvider>();
    final shopProvider = context.watch<ChaiHotelProvider>();
    context.watch<AppThemeProvider>();
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    final active = karobarProvider.activeBusiness;

    final typeLabel = active != null
        ? _categoryLabel(active.businessType, lang)
        : AppStrings.catCustom(lang);
    final catIcon = active != null ? _categoryIcon(active.businessType) : Icons.storefront_rounded;

    final dailyPnl = shopProvider.computePeriodDualTrackPnl('daily');
    final sales = dailyPnl['bookedRevenue'] ?? 0.0;
    final expenses = dailyPnl['totalOpEx'] ?? 0.0;
    final netProfit = dailyPnl['bookedNetProfit'] ?? 0.0;

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: KarobarHeaderBar(provider: karobarProvider),
      body: SingleChildScrollView(
        physics: AdaptivePlatform.scrollPhysics(context),
        padding: const EdgeInsets.all(16),
        child: AdaptiveContentContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Dynamic Category Identity Banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryLight, AppColors.surfaceCard],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.primary.withAlpha(70)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primary,
                    child: Icon(catIcon, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$typeLabel • ${AppStrings.dedicatedWorkspaceLabel(lang)}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          active != null
                              ? BilingualTranslator.localize(active.name, isUrdu: lang == AppLanguage.urdu)
                              : AppStrings.selectShop(lang),
                          style: AppFonts.headline(context).copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.generalKarobarDesc(lang, typeLabel),
                          style: AppFonts.body(context, color: AppColors.textSecondary)
                              .copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Live Profit Snapshot Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppStrings.todayLiveSummary(lang),
                      style: AppFonts.title(context, weight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _MetricBlock(
                            label: AppStrings.todaySales(lang),
                            value: 'Rs. ${sales.toStringAsFixed(0)}',
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Expanded(
                          child: _MetricBlock(
                            label: AppStrings.totalExpenses(lang),
                            value: 'Rs. ${expenses.toStringAsFixed(0)}',
                            color: AppColors.negative,
                          ),
                        ),
                        Expanded(
                          child: _MetricBlock(
                            label: AppStrings.netProfit(lang),
                            value: 'Rs. ${netProfit.toStringAsFixed(0)}',
                            color: netProfit >= 0 ? AppColors.positive : AppColors.negative,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 360° Khata Action Card + Expense Quick Entry
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.khataTitle(lang),
                            style: AppFonts.title(context, weight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => const Khata360Sheet(),
                            );
                          },
                          child: Text(AppStrings.addContactBtn(lang)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _MetricBlock(
                            label: AppStrings.receivableLabel(lang),
                            value: 'Rs. ${shopProvider.totalShopReceivables.toStringAsFixed(0)}',
                            color: AppColors.positive,
                          ),
                        ),
                        Expanded(
                          child: _MetricBlock(
                            label: AppStrings.payableLabel(lang),
                            value: 'Rs. ${shopProvider.totalShopPayables.toStringAsFixed(0)}',
                            color: AppColors.negative,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: Icon(AdaptiveIcons.khata(context), size: 18),
                      label: Text(AppStrings.khataTitle(lang)),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const Khata360Sheet(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Switch Business / Combined Portfolio Profit Quick Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: Icon(AdaptiveIcons.shop(context), color: AppColors.primary),
                    label: Text(
                      AppStrings.switchKarobarCta(lang),
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (_) => KarobarSwitcherModal(provider: karobarProvider),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: Icon(AdaptiveIcons.portfolio(context), size: 18),
                    label: Text(
                      AppStrings.allShopsProfitBtn(lang),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    onPressed: () => adaptivePush(context, const PortfolioDashboardScreen()),
                  ),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricBlock({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppFonts.tabularFigures(fontSize: 15, weight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
