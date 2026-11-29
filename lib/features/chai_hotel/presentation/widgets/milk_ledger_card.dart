import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';

/// Card showing Zero-Friction "Doodh In — Doodh Out" Ledger
class MilkLedgerCard extends StatelessWidget {
  const MilkLedgerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final latest = provider.latestMilkEntry;

    final inLiters = latest?.morningMilkInLiters ?? 0.0;
    final inCost = latest?.morningMilkCost ?? 0.0;
    final leftLiters = latest?.eveningMilkLeftLiters ?? 0.0;
    final consumedLiters = latest?.consumedLiters ?? 0.0;
    final actualCost = latest?.actualMilkCost ?? 0.0;
    final cups = latest?.estimatedCups ?? 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.emeraldPrimary.withAlpha(40)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              AppColors.emeraldContainer.withAlpha(20),
            ],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.water_drop, color: AppColors.emeraldPrimary, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'روزانہ دودھ کا کھاتہ (Zero-Friction Milk)',
                    style: AppFonts.urduTitle(fontSize: 16, weight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.jamaGreen.withAlpha(30),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'آج کا حساب',
                    style: AppFonts.urduBody(fontSize: 12, color: AppColors.jamaGreen),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'صبح: دودھ آیا',
                    value: inLiters > 0 ? '${inLiters.toStringAsFixed(1)} L' : '0 L',
                    subtext: inCost > 0 ? 'Rs. ${inCost.toStringAsFixed(0)}' : 'درج نہیں',
                    color: AppColors.emeraldPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricTile(
                    label: 'شام: دودھ بچا',
                    value: leftLiters > 0 ? '${leftLiters.toStringAsFixed(1)} L' : '0 L',
                    subtext: leftLiters > 0 ? 'بقیہ بیلنس' : 'پینڈنگ',
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricTile(
                    label: 'کل خرچ (Consumed)',
                    value: consumedLiters > 0 ? '${consumedLiters.toStringAsFixed(1)} L' : '0 L',
                    subtext: actualCost > 0 ? 'Rs. ${actualCost.toStringAsFixed(0)}' : 'Rs. 0',
                    color: AppColors.jamaGreen,
                  ),
                ),
              ],
            ),
            if (cups > 0) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.emeraldContainer.withAlpha(40),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.coffee, size: 16, color: AppColors.emeraldPrimary),
                    const SizedBox(width: 6),
                    Text(
                      'کل تخمینی چائے کپ بنے: $cups کپ | اصل لاگت: Rs. ${actualCost.toStringAsFixed(0)}',
                      style: AppFonts.urduBody(fontSize: 13, weight: FontWeight.w600, color: AppColors.emeraldPrimary),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emeraldPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(
                      'صبح کا دودھ درج کریں',
                      style: AppFonts.urduBody(fontSize: 13, color: Colors.white, weight: FontWeight.w600),
                    ),
                    onPressed: () => _showMorningMilkDialog(context, provider),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.emeraldPrimary,
                      side: const BorderSide(color: AppColors.emeraldPrimary),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.nightlight_round, size: 18),
                    label: Text(
                      'شام کا دودھ درج کریں',
                      style: AppFonts.urduBody(fontSize: 13, weight: FontWeight.w600),
                    ),
                    onPressed: latest != null
                        ? () => _showEveningMilkDialog(context, provider, latest.id)
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showMorningMilkDialog(BuildContext context, ChaiHotelProvider provider) {
    final litersController = TextEditingController(text: '40');
    final costController = TextEditingController(text: '9600');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('صبح: دودھ آیا درج کریں', style: AppFonts.urduTitle(fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: litersController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'کتنے لیٹر دودھ آیا؟ (Liters)',
                suffixText: 'L',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: costController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'کل رقم ادا کی / کھاتہ (PKR)',
                prefixText: 'Rs. ',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('منسوخ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldPrimary),
            onPressed: () {
              final liters = double.tryParse(litersController.text) ?? 0.0;
              final cost = double.tryParse(costController.text) ?? 0.0;
              if (liters > 0) {
                provider.recordMorningMilk(liters, cost);
                Navigator.pop(ctx);
              }
            },
            child: const Text('محفوظ کریں', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEveningMilkDialog(BuildContext context, ChaiHotelProvider provider, String entryId) {
    final leftoverController = TextEditingController(text: '4');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('شام: کتنا دودھ بچا؟', style: AppFonts.urduTitle(fontSize: 18)),
        content: TextField(
          controller: leftoverController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'بچا ہوا دودھ (Liters Left)',
            suffixText: 'L',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('منسوخ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.emeraldPrimary),
            onPressed: () {
              final left = double.tryParse(leftoverController.text) ?? 0.0;
              provider.recordEveningMilk(entryId, left);
              Navigator.pop(ctx);
            },
            child: const Text('محفوظ کریں', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String subtext;
  final Color color;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.subtext,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppFonts.urduBody(fontSize: 11, color: Colors.grey[700]), maxLines: 1),
          const SizedBox(height: 4),
          Text(value, style: AppFonts.tabularFigures(fontSize: 16, weight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(subtext, style: AppFonts.tabularFigures(fontSize: 11, color: Colors.grey[600]), maxLines: 1),
        ],
      ),
    );
  }
}
