import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';
import '../widgets/chai_catalog_grid.dart';

/// Dedicated Menu Catalog Management Screen (opened strictly via Navigation Drawer -> Add New Menu)
class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  String _selectedFilter = 'all';

  @override
  Widget build(BuildContext context) {
    context.watch<AppThemeProvider>();
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;
    final isUrdu = langProvider.isUrdu;
    final provider = context.watch<ChaiHotelProvider>();

    final allItems = provider.allMenuItems;
    final items = _selectedFilter == 'all'
        ? allItems
        : allItems.where((m) {
            if (_selectedFilter == 'kitchen') {
              return m.category == 'kitchen' || m.category == 'food';
            }
            return m.category == _selectedFilter;
          }).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceCard,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          AppStrings.menuListPageTitle(lang),
          style: AppFonts.headline(context, color: AppColors.textPrimary).copyWith(fontSize: 19),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_menu_fab'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => showChaiMenuItemDialog(context),
        icon: Icon(AdaptiveIcons.add(context)),
        label: Text(AppStrings.drawerAddNewMenu(lang)),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                _MenuCategoryChip(
                  label: AppStrings.catAll(lang),
                  selected: _selectedFilter == 'all',
                  onTap: () => setState(() => _selectedFilter = 'all'),
                ),
                _MenuCategoryChip(
                  label: AppStrings.catBeverages(lang),
                  selected: _selectedFilter == 'beverage',
                  onTap: () => setState(() => _selectedFilter = 'beverage'),
                ),
                _MenuCategoryChip(
                  label: AppStrings.catKitchen(lang),
                  selected: _selectedFilter == 'kitchen',
                  onTap: () => setState(() => _selectedFilter = 'kitchen'),
                ),
                if (provider.outsourcedRotiEnabled)
                  _MenuCategoryChip(
                    label: AppStrings.catRoti(lang),
                    selected: _selectedFilter == 'outsourced_vendor',
                    onTap: () => setState(() => _selectedFilter = 'outsourced_vendor'),
                  ),
                _MenuCategoryChip(
                  label: AppStrings.catBakery(lang),
                  selected: _selectedFilter == 'bakery_resale',
                  onTap: () => setState(() => _selectedFilter = 'bakery_resale'),
                ),
                _MenuCategoryChip(
                  label: AppStrings.catColdDrinks(lang),
                  selected: _selectedFilter == 'cold_drink',
                  onTap: () => setState(() => _selectedFilter = 'cold_drink'),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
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
                              AppStrings.createMenuItemEmptyHint(lang),
                              textAlign: TextAlign.center,
                              style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    physics: AdaptivePlatform.scrollPhysics(context),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final item = items[idx];
                      final title = BilingualTranslator.display(
                        en: item.name,
                        ur: item.urduName,
                        isUrdu: isUrdu,
                      );
                      final subtitle = BilingualTranslator.display(
                        en: item.name,
                        ur: item.urduName,
                        isUrdu: !isUrdu,
                      );

                      return Material(
                        color: item.isActive ? AppColors.surfaceCard : AppColors.surfaceMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: AppColors.surfaceBorder),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          onTap: () => showChaiMenuItemDialog(context, existing: item),
                          title: Text(
                            title,
                            style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 15),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (subtitle.trim().isNotEmpty && subtitle != title)
                                Text(
                                  subtitle,
                                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                ),
                              const SizedBox(height: 2),
                              Text(
                                'Rs. ${item.salePrice.toStringAsFixed(0)}',
                                style: AppFonts.tabularFigures(
                                  fontSize: 14,
                                  weight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch.adaptive(
                                value: item.isActive,
                                activeColor: AppColors.primary,
                                onChanged: (val) => provider.toggleMenuItemActive(item.id, val),
                              ),
                              IconButton(
                                tooltip: AppStrings.editItem(lang),
                                icon: Icon(AdaptiveIcons.edit(context), color: AppColors.primary, size: 20),
                                onPressed: () => showChaiMenuItemDialog(context, existing: item),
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

class _MenuCategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MenuCategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
        selected: selected,
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surfaceCard,
        side: BorderSide(color: selected ? AppColors.primary : AppColors.surfaceBorder),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
