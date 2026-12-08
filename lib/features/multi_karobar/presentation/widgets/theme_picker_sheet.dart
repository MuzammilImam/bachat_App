import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/typography/app_fonts.dart';

/// Live App Theme & Color Switcher Bottom Sheet
class ThemePickerSheet extends StatelessWidget {
  const ThemePickerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<AppThemeProvider>();
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    final isEn = lang == AppLanguage.english;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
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
            children: [
              Icon(AdaptiveIcons.palette(context), color: AppColors.primary, size: 22),
              const SizedBox(width: 8),
              Text(
                AppStrings.chooseTheme(lang),
                style: AppFonts.headline(context).copyWith(fontSize: 19),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            AppStrings.chooseThemeSub(lang),
            style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 13),
          ),
          const SizedBox(height: 16),
          ...AppThemeProvider.presets.map((preset) {
            final isSelected = preset.id == themeProvider.currentThemeId;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  AdaptivePlatform.tapFeedback(context);
                  themeProvider.setTheme(preset.id);
                  Navigator.pop(context);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected ? preset.primaryLight : AppColors.surfaceBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? preset.primary : AppColors.surfaceBorder,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [preset.primaryVibrant, preset.primary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isEn ? preset.nameEn : preset.nameUr,
                          style: AppFonts.title(
                            context,
                            color: isSelected ? preset.primaryDark : AppColors.textPrimary,
                            weight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(AdaptiveIcons.check(context), color: preset.primary, size: 22),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
