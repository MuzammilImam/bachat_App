import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../karobar_provider.dart';
import '../../../onboarding/presentation/shop_setup_screen.dart';

/// Modal bottom sheet allowing owner to switch between multiple shops in 0.2s
class KarobarSwitcherModal extends StatelessWidget {
  final KarobarProvider provider;

  const KarobarSwitcherModal({super.key, required this.provider});

  IconData _getIconForType(String type) {
    switch (type.toUpperCase()) {
      case 'GROCERY':
        return Icons.shopping_basket_rounded;
      case 'CHAI_HOTEL':
        return Icons.coffee_rounded;
      case 'BOOKSHOP':
        return Icons.menu_book_rounded;
      case 'TANDOOR':
        return Icons.bakery_dining_rounded;
      default:
        return Icons.storefront_rounded;
    }
  }

  String _getLabelForType(String type) {
    switch (type.toUpperCase()) {
      case 'GROCERY':
        return 'کریانہ و پنساری';
      case 'CHAI_HOTEL':
        return 'چائے ہوٹل و ڈھابہ';
      case 'BOOKSHOP':
        return 'بک ڈپو و یونیفارم';
      case 'TANDOOR':
        return 'تندور و نان بائی';
      default:
        return 'کاروبار';
    }
  }

  @override
  Widget build(BuildContext context) {
    final businesses = provider.portfolioBusinesses;
    final activeId = provider.activeBusiness?.id;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'اپنا کاروبار منتخب کریں',
                style: AppFonts.headline(context),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.emeraldContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'کل دکانیں: ${businesses.length}',
                  style: AppFonts.body(context, color: AppColors.emeraldPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: businesses.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final biz = businesses[index];
              final isSelected = biz.id == activeId;

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                leading: CircleAvatar(
                  backgroundColor: isSelected ? AppColors.emeraldPrimary : AppColors.surfaceMuted,
                  child: Icon(
                    _getIconForType(biz.businessType),
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
                title: Text(
                  biz.name,
                  style: AppFonts.title(
                    context,
                    weight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppColors.emeraldPrimary : AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${_getLabelForType(biz.businessType)} • ${biz.address ?? ""}',
                  style: AppFonts.body(context, color: AppColors.textSecondary),
                ),
                trailing: isSelected
                  ? const Icon(Icons.check_circle_rounded, color: AppColors.jamaGreen, size: 24)
                  : null,
                onTap: () {
                  provider.selectBusiness(biz);
                  Navigator.pop(context);
                },
              );
            },
          ),
          const SizedBox(height: 12),
          const Divider(),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            leading: const CircleAvatar(
              backgroundColor: AppColors.emeraldContainer,
              child: Icon(Icons.add_business_rounded, color: AppColors.emeraldPrimary),
            ),
            title: Text(
              '+ نئی دکان شامل کریں',
              style: AppFonts.title(context, weight: FontWeight.bold, color: AppColors.emeraldPrimary),
            ),
            subtitle: Text(
              'نیا ہوٹل، کریانہ، تندور یا بک شاپ بنائیں',
              style: AppFonts.body(context, color: AppColors.textSecondary),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShopSetupScreen(isAdditionalShop: true)),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
