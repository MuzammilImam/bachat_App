import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';

/// Zero-Friction Milk Ledger Card (Dynamic Bilingual + Zero Pre-Filled Numbers)
class MilkLedgerCard extends StatelessWidget {
  const MilkLedgerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    final latest = provider.latestMilkEntry;

    final inLiters = latest?.morningMilkInLiters ?? 0.0;
    final inCost = latest?.morningMilkCost ?? 0.0;
    final leftLiters = latest?.eveningMilkLeftLiters ?? 0.0;
    final consumedLiters = latest?.consumedLiters ?? 0.0;
    final actualCost = latest?.actualMilkCost ?? 0.0;
    final cups = latest?.estimatedCups ?? 0;
    final ratePerLiter = inLiters > 0 ? (inCost / inLiters) : 0.0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.water_drop_rounded, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.milkTitle(lang),
                    style: AppFonts.title(context, weight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.positiveLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    AppStrings.milkTodayBadge(lang),
                    style: AppFonts.body(context, color: AppColors.positive).copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (ratePerLiter > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  AppStrings.autoRatePerLitreLabel(lang, ratePerLiter),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: AppStrings.milkInLabel(lang),
                    value: '${inLiters.toStringAsFixed(1)} L',
                    subtext: inCost > 0
                        ? 'Rs. ${inCost.toStringAsFixed(0)}'
                        : AppStrings.milkNotRecorded(lang),
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricTile(
                    label: AppStrings.milkLeftLabel(lang),
                    value: '${leftLiters.toStringAsFixed(1)} L',
                    subtext: leftLiters > 0
                        ? AppStrings.milkLeftLabel(lang)
                        : AppStrings.milkPending(lang),
                    color: AppColors.info,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricTile(
                    label: AppStrings.milkConsumedLabel(lang),
                    value: '${consumedLiters.toStringAsFixed(1)} L',
                    subtext: 'Rs. ${actualCost.toStringAsFixed(0)}',
                    color: AppColors.positive,
                  ),
                ),
              ],
            ),
            if (cups > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.coffee_rounded, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        AppStrings.milkEstimatedYield(lang, cups, actualCost),
                        style: AppFonts.body(context, color: AppColors.primary).copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                      AppStrings.addMorningMilkBtn(lang),
                      style: AppFonts.urduBody(fontSize: 13, color: Colors.white, weight: FontWeight.w600),
                    ),
                    onPressed: () => _showMorningMilkDialog(context, provider, lang),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.nightlight_round, size: 18),
                    label: Text(
                      AppStrings.addEveningMilkBtn(lang),
                      style: AppFonts.urduBody(fontSize: 13, color: AppColors.primary, weight: FontWeight.w600),
                    ),
                    onPressed: latest != null
                        ? () => _showEveningMilkDialog(context, provider, latest.id, lang)
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextButton.icon(
              key: const Key('milk_spoilage_btn'),
              onPressed: () => _showSpoilageDialog(context, provider, lang, ratePerLiter),
              icon: Icon(Icons.warning_amber_rounded, size: 17, color: AppColors.warmAmber),
              label: Text(
                AppStrings.milkSpoilageBtn(lang),
                style: TextStyle(color: AppColors.warmAmber, fontWeight: FontWeight.w600),
              ),
            ),
            const Divider(color: AppColors.surfaceBorder),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 4),
              shape: const Border(),
              collapsedShape: const Border(),
              title: Text(
                AppStrings.productionCheckToggle(lang),
                style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: [
                _buildThreeWayReconBanner(context, provider, lang),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSpoilageDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    AppLanguage lang,
    double ratePerLiter,
  ) {
    showDialog(
      context: context,
      builder: (_) => _MilkSpoilageDialog(
        provider: provider,
        lang: lang,
        ratePerLiter: ratePerLiter,
      ),
    );
  }

  void _showMorningMilkDialog(BuildContext context, ChaiHotelProvider provider, AppLanguage lang) {
    final litersController = TextEditingController();
    final costController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.morningMilkDialogTitle(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: litersController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              decoration: InputDecoration(
                labelText: AppStrings.milkLitresLabel(lang),
                hintText: AppStrings.milkLitresHint(lang),
                suffixText: 'L',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: costController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: AppStrings.milkCostLabel(lang),
                hintText: AppStrings.milkCostHint(lang),
                prefixText: 'Rs. ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel(lang)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final liters = double.tryParse(litersController.text.trim()) ?? 0.0;
              final cost = double.tryParse(costController.text.trim()) ?? 0.0;
              if (liters <= 0 || cost <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.invalidInputMsg(lang)),
                    backgroundColor: AppColors.negative,
                  ),
                );
                return;
              }
              await provider.recordMorningMilk(liters, cost);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.milkSavedMsg(lang)), backgroundColor: AppColors.positive),
                );
              }
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showEveningMilkDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    String entryId,
    AppLanguage lang,
  ) {
    final leftoverController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.eveningMilkDialogTitle(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
        content: TextField(
          controller: leftoverController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            labelText: AppStrings.leftoverMilkLabel(lang),
            hintText: AppStrings.milkLeftHint(lang),
            suffixText: 'L',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel(lang)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final left = double.tryParse(leftoverController.text.trim());
              final morningIn = provider.latestMilkEntry?.morningMilkInLiters ?? 0.0;
              if (left == null || left < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.invalidInputMsg(lang)),
                    backgroundColor: AppColors.negative,
                  ),
                );
                return;
              }
              if (morningIn > 0 && left > morningIn) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.milkLeftExceedsInMsg(lang)),
                    backgroundColor: AppColors.negative,
                  ),
                );
                return;
              }
              await provider.recordEveningMilk(entryId, left);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.milkSavedMsg(lang)), backgroundColor: AppColors.positive),
                );
              }
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  Widget _buildThreeWayReconBanner(
    BuildContext context,
    ChaiHotelProvider provider,
    AppLanguage lang,
  ) {
    final recon = provider.threeWayReconciliation;
    final yieldCups = recon['milkYieldCups'] ?? 0;
    final counterCups = recon['counterCupsPoured'] ?? 0;
    final billedCups = recon['billedTeaCups'] ?? 0;
    final gap = recon['unbilledGap'] ?? 0;
    final hasGap = gap > 3;

    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: hasGap ? AppColors.warmAmberLight.withAlpha(150) : AppColors.surfaceBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasGap ? AppColors.warmAmber : AppColors.surfaceBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.threeWayReconTitle(lang),
                      style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 13),
                    ),
                    Text(
                      AppStrings.threeWayReconSub(lang),
                      style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _showCounterTallyDialog(context, provider, counterCups, lang),
                child: Text(AppStrings.updateCounterTally(lang), style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _ReconPill(label: AppStrings.milkYieldCupsLabel(lang), value: '$yieldCups'),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ReconPill(label: AppStrings.counterCupsInputLabel(lang), value: '$counterCups'),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _ReconPill(label: AppStrings.billedTeaCupsLabel(lang), value: '$billedCups'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            hasGap
                ? AppStrings.unbilledShortageLabel(lang, gap)
                : AppStrings.reconMatchBadge(lang),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: hasGap ? AppColors.negative : AppColors.positive,
            ),
          ),
        ],
      ),
    );
  }

  void _showCounterTallyDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    int current,
    AppLanguage lang,
  ) {
    final ctrl = TextEditingController(text: current > 0 ? '$current' : '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.threeWayReconTitle(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: AppStrings.counterCupsInputLabel(lang)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final count = int.tryParse(ctrl.text.trim()) ?? 0;
              await provider.setCounterCupsPoured(count);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }
}

class _ReconPill extends StatelessWidget {
  final String label;
  final String value;
  const _ReconPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        children: [
          Text(value, style: AppFonts.tabularFigures(fontSize: 14, weight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textSecondary), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppFonts.tabularFigures(fontSize: 16, weight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            style: AppFonts.tabularFigures(fontSize: 11, color: AppColors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _MilkSpoilageDialog extends StatefulWidget {
  final ChaiHotelProvider provider;
  final AppLanguage lang;
  final double ratePerLiter;

  const _MilkSpoilageDialog({
    required this.provider,
    required this.lang,
    required this.ratePerLiter,
  });

  @override
  State<_MilkSpoilageDialog> createState() => _MilkSpoilageDialogState();
}

class _MilkSpoilageDialogState extends State<_MilkSpoilageDialog> {
  final _litersCtrl = TextEditingController();
  final _fallbackLossCtrl = TextEditingController();

  @override
  void dispose() {
    _litersCtrl.dispose();
    _fallbackLossCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final spoiled = double.tryParse(_litersCtrl.text.trim()) ?? 0.0;
    final hasAutoRate = widget.ratePerLiter > 0;
    final autoLoss = spoiled * widget.ratePerLiter;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(AppStrings.milkSpoilageTitle(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('milk_spoilage_liters_input'),
            controller: _litersCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: AppStrings.milkSpoilageLitresLabel(lang),
              suffixText: 'L',
            ),
          ),
          const SizedBox(height: 10),
          if (hasAutoRate)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warmAmberLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                AppStrings.autoCalculatedLossLabel(lang, widget.ratePerLiter, autoLoss),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.warmAmber),
              ),
            )
          else
            TextField(
              key: const Key('milk_spoilage_manual_loss_input'),
              controller: _fallbackLossCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppStrings.amountLabel(lang),
                hintText: AppStrings.priceHint(lang),
                prefixText: 'Rs. ',
              ),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.cancel(lang))),
        ElevatedButton(
          key: const Key('milk_spoilage_save_btn'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.warmAmber, foregroundColor: Colors.white),
          onPressed: () async {
            final qty = double.tryParse(_litersCtrl.text.trim()) ?? 0.0;
            if (qty <= 0) return;
            final manual = hasAutoRate ? null : double.tryParse(_fallbackLossCtrl.text.trim());
            final messenger = ScaffoldMessenger.of(context);
            await widget.provider.recordMilkSpoilage(
              spoiledLiters: qty,
              expenseTitle: AppStrings.milkSpoilageBtn(lang),
              explicitLossAmount: manual,
            );
            if (!context.mounted) return;
            Navigator.pop(context);
            messenger.showSnackBar(
              SnackBar(content: Text(AppStrings.milkSpoilageSavedMsg(lang)), backgroundColor: AppColors.warmAmber),
            );
          },
          child: Text(AppStrings.save(lang)),
        ),
      ],
    );
  }
}
