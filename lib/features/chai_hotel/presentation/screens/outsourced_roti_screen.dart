import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';

/// Dedicated Outsourced Roti Vendor Payables Screen (100% Dynamic & Bilingual)
class OutsourcedRotiScreen extends StatefulWidget {
  const OutsourcedRotiScreen({super.key});

  @override
  State<OutsourcedRotiScreen> createState() => _OutsourcedRotiScreenState();
}

class _OutsourcedRotiScreenState extends State<OutsourcedRotiScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<OutsourcedRotiEntry> _filterEntries(List<OutsourcedRotiEntry> entries) {
    final now = DateTime.now();
    if (_tabController.index == 0) {
      return entries
          .where((e) => e.date.year == now.year && e.date.month == now.month && e.date.day == now.day)
          .toList();
    } else if (_tabController.index == 1) {
      final weekAgo = now.subtract(const Duration(days: 7));
      return entries.where((e) => e.date.isAfter(weekAgo)).toList();
    } else {
      return entries
          .where((e) => e.date.year == now.year && e.date.month == now.month)
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    final filtered = _filterEntries(provider.rotiEntries);

    final totalRotis = filtered.fold<int>(0, (s, e) => s + e.tokensFetched);
    final unpaidEntries = filtered.where((e) => !e.isPaid).toList();
    final unpaidTotal = unpaidEntries.fold<double>(0.0, (s, e) => s + e.totalPayable);

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        title: Text(
          AppStrings.rotiTitle(lang),
          style: AppFonts.title(context, color: Colors.white, weight: FontWeight.bold),
        ),
        backgroundColor: AppColors.primary,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: AppStrings.filterToday(lang)),
            Tab(text: AppStrings.filterWeek(lang)),
            Tab(text: AppStrings.filterMonth(lang)),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.rotiPayableTitle(lang),
                            style: AppFonts.title(context, weight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: unpaidTotal > 0 ? AppColors.negativeLight : AppColors.positiveLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            unpaidTotal > 0 ? AppStrings.unpaidLabel(lang) : AppStrings.clearedLabel(lang),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: unpaidTotal > 0 ? AppColors.negative : AppColors.positive,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatColumn(
                          label: AppStrings.rotisOrderedToday(lang),
                          value: AppStrings.rotisUnit(lang, totalRotis),
                          color: AppColors.primary,
                        ),
                        _StatColumn(
                          label: AppStrings.rotiPayableTitle(lang),
                          value: 'Rs. ${unpaidTotal.toStringAsFixed(0)}',
                          color: unpaidTotal > 0 ? AppColors.negative : AppColors.positive,
                        ),
                      ],
                    ),
                    if (unpaidTotal > 0) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.check_circle_rounded, size: 18),
                          label: Text(AppStrings.payVendorBtn(lang, unpaidTotal)),
                          onPressed: () async {
                            for (final e in unpaidEntries) {
                              await provider.markRotiPaid(e.id);
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(AppStrings.vendorPaidMsg(lang, unpaidTotal)),
                                  backgroundColor: AppColors.positive,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      AppStrings.noRotiRecords(lang),
                      style: AppFonts.body(context, color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, index) {
                      final item = filtered[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: item.isPaid ? AppColors.positiveLight : AppColors.negativeLight,
                            child: Icon(
                              item.isPaid ? Icons.check_rounded : Icons.schedule_rounded,
                              color: item.isPaid ? AppColors.positive : AppColors.negative,
                            ),
                          ),
                          title: Text(
                            '${AppStrings.rotisUnit(lang, item.tokensFetched)} (@ Rs. ${item.unitRate.toStringAsFixed(0)})',
                            style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 14),
                          ),
                          subtitle: Text(
                            '${BilingualTranslator.localize(item.vendorName, isUrdu: lang == AppLanguage.urdu)} • ${item.date.day}/${item.date.month}/${item.date.year}',
                            style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Rs. ${item.totalPayable.toStringAsFixed(0)}',
                                style: AppFonts.tabularFigures(
                                  fontSize: 15,
                                  weight: FontWeight.bold,
                                  color: item.isPaid ? AppColors.positive : AppColors.negative,
                                ),
                              ),
                              Text(
                                item.isPaid ? AppStrings.paidLabel(lang) : AppStrings.unpaidLabel(lang),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: item.isPaid ? AppColors.positive : AppColors.negative,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: AppFonts.tabularFigures(fontSize: 17, weight: FontWeight.bold, color: color)),
      ],
    );
  }
}
