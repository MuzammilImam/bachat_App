import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../karobar_provider.dart';
import '../../../chai_hotel/presentation/chai_hotel_provider.dart';

/// Displays active shop's live isolated Daily P&L metrics from SQLite
class PnlOverviewCard extends StatelessWidget {
  final KarobarProvider? provider;

  const PnlOverviewCard({super.key, this.provider});

  @override
  Widget build(BuildContext context) {
    final activeProvider = provider ?? context.watch<KarobarProvider>();
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;
    final pnl = activeProvider.activeDailyPnl;
    final activeBiz = activeProvider.activeBusiness;

    final chaiProvider = context.watch<ChaiHotelProvider?>();
    final isChaiHotel = activeBiz?.businessType.toUpperCase() == 'CHAI_HOTEL';

    final double sales = (isChaiHotel && chaiProvider != null)
        ? chaiProvider.todaySales
        : (pnl?.totalSales ?? 0.0);

    final double expenses = (isChaiHotel && chaiProvider != null)
        ? chaiProvider.todayExpensesTotal
        : ((pnl?.dailyExpenses ?? 0.0) + (pnl?.rentReserve ?? 0.0) + (pnl?.electricityReserve ?? 0.0));

    final double netProfit = (isChaiHotel && chaiProvider != null)
        ? (chaiProvider.todayGrossProfit - expenses)
        : (pnl?.netProfit ?? 0.0);

    final double galla = (isChaiHotel && chaiProvider != null)
        ? (chaiProvider.todayCashSales - expenses)
        : (pnl?.closingGalla ?? 0.0);

    final marginPercent = sales > 0 ? (netProfit / sales * 100).toStringAsFixed(1) : '0.0';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          AppStrings.todayPnlTitle(lang),
                          style: AppFonts.title(context, weight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      activeBiz != null
                          ? BilingualTranslator.localize(
                              activeBiz.name.split('(').first.trim(),
                              isUrdu: langProvider.isUrdu,
                            )
                          : AppStrings.selectShop(lang),
                      style: AppFonts.body(context, color: AppColors.primary).copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    title: AppStrings.todaySales(lang),
                    amount: sales,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    title: AppStrings.netProfit(lang),
                    amount: netProfit,
                    badge: '$marginPercent%',
                    color: netProfit >= 0 ? AppColors.positive : AppColors.negative,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    title: AppStrings.cashInDrawer(lang),
                    amount: galla,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    title: AppStrings.totalExpenses(lang),
                    amount: expenses,
                    color: AppColors.negative,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String title;
  final double amount;
  final String? badge;
  final Color color;

  const _MetricTile({
    required this.title,
    required this.amount,
    this.badge,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.positiveLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.positive),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Rs. ${amount.toStringAsFixed(0)}',
            style: AppFonts.currency(context, color: color, baseSize: 18),
          ),
        ],
      ),
    );
  }
}
