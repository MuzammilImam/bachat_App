import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bachat_app/core/localization/app_language_provider.dart';
import 'package:bachat_app/core/localization/app_strings.dart';
import 'package:bachat_app/core/theme/app_colors.dart';
import 'package:bachat_app/core/typography/app_fonts.dart';
import 'package:bachat_app/features/multi_karobar/presentation/karobar_provider.dart';
import 'package:bachat_app/features/multi_karobar/presentation/widgets/karobar_header_bar.dart';
import 'package:bachat_app/features/multi_karobar/presentation/widgets/pnl_overview_card.dart';
import '../chai_hotel_provider.dart';
import '../widgets/milk_ledger_card.dart';
import '../widgets/outsourced_roti_banner.dart';
import '../widgets/chai_catalog_grid.dart';
import '../widgets/active_order_bar.dart';

/// Redesigned Spacious, Serene Operational Hub for Chai Hotel & Dhaba
/// Designed by Sara: 4 dedicated, focused tabs eliminating all clutter.
class ChaiHotelScreen extends StatefulWidget {
  const ChaiHotelScreen({super.key});

  @override
  State<ChaiHotelScreen> createState() => _ChaiHotelScreenState();
}

class _ChaiHotelScreenState extends State<ChaiHotelScreen> {
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final karobar = context.read<KarobarProvider>();
      final chaiProvider = context.read<ChaiHotelProvider>();
      if (karobar.activeBusiness != null) {
        chaiProvider.init(karobar.activeBusiness!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: const KarobarHeaderBar(),
      body: IndexedStack(
        index: _selectedTabIndex,
        children: [
          // Tab 0: Counter & Fast Billing
          _buildCounterTab(),

          // Tab 1: Milk Ledger (Doodh Ka Khata)
          _buildMilkTab(),

          // Tab 2: Outsourced Roti (Tandoor Accounts)
          _buildRotiTab(),

          // Tab 3: Daily Bachat & Galla (P&L and Cash Drawer)
          _buildBachatTab(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          border: const Border(top: BorderSide(color: AppColors.surfaceBorder)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: NavigationBar(
            selectedIndex: _selectedTabIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedTabIndex = index);
            },
            backgroundColor: AppColors.surfaceCard,
            indicatorColor: AppColors.calmGreenLight,
            elevation: 0,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.point_of_sale_outlined),
                selectedIcon: const Icon(Icons.point_of_sale_rounded, color: AppColors.calmGreen),
                label: AppStrings.tabCounter(lang),
              ),
              NavigationDestination(
                icon: const Icon(Icons.water_drop_outlined),
                selectedIcon: const Icon(Icons.water_drop_rounded, color: AppColors.calmGreen),
                label: AppStrings.tabMilk(lang),
              ),
              NavigationDestination(
                icon: const Icon(Icons.breakfast_dining_outlined),
                selectedIcon: const Icon(Icons.breakfast_dining_rounded, color: AppColors.calmGreen),
                label: AppStrings.tabRoti(lang),
              ),
              NavigationDestination(
                icon: const Icon(Icons.analytics_outlined),
                selectedIcon: const Icon(Icons.analytics_rounded, color: AppColors.calmGreen),
                label: AppStrings.tabBachat(lang),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Tab 0: Counter & Fast Billing ---
  Widget _buildCounterTab() {
    return const Column(
      children: [
        Expanded(
          child: ChaiCatalogGrid(),
        ),
        ActiveOrderBar(),
      ],
    );
  }

  // --- Tab 1: Milk Ledger (2-Card Dhaba Flow) ---
  Widget _buildMilkTab() {
    return const SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MilkLedgerCard(),
        ],
      ),
    );
  }

  // --- Tab 2: Outsourced Roti (Tandoor Subsystem) ---
  Widget _buildRotiTab() {
    return const SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutsourcedRotiBanner(),
        ],
      ),
    );
  }

  // --- Tab 3: Daily Bachat & Galla (P&L and Cash Drawer) ---
  Widget _buildBachatTab() {
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Daily Financial Health & Drawer Overview
          const PnlOverviewCard(),

          const SizedBox(height: 8),

          // Operational Action Buttons (Galla Bandi, Expense, Audit)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.calmGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.point_of_sale_rounded, size: 20),
                    label: Text(
                      AppStrings.gallaBandiBtn(lang),
                      style: AppFonts.urduBody(fontSize: 14, color: Colors.white, weight: FontWeight.bold),
                    ),
                    onPressed: () => _showGallaBandiDialog(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.udhaarRed,
                      side: const BorderSide(color: AppColors.udhaarRed),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.money_off_rounded, size: 20),
                    label: Text(
                      AppStrings.recordExpenseBtn(lang),
                      style: AppFonts.urduBody(fontSize: 14, color: AppColors.udhaarRed, weight: FontWeight.bold),
                    ),
                    onPressed: () => _showRecordExpenseDialog(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Dialog for Galla Bandi (Drawer Closing Count)
  void _showGallaBandiDialog(BuildContext context) {
    final physicalCashController = TextEditingController();
    final lang = context.read<AppLanguageProvider>().currentLanguage;
    final isUrdu = lang == AppLanguage.urdu;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.point_of_sale, color: AppColors.calmGreen),
            const SizedBox(width: 8),
            Text(
              isUrdu ? 'شام کی گلہ بندی' : 'Drawer Closing Count',
              style: AppFonts.urduTitle(fontSize: 18, weight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isUrdu
                  ? 'گلے میں موجود اصل کیش گن کر درج کریں:'
                  : 'Count and enter actual physical cash in drawer:',
              style: AppFonts.urduBody(fontSize: 14),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: physicalCashController,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: AppFonts.numericTabular.copyWith(fontSize: 20, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: isUrdu ? 'اصل کیش رقم (روپے)' : 'Actual Physical Cash (PKR)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.currency_rupee, color: AppColors.calmGreen),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel(lang)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.calmGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final count = double.tryParse(physicalCashController.text.trim()) ?? 0.0;
              final provider = context.read<ChaiHotelProvider>();
              await provider.reconcileGalla(
                morningOpeningCash: 0.0,
                physicalCashCounted: count,
                notes: 'Daily Evening Audit',
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isUrdu ? 'گلہ بندی محفوظ ہوگئی' : 'Drawer count recorded successfully'),
                    backgroundColor: AppColors.jamaGreen,
                  ),
                );
              }
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  // Dialog for Recording Petty Cash Expenses
  void _showRecordExpenseDialog(BuildContext context) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final lang = context.read<AppLanguageProvider>().currentLanguage;
    final isUrdu = lang == AppLanguage.urdu;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.money_off_rounded, color: AppColors.udhaarRed),
            const SizedBox(width: 8),
            Text(
              isUrdu ? 'نیا خرچہ درج کریں' : 'Record New Expense',
              style: AppFonts.urduTitle(fontSize: 18, weight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: isUrdu ? 'خرچے کی تفصیل (مثلاً برف، گیس، سبزی)' : 'Expense Title (e.g. Ice, Gas, Veg)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: isUrdu ? 'رقم (روپے)' : 'Amount (PKR)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.currency_rupee, color: AppColors.udhaarRed),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel(lang)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.udhaarRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
              final title = titleController.text.trim();
              if (title.isNotEmpty && amount > 0) {
                final provider = context.read<ChaiHotelProvider>();
                await provider.recordExpense(
                  category: 'petty_cash',
                  urduTitle: title,
                  amount: amount,
                  paymentMode: 'cash',
                );
              }
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isUrdu ? 'خرچہ درج ہوگیا' : 'Expense recorded successfully'),
                    backgroundColor: AppColors.udhaarRed,
                  ),
                );
              }
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }
}
