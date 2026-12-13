import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_scaffold.dart';
import '../../../../core/karobar/karobar_provider.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/widgets/karobar_header_bar.dart';
import '../pansari_viewmodel.dart';
import '../widgets/buy_list_audit_tab.dart';
import '../widgets/counter_pos_tab.dart';
import '../widgets/sauda_khata_tab.dart';
import '../widgets/van_inward_deals_tab.dart';

/// Complete Spec-Compliant, Platform-Adaptive (Android M3 / iOS HIG)
/// Pansari & Grocery Store (`GROCERY_PANSARI`) Operational Hub.
class PansariScreen extends StatefulWidget {
  const PansariScreen({super.key});

  @override
  State<PansariScreen> createState() => _PansariScreenState();
}

class _PansariScreenState extends State<PansariScreen> {
  int _selectedTabIndex = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final activeBiz = context.watch<KarobarProvider>().activeBusiness;
    final vm = context.read<PansariViewModel>();
    if (activeBiz != null && vm.businessId != activeBiz.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          vm.init(activeBiz.id);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    context.watch<AppThemeProvider>();
    final activeBiz = context.watch<KarobarProvider>().activeBusiness;
    final vm = context.watch<PansariViewModel>();
    final shopName = activeBiz?.name ?? AppStrings.catGrocery(lang);

    return AdaptiveNavigationScaffold(
      appBar: const KarobarHeaderBar(),
      currentIndex: _selectedTabIndex,
      onIndexChanged: (index) => setState(() => _selectedTabIndex = index),
      destinations: [
        AdaptiveNavItem(
          icon: AdaptiveIcons.counter(context),
          activeIcon: AdaptiveIcons.counterActive(context),
          label: AppStrings.pansariTabPos(lang),
        ),
        AdaptiveNavItem(
          icon: Icons.local_shipping_outlined,
          activeIcon: Icons.local_shipping_rounded,
          label: AppStrings.pansariTabStockVan(lang),
        ),
        AdaptiveNavItem(
          icon: AdaptiveIcons.khata(context),
          activeIcon: AdaptiveIcons.khata(context),
          label: AppStrings.pansariTabKhata(lang),
        ),
        AdaptiveNavItem(
          icon: AdaptiveIcons.bachat(context),
          activeIcon: AdaptiveIcons.bachatActive(context),
          label: AppStrings.pansariTabAudit(lang),
        ),
      ],
      pages: [
        CounterPosTab(vm: vm, lang: lang),
        VanInwardDealsTab(vm: vm, lang: lang),
        SaudaKhataTab(vm: vm, lang: lang, shopName: shopName),
        BuyListAuditTab(vm: vm, lang: lang, shopName: shopName),
      ],
    );
  }
}
