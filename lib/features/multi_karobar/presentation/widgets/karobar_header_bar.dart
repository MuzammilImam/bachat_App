import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../karobar_provider.dart';
import 'karobar_switcher_modal.dart';
import '../../../onboarding/presentation/shop_setup_screen.dart';

/// Top Bar Karobar Switcher Header with Language Toggle and Quick Actions
class KarobarHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  final KarobarProvider? provider;

  const KarobarHeaderBar({super.key, this.provider});

  @override
  Size get preferredSize => const Size.fromHeight(64.0);

  @override
  Widget build(BuildContext context) {
    final activeProvider = provider ?? context.watch<KarobarProvider>();
    final langProvider = context.watch<AppLanguageProvider>();
    final active = activeProvider.activeBusiness;
    final title = active?.name ?? (langProvider.isUrdu ? 'دکان منتخب کریں' : 'Select Shop');

    return AppBar(
      backgroundColor: AppColors.emeraldPrimary,
      elevation: 0,
      title: InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (_) => KarobarSwitcherModal(provider: activeProvider),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  style: AppFonts.title(context, color: Colors.white, weight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 20),
            ],
          ),
        ),
      ),
      actions: [
        // 1-Tap Language Toggle Button (EN <-> اردو)
        IconButton(
          tooltip: 'Language / زبان تبدیل کریں',
          onPressed: () => langProvider.toggleLanguage(),
          icon: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(40),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withAlpha(80)),
            ),
            child: Text(
              langProvider.isUrdu ? 'EN' : 'اردو',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
            ),
          ),
        ),
        // Add New Shop Button
        IconButton(
          icon: const Icon(Icons.add_business_rounded, color: Colors.white),
          tooltip: 'نئی دکان شامل کریں (Add Shop)',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ShopSetupScreen(isAdditionalShop: true)),
            );
          },
        ),
        // Disaster Recovery Backup Snapshot
        IconButton(
          icon: const Icon(Icons.backup_rounded, color: Colors.white),
          tooltip: 'محفوظ بیک اپ (Backup)',
          onPressed: () async {
            final path = await activeProvider.createManualBackup();
            if (context.mounted && path != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.jamaGreen,
                  content: Text(
                    '✅ محفوظ بیک اپ بن گیا!\n$path',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              );
            }
          },
        ),
      ],
    );
  }
}
