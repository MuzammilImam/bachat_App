import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_navigation.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../../../../core/karobar/karobar_provider.dart';
import '../../../../core/widgets/karobar_header_bar.dart';
import '../../../../core/widgets/pnl_overview_card.dart';

/// Dynamic Master Multi-Karobar Portfolio Command Center (Live SQLite Rollup)
class PortfolioDashboardScreen extends StatefulWidget {
  const PortfolioDashboardScreen({super.key});

  @override
  State<PortfolioDashboardScreen> createState() => _PortfolioDashboardScreenState();
}

class _PortfolioDashboardScreenState extends State<PortfolioDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<KarobarProvider>().refreshLivePortfolio();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KarobarProvider>();
    final lang = context.watch<AppLanguageProvider>().currentLanguage;

    if (provider.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.surfaceBackground,
        body: Center(
          child: AdaptiveProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final consolidated = provider.consolidatedPnl;
    final totalPortfolioNet = consolidated['totalNetProfit'] ?? 0.0;
    final totalPortfolioSales = consolidated['totalSales'] ?? 0.0;
    final businesses = provider.portfolioBusinesses;
    final liveBranches = provider.liveBranchSummaries;

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: KarobarHeaderBar(provider: provider),
      body: RefreshIndicator(
        onRefresh: () => provider.refreshLivePortfolio(),
        child: SingleChildScrollView(
          physics: AdaptivePlatform.scrollPhysics(context),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: AdaptiveContentContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PnlOverviewCard(provider: provider),
              const SizedBox(height: 12),

              // Consolidated Portfolio Rollup (All Shops Combined from SQLite)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(Icons.corporate_fare_rounded, color: AppColors.primary, size: 20),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    AppStrings.allShopsSummary(lang),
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
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              AppStrings.totalShopsCount(lang, businesses.length),
                              style: AppFonts.body(context, color: AppColors.primary).copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.combinedSales(lang),
                                  style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Rs. ${totalPortfolioSales.toStringAsFixed(0)}',
                                  style: AppFonts.currency(context, color: AppColors.textPrimary, baseSize: 18),
                                ),
                              ],
                            ),
                          ),
                          Container(width: 1, height: 38, color: AppColors.surfaceBorder),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.combinedProfit(lang),
                                  style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Rs. ${totalPortfolioNet.toStringAsFixed(0)}',
                                  style: AppFonts.currency(context, color: AppColors.positive, baseSize: 18),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Dynamic List of Registered Businesses
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.compare_arrows_rounded, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppStrings.branchComparison(lang),
                              style: AppFonts.title(context, weight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1, color: AppColors.surfaceBorder),
                      if (businesses.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            AppStrings.noShopsYet(lang),
                            textAlign: TextAlign.center,
                            style: AppFonts.body(context, color: AppColors.textSecondary),
                          ),
                        )
                      else
                        ...businesses.map((biz) {
                          final liveMatch = liveBranches
                              .where((m) => (m['business'] as BusinessEntry).id == biz.id)
                              .firstOrNull;
                          final sales = (liveMatch?['sales'] as double?) ?? 0.0;
                          final profit = (liveMatch?['netProfit'] as double?) ?? 0.0;
                          final margin = sales > 0 ? '${(profit / sales * 100).toStringAsFixed(1)}%' : '0.0%';

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              BilingualTranslator.localize(biz.name, isUrdu: lang == AppLanguage.urdu),
                              style: AppFonts.title(context, weight: FontWeight.w600).copyWith(fontSize: 14),
                            ),
                            subtitle: Text(
                              '${AppStrings.todaySales(lang)}: Rs. ${sales.toStringAsFixed(0)}',
                              style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Rs. ${profit.toStringAsFixed(0)}',
                                  style: AppFonts.tabularFigures(
                                    fontSize: 14,
                                    weight: FontWeight.bold,
                                    color: profit >= 0 ? AppColors.positive : AppColors.negative,
                                  ),
                                ),
                                Text(
                                  margin,
                                  style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            onTap: () {
                              provider.selectBusiness(biz);
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              }
                            },
                          );
                        }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
          ),
        ),
      ),
    );
  }
}
