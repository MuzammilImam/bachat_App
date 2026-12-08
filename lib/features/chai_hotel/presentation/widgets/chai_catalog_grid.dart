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

/// Shows the streamlined Add / Edit Menu Item Dialog (1 Name + Voice Mic + 1 Selling Price)
Future<void> showChaiMenuItemDialog(BuildContext context, {ChaiMenuItemEntry? existing}) async {
  final provider = context.read<ChaiHotelProvider>();
  final lang = context.read<AppLanguageProvider>().currentLanguage;
  final isUrdu = lang == AppLanguage.urdu;

  final primaryController = TextEditingController(
    text: existing == null
        ? ''
        : BilingualTranslator.display(en: existing.name, ur: existing.urduName, isUrdu: isUrdu),
  );
  final salePriceController = TextEditingController(
    text: existing == null ? '' : existing.salePrice.toStringAsFixed(0),
  );
  final costPriceController = TextEditingController(
    text: existing == null ? '' : (existing.vendorCostPrice > 0 ? existing.vendorCostPrice.toStringAsFixed(0) : ''),
  );
  final vendorController = TextEditingController(
    text: existing?.vendorName ?? '',
  );

  String category = existing?.category == 'food'
      ? 'kitchen'
      : (existing?.category == 'outsourced_vendor' ? 'kitchen' : (existing?.category ?? 'beverage'));
  bool isOutsourced = existing?.itemType == 'outsourced_vendor' || existing?.category == 'outsourced_vendor';
  bool isAvailable = existing?.isActive ?? true;

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setModalState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(
                existing == null ? AdaptiveIcons.add(context) : AdaptiveIcons.edit(context),
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  existing == null ? AppStrings.manageMenuBtn(lang) : AppStrings.editItem(lang),
                  style: AppFonts.title(context, weight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('menu_item_name_input'),
                  controller: primaryController,
                  decoration: InputDecoration(
                    labelText: AppStrings.itemNameSingleLabel(lang),
                    hintText: AppStrings.itemPrimaryNameHint(lang),
                    suffixIcon: VoiceMicSuffixButton(
                      controller: primaryController,
                      prompt: AppStrings.speakHintLabel(lang),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: InputDecoration(labelText: AppStrings.categoryLabel(lang)),
                  items: [
                    DropdownMenuItem(value: 'beverage', child: Text(AppStrings.catBeverages(lang))),
                    DropdownMenuItem(value: 'kitchen', child: Text(AppStrings.catKitchen(lang))),
                    DropdownMenuItem(value: 'bakery_resale', child: Text(AppStrings.catBakery(lang))),
                    DropdownMenuItem(value: 'cold_drink', child: Text(AppStrings.catColdDrinks(lang))),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setModalState(() => category = val);
                    }
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  key: const Key('menu_item_external_switch'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: AppColors.primary,
                  title: Text(
                    AppStrings.externalSourceToggleTitle(lang),
                    style: AppFonts.body(context, color: AppColors.textPrimary).copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    AppStrings.externalSourceToggleHint(lang),
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                  value: isOutsourced,
                  onChanged: (v) => setModalState(() => isOutsourced = v),
                ),
                if (isOutsourced) ...[
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('menu_item_vendor_input'),
                    controller: vendorController,
                    decoration: InputDecoration(
                      labelText: AppStrings.vendorNameLabel(lang),
                      hintText: AppStrings.externalVendorNameHint(lang),
                      suffixIcon: VoiceMicSuffixButton(
                        controller: vendorController,
                        prompt: AppStrings.speakHintLabel(lang),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('menu_item_price_input'),
                        controller: salePriceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppStrings.singlePriceLabel(lang),
                          hintText: AppStrings.priceHint(lang),
                        ),
                      ),
                    ),
                    if (isOutsourced) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: costPriceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: AppStrings.costPriceLabel(lang),
                            hintText: AppStrings.priceHint(lang),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (existing != null) ...[
                  const SizedBox(height: 12),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(AppStrings.itemAvailableLabel(lang)),
                    value: isAvailable,
                    onChanged: (v) => setModalState(() => isAvailable = v),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () async {
                  await provider.deleteMenuItem(existing.id);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(
                  AppStrings.delete(lang),
                  style: const TextStyle(color: AppColors.negative, fontWeight: FontWeight.bold),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppStrings.cancel(lang)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                final primary = primaryController.text.trim();
                final salePrice = double.tryParse(salePriceController.text.trim()) ?? 0.0;
                final costPrice = isOutsourced
                    ? (double.tryParse(costPriceController.text.trim()) ?? 0.0)
                    : 0.0;

                if (primary.isEmpty || salePrice <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.invalidInputMsg(lang)),
                      backgroundColor: AppColors.negative,
                    ),
                  );
                  return;
                }

                final String enName;
                final String urName;
                if (existing == null) {
                  enName = BilingualTranslator.toEnglish(primary);
                  urName = BilingualTranslator.toUrdu(primary);
                } else {
                  enName = isUrdu
                      ? (existing.name == existing.urduName
                          ? BilingualTranslator.toEnglish(primary)
                          : existing.name)
                      : BilingualTranslator.toEnglish(primary);
                  urName = isUrdu
                      ? BilingualTranslator.toUrdu(primary)
                      : (existing.name == existing.urduName
                          ? BilingualTranslator.toUrdu(primary)
                          : existing.urduName);
                }
                final vendor = vendorController.text.trim().isNotEmpty
                    ? vendorController.text.trim()
                    : null;

                if (existing == null) {
                  await provider.addMenuItem(
                    name: enName,
                    urduName: urName,
                    category: category,
                    salePrice: salePrice,
                    vendorCostPrice: costPrice,
                    vendorName: vendor,
                    isOutsourced: isOutsourced,
                  );
                } else {
                  await provider.updateMenuItem(
                    itemId: existing.id,
                    name: enName,
                    urduName: urName,
                    category: category,
                    salePrice: salePrice,
                    vendorCostPrice: costPrice,
                    vendorName: vendor,
                    isOutsourced: isOutsourced,
                    isActive: isAvailable,
                  );
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(AppStrings.save(lang)),
            ),
          ],
        );
      },
    ),
  );
}

/// Dynamic, Platform-Adaptive Counter Order Menu Catalog Grid
class ChaiCatalogGrid extends StatefulWidget {
  final bool orderModeOnly;

  const ChaiCatalogGrid({super.key, this.orderModeOnly = false});

  @override
  State<ChaiCatalogGrid> createState() => _ChaiCatalogGridState();
}

class _ChaiCatalogGridState extends State<ChaiCatalogGrid> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showItemDialog(BuildContext context, {ChaiMenuItemEntry? existing}) {
    showChaiMenuItemDialog(context, existing: existing);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;
    final isUrdu = langProvider.isUrdu;
    final items = provider.menuItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: provider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: AppStrings.searchMenuHint(lang),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                    suffixIcon: provider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                          )
                        : null,
                    fillColor: AppColors.surfaceCard,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text(
                  AppStrings.showUnavailableToggle(lang),
                  style: TextStyle(
                    fontSize: 11,
                    color: provider.showUnavailable ? Colors.white : AppColors.textSecondary,
                  ),
                ),
                selected: provider.showUnavailable,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surfaceCard,
                side: const BorderSide(color: AppColors.surfaceBorder),
                onSelected: provider.setShowUnavailable,
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              _FilterChip(label: AppStrings.catAll(lang), categoryKey: 'all', selected: provider.isCategorySelected('all')),
              _FilterChip(label: AppStrings.catBeverages(lang), categoryKey: 'beverage', selected: provider.isCategorySelected('beverage')),
              _FilterChip(label: AppStrings.catKitchen(lang), categoryKey: 'kitchen', selected: provider.isCategorySelected('kitchen')),
              if (provider.outsourcedRotiEnabled)
                _FilterChip(label: AppStrings.catRoti(lang), categoryKey: 'outsourced_vendor', selected: provider.isCategorySelected('outsourced_vendor')),
              _FilterChip(label: AppStrings.catBakery(lang), categoryKey: 'bakery_resale', selected: provider.isCategorySelected('bakery_resale')),
              _FilterChip(label: AppStrings.catColdDrinks(lang), categoryKey: 'cold_drink', selected: provider.isCategorySelected('cold_drink')),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    physics: AdaptivePlatform.scrollPhysics(context),
                    padding: const EdgeInsets.all(20),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.restaurant_menu_rounded, size: 36, color: AppColors.primary),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            AppStrings.emptyMenuTitle(lang),
                            textAlign: TextAlign.center,
                            style: AppFonts.title(context, weight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.orderModeOnly ? AppStrings.emptyMenuOrderHint(lang) : AppStrings.emptyMenuCleanDesc(lang),
                            textAlign: TextAlign.center,
                            style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 13),
                          ),
                          if (!widget.orderModeOnly) ...[
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                              ),
                              icon: const Icon(Icons.restaurant_menu_rounded, size: 18),
                              label: Text(AppStrings.manageMenuBtn(lang)),
                              onPressed: () => _showItemDialog(context),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final gridCols = w >= 780 ? 4 : (w >= 520 ? 3 : 2);
                    return GridView.builder(
                      physics: AdaptivePlatform.scrollPhysics(context),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: gridCols,
                        mainAxisExtent: 118,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: items.length,
                      itemBuilder: (ctx, index) {
                    final item = items[index];
                    final cartItem = provider.cart[item.id];
                    final count = cartItem?.quantity ?? 0;
                    final primaryTitle = BilingualTranslator.display(
                      en: item.name,
                      ur: item.urduName,
                      isUrdu: isUrdu,
                    );
                    final secondaryTitle = BilingualTranslator.display(
                      en: item.name,
                      ur: item.urduName,
                      isUrdu: !isUrdu,
                    );

                    return InkWell(
                      onTap: item.isActive
                          ? () {
                              AdaptivePlatform.tapFeedback(context);
                              provider.addToCart(item);
                            }
                          : (widget.orderModeOnly ? null : () => _showItemDialog(context, existing: item)),
                      onLongPress: widget.orderModeOnly ? null : () => _showItemDialog(context, existing: item),
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        decoration: BoxDecoration(
                          color: !item.isActive
                              ? AppColors.surfaceMuted
                              : (count > 0 ? AppColors.primaryLight : AppColors.surfaceCard),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: count > 0 ? AppColors.primary : AppColors.surfaceBorder,
                            width: count > 0 ? 1.8 : 1.0,
                          ),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        primaryTitle,
                                        style: AppFonts.title(
                                          context,
                                          weight: FontWeight.bold,
                                          color: !item.isActive
                                              ? AppColors.textDisabled
                                              : (count > 0 ? AppColors.primaryDark : AppColors.textPrimary),
                                        ).copyWith(fontSize: 15),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      if (secondaryTitle.toLowerCase() != primaryTitle.toLowerCase())
                                        Text(
                                          secondaryTitle,
                                          style: AppFonts.body(context, color: AppColors.textSecondary)
                                              .copyWith(fontSize: 11),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                    ],
                                  ),
                                ),
                                if (!item.isActive)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.negativeLight,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      AppStrings.outOfStockBadge(lang),
                                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.negative),
                                    ),
                                  )
                                else if (count > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  )
                                else
                                  InkWell(
                                    onTap: () => _showItemDialog(context, existing: item),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.all(2),
                                      child: Icon(AdaptiveIcons.edit(context), size: 16, color: AppColors.textDisabled),
                                    ),
                                  ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Text(
                                      'Rs. ${item.salePrice.toStringAsFixed(0)}',
                                      style: AppFonts.tabularFigures(
                                        fontSize: 16,
                                        weight: FontWeight.bold,
                                        color: item.isActive ? AppColors.primary : AppColors.textDisabled,
                                      ),
                                    ),
                                  ),
                                ),
                                if (item.isActive) ...[
                                  const SizedBox(width: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (count > 0) ...[
                                        InkWell(
                                          onTap: () => provider.decrementFromCart(item),
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: const BoxDecoration(
                                              color: AppColors.surfaceMuted,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.remove_rounded, size: 15, color: AppColors.textPrimary),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(AdaptiveIcons.add(context), size: 15, color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String categoryKey;
  final bool selected;

  const _FilterChip({
    required this.label,
    required this.categoryKey,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ChaiHotelProvider>();
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(
          label,
          style: AppFonts.body(
            context,
            color: selected ? Colors.white : AppColors.textPrimary,
          ).copyWith(fontSize: 12, fontWeight: selected ? FontWeight.bold : FontWeight.w500),
        ),
        selected: selected,
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        backgroundColor: AppColors.surfaceCard,
        side: BorderSide(color: selected ? AppColors.primary : AppColors.surfaceBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onSelected: (_) => provider.toggleCategory(categoryKey),
      ),
    );
  }
}
