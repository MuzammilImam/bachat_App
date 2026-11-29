import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../karobar_provider.dart';
import '../widgets/karobar_header_bar.dart';
import '../widgets/pnl_overview_card.dart';

/// The Master Multi-Karobar & Portfolio Command Center Screen
class PortfolioDashboardScreen extends StatelessWidget {
  const PortfolioDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KarobarProvider>();

    if (provider.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
        ),
      );
    }

    final activeBiz = provider.activeBusiness;
    final consolidated = provider.consolidatedPnl;
    final totalPortfolioNet = consolidated['totalNetProfit'] ?? 0.0;
    final totalPortfolioSales = consolidated['totalSales'] ?? 0.0;

    return Scaffold(
      backgroundColor: AppColors.surfaceBase,
      appBar: KarobarHeaderBar(provider: provider),
      body: RefreshIndicator(
        onRefresh: () async {
          if (activeBiz != null) {
            provider.selectBusiness(activeBiz);
          }
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Active Shop's Isolated Daily P&L Card
              PnlOverviewCard(provider: provider),
              const SizedBox(height: 16),

              // 2. Consolidated Master Portfolio Summary (All Shops Combined)
              Card(
                elevation: 1,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.corporate_fare_rounded, color: AppColors.emeraldPrimary, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'مجموعی پورٹ فولیو (تمام دکانیں)',
                                style: AppFonts.title(context, weight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.jamaGreen.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'کل کمائی',
                              style: AppFonts.body(context, color: AppColors.jamaGreen),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('کل مشترکہ سیل', style: AppFonts.body(context, color: AppColors.textSecondary)),
                                const SizedBox(height: 4),
                                Text(
                                  'Rs. ${totalPortfolioSales.toStringAsFixed(0)}',
                                  style: AppFonts.currency(context, color: AppColors.textPrimary, baseSize: 18),
                                ),
                              ],
                            ),
                          ),
                          Container(width: 1, height: 40, color: Colors.grey.shade300),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('کل خالص منافع (جیب)', style: AppFonts.body(context, color: AppColors.textSecondary)),
                                const SizedBox(height: 4),
                                Text(
                                  'Rs. ${totalPortfolioNet.toStringAsFixed(0)}',
                                  style: AppFonts.currency(context, color: AppColors.jamaGreen, baseSize: 18),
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
              const SizedBox(height: 16),

              // 3. Same-Category Branch-vs-Branch Benchmarking
              Card(
                elevation: 1,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.compare_arrows_rounded, color: AppColors.emeraldPrimary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'برانچ کا موازنہ (Branch Benchmarking)',
                            style: AppFonts.title(context, weight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      // Branch A (Main Bazaar)
                      const _BranchRow(
                        branchName: 'برانچ A (مین بازار کریانہ)',
                        sales: 65000,
                        profit: 10200,
                        margin: '15.7%',
                        color: AppColors.jamaGreen,
                      ),
                      const SizedBox(height: 8),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      // Branch B (Gali #4)
                      const _BranchRow(
                        branchName: 'برانچ B (گلی نمبر 4 کریانہ)',
                        sales: 38000,
                        profit: 6700,
                        margin: '17.6%',
                        color: AppColors.emeraldPrimary,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 4. Universal Shared Customer Khata Sample (Master Tariq)
              Card(
                elevation: 1,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.people_alt_rounded, color: AppColors.emeraldPrimary, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'مشترکہ کھاتہ (ماسٹر طارق صاحب)',
                                style: AppFonts.title(context, weight: FontWeight.bold),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.udhaarRed.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'ادھار',
                              style: AppFonts.body(context, color: AppColors.udhaarRed),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const _KhataRow(label: 'مین بازار کریانہ بقایا:', amount: 3500),
                      const SizedBox(height: 4),
                      const _KhataRow(label: 'چائے ہوٹل بقایا:', amount: 650),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('کل بقایا ادھار (تمام دکانیں):', style: AppFonts.title(context, weight: FontWeight.bold)),
                          Text('Rs. 4,150', style: AppFonts.currency(context, color: AppColors.udhaarRed, baseSize: 18)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _BranchRow extends StatelessWidget {
  final String branchName;
  final double sales;
  final double profit;
  final String margin;
  final Color color;

  const _BranchRow({
    required this.branchName,
    required this.sales,
    required this.profit,
    required this.margin,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(branchName, style: AppFonts.title(context, weight: FontWeight.w600)),
            Text('سیل: Rs. ${sales.toStringAsFixed(0)}', style: AppFonts.body(context, color: AppColors.textSecondary)),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('منافع: Rs. ${profit.toStringAsFixed(0)}', style: AppFonts.currency(context, color: color, baseSize: 15)),
            Text('مارجن: $margin', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ],
    );
  }
}

class _KhataRow extends StatelessWidget {
  final String label;
  final double amount;

  const _KhataRow({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppFonts.body(context, color: AppColors.textSecondary)),
        Text('Rs. ${amount.toStringAsFixed(0)}', style: AppFonts.currency(context, baseSize: 14)),
      ],
    );
  }
}
