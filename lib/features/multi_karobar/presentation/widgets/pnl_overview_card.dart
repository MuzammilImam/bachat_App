import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../karobar_provider.dart';
import '../../../chai_hotel/presentation/chai_hotel_provider.dart';

/// Sara's Modular Metric Card: Displays the active shop's isolated Daily P&L (Dynamic Live SQLite)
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
      elevation: 1,
      color: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                      const Icon(Icons.account_balance_wallet_rounded, color: AppColors.emeraldPrimary, size: 20),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          langProvider.isUrdu ? 'آج کا حساب و گلہ' : 'Today\'s Cash & P&L',
                          style: AppFonts.title(context, weight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    activeBiz?.name.split('(').first.trim() ?? (langProvider.isUrdu ? 'دکان' : 'Shop'),
                    style: AppFonts.body(context, color: AppColors.emeraldPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Metric 2x2 Grid
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    title: AppStrings.todaySales(lang),
                    amount: sales,
                    color: AppColors.textPrimary,
                    icon: Icons.trending_up_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    title: AppStrings.netProfit(lang),
                    amount: netProfit,
                    badge: '$marginPercent%',
                    color: netProfit >= 0 ? AppColors.jamaGreen : AppColors.udhaarRed,
                    icon: Icons.savings_rounded,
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
                    color: AppColors.emeraldPrimary,
                    icon: Icons.point_of_sale_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricTile(
                    title: AppStrings.totalExpenses(lang),
                    amount: expenses,
                    color: AppColors.udhaarRed,
                    icon: Icons.receipt_long_rounded,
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
  final IconData icon;

  const _MetricTile({
    required this.title,
    required this.amount,
    this.badge,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceBase,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppFonts.body(context, color: AppColors.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.jamaGreen.withAlpha(30),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.jamaGreen),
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
