import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';

/// Clean, Peaceful Language Selection Onboarding Screen
/// Designed by Sara for 100% clarity and zero confusion.
class LanguageSelectionScreen extends StatefulWidget {
  final VoidCallback onLanguageSelected;

  const LanguageSelectionScreen({
    super.key,
    required this.onLanguageSelected,
  });

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  AppLanguage _selectedLang = AppLanguage.urdu;

  @override
  void initState() {
    super.initState();
    final langProvider = context.read<AppLanguageProvider>();
    _selectedLang = langProvider.currentLanguage;
  }

  void _chooseLanguage(AppLanguage lang) {
    setState(() => _selectedLang = lang);
    context.read<AppLanguageProvider>().setLanguage(lang);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // App Logo / Welcome Icon
              Center(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.calmGreenLight,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.calmGreen.withAlpha(50),
                      width: 2,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.translate_rounded,
                      size: 46,
                      color: AppColors.calmGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Title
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

              // Subtitle
              Text(
                AppStrings.languageSubtitle(_selectedLang),
                textAlign: TextAlign.center,
                style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 36),

              // Option 1: Urdu Card
              _LanguageOptionCard(
                flag: '🇵🇰',
                title: AppStrings.urduTitle(_selectedLang),
                subtitle: AppStrings.urduSubtitle(_selectedLang),
                isSelected: _selectedLang == AppLanguage.urdu,
                onTap: () => _chooseLanguage(AppLanguage.urdu),
              ),
              const SizedBox(height: 16),

              // Option 2: English Card
              _LanguageOptionCard(
                flag: '🇬🇧',
                title: AppStrings.englishTitle(_selectedLang),
                subtitle: AppStrings.englishSubtitle(_selectedLang),
                isSelected: _selectedLang == AppLanguage.english,
                onTap: () => _chooseLanguage(AppLanguage.english),
              ),

              const Spacer(flex: 2),

              // Big Continue Button (Min 56dp height)
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.calmGreen,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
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
                        style: AppFonts.urduBody(
                          fontSize: 18,
                          color: Colors.white,
                          weight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 22),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOptionCard extends StatelessWidget {
  final String flag;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageOptionCard({
    required this.flag,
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
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.calmGreenLight : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.calmGreen : AppColors.surfaceBorder,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isSelected ? 10 : 4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.urduBody(
                      fontSize: 18,
                      weight: FontWeight.bold,
                      color: isSelected
                          ? AppColors.calmGreenDark
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppFonts.urduBody(
                      fontSize: 13,
                      color: isSelected
                          ? AppColors.calmGreen
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.calmGreen : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.calmGreen : AppColors.textDisabled,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
