import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';

/// Clean, High-Contrast Language Selection Onboarding Screen
class LanguageSelectionScreen extends StatefulWidget {
  final VoidCallback onLanguageSelected;
  final VoidCallback? onBack;

  const LanguageSelectionScreen({
    super.key,
    required this.onLanguageSelected,
    this.onBack,
  });

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  AppLanguage _selectedLang = AppLanguage.urdu;

  @override
  void initState() {
    super.initState();
    _selectedLang = context.read<AppLanguageProvider>().currentLanguage;
  }

  void _chooseLanguage(AppLanguage lang) {
    setState(() {
      _selectedLang = lang;
      AppFonts.isUrdu = lang == AppLanguage.urdu;
    });
  }

  @override
  Widget build(BuildContext context) {
    final canGoBack = widget.onBack != null || Navigator.canPop(context);
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: canGoBack
          ? AppBar(
              backgroundColor: Colors.transparent,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: widget.onBack ?? () => Navigator.of(context).pop(),
              ),
            )
          : null,
      body: SafeArea(
        child: AdaptiveContentContainer(
          maxWidth: 540,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.primary.withAlpha(45),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.translate_rounded,
                      size: 42,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                AppStrings.selectLanguage(_selectedLang),
                textAlign: TextAlign.center,
                style: AppFonts.headline(context).copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.languageSubtitle(_selectedLang),
                textAlign: TextAlign.center,
                style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 32),
              _LanguageOptionCard(
                badge: 'UR',
                title: AppStrings.urduTitle(_selectedLang),
                subtitle: AppStrings.urduSubtitle(_selectedLang),
                isSelected: _selectedLang == AppLanguage.urdu,
                onTap: () => _chooseLanguage(AppLanguage.urdu),
              ),
              const SizedBox(height: 14),
              _LanguageOptionCard(
                badge: 'EN',
                title: AppStrings.englishTitle(_selectedLang),
                subtitle: AppStrings.englishSubtitle(_selectedLang),
                isSelected: _selectedLang == AppLanguage.english,
                onTap: () => _chooseLanguage(AppLanguage.english),
              ),
              const Spacer(flex: 2),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    context.read<AppLanguageProvider>().setLanguage(_selectedLang);
                    widget.onLanguageSelected();
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.continueBtn(_selectedLang),
                        style: AppFonts.body(
                          context,
                          color: Colors.white,
                        ).copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  final String badge;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOptionCard({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.surfaceBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  badge,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.urduBody(
                      fontSize: 17,
                      weight: FontWeight.bold,
                      color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: AppFonts.urduBody(
                      fontSize: 13,
                      color: isSelected ? AppColors.primary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: isSelected ? AppColors.primary : AppColors.textDisabled,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
