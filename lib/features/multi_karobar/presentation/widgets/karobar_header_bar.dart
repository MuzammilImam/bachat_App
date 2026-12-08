import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_navigation.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/typography/app_fonts.dart';
import '../karobar_provider.dart';
import '../screens/portfolio_dashboard_screen.dart';
import 'karobar_switcher_modal.dart';
import 'theme_picker_sheet.dart';
import '../../../onboarding/presentation/shop_setup_screen.dart';

/// Top Bar Karobar Switcher Header with Live Theme, Language Toggle, Portfolio Profit & Backup
class KarobarHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  final KarobarProvider? provider;

  const KarobarHeaderBar({super.key, this.provider});

  @override
  Size get preferredSize => const Size.fromHeight(62.0);

  @override
  Widget build(BuildContext context) {
    final activeProvider = provider ?? context.watch<KarobarProvider>();
    final langProvider = context.watch<AppLanguageProvider>();
    context.watch<AppThemeProvider>();
    final lang = langProvider.currentLanguage;
    final active = activeProvider.activeBusiness;
    final title = active != null
        ? BilingualTranslator.localize(active.name, isUrdu: langProvider.isUrdu)
        : AppStrings.selectShop(lang);
    final isCompactWidth = MediaQuery.sizeOf(context).width < 430;

    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      title: InkWell(
        onTap: () {
          AdaptivePlatform.tapFeedback(context);
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (_) => KarobarSwitcherModal(provider: activeProvider),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AdaptiveIcons.shop(context), color: Colors.white, size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  title,
                  style: AppFonts.title(context, color: Colors.white, weight: FontWeight.bold)
                      .copyWith(fontSize: isCompactWidth ? 15 : 17),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          tooltip: AppStrings.allShopsProfitBtn(lang),
          icon: Icon(AdaptiveIcons.portfolio(context), color: Colors.white),
          onPressed: () {
            AdaptivePlatform.tapFeedback(context);
            adaptivePush(context, const PortfolioDashboardScreen());
          },
        ),
        IconButton(
          tooltip: AppStrings.languageToggleTooltip(lang),
          onPressed: () {
            AdaptivePlatform.tapFeedback(context);
            langProvider.toggleLanguage();
          },
          icon: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(35),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withAlpha(80)),
            ),
            child: Text(
              langProvider.isUrdu ? 'EN' : 'اردو',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
            ),
          ),
        ),
        if (!isCompactWidth) ...[
          IconButton(
            tooltip: AppStrings.themeTooltip(lang),
            icon: Icon(AdaptiveIcons.palette(context), color: Colors.white),
            onPressed: () {
              AdaptivePlatform.tapFeedback(context);
              showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                builder: (_) => const ThemePickerSheet(),
              );
            },
          ),
          IconButton(
            icon: Icon(AdaptiveIcons.addShop(context), color: Colors.white),
            tooltip: AppStrings.addNewShop(lang),
            onPressed: () {
              AdaptivePlatform.tapFeedback(context);
              adaptivePush(context, const ShopSetupScreen(isAdditionalShop: true));
            },
          ),
          IconButton(
            icon: Icon(AdaptiveIcons.backup(context), color: Colors.white),
            tooltip: AppStrings.backupTooltip(lang),
            onPressed: () => _runBackup(context, activeProvider, lang),
          ),
        ] else
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
            onSelected: (value) {
              AdaptivePlatform.tapFeedback(context);
              if (value == 'theme') {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const ThemePickerSheet(),
                );
              } else if (value == 'add_shop') {
                adaptivePush(context, const ShopSetupScreen(isAdditionalShop: true));
              } else if (value == 'backup') {
                _runBackup(context, activeProvider, lang);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'theme',
                child: Row(
                  children: [
                    Icon(AdaptiveIcons.palette(context), size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(AppStrings.themeTooltip(lang)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'add_shop',
                child: Row(
                  children: [
                    Icon(AdaptiveIcons.addShop(context), size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(AppStrings.addNewShop(lang)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'backup',
                child: Row(
                  children: [
                    Icon(AdaptiveIcons.backup(context), size: 18, color: AppColors.positive),
                    const SizedBox(width: 8),
                    Text(AppStrings.backupTooltip(lang)),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _runBackup(
    BuildContext context,
    KarobarProvider activeProvider,
    AppLanguage lang,
  ) async {
    final path = await activeProvider.createManualBackup();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: path != null ? AppColors.positive : AppColors.negative,
        content: Text(
          path != null ? AppStrings.backupSuccess(lang, path) : AppStrings.backupFailed(lang),
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
