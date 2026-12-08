import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/voice_input_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';
import '../screens/outsourced_roti_screen.dart';

/// Dynamic Outsourced Roti Vendor Card with Quick Log & 1-Tap Settlement
class OutsourcedRotiBanner extends StatelessWidget {
  const OutsourcedRotiBanner({super.key});

  void _showLogRotiDialog(BuildContext context, ChaiHotelProvider provider, AppLanguage lang) {
    final vendorController = TextEditingController();
    final countController = TextEditingController();
    final rateController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.rotiBatchBtn(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: vendorController,
              decoration: InputDecoration(
                labelText: AppStrings.vendorNameLabel(lang),
                hintText: AppStrings.vendorNameHint(lang),
                suffixIcon: VoiceMicSuffixButton(
                  controller: vendorController,
                  prompt: AppStrings.speakHintLabel(lang),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: countController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppStrings.rotiCountLabel(lang),
                hintText: AppStrings.rotiCountHint(lang),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: rateController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: AppStrings.rotiRateLabel(lang),
                hintText: AppStrings.rotiRateHint(lang),
                prefixText: 'Rs. ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final vendor = vendorController.text.trim();
              final count = int.tryParse(countController.text.trim()) ?? 0;
              final rate = double.tryParse(rateController.text.trim()) ?? 0.0;
              if (vendor.isEmpty || count <= 0 || rate <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
                );
                return;
              }
              await provider.recordRotiBatch(
                vendorName: vendor,
                tokensFetched: count,
                unitRate: rate,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    final unpaidPayable = provider.totalUnpaidRotiPayable;
    final totalRotis = provider.todayRotisFetched;
    final unpaidEntries = provider.rotiEntries.where((e) => !e.isPaid).toList();
    final isUnpaid = unpaidPayable > 0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OutsourcedRotiScreen()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isUnpaid ? AppColors.negativeLight : AppColors.positiveLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.bakery_dining_rounded,
                      color: isUnpaid ? AppColors.negative : AppColors.positive,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppStrings.rotiTitle(lang),
                      style: AppFonts.title(context, weight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isUnpaid ? AppColors.negativeLight : AppColors.positiveLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isUnpaid ? AppStrings.unpaidLabel(lang) : AppStrings.paidLabel(lang),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isUnpaid ? AppColors.negative : AppColors.positive,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                AppStrings.rotiSummaryLine(lang, totalRotis),
                style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 13),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.rotiPayableTitle(lang),
                            style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Rs. ${unpaidPayable.toStringAsFixed(0)}',
                            style: AppFonts.tabularFigures(
                              fontSize: 20,
                              weight: FontWeight.bold,
                              color: isUnpaid ? AppColors.negative : AppColors.positive,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const OutsourcedRotiScreen()),
                        );
                      },
                      child: Text(
                        AppStrings.viewDetails(lang),
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(AppStrings.rotiBatchBtn(lang)),
                      onPressed: () => _showLogRotiDialog(context, provider, lang),
                    ),
                  ),
                  if (isUnpaid && unpaidEntries.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                        label: Text(AppStrings.payVendorBtn(lang, unpaidPayable)),
                        onPressed: () async {
                          for (final entry in unpaidEntries) {
                            await provider.markRotiPaid(entry.id);
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(AppStrings.vendorPaidMsg(lang, unpaidPayable)),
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
            ],
          ),
        ),
      ),
    );
  }
}
