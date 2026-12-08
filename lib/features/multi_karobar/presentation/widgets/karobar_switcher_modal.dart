import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_navigation.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../karobar_provider.dart';
import '../screens/portfolio_dashboard_screen.dart';
import '../../../onboarding/presentation/shop_setup_screen.dart';

/// Modal bottom sheet allowing owner to switch between multiple shops in 0.2s
class KarobarSwitcherModal extends StatelessWidget {
  final KarobarProvider provider;

  const KarobarSwitcherModal({super.key, required this.provider});

  IconData _getIconForType(String type) {
    final upper = type.toUpperCase();
    if (upper.contains('GROCERY')) return Icons.shopping_basket_rounded;
    if (upper.contains('CHAI')) return Icons.coffee_rounded;
    if (upper.contains('BOOK')) return Icons.menu_book_rounded;
    if (upper.contains('TANDOOR')) return Icons.bakery_dining_rounded;
    return Icons.storefront_rounded;
  }

  String _getLabelForType(String type, AppLanguage lang) {
    final upper = type.toUpperCase();
    if (upper.contains('GROCERY')) return AppStrings.catGrocery(lang);
    if (upper.contains('CHAI')) return AppStrings.catChaiHotel(lang);
    if (upper.contains('BOOK')) return AppStrings.catBookshop(lang);
    if (upper.contains('TANDOOR')) return AppStrings.catTandoor(lang);
    return AppStrings.catCustom(lang);
  }

  @override
  Widget build(BuildContext context) {
    final businesses = provider.portfolioBusinesses;
    final activeId = provider.activeBusiness?.id;
    final lang = context.watch<AppLanguageProvider>().currentLanguage;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.chooseBusiness(lang),
                style: AppFonts.headline(context).copyWith(fontSize: 19),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  AppStrings.totalShopsCount(lang, businesses.length),
                  style: AppFonts.body(context, color: AppColors.primary).copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.surfaceBorder),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: businesses.length,
              separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.surfaceBorder),
              itemBuilder: (context, index) {
                final biz = businesses[index];
                final isSelected = biz.id == activeId;

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  leading: CircleAvatar(
                    backgroundColor: isSelected ? AppColors.primary : AppColors.surfaceMuted,
                    child: Icon(
                      _getIconForType(biz.businessType),
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                  title: Text(
                    BilingualTranslator.localize(biz.name, isUrdu: lang == AppLanguage.urdu),
                    style: AppFonts.title(
                      context,
                      weight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    biz.address != null && biz.address!.isNotEmpty
                        ? '${_getLabelForType(biz.businessType, lang)} • ${biz.address}'
                        : _getLabelForType(biz.businessType, lang),
                    style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.positive, size: 22)
                      : null,
                  onTap: () {
                    provider.selectBusiness(biz);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          const Divider(color: AppColors.surfaceBorder),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            leading: CircleAvatar(
              backgroundColor: AppColors.positiveLight,
              child: Icon(AdaptiveIcons.portfolio(context), color: AppColors.positive),
            ),
            title: Text(
              AppStrings.allShopsProfitBtn(lang),
              style: AppFonts.title(context, weight: FontWeight.bold, color: AppColors.positive),
            ),
            subtitle: Text(
              AppStrings.openPortfolioProfit(lang),
              style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
            ),
            onTap: () {
              AdaptivePlatform.tapFeedback(context);
              Navigator.pop(context);
              adaptivePush(context, const PortfolioDashboardScreen());
            },
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            leading: CircleAvatar(
              backgroundColor: AppColors.primaryLight,
              child: Icon(AdaptiveIcons.addShop(context), color: AppColors.primary),
            ),
            title: Text(
              AppStrings.addNewShop(lang),
              style: AppFonts.title(context, weight: FontWeight.bold, color: AppColors.primary),
            ),
            subtitle: Text(
              AppStrings.addNewShopSub(lang),
              style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
            ),
            onTap: () {
              AdaptivePlatform.tapFeedback(context);
              Navigator.pop(context);
              adaptivePush(context, const ShopSetupScreen(isAdditionalShop: true));
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
