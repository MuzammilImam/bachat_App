import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/services/voice_input_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';
import '../chai_hotel_strings.dart';
import 'ingredient_unit_helper.dart';

/// Milk-Style Dynamic Daily Kitchen Ingredients Calculator for Milk & Roti Tab:
/// - Owner creates custom categories (e.g. Paratha, Omelette, Pakora) to calculate & group expenses
/// - Every ingredient uses the exact same workflow as Milk:
///   1) Brought In (Qty + Total Price -> Rate/Unit)
///   2) Evening Leftover (Consumed = Morning In - Left -> Auto Consumed Cost)
///   3) Spoiled / Damaged Qty -> Live Auto-Calculated Loss from Rate/Unit
class DailyIngredientsCard extends StatefulWidget {
  const DailyIngredientsCard({super.key});

  @override
  State<DailyIngredientsCard> createState() => _DailyIngredientsCardState();
}

class _DailyIngredientsCardState extends State<DailyIngredientsCard> {
  String _selectedCatId = 'all';

  Future<void> _showAddCategoryDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    AppLanguage lang,
  ) async {
    final created = await showDialog<IngredientCategoryMeta>(
      context: context,
      builder: (_) => _AddIngredientCategoryDialog(provider: provider, lang: lang),
    );
    if (created != null && mounted) {
      setState(() => _selectedCatId = created.id);
    }
  }

  Future<void> _confirmDeleteCategory(
    BuildContext context,
    ChaiHotelProvider provider,
    IngredientCategoryMeta cat,
    String catTitle,
    AppLanguage lang,
  ) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(ChaiHotelStrings.confirmDeleteCategoryTitle(lang)),
            content: Text(ChaiHotelStrings.confirmDeleteCategoryBody(lang, catTitle)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.cancel(lang))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.negative, foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(ChaiHotelStrings.deleteIngredientBtn(lang).split(' ').first),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    await provider.deleteIngredientCategory(cat.id);
    if (mounted && _selectedCatId == cat.id) {
      setState(() => _selectedCatId = 'all');
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ChaiHotelStrings.categoryDeletedPreservedMsg(lang, catTitle)),
          backgroundColor: AppColors.warmAmber,
        ),
      );
    }
  }

  Future<void> _confirmArchiveIngredient(
    BuildContext context,
    ChaiHotelProvider provider,
    RawMaterialEntry mat,
    String title,
    AppLanguage lang,
  ) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(ChaiHotelStrings.confirmDeleteIngredientTitle(lang)),
            content: Text(ChaiHotelStrings.confirmDeleteIngredientBody(lang, title)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppStrings.cancel(lang))),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.negative, foregroundColor: Colors.white),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(ChaiHotelStrings.deleteIngredientBtn(lang)),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    await provider.archiveRawMaterial(mat.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ChaiHotelStrings.ingredientArchivedMsg(lang, title)),
          backgroundColor: AppColors.warmAmber,
        ),
      );
    }
  }

  void _showArchivedIngredientsSheet(
    BuildContext context,
    ChaiHotelProvider provider,
    AppLanguage lang,
    bool isUrdu,
  ) {
    final archived = provider.archivedRawMaterials;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ChaiHotelStrings.archivedHistoryBtn(lang, archived.length),
              style: AppFonts.headline(context).copyWith(fontSize: 18),
            ),
            const Divider(),
            if (archived.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(AppStrings.ingredientNoItemsYet(lang), textAlign: TextAlign.center),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: archived.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (_, idx) {
                    final mat = archived[idx];
                    final name = BilingualTranslator.display(en: mat.name, ur: mat.urduName, isUrdu: isUrdu);
                    final rec = provider.dailyRecordForMaterial(mat);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(name, style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 14)),
                      subtitle: Text(
                        '${mat.unit} • Rs. ${mat.latestPurchasePrice.toStringAsFixed(0)}/${mat.unit}'
                        '${rec.morningInCost > 0 ? ' • Today In: Rs. ${rec.morningInCost.toStringAsFixed(0)}' : ''}',
                      ),
                      trailing: TextButton(
                        key: Key('restore_archived_${mat.id}'),
                        onPressed: () async {
                          await provider.restoreRawMaterial(mat.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(ChaiHotelStrings.restoredMsg(lang, name)),
                                backgroundColor: AppColors.positive,
                              ),
                            );
                          }
                        },
                        child: Text(ChaiHotelStrings.restoreBtn(lang)),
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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;
    final isUrdu = langProvider.isUrdu;

    final categories = provider.ingredientCategories;
    final activeCatId = (_selectedCatId == 'all' || categories.any((c) => c.id == _selectedCatId))
        ? _selectedCatId
        : 'all';
    final catById = {for (final c in categories) c.id: c};
    final catExpenses = provider.todayIngredientExpenseByCategory;
    final totalAllExpense = catExpenses.values.fold<double>(0.0, (s, v) => s + v);

    final filteredMaterials = activeCatId == 'all'
        ? provider.rawMaterials
        : provider.rawMaterials
            .where((m) => provider.categoryIdForMaterial(m.id) == activeCatId)
            .toList();

    final summary = provider.getCategoryDailySummary(activeCatId);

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
                    color: AppColors.warmAmberLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.kitchen_rounded, color: AppColors.warmAmber, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.dailyIngredientsTitle(lang),
                        style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 15),
                      ),
                      Text(
                        AppStrings.dailyIngredientsSub(lang),
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  key: const Key('daily_ingredient_add_btn'),
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => _AddDailyIngredientDialog(
                      lang: lang,
                      initialCategoryId: _selectedCatId == 'all' ? 'paratha' : _selectedCatId,
                    ),
                  ),
                  icon: Icon(AdaptiveIcons.add(context), size: 17),
                  label: Text(
                    AppStrings.addIngredientBtn(lang),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ChoiceChip(
                  key: const Key('ing_cat_chip_all'),
                  label: Text(
                    totalAllExpense > 0
                        ? '${AppStrings.catAllIngredients(lang)} (Rs. ${totalAllExpense.toStringAsFixed(0)})'
                        : AppStrings.catAllIngredients(lang),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _selectedCatId == 'all' ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  selected: _selectedCatId == 'all',
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surfaceBackground,
                  onSelected: (_) => setState(() => _selectedCatId = 'all'),
                ),
                ...categories.map((cat) {
                  final catTitle = BilingualTranslator.display(
                    en: cat.name,
                    ur: cat.urduName,
                    isUrdu: isUrdu,
                  );
                  final catCost = catExpenses[cat.id] ?? 0.0;
                  final isSel = activeCatId == cat.id;
                  return InputChip(
                    key: Key('ing_cat_chip_${cat.id}'),
                    label: Text(
                      catCost > 0 ? '$catTitle (Rs. ${catCost.toStringAsFixed(0)})' : catTitle,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSel ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    selected: isSel,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surfaceBackground,
                    showCheckmark: false,
                    deleteIcon: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: isSel ? Colors.white : AppColors.textSecondary,
                    ),
                    onDeleted: cat.isCustom
                        ? () => _confirmDeleteCategory(context, provider, cat, catTitle, lang)
                        : null,
                    onSelected: (_) => setState(() => _selectedCatId = cat.id),
                  );
                }),
                ActionChip(
                  key: const Key('daily_ingredient_add_cat_btn'),
                  backgroundColor: AppColors.primaryLight,
                  label: Text(
                    AppStrings.addCategoryBtn(lang),
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  onPressed: () => _showAddCategoryDialog(context, provider, lang),
                ),
                if (provider.archivedRawMaterials.isNotEmpty)
                  ActionChip(
                    key: const Key('daily_ingredient_archived_btn'),
                    backgroundColor: AppColors.warmAmberLight,
                    label: Text(
                      ChaiHotelStrings.archivedHistoryBtn(lang, provider.archivedRawMaterials.length),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.warmAmber),
                    ),
                    onPressed: () => _showArchivedIngredientsSheet(context, provider, lang, isUrdu),
                  ),
              ],
            ),
            if (filteredMaterials.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                AppStrings.ingCategorySummaryTitle(lang),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _IngSummaryTile(
                      label: AppStrings.ingBroughtLabel(lang),
                      value: 'Rs. ${(summary['morningInCost'] ?? 0.0).toStringAsFixed(0)}',
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _IngSummaryTile(
                      label: AppStrings.ingLeftLabel(lang),
                      value: 'Rs. ${(summary['leftValue'] ?? 0.0).toStringAsFixed(0)}',
                      color: AppColors.info,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _IngSummaryTile(
                      label: AppStrings.ingConsumedLabelShort(lang),
                      value: 'Rs. ${(summary['consumedCost'] ?? 0.0).toStringAsFixed(0)}',
                      color: AppColors.positive,
                    ),
                  ),
                ],
              ),
            ],
            if (filteredMaterials.isEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Text(
                  AppStrings.ingredientNoItemsYet(lang),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
            ] else ...[
              const SizedBox(height: 10),
              ...filteredMaterials.map((mat) {
                final title = BilingualTranslator.display(
                  en: mat.name,
                  ur: mat.urduName,
                  isUrdu: isUrdu,
                );
                final matCatId = provider.categoryIdForMaterial(mat.id);
                final matCat = catById[matCatId];
                final matCatLabel = matCat != null
                    ? BilingualTranslator.display(en: matCat.name, ur: matCat.urduName, isUrdu: isUrdu)
                    : '';

                final rec = provider.dailyRecordForMaterial(mat);
                final rate = rec.ratePerUnit > 0 ? rec.ratePerUnit : mat.latestPurchasePrice;
                final customPack = provider.packSizeForMaterial(mat.id, mat.unit);
                final verifyQty = rec.morningInQty > 0 ? rec.morningInQty : mat.currentStock;
                final verifyLine = IngredientUnitHelper.verificationSummary(
                  lang,
                  unit: mat.unit,
                  qty: verifyQty,
                  customPackSize: customPack,
                );

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.surfaceBorder),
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
                                  title,
                                  style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 14),
                                ),
                                if (matCatLabel.isNotEmpty)
                                  Text(
                                    matCatLabel,
                                    style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                  ),
                                Text(
                                  verifyLine,
                                  style: const TextStyle(fontSize: 10, color: AppColors.info, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          if (rate > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Rs. ${rate.toStringAsFixed(0)}/${mat.unit}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          IconButton(
                            key: Key('ingredient_delete_${mat.id}'),
                            tooltip: ChaiHotelStrings.deleteIngredientBtn(lang),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                            icon: const Icon(Icons.delete_outline_rounded, size: 19, color: AppColors.negative),
                            onPressed: () => _confirmArchiveIngredient(context, provider, mat, title, lang),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Milk-style 3 metric tiles (Morning In | Evening Left | Used Today)
                      Row(
                        children: [
                          Expanded(
                            child: _IngMetricTile(
                              label: AppStrings.ingBroughtLabel(lang),
                              value: '${rec.morningInQty.toStringAsFixed(1)} ${mat.unit}',
                              subtext: 'Rs. ${rec.morningInCost.toStringAsFixed(0)}',
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _IngMetricTile(
                              label: AppStrings.ingLeftLabel(lang),
                              value: rec.hasEveningClosing
                                  ? '${rec.eveningLeftQty.toStringAsFixed(1)} ${mat.unit}'
                                  : '${mat.currentStock.toStringAsFixed(1)} ${mat.unit}',
                              subtext: rec.hasEveningClosing
                                  ? 'Rs. ${(rec.eveningLeftQty * rate).toStringAsFixed(0)}'
                                  : AppStrings.milkPending(lang),
                              color: AppColors.info,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _IngMetricTile(
                              label: AppStrings.ingConsumedLabelShort(lang),
                              value: '${rec.consumedQty.toStringAsFixed(1)} ${mat.unit}',
                              subtext: 'Rs. ${rec.actualConsumedCost.toStringAsFixed(0)}',
                              color: AppColors.positive,
                            ),
                          ),
                        ],
                      ),
                      if (rec.spoiledQty > 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          '${AppStrings.ingSpoilageBtn(lang)}: ${rec.spoiledQty.toStringAsFixed(1)} ${mat.unit} (-Rs. ${rec.spoilageLossAmount.toStringAsFixed(0)})',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.warmAmber),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              key: Key('ingredient_brought_${mat.id}'),
                              style: OutlinedButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                side: BorderSide(color: AppColors.primary),
                                foregroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                              ),
                              onPressed: () => showDialog(
                                context: context,
                                builder: (_) => _IngredientBroughtDialog(material: mat, title: title, lang: lang),
                              ),
                              child: Text(AppStrings.ingredientBroughtBtn(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              key: Key('ingredient_leftover_${mat.id}'),
                              style: ElevatedButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                              ),
                              onPressed: () => showDialog(
                                context: context,
                                builder: (_) => _IngredientEveningLeftDialog(material: mat, title: title, lang: lang),
                              ),
                              child: Text(AppStrings.ingredientLeftoverBtn(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        key: Key('ingredient_spoilage_${mat.id}'),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.only(top: 4),
                        ),
                        onPressed: () => showDialog(
                          context: context,
                          builder: (_) => _IngredientSpoilageDialog(
                            material: mat,
                            title: title,
                            ratePerUnit: rate,
                            lang: lang,
                          ),
                        ),
                        icon: Icon(Icons.warning_amber_rounded, size: 15, color: AppColors.warmAmber),
                        label: Text(
                          AppStrings.ingSpoilageBtn(lang),
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.warmAmber),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

class _IngSummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _IngSummaryTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(value, style: AppFonts.tabularFigures(fontSize: 13, weight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

class _IngMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String subtext;
  final Color color;

  const _IngMetricTile({
    required this.label,
    required this.value,
    required this.subtext,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(value, style: AppFonts.tabularFigures(fontSize: 13, weight: FontWeight.bold, color: color)),
          Text(subtext, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _AddIngredientCategoryDialog extends StatefulWidget {
  final ChaiHotelProvider provider;
  final AppLanguage lang;

  const _AddIngredientCategoryDialog({required this.provider, required this.lang});

  @override
  State<_AddIngredientCategoryDialog> createState() => _AddIngredientCategoryDialogState();
}

class _AddIngredientCategoryDialogState extends State<_AddIngredientCategoryDialog> {
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(AppStrings.newCategoryTitle(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
      content: TextField(
        key: const Key('ingredient_custom_cat_input'),
        controller: _nameCtrl,
        autofocus: true,
        decoration: InputDecoration(
          labelText: AppStrings.categoryLabel(lang),
          hintText: AppStrings.categoryNameHint(lang),
          suffixIcon: VoiceMicSuffixButton(
            controller: _nameCtrl,
            prompt: AppStrings.speakHintLabel(lang),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.cancel(lang))),
        ElevatedButton(
          key: const Key('ingredient_custom_cat_save_btn'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
          onPressed: () async {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) return;
            final created = await widget.provider.addCustomIngredientCategory(name);
            if (!context.mounted) return;
            Navigator.pop(context, created);
          },
          child: Text(AppStrings.save(lang)),
        ),
      ],
    );
  }
}

class _AddDailyIngredientDialog extends StatefulWidget {
  final AppLanguage lang;
  final String initialCategoryId;

  const _AddDailyIngredientDialog({
    required this.lang,
    required this.initialCategoryId,
  });

  @override
  State<_AddDailyIngredientDialog> createState() => _AddDailyIngredientDialogState();
}

class _AddDailyIngredientDialogState extends State<_AddDailyIngredientDialog> {
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _totalPriceCtrl = TextEditingController();
  final _packSizeCtrl = TextEditingController(text: '180');
  String _selectedUnit = 'kg';
  String? _validationError;
  late String _categoryId;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.initialCategoryId;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _totalPriceCtrl.dispose();
    _packSizeCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(String name, String unit, String catId, {int? packSize}) {
    setState(() {
      _nameCtrl.text = name;
      _selectedUnit = IngredientUnitHelper.tryNormalizeUnit(unit) ?? 'kg';
      _categoryId = catId;
      if (packSize != null) {
        _packSizeCtrl.text = packSize.toString();
      }
      _validationError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final isUrdu = lang == AppLanguage.urdu;
    final provider = context.watch<ChaiHotelProvider>();
    final categories = provider.ingredientCategories;
    if (!categories.any((c) => c.id == _categoryId) && categories.isNotEmpty) {
      _categoryId = categories.first.id;
    }

    final qty = IngredientUnitHelper.parseStrictPositiveDouble(_qtyCtrl.text) ?? 0.0;
    final totalCost = IngredientUnitHelper.parseStrictPositiveDouble(_totalPriceCtrl.text) ?? 0.0;
    final packSize = IngredientUnitHelper.parseStrictPositiveInt(_packSizeCtrl.text) ??
        IngredientUnitHelper.defaultPackSizeForUnit(_selectedUnit);
    final verifySummary = IngredientUnitHelper.verificationSummary(
      lang,
      unit: _selectedUnit,
      qty: qty > 0 ? qty : 1.0,
      totalCost: qty > 0 && totalCost > 0 ? totalCost : 0.0,
      customPackSize: packSize,
    );

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(AppStrings.addIngredientBtn(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.ingredientQuickPresetsLabel(lang),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                ActionChip(
                  label: Text(AppStrings.parathaAttaPreset(lang), style: const TextStyle(fontSize: 11)),
                  onPressed: () => _applyPreset(AppStrings.parathaAttaPreset(lang), 'kg', 'paratha'),
                ),
                ActionChip(
                  label: Text(AppStrings.parathaOilPreset(lang), style: const TextStyle(fontSize: 11)),
                  onPressed: () => _applyPreset(AppStrings.parathaOilPreset(lang), 'liters', 'paratha'),
                ),
                ActionChip(
                  label: Text(AppStrings.teaPattiPreset(lang), style: const TextStyle(fontSize: 11)),
                  onPressed: () => _applyPreset(AppStrings.teaPattiPreset(lang), 'kg', 'tea_making'),
                ),
                ActionChip(
                  label: Text(AppStrings.sugarPreset(lang), style: const TextStyle(fontSize: 11)),
                  onPressed: () => _applyPreset(AppStrings.sugarPreset(lang), 'kg', 'tea_making'),
                ),
                ActionChip(
                  label: Text(ChaiHotelStrings.eggsDozenPreset(lang), style: const TextStyle(fontSize: 11)),
                  onPressed: () => _applyPreset(ChaiHotelStrings.eggsDozenPreset(lang), 'dozen', 'salan_kitchen'),
                ),
                ActionChip(
                  label: Text(ChaiHotelStrings.eggsCartonPreset(lang), style: const TextStyle(fontSize: 11)),
                  onPressed: () =>
                      _applyPreset(ChaiHotelStrings.eggsCartonPreset(lang), 'carton', 'salan_kitchen', packSize: 180),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const Key('ingredient_category_dropdown'),
              initialValue: _categoryId,
              isExpanded: true,
              decoration: InputDecoration(labelText: AppStrings.categoryLabel(lang)),
              items: categories
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(BilingualTranslator.display(en: c.name, ur: c.urduName, isUrdu: isUrdu)),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _categoryId = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('ingredient_name_input'),
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: AppStrings.materialNameLabel(lang),
                suffixIcon: VoiceMicSuffixButton(
                  controller: _nameCtrl,
                  prompt: AppStrings.speakHintLabel(lang),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    key: const Key('ingredient_qty_input'),
                    controller: _qtyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [IngredientUnitHelper.decimalInputFormatter],
                    onChanged: (_) => setState(() => _validationError = null),
                    decoration: InputDecoration(labelText: AppStrings.currentQtyLabel(lang)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    key: const Key('ingredient_unit_input'),
                    initialValue: _selectedUnit,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: ChaiHotelStrings.unitLabel(lang)),
                    items: IngredientUnitHelper.supportedUnits
                        .map(
                          (u) => DropdownMenuItem(
                            value: u.code,
                            child: Text(
                              IngredientUnitHelper.dropdownLabel(lang, u),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _selectedUnit = v;
                          _validationError = null;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            if (_selectedUnit == 'carton') ...[
              const SizedBox(height: 10),
              TextField(
                key: const Key('ingredient_carton_pcs_input'),
                controller: _packSizeCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [IngredientUnitHelper.integerInputFormatter],
                onChanged: (_) => setState(() => _validationError = null),
                decoration: InputDecoration(
                  labelText: ChaiHotelStrings.piecesPerCartonLabel(lang),
                  hintText: '180',
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              key: const Key('ingredient_total_cost_input'),
              controller: _totalPriceCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [IngredientUnitHelper.decimalInputFormatter],
              onChanged: (_) => setState(() => _validationError = null),
              decoration: InputDecoration(
                labelText: AppStrings.totalPurchaseCostLabel(lang),
                prefixText: 'Rs. ',
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ChaiHotelStrings.unitVerificationTitle(lang),
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    verifySummary,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ],
              ),
            ),
            if (_validationError != null) ...[
              const SizedBox(height: 8),
              Text(
                _validationError!,
                style: const TextStyle(fontSize: 11, color: AppColors.negative, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.cancel(lang))),
        ElevatedButton(
          key: const Key('ingredient_save_btn'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
          onPressed: () async {
            final rawName = _nameCtrl.text.trim();
            final normalizedUnit = IngredientUnitHelper.tryNormalizeUnit(_selectedUnit);
            final q = IngredientUnitHelper.parseStrictPositiveDouble(_qtyCtrl.text);
            final total = IngredientUnitHelper.parseStrictPositiveDouble(_totalPriceCtrl.text);
            final parsedPack = _selectedUnit == 'carton'
                ? IngredientUnitHelper.parseStrictPositiveInt(_packSizeCtrl.text)
                : IngredientUnitHelper.defaultPackSizeForUnit(_selectedUnit);

            if (rawName.isEmpty || normalizedUnit == null || q == null || total == null || parsedPack == null) {
              setState(() => _validationError = ChaiHotelStrings.invalidUnitOrNumberMsg(lang));
              return;
            }
            final enName = BilingualTranslator.toEnglish(rawName);
            final perUnitPrice = total / q;
            final prov = context.read<ChaiHotelProvider>();
            await prov.addRawMaterial(
              name: enName,
              urduName: BilingualTranslator.toUrdu(rawName),
              unit: normalizedUnit,
              currentStock: q,
              pricePerUnit: perUnitPrice,
              minThreshold: (q * 0.2).clamp(1.0, 5.0),
            );
            await Future.delayed(const Duration(milliseconds: 20));
            final createdMat = prov.rawMaterials.where((m) => m.name == enName).lastOrNull;
            if (createdMat != null) {
              await prov.setMaterialCategory(createdMat.id, _categoryId);
              if (normalizedUnit == 'carton') {
                await prov.setMaterialPackSize(createdMat.id, parsedPack);
              }
              await prov.recordIngredientMorningIn(
                materialId: createdMat.id,
                qty: q,
                totalCost: total,
                updateInventoryStock: false,
              );
            }
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: Text(AppStrings.save(lang)),
        ),
      ],
    );
  }
}

class _IngredientBroughtDialog extends StatefulWidget {
  final RawMaterialEntry material;
  final String title;
  final AppLanguage lang;

  const _IngredientBroughtDialog({
    required this.material,
    required this.title,
    required this.lang,
  });

  @override
  State<_IngredientBroughtDialog> createState() => _IngredientBroughtDialogState();
}

class _IngredientBroughtDialogState extends State<_IngredientBroughtDialog> {
  final _qtyCtrl = TextEditingController();
  final _totalCostCtrl = TextEditingController();

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _totalCostCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('${AppStrings.ingredientBroughtBtn(lang)} — ${widget.title}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _qtyCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            decoration: InputDecoration(
              labelText: AppStrings.currentQtyLabel(lang),
              suffixText: widget.material.unit,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _totalCostCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: AppStrings.totalPurchaseCostLabel(lang),
              prefixText: 'Rs. ',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.cancel(lang))),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
          onPressed: () async {
            final q = double.tryParse(_qtyCtrl.text.trim()) ?? 0.0;
            final total = double.tryParse(_totalCostCtrl.text.trim()) ?? 0.0;
            if (q <= 0 || total <= 0) return;
            await context.read<ChaiHotelProvider>().recordIngredientMorningIn(
                  materialId: widget.material.id,
                  qty: q,
                  totalCost: total,
                );
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: Text(AppStrings.save(lang)),
        ),
      ],
    );
  }
}

class _IngredientEveningLeftDialog extends StatefulWidget {
  final RawMaterialEntry material;
  final String title;
  final AppLanguage lang;

  const _IngredientEveningLeftDialog({
    required this.material,
    required this.title,
    required this.lang,
  });

  @override
  State<_IngredientEveningLeftDialog> createState() => _IngredientEveningLeftDialogState();
}

class _IngredientEveningLeftDialogState extends State<_IngredientEveningLeftDialog> {
  final _leftCtrl = TextEditingController();
  bool _logAsExpense = true;

  @override
  void dispose() {
    _leftCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final provider = context.read<ChaiHotelProvider>();
    final rec = provider.dailyRecordForMaterial(widget.material);
    final opening = rec.morningInQty > 0 ? rec.morningInQty : widget.material.currentStock;
    final rate = rec.ratePerUnit > 0 ? rec.ratePerUnit : widget.material.latestPurchasePrice;

    final left = double.tryParse(_leftCtrl.text.trim());
    final consumed = (left != null && left >= 0 && left <= opening) ? (opening - left) : 0.0;
    final cost = consumed * rate;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('${AppStrings.ingredientLeftoverBtn(lang)} — ${widget.title}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${AppStrings.ingBroughtLabel(lang)}: ${opening.toStringAsFixed(1)} ${widget.material.unit} @ Rs. ${rate.toStringAsFixed(0)}/${widget.material.unit}',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          TextField(
            key: Key('ingredient_left_input_${widget.material.id}'),
            controller: _leftCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: AppStrings.ingredientLeftoverBtn(lang),
              suffixText: widget.material.unit,
            ),
          ),
          if (consumed > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.positiveLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                AppStrings.ingredientConsumedLabel(lang, consumed, widget.material.unit, cost),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.positive),
              ),
            ),
          ],
          const SizedBox(height: 6),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: _logAsExpense,
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => _logAsExpense = v ?? true),
            title: Text(
              AppStrings.logConsumedExpenseCheckbox(lang),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.cancel(lang))),
        ElevatedButton(
          key: Key('ingredient_left_save_${widget.material.id}'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
          onPressed: () async {
            final val = double.tryParse(_leftCtrl.text.trim());
            if (val == null || val < 0 || val > opening) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
              );
              return;
            }
            await provider.recordIngredientClosing(
              materialId: widget.material.id,
              eveningLeftoverQty: val,
              logAsExpense: _logAsExpense,
              materialLabel: widget.title,
            );
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: Text(AppStrings.save(lang)),
        ),
      ],
    );
  }
}

class _IngredientSpoilageDialog extends StatefulWidget {
  final RawMaterialEntry material;
  final String title;
  final double ratePerUnit;
  final AppLanguage lang;

  const _IngredientSpoilageDialog({
    required this.material,
    required this.title,
    required this.ratePerUnit,
    required this.lang,
  });

  @override
  State<_IngredientSpoilageDialog> createState() => _IngredientSpoilageDialogState();
}

class _IngredientSpoilageDialogState extends State<_IngredientSpoilageDialog> {
  final _qtyCtrl = TextEditingController();

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final spoiled = double.tryParse(_qtyCtrl.text.trim()) ?? 0.0;
    final autoLoss = spoiled * widget.ratePerUnit;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('${AppStrings.ingSpoilageTitle(lang)} — ${widget.title}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: Key('ingredient_spoilage_qty_${widget.material.id}'),
            controller: _qtyCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: AppStrings.ingSpoilageQtyLabel(lang, widget.material.unit),
              suffixText: widget.material.unit,
            ),
          ),
          if (widget.ratePerUnit > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warmAmberLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                AppStrings.ingAutoLossLabel(lang, widget.ratePerUnit, widget.material.unit, autoLoss),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.warmAmber),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(AppStrings.cancel(lang))),
        ElevatedButton(
          key: Key('ingredient_spoilage_save_${widget.material.id}'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.warmAmber, foregroundColor: Colors.white),
          onPressed: () async {
            final q = double.tryParse(_qtyCtrl.text.trim()) ?? 0.0;
            if (q <= 0) return;
            await context.read<ChaiHotelProvider>().recordIngredientSpoilage(
                  materialId: widget.material.id,
                  spoiledQty: q,
                  titlePrefix: '${widget.title} ${AppStrings.ingSpoilageBtn(lang)}',
                );
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: Text(AppStrings.save(lang)),
        ),
      ],
    );
  }
}
