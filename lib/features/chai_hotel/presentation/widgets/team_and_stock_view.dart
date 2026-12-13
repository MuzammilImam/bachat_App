import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/services/voice_input_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';
import '../chai_hotel_strings.dart';

/// Team (Attendance + Peshgi + Settlement), Stock (Low-Stock, Buy List, Inflation, Audit) & Equipment View
class TeamAndStockView extends StatelessWidget {
  const TeamAndStockView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;
    final isUrdu = langProvider.isUrdu;

    final inflationMap = provider.latestPriceHistoryByMaterial;
    final lowStockCount = provider.lowStockMaterials.length;

    // Detect highest recent inflation & beverage margin erosion warning (§5.5)
    final erosionReport = provider.analyzeInflation(isUrdu: isUrdu);
    RawMaterialEntry? topInflatedMat;
    double topInflationPct = 0.0;
    for (final mat in provider.rawMaterials) {
      final hist = inflationMap[mat.id];
      if (hist != null && hist.inflationDeltaPct > topInflationPct) {
        topInflationPct = hist.inflationDeltaPct;
        topInflatedMat = mat;
      }
    }

    return SingleChildScrollView(
      physics: AdaptivePlatform.scrollPhysics(context),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (topInflatedMat != null && topInflationPct > 0) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warmAmberLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.warmAmber),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.trending_up_rounded, color: AppColors.warmAmber),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.inflationAlertBanner(
                            lang,
                            isUrdu ? topInflatedMat.urduName : topInflatedMat.name,
                            topInflationPct,
                          ),
                          style: AppFonts.body(context, color: AppColors.textPrimary).copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (erosionReport.hasErosionAlert) ...[
                          const SizedBox(height: 4),
                          Text(
                            ChaiHotelStrings.marginErosionWarning(
                              lang,
                              itemName: isUrdu
                                  ? erosionReport.erodedBeverage!.urduName
                                  : erosionReport.erodedBeverage!.name,
                              oldMarginPct: erosionReport.oldMarginPct,
                              newMarginPct: erosionReport.newMarginPct,
                              suggestedPrice: erosionReport.suggestedSellingPrice,
                              wfiPct: erosionReport.weightedInflationIndexPct,
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.negative,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 1. Staff, Half-Day/Leave Attendance, Peshgi & Confirm Settlement
          _SectionCard(
            icon: AdaptiveIcons.teamStockActive(context),
            title: AppStrings.staffSectionTitle(lang),
            actionLabel: AppStrings.addStaffBtn(lang),
            onAction: () => _showAddStaffDialog(context, provider, lang),
            child: provider.staff.isEmpty
                ? _EmptyLine(text: AppStrings.noStaffYet(lang))
                : Column(
                    children: provider.staff.map((member) {
                      return Container(
                        margin: const EdgeInsets.only(top: 10),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    BilingualTranslator.localize(member.name, isUrdu: isUrdu),
                                    style: AppFonts.title(context, weight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  'Rs. ${member.wageRate.toStringAsFixed(0)}',
                                  style: AppFonts.tabularFigures(
                                    fontSize: 13,
                                    weight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _MiniBtn(
                                  label: AppStrings.presentBtn(lang),
                                  color: AppColors.positive,
                                  onTap: () => _markAttendance(context, provider, member, 'present', lang),
                                ),
                                _MiniBtn(
                                  label: AppStrings.halfDayBtn(lang),
                                  color: AppColors.info,
                                  onTap: () => _markAttendance(context, provider, member, 'half_day', lang),
                                ),
                                _MiniBtn(
                                  label: AppStrings.leaveBtn(lang),
                                  color: AppColors.primaryVibrant,
                                  onTap: () => _markAttendance(context, provider, member, 'paid_leave', lang),
                                ),
                                _MiniBtn(
                                  label: AppStrings.absentBtn(lang),
                                  color: AppColors.textSecondary,
                                  onTap: () => _markAttendance(context, provider, member, 'absent', lang),
                                ),
                                _MiniBtn(
                                  label: AppStrings.peshgiBtn(lang),
                                  color: AppColors.warmAmber,
                                  onTap: () => _showPeshgiDialog(context, provider, member, lang),
                                ),
                                _MiniBtn(
                                  label: AppStrings.settlementBtn(lang),
                                  color: AppColors.primary,
                                  onTap: () => _showSettlementDialog(context, provider, member, lang),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),

          const SizedBox(height: 16),

          // 2. Kitchen Raw Stock, Low-Stock Warnings, Smart Buy List, Restock, Audit & Price History
          _SectionCard(
            icon: Icons.inventory_2_rounded,
            title: AppStrings.stockSectionTitle(lang),
            actionLabel: AppStrings.addStockBtn(lang),
            onAction: () => _showAddStockDialog(context, provider, lang),
            secondaryActionLabel: lowStockCount > 0
                ? '${AppStrings.smartBuyListBtn(lang)} ($lowStockCount)'
                : AppStrings.smartBuyListBtn(lang),
            onSecondaryAction: () => _showSmartBuySheet(context, provider, lang, isUrdu),
            tertiaryActionLabel: AppStrings.priceHistoryBtn(lang),
            onTertiaryAction: () => _showPriceHistorySheet(context, provider, lang, isUrdu),
            child: provider.rawMaterials.isEmpty
                ? _EmptyLine(text: AppStrings.noStockYet(lang))
                : Column(
                    children: provider.rawMaterials.map((mat) {
                      final matTitle = BilingualTranslator.display(
                        en: mat.name,
                        ur: mat.urduName,
                        isUrdu: isUrdu,
                      );
                      final isLow = mat.currentStock <= mat.minThreshold;
                      final inf = inflationMap[mat.id]?.inflationDeltaPct ?? 0.0;
                      return Container(
                        margin: const EdgeInsets.only(top: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isLow ? AppColors.negative.withAlpha(90) : AppColors.surfaceBorder,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    matTitle,
                                    style: AppFonts.title(context, weight: FontWeight.w600).copyWith(fontSize: 15),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isLow)
                                  Container(
                                    margin: const EdgeInsets.only(left: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.negativeLight,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      AppStrings.lowStockBadge(lang),
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.negative),
                                    ),
                                  ),
                                if (inf > 0)
                                  Container(
                                    margin: const EdgeInsets.only(left: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.warmAmberLight,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      AppStrings.inflationBadge(lang, inf),
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.warmAmber),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${mat.currentStock.toStringAsFixed(1)} ${mat.unit} • Rs. ${mat.latestPurchasePrice.toStringAsFixed(0)}/${mat.unit}',
                              style: AppFonts.body(context).copyWith(fontSize: 12),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => _showRestockDialog(context, provider, mat, lang, isUrdu),
                                    child: Text(AppStrings.buyStockBtn(lang)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                    ),
                                    onPressed: () => _showAuditDialog(context, provider, mat, lang, isUrdu),
                                    child: Text(AppStrings.auditStockBtn(lang)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),

          const SizedBox(height: 16),

          // 3. Equipment & Breakage
          _SectionCard(
            icon: Icons.kitchen_rounded,
            title: AppStrings.assetsSectionTitle(lang),
            actionLabel: AppStrings.addAssetBtn(lang),
            onAction: () => _showAddAssetDialog(context, provider, lang),
            child: provider.fixedAssets.isEmpty
                ? _EmptyLine(text: AppStrings.noAssetsYet(lang))
                : Column(
                    children: provider.fixedAssets.map((asset) {
                      final assetTitle = BilingualTranslator.display(
                        en: asset.name,
                        ur: asset.urduName,
                        isUrdu: isUrdu,
                      );
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(assetTitle, style: AppFonts.title(context, weight: FontWeight.w600).copyWith(fontSize: 15)),
                        subtitle: Text(
                          '${asset.quantity} • Rs. ${asset.purchaseCost.toStringAsFixed(0)}',
                          style: AppFonts.body(context).copyWith(fontSize: 12),
                        ),
                        trailing: TextButton(
                          onPressed: () => _showBreakageDialog(context, provider, asset, lang),
                          child: Text(
                            AppStrings.logBreakageBtn(lang),
                            style: const TextStyle(color: AppColors.negative),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _markAttendance(
    BuildContext context,
    ChaiHotelProvider provider,
    HotelStaffEntry member,
    String status,
    AppLanguage lang,
  ) async {
    await provider.recordStaffAttendance(staffId: member.id, status: status);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.attendanceMarkedMsg(lang, member.name)),
          backgroundColor: AppColors.positive,
        ),
      );
    }
  }

  void _showAddStaffDialog(BuildContext context, ChaiHotelProvider provider, AppLanguage lang) {
    final nameCtrl = TextEditingController();
    final wageCtrl = TextEditingController();
    String role = 'karigar';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(AppStrings.addStaffBtn(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: AppStrings.staffNameLabel(lang),
                  hintText: AppStrings.staffNameHint(lang),
                  suffixIcon: VoiceMicSuffixButton(
                    controller: nameCtrl,
                    prompt: AppStrings.speakHintLabel(lang),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: role,
                decoration: InputDecoration(labelText: AppStrings.staffRoleLabel(lang)),
                items: [
                  DropdownMenuItem(value: 'karigar', child: Text(AppStrings.staffRoleKarigar(lang))),
                  DropdownMenuItem(value: 'helper', child: Text(AppStrings.staffRoleHelper(lang))),
                  DropdownMenuItem(value: 'cook', child: Text(AppStrings.staffRoleCook(lang))),
                ],
                onChanged: (v) {
                  if (v != null) setModalState(() => role = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: wageCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppStrings.dailyWageLabel(lang),
                  hintText: AppStrings.priceHint(lang),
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
                final name = nameCtrl.text.trim();
                final wage = double.tryParse(wageCtrl.text.trim()) ?? 0.0;
                if (name.isEmpty || wage <= 0) return;
                await provider.addStaffMember(name: name, role: role, wageRate: wage);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(AppStrings.save(lang)),
            ),
          ],
        ),
      ),
    );
  }

  void _showPeshgiDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    HotelStaffEntry member,
    AppLanguage lang,
  ) {
    final amountCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${AppStrings.peshgiDialogTitle(lang)} (${member.name})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(labelText: AppStrings.amountLabel(lang), prefixText: 'Rs. '),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(labelText: AppStrings.peshgiReasonLabel(lang)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.warmAmber, foregroundColor: Colors.white),
            onPressed: () async {
              final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
              if (amt <= 0) return;
              await provider.recordStaffAdvance(
                staffId: member.id,
                amount: amt,
                reason: reasonCtrl.text.trim().isNotEmpty ? reasonCtrl.text.trim() : null,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.peshgiSavedMsg(lang)), backgroundColor: AppColors.warmAmber),
                );
              }
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  Future<void> _showSettlementDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    HotelStaffEntry member,
    AppLanguage lang,
  ) async {
    final data = await provider.getStaffSettlement(member.id);
    if (!context.mounted) return;
    final net = data['netPayout'] ?? 0.0;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${AppStrings.salarySummaryTitle(lang)} • ${member.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SummaryRow(label: AppStrings.daysWorkedLabel(lang), value: (data['totalDays'] ?? 0).toStringAsFixed(1)),
            _SummaryRow(label: AppStrings.grossEarnedLabel(lang), value: 'Rs. ${(data['grossEarned'] ?? 0).toStringAsFixed(0)}'),
            _SummaryRow(label: AppStrings.advanceDeductedLabel(lang), value: '- Rs. ${(data['totalPeshgi'] ?? 0).toStringAsFixed(0)}'),
            const Divider(),
            _SummaryRow(
              label: AppStrings.netPayableLabel(lang),
              value: 'Rs. ${net.toStringAsFixed(0)}',
              highlight: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.close(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final paid = await provider.settleAndClearStaffSalary(
                staffId: member.id,
                staffName: member.name,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.salaryPaidMsg(lang, member.name, paid)),
                    backgroundColor: AppColors.positive,
                  ),
                );
              }
            },
            child: Text(AppStrings.confirmPayoutBtn(lang)),
          ),
        ],
      ),
    );
  }

  void _showAddStockDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    AppLanguage lang,
  ) {
    final nameCtrl = TextEditingController();
    final unitCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final minCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.addStockBtn(lang)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: AppStrings.materialNameLabel(lang),
                  hintText: AppStrings.materialNameHint(lang),
                  suffixIcon: VoiceMicSuffixButton(
                    controller: nameCtrl,
                    prompt: AppStrings.speakHintLabel(lang),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: unitCtrl,
                decoration: InputDecoration(
                  labelText: AppStrings.unitLabel(lang),
                  hintText: 'kg',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: qtyCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: AppStrings.currentQtyLabel(lang)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: minCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: AppStrings.minThresholdLabel(lang)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: priceCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: AppStrings.unitPriceLabel(lang), prefixText: 'Rs. '),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final unit = unitCtrl.text.trim().isNotEmpty ? unitCtrl.text.trim() : 'kg';
              final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0.0;
              final minLevel = double.tryParse(minCtrl.text.trim()) ?? 2.0;
              final price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
              if (name.isEmpty || qty < 0) return;
              await provider.addRawMaterial(
                name: BilingualTranslator.toEnglish(name),
                urduName: BilingualTranslator.toUrdu(name),
                unit: unit,
                currentStock: qty,
                pricePerUnit: price,
                minThreshold: minLevel,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showRestockDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    RawMaterialEntry mat,
    AppLanguage lang,
    bool isUrdu,
  ) {
    final qtyCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${AppStrings.restockDialogTitle(lang)} • ${isUrdu ? mat.urduName : mat.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              decoration: InputDecoration(labelText: AppStrings.qtyBoughtLabel(lang), suffixText: mat.unit),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: AppStrings.unitPriceLabel(lang), prefixText: 'Rs. '),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final qty = double.tryParse(qtyCtrl.text.trim()) ?? 0.0;
              final price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
              if (qty <= 0 || price <= 0) return;
              final inflation = await provider.recordMaterialPurchase(
                materialId: mat.id,
                quantityBought: qty,
                pricePerUnit: price,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted && inflation > 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.inflationAlertBanner(lang, isUrdu ? mat.urduName : mat.name, inflation)),
                    backgroundColor: AppColors.warmAmber,
                  ),
                );
              }
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showSmartBuySheet(
    BuildContext context,
    ChaiHotelProvider provider,
    AppLanguage lang,
    bool isUrdu,
  ) {
    final suggestions = provider.smartBuyList;
    final totalCash = suggestions.fold<double>(0.0, (s, e) => s + e.estimatedCash);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.smartBuyListBtn(lang), style: AppFonts.headline(context).copyWith(fontSize: 19)),
                if (totalCash > 0)
                  Text(
                    '${AppStrings.estCashRequired(lang)}: Rs. ${totalCash.toStringAsFixed(0)}',
                    style: AppFonts.tabularFigures(fontSize: 13, weight: FontWeight.bold, color: AppColors.primary),
                  ),
              ],
            ),
            const Divider(color: AppColors.surfaceBorder),
            if (suggestions.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(AppStrings.smartBuyEmpty(lang), textAlign: TextAlign.center),
              )
            else
              ...suggestions.map((item) {
                final name = isUrdu ? item.material.urduName : item.material.name;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(name, style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 14)),
                  subtitle: Text(
                    '${AppStrings.suggestedBuyLabel(lang)}: ${item.suggestedQty.toStringAsFixed(1)} ${item.material.unit}',
                  ),
                  trailing: Text(
                    'Rs. ${item.estimatedCash.toStringAsFixed(0)}',
                    style: AppFonts.tabularFigures(fontSize: 14, weight: FontWeight.bold, color: AppColors.negative),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  void _showAuditDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    RawMaterialEntry mat,
    AppLanguage lang,
    bool isUrdu,
  ) {
    final actualCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${AppStrings.auditDialogTitle(lang)} • ${isUrdu ? mat.urduName : mat.name}'),
        content: TextField(
          controller: actualCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: InputDecoration(
            labelText: AppStrings.actualCountLabel(lang),
            suffixText: mat.unit,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final actual = double.tryParse(actualCtrl.text.trim());
              if (actual == null || actual < 0) return;
              final log = await provider.auditStock(
                materialId: mat.id,
                actualPhysicalCount: actual,
                auditedBy: 'Owner',
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted && log != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.auditSavedMsg(lang, log.varianceQuantity)),
                    backgroundColor: log.varianceQuantity < 0 ? AppColors.warmAmber : AppColors.positive,
                  ),
                );
              }
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showAddAssetDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    AppLanguage lang,
  ) {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final costCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.addAssetBtn(lang)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: AppStrings.materialNameLabel(lang),
                suffixIcon: VoiceMicSuffixButton(
                  controller: nameCtrl,
                  prompt: AppStrings.speakHintLabel(lang),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: AppStrings.currentQtyLabel(lang)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: costCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: AppStrings.amountLabel(lang), prefixText: 'Rs. '),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
              final cost = double.tryParse(costCtrl.text.trim()) ?? 0.0;
              if (name.isEmpty || qty <= 0) return;
              await provider.addFixedAsset(
                name: BilingualTranslator.toEnglish(name),
                urduName: BilingualTranslator.toUrdu(name),
                category: 'crockery_utensils',
                quantity: qty,
                purchaseCost: cost,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showBreakageDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    HotelFixedAssetEntry asset,
    AppLanguage lang,
  ) {
    final countCtrl = TextEditingController();
    final costCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${AppStrings.logBreakageBtn(lang)} • ${asset.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: countCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: AppStrings.currentQtyLabel(lang)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: costCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: AppStrings.amountLabel(lang), prefixText: 'Rs. '),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.negative, foregroundColor: Colors.white),
            onPressed: () async {
              final count = int.tryParse(countCtrl.text.trim()) ?? 0;
              final cost = double.tryParse(costCtrl.text.trim()) ?? 0.0;
              if (count <= 0 && cost <= 0) return;
              await provider.recordAssetDamage(
                assetId: asset.id,
                lossType: 'breakage_toot_phoot',
                damagedCount: count,
                expenseAmount: cost,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showPriceHistorySheet(
    BuildContext context,
    ChaiHotelProvider provider,
    AppLanguage lang,
    bool isUrdu,
  ) {
    final matById = {for (final m in provider.rawMaterials) m.id: m};
    final entries = provider.priceHistory;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxHeight: 460),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.timeline_rounded, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(AppStrings.priceHistoryTitle(lang), style: AppFonts.headline(context).copyWith(fontSize: 18)),
              ],
            ),
            const Divider(color: AppColors.surfaceBorder),
            Expanded(
              child: entries.isEmpty
                  ? Center(child: Text(AppStrings.noPriceHistory(lang)))
                  : ListView.separated(
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => const Divider(color: AppColors.surfaceBorder),
                      itemBuilder: (c, i) {
                        final item = entries[i];
                        final mat = matById[item.materialId];
                        final matTitle = mat == null ? item.materialId : (isUrdu ? mat.urduName : mat.name);
                        final dateStr = item.purchaseDate.toIso8601String().substring(0, 10);
                        final win = mat == null ? null : provider.inflationWindowFor(mat);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(matTitle, style: AppFonts.title(context, weight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$dateStr • ${item.quantityBought.toStringAsFixed(1)} ${mat?.unit ?? ''}'),
                              if (win != null && (win.delta15DaysPct != 0 || win.delta30DaysPct != 0 || win.delta90DaysPct != 0))
                                Text(
                                  ChaiHotelStrings.windowInflationSummary(
                                    lang,
                                    d15: win.delta15DaysPct,
                                    d30: win.delta30DaysPct,
                                    d90: win.delta90DaysPct,
                                  ),
                                  style: TextStyle(fontSize: 10, color: AppColors.warmAmber, fontWeight: FontWeight.w600),
                                ),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Rs. ${item.pricePerUnit.toStringAsFixed(0)}',
                                style: AppFonts.tabularFigures(fontSize: 14, weight: FontWeight.bold, color: AppColors.primary),
                              ),
                              if (item.inflationDeltaPct != 0)
                                Text(
                                  '${item.inflationDeltaPct > 0 ? '+' : ''}${item.inflationDeltaPct.toStringAsFixed(1)}%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: item.inflationDeltaPct > 0 ? AppColors.negative : AppColors.positive,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String actionLabel;
  final VoidCallback onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final String? tertiaryActionLabel;
  final VoidCallback? onTertiaryAction;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.tertiaryActionLabel,
    this.onTertiaryAction,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title, style: AppFonts.title(context, weight: FontWeight.bold)),
                ),
                TextButton.icon(
                  onPressed: onAction,
                  icon: Icon(AdaptiveIcons.add(context), size: 17),
                  label: Text(actionLabel),
                ),
              ],
            ),
            if ((secondaryActionLabel != null && onSecondaryAction != null) ||
                (tertiaryActionLabel != null && onTertiaryAction != null))
              Wrap(
                spacing: 6,
                children: [
                  if (secondaryActionLabel != null && onSecondaryAction != null)
                    TextButton.icon(
                      onPressed: onSecondaryAction,
                      icon: Icon(Icons.shopping_bag_outlined, size: 17, color: AppColors.warmAmber),
                      label: Text(
                        secondaryActionLabel!,
                        style: TextStyle(color: AppColors.warmAmber, fontWeight: FontWeight.bold),
                      ),
                    ),
                  if (tertiaryActionLabel != null && onTertiaryAction != null)
                    TextButton.icon(
                      onPressed: onTertiaryAction,
                      icon: Icon(Icons.timeline_rounded, size: 17, color: AppColors.primary),
                      label: Text(
                        tertiaryActionLabel!,
                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            const Divider(color: AppColors.surfaceBorder),
            child,
          ],
        ),
      ),
    );
  }
}

class _EmptyLine extends StatelessWidget {
  final String text;
  const _EmptyLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 13),
      ),
    );
  }
}

class _MiniBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MiniBtn({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withAlpha(22),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withAlpha(70)),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: highlight ? AppColors.positive : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
