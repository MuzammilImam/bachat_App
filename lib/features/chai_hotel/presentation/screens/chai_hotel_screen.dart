import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:bachat_app/core/adaptive/adaptive_icons.dart';
import 'package:bachat_app/core/adaptive/adaptive_platform.dart';
import 'package:bachat_app/core/adaptive/adaptive_scaffold.dart';
import 'package:bachat_app/core/database/app_database.dart';
import 'package:bachat_app/core/localization/app_language_provider.dart';
import 'package:bachat_app/core/localization/app_strings.dart';
import 'package:bachat_app/core/localization/bilingual_translator.dart';
import 'package:bachat_app/core/services/voice_input_service.dart';
import 'package:bachat_app/core/theme/app_colors.dart';
import 'package:bachat_app/core/theme/app_theme_provider.dart';
import 'package:bachat_app/core/typography/app_fonts.dart';
import 'package:bachat_app/core/karobar/karobar_provider.dart';
import 'package:bachat_app/core/widgets/karobar_header_bar.dart';
import 'package:bachat_app/core/widgets/pnl_overview_card.dart';
import '../chai_hotel_provider.dart';
import '../chai_hotel_strings.dart';
import '../widgets/daily_ingredients_card.dart';
import '../widgets/milk_ledger_card.dart';
import '../widgets/outsourced_roti_banner.dart';
import '../widgets/team_and_stock_view.dart';
import '../widgets/khata_360_sheet.dart';
import '../widgets/update_order_dialog.dart';
import '../widgets/overdue_blink_badge.dart';
import 'create_order_screen.dart';
import 'menu_management_screen.dart';
import 'udhaar_list_screen.dart';

/// Complete Spec-Compliant, Platform-Adaptive (Android M3 / iOS HIG) Chai Hotel Operational Hub
class ChaiHotelScreen extends StatefulWidget {
  const ChaiHotelScreen({super.key});

  @override
  State<ChaiHotelScreen> createState() => _ChaiHotelScreenState();
}

class _ChaiHotelScreenState extends State<ChaiHotelScreen> {
  int _selectedTabIndex = 0;
  String _pnlPeriod = 'daily';
  String _orderListFilter = 'all';
  final TextEditingController _totalTablesInlineController = TextEditingController();

  @override
  void dispose() {
    _totalTablesInlineController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final activeBiz = context.watch<KarobarProvider>().activeBusiness;
    final chaiProvider = context.read<ChaiHotelProvider>();
    if (activeBiz != null && chaiProvider.businessId != activeBiz.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          chaiProvider.init(activeBiz.id);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    context.watch<AppThemeProvider>();

    return AdaptiveNavigationScaffold(
      appBar: const KarobarHeaderBar(),
      drawer: _buildChaiDrawer(context, lang),
      currentIndex: _selectedTabIndex,
      onIndexChanged: (index) => setState(() => _selectedTabIndex = index),
      destinations: [
        AdaptiveNavItem(
          icon: AdaptiveIcons.counter(context),
          activeIcon: AdaptiveIcons.counterActive(context),
          label: AppStrings.tabCounter(lang),
        ),
        AdaptiveNavItem(
          icon: AdaptiveIcons.supplies(context),
          activeIcon: AdaptiveIcons.suppliesActive(context),
          label: AppStrings.tabSupplies(lang),
        ),
        AdaptiveNavItem(
          icon: AdaptiveIcons.bachat(context),
          activeIcon: AdaptiveIcons.bachatActive(context),
          label: AppStrings.tabBachat(lang),
        ),
        AdaptiveNavItem(
          icon: AdaptiveIcons.teamStock(context),
          activeIcon: AdaptiveIcons.teamStockActive(context),
          label: AppStrings.tabTeamStock(lang),
        ),
      ],
      pages: [
        _buildCounterTab(lang),
        _buildSuppliesTab(lang),
        _buildBachatTab(lang),
        const TeamAndStockView(),
      ],
    );
  }

  Widget _buildChaiDrawer(BuildContext context, AppLanguage lang) {
    final activeBiz = context.watch<KarobarProvider>().activeBusiness;
    final provider = context.watch<ChaiHotelProvider>();

    return Drawer(
      backgroundColor: AppColors.surfaceCard,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryVibrant],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.coffee_rounded, color: Colors.white, size: 32),
                  const SizedBox(height: 10),
                  Text(
                    activeBiz != null
                        ? BilingualTranslator.localize(activeBiz.name, isUrdu: lang == AppLanguage.urdu)
                        : AppStrings.catChaiHotel(lang),
                    style: AppFonts.headline(context, color: Colors.white).copyWith(fontSize: 19),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.catChaiHotel(lang),
                    style: TextStyle(color: Colors.white.withAlpha(220), fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: Icon(Icons.restaurant_menu_rounded, color: AppColors.primary, size: 20),
              ),
              title: Text(
                AppStrings.drawerAddNewMenu(lang),
                style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 15),
              ),
              subtitle: Text(
                AppStrings.drawerAddNewMenuSub(lang),
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              onTap: () {
                Navigator.pop(context);
                AdaptivePlatform.adaptivePush(context, const MenuManagementScreen());
              },
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: Icon(Icons.add_shopping_cart_rounded, color: AppColors.primary, size: 20),
              ),
              title: Text(
                AppStrings.drawerAddNewOrder(lang),
                style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 15),
              ),
              subtitle: Text(
                AppStrings.drawerAddNewOrderSub(lang),
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              onTap: () {
                Navigator.pop(context);
                provider.startNewOrderMode();
                AdaptivePlatform.adaptivePush(context, const CreateOrderScreen());
              },
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.warmAmberLight,
                child: Icon(AdaptiveIcons.receipt(context), color: AppColors.warmAmber, size: 20),
              ),
              title: Text(
                AppStrings.drawerOrdersList(lang),
                style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 15),
              ),
              trailing: provider.openTableTabs.isNotEmpty
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.warmAmberLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${provider.openTableTabs.length}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.warmAmber,
                        ),
                      ),
                    )
                  : null,
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedTabIndex = 0);
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.negativeLight,
                child: Icon(Icons.receipt_long_rounded, color: AppColors.negative, size: 20),
              ),
              title: Text(
                AppStrings.drawerUdhaarList(lang),
                style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 15),
              ),
              trailing: provider.overdue20UdhaarCount > 0
                  ? OverdueBlinkBadge(label: '20+d: ${provider.overdue20UdhaarCount}')
                  : (provider.udhaarCustomersWithDue.isNotEmpty
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.negativeLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${provider.udhaarCustomersWithDue.length}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.negative,
                            ),
                          ),
                        )
                      : null),
              onTap: () {
                Navigator.pop(context);
                AdaptivePlatform.adaptivePush(context, const UdhaarListScreen());
              },
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: Icon(Icons.table_bar_rounded, color: AppColors.primary, size: 20),
              ),
              title: Text(
                AppStrings.drawerTotalTables(lang),
                style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 15),
              ),
              trailing: provider.hasConfiguredTotalTables
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${provider.totalTables}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : null,
              onTap: () {
                Navigator.pop(context);
                _showTotalTablesDialog(context, lang);
              },
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primaryLight,
                child: Icon(AdaptiveIcons.khata(context), color: AppColors.primary, size: 20),
              ),
              title: Text(
                AppStrings.khataTitle(lang),
                style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 15),
              ),
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const Khata360Sheet(),
                );
              },
            ),
            const Divider(color: AppColors.surfaceBorder),
            ListTile(
              leading: Icon(AdaptiveIcons.counter(context), color: AppColors.textSecondary),
              title: Text(AppStrings.tabCounter(lang)),
              selected: _selectedTabIndex == 0,
              selectedColor: AppColors.primary,
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedTabIndex = 0);
              },
            ),
            ListTile(
              leading: Icon(AdaptiveIcons.supplies(context), color: AppColors.textSecondary),
              title: Text(AppStrings.tabSupplies(lang)),
              selected: _selectedTabIndex == 1,
              selectedColor: AppColors.primary,
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedTabIndex = 1);
              },
            ),
            ListTile(
              leading: Icon(AdaptiveIcons.bachat(context), color: AppColors.textSecondary),
              title: Text(AppStrings.tabBachat(lang)),
              selected: _selectedTabIndex == 2,
              selectedColor: AppColors.primary,
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedTabIndex = 2);
              },
            ),
            ListTile(
              leading: Icon(AdaptiveIcons.teamStock(context), color: AppColors.textSecondary),
              title: Text(AppStrings.tabTeamStock(lang)),
              selected: _selectedTabIndex == 3,
              selectedColor: AppColors.primary,
              onTap: () {
                Navigator.pop(context);
                setState(() => _selectedTabIndex = 3);
              },
            ),
            const Divider(color: AppColors.surfaceBorder),
            ListTile(
              key: const Key('drawer_advanced_recipe_tile'),
              leading: const Icon(Icons.tune_rounded, color: AppColors.textSecondary),
              title: Text(AppStrings.drawerAdvancedRecipe(lang)),
              subtitle: Text(
                AppStrings.drawerAdvancedRecipeSub(lang),
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              onTap: () {
                Navigator.pop(context);
                _showAdvancedRecipeDialog(context, lang);
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- Tab 0: Clean Orders List Dashboard (Menu & New Order actions live strictly in Drawer) ---
  Widget _buildCounterTab(AppLanguage lang) {
    final provider = context.watch<ChaiHotelProvider>();
    final allBills = provider.todayBills;
    final openTabs = provider.openTableTabs;
    final udhaarTotal = provider.totalShopReceivables > 0
        ? provider.totalShopReceivables
        : provider.totalUdhaarOutstanding;

    final filteredBills = allBills.where((b) {
      if (_orderListFilter == 'open_tab') return b.paymentStatus == 'open_tab';
      if (_orderListFilter == 'takeaway') return b.tableOrToken.toLowerCase().startsWith('takeaway');
      if (_orderListFilter == 'table') return !b.tableOrToken.toLowerCase().startsWith('takeaway');
      return true;
    }).toList();
    final lowStockMats = provider.lowStockMaterials;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lowStockMats.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: InkWell(
              key: const Key('counter_low_stock_banner'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _selectedTabIndex = 3),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.warmAmberLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.warmAmber),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: AppColors.warmAmber, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        ChaiHotelStrings.lowStockCounterWarning(
                          lang,
                          lowStockMats
                              .take(3)
                              .map((m) => lang == AppLanguage.urdu ? m.urduName : m.name)
                              .join(', '),
                        ),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (!provider.hasConfiguredTotalTables)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 10, 16, 2),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.table_bar_rounded, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.totalTablesSetupTitle(lang),
                        style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.totalTablesSetupDesc(lang),
                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('first_time_total_tables_input'),
                        controller: _totalTablesInlineController,
                        keyboardType: TextInputType.number,
                        maxLength: 3,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        decoration: InputDecoration(
                          isDense: true,
                          counterText: '',
                          fillColor: AppColors.surfaceCard,
                          labelText: AppStrings.totalTablesLabel(lang),
                          hintText: AppStrings.totalTablesHint(lang),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      key: const Key('first_time_save_tables_btn'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      ),
                      onPressed: () async {
                        final count = int.tryParse(_totalTablesInlineController.text.trim()) ?? 0;
                        if (count < 1 || count > 999) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(AppStrings.totalTablesRangeError(lang)),
                              backgroundColor: AppColors.negative,
                            ),
                          );
                          return;
                        }
                        await provider.setTotalTables(count);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(AppStrings.totalTablesSavedMsg(lang, count)),
                            backgroundColor: AppColors.positive,
                          ),
                        );
                      },
                      child: Text(AppStrings.saveTablesBtn(lang)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.surfaceBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(AdaptiveIcons.receipt(context), size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${AppStrings.drawerOrdersList(lang)}: ${allBills.length}',
                          style: AppFonts.body(context, color: AppColors.textPrimary).copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (udhaarTotal > 0 || provider.overdue20UdhaarCount > 0)
                        InkWell(
                          key: const Key('counter_udhaar_tracker_pill'),
                          onTap: () => AdaptivePlatform.adaptivePush(context, const UdhaarListScreen()),
                          borderRadius: BorderRadius.circular(8),
                          child: provider.overdue20UdhaarCount > 0
                              ? OverdueBlinkBadge(
                                  label: 'Rs. ${udhaarTotal.toStringAsFixed(0)} (${provider.overdue20UdhaarCount}!)',
                                )
                              : Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.negativeLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Rs. ${udhaarTotal.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.negative,
                                    ),
                                  ),
                                ),
                        ),
                    ],
                  ),
                ),
              ),
              if (openTabs.isNotEmpty) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => setState(() => _orderListFilter = 'open_tab'),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                    decoration: BoxDecoration(
                      color: AppColors.warmAmberLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.warmAmber),
                    ),
                    child: Text(
                      '${AppStrings.openTabsTitle(lang)}: ${openTabs.length}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.warmAmber,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Row(
            children: [
              _OrderFilterChip(
                label: AppStrings.orderFilterAll(lang),
                selected: _orderListFilter == 'all',
                onTap: () => setState(() => _orderListFilter = 'all'),
              ),
              _OrderFilterChip(
                label: AppStrings.orderFilterOpen(lang),
                selected: _orderListFilter == 'open_tab',
                onTap: () => setState(() => _orderListFilter = 'open_tab'),
              ),
              _OrderFilterChip(
                label: AppStrings.orderFilterTable(lang),
                selected: _orderListFilter == 'table',
                onTap: () => setState(() => _orderListFilter = 'table'),
              ),
              _OrderFilterChip(
                label: AppStrings.orderFilterTakeaway(lang),
                selected: _orderListFilter == 'takeaway',
                onTap: () => setState(() => _orderListFilter = 'takeaway'),
              ),
            ],
          ),
        ),
        Expanded(
          child: filteredBills.isEmpty
              ? Center(
                  child: SingleChildScrollView(
                    physics: AdaptivePlatform.scrollPhysics(context),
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
                            child: Icon(AdaptiveIcons.receipt(context), size: 36, color: AppColors.primary),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            AppStrings.noBillsToday(lang),
                            textAlign: TextAlign.center,
                            style: AppFonts.title(context, weight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppStrings.emptyOrdersGuide(lang),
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
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filteredBills.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, idx) => _buildOrderCard(context, provider, filteredBills[idx], lang),
                ),
        ),
      ],
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    ChaiHotelProvider provider,
    HotelCustomerBillEntry b,
    AppLanguage lang,
  ) {
    final stColor = _statusColor(b.paymentStatus);
    final stLabel = _statusLabel(b.paymentStatus, lang);
    final isPaid = b.paymentStatus == 'paid_cash' || b.paymentStatus == 'paid_digital';
    final isOpen = b.paymentStatus == 'open_tab';
    final isOpenOrUdhaar = isOpen || b.paymentStatus == 'unpaid_udhaar';
    final isTakeaway = b.tableOrToken.toLowerCase().startsWith('takeaway');
    final linkedCustomer = provider.getContactById(b.customerId);
    final billDays = DateTime.now().difference(b.createdAt).inDays;
    final matchingKhata = b.customerId != null
        ? provider.customerKhataAccounts.where((k) => k.contact.id == b.customerId).firstOrNull
        : null;
    final isOverdue20 = b.paymentStatus == 'unpaid_udhaar' &&
        (billDays >= 20 || (matchingKhata?.isOverdue20Days == true));
    final overdueDays = (matchingKhata?.daysSinceLastTx ?? 0) > billDays
        ? matchingKhata!.daysSinceLastTx
        : billDays;

    return OverdueRedBlinkCard(
      isOverdue: isOverdue20,
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => _showBillBreakdownDialog(context, provider, b, lang),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    isTakeaway ? Icons.shopping_bag_rounded : Icons.table_restaurant_rounded,
                    size: 17,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        BilingualTranslator.localize(b.tableOrToken, isUrdu: lang == AppLanguage.urdu),
                        style: AppFonts.title(context).copyWith(fontSize: 14, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${b.billNumber} • ${AppStrings.formatOrderDateTime(b.createdAt)}',
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      if (linkedCustomer != null)
                        Text(
                          '${BilingualTranslator.localize(linkedCustomer.name, isUrdu: lang == AppLanguage.urdu)}${linkedCustomer.phone != null && linkedCustomer.phone!.isNotEmpty ? ' • ${linkedCustomer.phone}' : ''}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.negative,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                Text(
                  'Rs. ${b.netAmount.toStringAsFixed(0)}',
                  style: AppFonts.tabularFigures(fontSize: 16, weight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          if (isOverdue20) ...[
            const SizedBox(height: 8),
            OverdueBlinkBadge(label: AppStrings.overdue20DaysBadge(lang, overdueDays)),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (isPaid)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: stColor.withAlpha(28),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: stColor.withAlpha(110)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_rounded, size: 14, color: stColor),
                      const SizedBox(width: 4),
                      Text(
                        '${AppStrings.orderStatusLabel(lang)}: $stLabel',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: stColor),
                      ),
                    ],
                  ),
                )
              else
                PopupMenuButton<String>(
                  key: Key('order_status_btn_${b.id}'),
                  tooltip: AppStrings.orderStatusLabel(lang),
                  onSelected: (newStatus) async {
                    if (newStatus == 'unpaid_udhaar') {
                      await _showUdhaarCustomerDialog(context, provider, b, lang);
                      return;
                    }
                    await provider.settleCustomerBill(b.id, paymentStatus: newStatus);
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'paid_cash', child: Text(AppStrings.statusPaidCashLabel(lang))),
                    PopupMenuItem(value: 'paid_digital', child: Text(AppStrings.statusPaidDigitalLabel(lang))),
                    if (isOpen)
                      PopupMenuItem(value: 'unpaid_udhaar', child: Text(AppStrings.statusUdhaarLabel(lang))),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: stColor.withAlpha(28),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: stColor.withAlpha(110)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${AppStrings.orderStatusLabel(lang)}: $stLabel',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: stColor),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.arrow_drop_down_rounded, size: 16, color: stColor),
                      ],
                    ),
                  ),
                ),
              if (isOpen)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.edit_note_rounded, size: 16),
                  label: Text(AppStrings.updateOrderBtn(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  onPressed: () => showUpdateOrderDialog(context, order: b),
                ),
              if (isOpenOrUdhaar)
                ElevatedButton.icon(
                  key: Key('order_mark_paid_btn_${b.id}'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.positive,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => _showSettlePaymentDialog(context, provider, b, lang),
                  icon: const Icon(Icons.payments_rounded, size: 14),
                  label: Text(AppStrings.markPaidBtn(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Tab 1: Milk Ledger, Dynamic Outsourced Roti Toggle & 360° Khata ---
  Widget _buildSuppliesTab(AppLanguage lang) {
    final provider = context.watch<ChaiHotelProvider>();

    return SingleChildScrollView(
      physics: AdaptivePlatform.scrollPhysics(context),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const MilkLedgerCard(),
          const DailyIngredientsCard(),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SwitchListTile.adaptive(
              title: Text(
                AppStrings.enableOutsourcedRotiLabel(lang),
                style: AppFonts.title(context, weight: FontWeight.w600).copyWith(fontSize: 14),
              ),
              subtitle: Text(
                AppStrings.outsourceToggleHint(lang),
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              value: provider.outsourcedRotiEnabled,
              activeColor: AppColors.primary,
              onChanged: (v) => provider.setOutsourcedRotiEnabled(v),
            ),
          ),
          if (provider.outsourcedRotiEnabled) const OutsourcedRotiBanner(),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(AdaptiveIcons.khata(context), color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.khataTitle(lang),
                          style: AppFonts.title(context, weight: FontWeight.bold),
                        ),
                      ),
                      if (provider.dormantKhataCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.warmAmberLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${provider.dormantKhataCount}!',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.warmAmber,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${AppStrings.receivableLabel(lang)}: Rs. ${provider.totalShopReceivables.toStringAsFixed(0)}',
                        style: const TextStyle(color: AppColors.positive, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Text(
                        '${AppStrings.payableLabel(lang)}: Rs. ${provider.totalShopPayables.toStringAsFixed(0)}',
                        style: const TextStyle(color: AppColors.negative, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: Icon(AdaptiveIcons.khata(context), size: 18),
                    label: Text(AppStrings.khataTitle(lang)),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => const Khata360Sheet(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Tab 2: 3-Tier Dual-Track P&L, Margin Leaderboard, Galla Bandi & Structured OpEx ---
  Widget _buildBachatTab(AppLanguage lang) {
    final provider = context.watch<ChaiHotelProvider>();
    final expenses = provider.filteredTodayExpenses;
    final galla = provider.todayGalla;
    final leaderboard = provider.productLeaderboard;

    return SingleChildScrollView(
      physics: AdaptivePlatform.scrollPhysics(context),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PnlOverviewCard(),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    icon: const Icon(Icons.point_of_sale_rounded, size: 19),
                    label: Text(
                      AppStrings.gallaBandiBtn(lang),
                      style: AppFonts.urduBody(fontSize: 14, color: Colors.white, weight: FontWeight.bold),
                    ),
                    onPressed: () => _showGallaBandiDialog(context, lang),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.negative,
                      side: const BorderSide(color: AppColors.negative),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    icon: const Icon(Icons.money_off_rounded, size: 19),
                    label: Text(
                      AppStrings.recordExpenseBtn(lang),
                      style: AppFonts.urduBody(fontSize: 14, color: AppColors.negative, weight: FontWeight.bold),
                    ),
                    onPressed: () => _showRecordExpenseDialog(context, lang),
                  ),
                ),
              ],
            ),
          ),

          // Dual-Track P&L (Daily / Weekly / Monthly §12.1-12.3)
          const SizedBox(height: 12),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(AppStrings.dualTrackTitle(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'daily', label: Text(AppStrings.filterToday(lang))),
                      ButtonSegment(value: 'weekly', label: Text(AppStrings.filterWeek(lang))),
                      ButtonSegment(value: 'monthly', label: Text(AppStrings.filterMonth(lang))),
                    ],
                    selected: {_pnlPeriod},
                    onSelectionChanged: (sel) => setState(() => _pnlPeriod = sel.first),
                  ),
                  const SizedBox(height: 12),
                  Builder(
                    builder: (context) {
                      final data = provider.computePeriodDualTrackPnl(_pnlPeriod);
                      final booked = data['bookedNetProfit'] ?? 0.0;
                      final realized = data['realizedCashProfit'] ?? 0.0;
                      final unrealized = data['unrealizedProfit'] ?? 0.0;
                      return Column(
                        children: [
                          _DualRow(label: AppStrings.bookedProfitLabel(lang), amount: booked, color: AppColors.primary),
                          _DualRow(label: AppStrings.realizedCashProfitLabel(lang), amount: realized, color: AppColors.positive),
                          _DualRow(label: AppStrings.unrealizedUdhaarLabel(lang), amount: unrealized, color: AppColors.warmAmber),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          if (leaderboard.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(AppStrings.leaderboardTitle(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${AppStrings.avgBillSizeLabel(lang)}: Rs. ${provider.avgTicketSize.toStringAsFixed(0)}'),
                        Text(
                          '${AppStrings.avgBillProfitLabel(lang)}: Rs. ${provider.avgTicketProfit.toStringAsFixed(0)}',
                          style: const TextStyle(color: AppColors.positive, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Divider(color: AppColors.surfaceBorder),
                    ...leaderboard.take(5).map((stat) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${BilingualTranslator.localize(stat.itemName, isUrdu: lang == AppLanguage.urdu)} (×${stat.qtySold})',
                          ),
                          trailing: Text(
                            '+Rs. ${stat.profit.toStringAsFixed(0)} (${stat.marginPct.toStringAsFixed(0)}%)',
                            style: AppFonts.tabularFigures(fontSize: 13, weight: FontWeight.bold, color: AppColors.positive),
                          ),
                        )),
                  ],
                ),
              ),
            ),
          ],

          if (galla != null) ...[
            const SizedBox(height: 12),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(AppStrings.gallaBandiBtn(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: galla.varianceStatus == 'BALANCED'
                                ? AppColors.positiveLight
                                : AppColors.warmAmberLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            galla.varianceStatus == 'BALANCED'
                                ? AppStrings.gallaBalanced(lang)
                                : (galla.varianceStatus == 'SURPLUS'
                                    ? AppStrings.gallaSurplus(lang)
                                    : AppStrings.gallaShortage(lang)),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: galla.varianceStatus == 'BALANCED'
                                  ? AppColors.positive
                                  : AppColors.warmAmber,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${AppStrings.gallaExpectedLabel(lang)}: Rs. ${galla.expectedCash.toStringAsFixed(0)}'),
                        Text('${AppStrings.gallaCountedShort(lang)}: Rs. ${galla.physicalCashCounted.toStringAsFixed(0)}'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${AppStrings.gallaVarianceLabel(lang)}: Rs. ${galla.varianceAmount.toStringAsFixed(0)}',
                      style: AppFonts.tabularFigures(
                        fontSize: 14,
                        weight: FontWeight.bold,
                        color: galla.varianceAmount < 0 ? AppColors.negative : AppColors.positive,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(AppStrings.todayExpensesList(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
                  const Divider(color: AppColors.surfaceBorder),
                  if (expenses.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        AppStrings.noExpensesToday(lang),
                        textAlign: TextAlign.center,
                        style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 13),
                      ),
                    )
                  else
                    ...expenses.map(
                      (exp) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.negativeLight,
                          child: Icon(Icons.receipt_outlined, color: AppColors.negative, size: 18),
                        ),
                        title: Text(
                          BilingualTranslator.localize(exp.urduTitle, isUrdu: lang == AppLanguage.urdu),
                          style: AppFonts.title(context, weight: FontWeight.w600).copyWith(fontSize: 14),
                        ),
                        subtitle: Text(
                          '${AppStrings.localizedExpenseCategory(exp.category, lang)} • ${exp.date.hour.toString().padLeft(2, '0')}:${exp.date.minute.toString().padLeft(2, '0')}',
                          style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
                        ),
                        trailing: Text(
                          'Rs. ${exp.amount.toStringAsFixed(0)}',
                          style: AppFonts.tabularFigures(fontSize: 15, weight: FontWeight.bold, color: AppColors.negative),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String status, AppLanguage lang) {
    switch (status) {
      case 'open_tab':
        return AppStrings.statusOpenLabel(lang);
      case 'paid_digital':
        return AppStrings.statusPaidDigitalLabel(lang);
      case 'unpaid_udhaar':
        return AppStrings.statusUdhaarLabel(lang);
      default:
        return AppStrings.statusPaidCashLabel(lang);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'open_tab':
        return AppColors.warmAmber;
      case 'paid_digital':
        return AppColors.info;
      case 'unpaid_udhaar':
        return AppColors.negative;
      default:
        return AppColors.positive;
    }
  }

  Future<void> _showSettlePaymentDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    HotelCustomerBillEntry bill,
    AppLanguage lang,
  ) async {
    Future<void> settleWith(BuildContext ctx, String status, Color snackColor, String msg) async {
      await provider.settleCustomerBill(bill.id, paymentStatus: status);
      if (ctx.mounted) Navigator.pop(ctx);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: snackColor),
        );
      }
    }

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.settleOrderDialogTitle(lang),
              style: AppFonts.title(ctx, weight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${bill.tableOrToken} • Rs. ${bill.netAmount.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              key: const Key('settle_option_cash'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.positive,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.payments_rounded, size: 18),
              label: Text(AppStrings.statusPaidCashLabel(lang), style: const TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => settleWith(
                ctx,
                'paid_cash',
                AppColors.positive,
                AppStrings.billCreatedCash(lang, bill.netAmount),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('settle_option_digital'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.info,
                side: const BorderSide(color: AppColors.info),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.qr_code_rounded, size: 18),
              label: Text(AppStrings.statusPaidDigitalLabel(lang), style: const TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () => settleWith(
                ctx,
                'paid_digital',
                AppColors.info,
                AppStrings.billCreatedDigital(lang, bill.netAmount),
              ),
            ),
            if (bill.paymentStatus == 'open_tab') ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('settle_option_udhaar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.negative,
                  side: const BorderSide(color: AppColors.negative),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.receipt_long_rounded, size: 18),
                label: Text(AppStrings.statusUdhaarLabel(lang), style: const TextStyle(fontWeight: FontWeight.bold)),
                onPressed: () {
                  Navigator.pop(ctx);
                  _showUdhaarCustomerDialog(context, provider, bill, lang);
                },
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel(lang)),
          ),
        ],
      ),
    );
  }

  Future<void> _showUdhaarCustomerDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    HotelCustomerBillEntry bill,
    AppLanguage lang,
  ) async {
    final initialName = bill.tableOrToken.toLowerCase().startsWith('takeaway:')
        ? bill.tableOrToken.substring('takeaway:'.length).trim()
        : '';
    final nameController = TextEditingController(text: initialName);
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    final existingCustomers = provider.customerKhataAccounts;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.receipt_long_rounded, color: AppColors.negative),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppStrings.udhaarCustomerDialogTitle(lang),
                style: AppFonts.title(ctx, weight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${bill.tableOrToken} • Rs. ${bill.netAmount.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
              if (existingCustomers.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: existingCustomers.take(5).map((acc) {
                    return ActionChip(
                      backgroundColor: AppColors.primaryLight,
                      label: Text(
                        '${acc.contact.name}${acc.contact.phone != null ? ' (${acc.contact.phone})' : ''}',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryDark),
                      ),
                      onPressed: () {
                        nameController.text = acc.contact.name;
                        phoneController.text = acc.contact.phone ?? '';
                      },
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                key: const Key('udhaar_name_input'),
                controller: nameController,
                autofocus: initialName.isEmpty,
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: Icon(Icons.person_outline_rounded, color: AppColors.primary, size: 19),
                  labelText: AppStrings.customerNameLabel(lang),
                  hintText: AppStrings.customerNameHint(lang),
                  suffixIcon: VoiceMicSuffixButton(
                    controller: nameController,
                    prompt: AppStrings.speakHintLabel(lang),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('udhaar_phone_input'),
                controller: phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 11,
                inputFormatters: const [
                  PakistanPhoneInputFormatter(),
                ],
                decoration: InputDecoration(
                  isDense: true,
                  counterText: '',
                  prefixIcon: Icon(Icons.phone_outlined, color: AppColors.primary, size: 19),
                  labelText: AppStrings.udhaarCustomerPhoneLabel(lang),
                  hintText: '03001234567',
                  helperText: AppStrings.pakistanPhoneFormatHelper(lang),
                  helperMaxLines: 2,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('udhaar_address_input'),
                controller: addressController,
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.textSecondary, size: 19),
                  labelText: AppStrings.udhaarCustomerAddressLabel(lang),
                  hintText: AppStrings.udhaarCustomerAddressHint(lang),
                  suffixIcon: VoiceMicSuffixButton(
                    controller: addressController,
                    prompt: AppStrings.speakHintLabel(lang),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel(lang)),
          ),
          ElevatedButton(
            key: const Key('udhaar_save_btn'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.negative,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final name = nameController.text.trim();
              final phone = phoneController.text.trim();
              final address = addressController.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.invalidInputMsg(lang)),
                    backgroundColor: AppColors.negative,
                  ),
                );
                return;
              }
              if (!AppStrings.isValidPakistanPhone(phone)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.invalidPakistanPhoneMsg(lang)),
                    backgroundColor: AppColors.negative,
                  ),
                );
                return;
              }
              await provider.assignOrderToUdhaar(
                billId: bill.id,
                customerName: name,
                phone: phone,
                address: address,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.udhaarSavedWithCustomerMsg(lang, name, phone)),
                    backgroundColor: AppColors.warmAmber,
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

  Future<void> _showTotalTablesDialog(BuildContext context, AppLanguage lang) async {
    final provider = context.read<ChaiHotelProvider>();
    final controller = TextEditingController(
      text: provider.totalTables != null ? '${provider.totalTables}' : '',
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.table_bar_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppStrings.totalTablesSetupTitle(lang),
                style: AppFonts.title(ctx, weight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.totalTablesSetupDesc(lang),
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              maxLength: 3,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              decoration: InputDecoration(
                counterText: '',
                labelText: AppStrings.totalTablesLabel(lang),
                hintText: AppStrings.totalTablesHint(lang),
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
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final parsed = int.tryParse(controller.text.trim()) ?? 0;
              if (parsed < 1 || parsed > 999) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.totalTablesRangeError(lang)),
                    backgroundColor: AppColors.negative,
                  ),
                );
                return;
              }
              await provider.setTotalTables(parsed);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.totalTablesSavedMsg(lang, parsed)),
                    backgroundColor: AppColors.positive,
                  ),
                );
              }
            },
            child: Text(AppStrings.saveTablesBtn(lang)),
          ),
        ],
      ),
    );
  }

  Future<void> _showBillBreakdownDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    HotelCustomerBillEntry bill,
    AppLanguage lang,
  ) async {
    final lines = await provider.getBillItems(bill.id);
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${AppStrings.billDetailsTitle(lang)} (${bill.billNumber})'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${AppStrings.orderStatusLabel(lang)}: ${_statusLabel(bill.paymentStatus, lang)}',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: _statusColor(bill.paymentStatus)),
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.formatOrderDateTime(bill.createdAt),
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              ...lines.map((line) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${BilingualTranslator.localize(line.itemNameSnapshot, isUrdu: lang == AppLanguage.urdu)} ×${line.quantity}',
                    ),
                    trailing: Text(
                      'Rs. ${line.lineTotal.toStringAsFixed(0)} (+${line.lineProfit.toStringAsFixed(0)})',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  )),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppStrings.billProfitLabel(lang), style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    '+Rs. ${bill.grossProfit.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.positive),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          if (bill.paymentStatus == 'open_tab')
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx); // Close breakdown dialog
                showUpdateOrderDialog(context, order: bill);
              },
              icon: const Icon(Icons.edit_note_rounded, size: 16),
              label: Text(AppStrings.updateOrderBtn(lang)),
            ),
          ElevatedButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.close(lang))),
        ],
      ),
    );
  }

  void _showGallaBandiDialog(BuildContext context, AppLanguage lang) {
    final openingController = TextEditingController();
    final physicalCashController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.point_of_sale_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppStrings.gallaDialogTitle(lang),
                style: AppFonts.title(context, weight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: openingController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppStrings.gallaOpeningLabel(lang),
                hintText: AppStrings.priceHint(lang),
                prefixText: 'Rs. ',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: physicalCashController,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: AppFonts.numericTabular.copyWith(fontSize: 18, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: AppStrings.gallaCountedLabel(lang),
                hintText: AppStrings.priceHint(lang),
                prefixText: 'Rs. ',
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
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final opening = double.tryParse(openingController.text.trim()) ?? 0.0;
              final count = double.tryParse(physicalCashController.text.trim());
              if (count == null || count < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
                );
                return;
              }
              await context.read<ChaiHotelProvider>().reconcileGalla(
                    morningOpeningCash: opening,
                    physicalCashCounted: count,
                    notes: 'Daily Audit',
                  );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.gallaSavedMsg(lang)),
                    backgroundColor: AppColors.positive,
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

  void _showRecordExpenseDialog(BuildContext context, AppLanguage lang) {
    showDialog(
      context: context,
      builder: (_) => _RecordExpenseDialog(lang: lang),
    );
  }

  /// Optional Advanced Recipe Tools (§3.3) — strictly tucked in Drawer so daily workflow stays zero-math
  void _showAdvancedRecipeDialog(BuildContext context, AppLanguage lang) {
    showDialog(
      context: context,
      builder: (_) => _AdvancedRecipeDialog(lang: lang),
    );
  }
}

class _RecordExpenseDialog extends StatefulWidget {
  final AppLanguage lang;

  const _RecordExpenseDialog({required this.lang});

  @override
  State<_RecordExpenseDialog> createState() => _RecordExpenseDialogState();
}

class _RecordExpenseDialogState extends State<_RecordExpenseDialog> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _category = 'gas';
  String _paymentMode = 'cash';

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.money_off_rounded, color: AppColors.negative),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppStrings.expenseDialogTitle(lang),
              style: AppFonts.title(context, weight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              value: _category,
              isExpanded: true,
              decoration: InputDecoration(labelText: AppStrings.expenseCategoryLabel(lang)),
              items: [
                DropdownMenuItem(value: 'electricity', child: Text(AppStrings.expElectricity(lang))),
                DropdownMenuItem(value: 'gas', child: Text(AppStrings.expGas(lang))),
                DropdownMenuItem(value: 'water', child: Text(AppStrings.expWater(lang))),
                DropdownMenuItem(value: 'rent', child: Text(AppStrings.expRent(lang))),
                DropdownMenuItem(value: 'municipal', child: Text(AppStrings.expMunicipal(lang))),
                DropdownMenuItem(value: 'security', child: Text(AppStrings.expWatchman(lang))),
                DropdownMenuItem(value: 'ice_consumables', child: Text(AppStrings.expCleaningIce(lang))),
                DropdownMenuItem(value: 'misc', child: Text(AppStrings.expMisc(lang))),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('expense_title_input'),
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: AppStrings.expenseTitleLabel(lang),
                hintText: AppStrings.expenseTitleHint(lang),
                suffixIcon: VoiceMicSuffixButton(
                  controller: _titleController,
                  prompt: AppStrings.speakHintLabel(lang),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('expense_amount_input'),
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppStrings.amountLabel(lang),
                hintText: AppStrings.priceHint(lang),
                prefixText: 'Rs. ',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.paymentModeLabel(lang),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                ChoiceChip(
                  label: Text(AppStrings.payModeCash(lang)),
                  selected: _paymentMode == 'cash',
                  onSelected: (_) => setState(() => _paymentMode = 'cash'),
                ),
                ChoiceChip(
                  label: Text(AppStrings.payModeDigital(lang)),
                  selected: _paymentMode == 'digital',
                  onSelected: (_) => setState(() => _paymentMode = 'digital'),
                ),
                ChoiceChip(
                  label: Text(AppStrings.payModeUdhaar(lang)),
                  selected: _paymentMode == 'udhaar',
                  onSelected: (_) => setState(() => _paymentMode = 'udhaar'),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(lang)),
        ),
        ElevatedButton(
          key: const Key('expense_save_btn'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.negative,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () async {
            final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
            final title = _titleController.text.trim();
            if (title.isEmpty || amount <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
              );
              return;
            }
            final messenger = ScaffoldMessenger.of(context);
            await context.read<ChaiHotelProvider>().recordExpense(
                  category: _category,
                  urduTitle: title,
                  amount: amount,
                  paymentMode: _paymentMode,
                );
            if (!context.mounted) return;
            Navigator.pop(context);
            messenger.showSnackBar(
              SnackBar(
                content: Text(AppStrings.expenseSavedMsg(lang)),
                backgroundColor: AppColors.positive,
              ),
            );
          },
          child: Text(AppStrings.save(lang)),
        ),
      ],
    );
  }
}

class _AdvancedRecipeDialog extends StatefulWidget {
  final AppLanguage lang;

  const _AdvancedRecipeDialog({required this.lang});

  @override
  State<_AdvancedRecipeDialog> createState() => _AdvancedRecipeDialogState();
}

class _AdvancedRecipeDialogState extends State<_AdvancedRecipeDialog> {
  late final TextEditingController _milkCtrl;
  late final TextEditingController _pattiCtrl;
  late final TextEditingController _sugarCtrl;
  late final TextEditingController _batchCtrl;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ChaiHotelProvider>();
    _milkCtrl = TextEditingController(text: provider.milkMlPerCup.toStringAsFixed(0));
    _pattiCtrl = TextEditingController(text: provider.pattiGramsPerCup.toStringAsFixed(1));
    _sugarCtrl = TextEditingController(text: provider.sugarGramsPerCup.toStringAsFixed(1));
    _batchCtrl = TextEditingController(text: '${provider.pateelaCupsBatch}');
  }

  @override
  void dispose() {
    _milkCtrl.dispose();
    _pattiCtrl.dispose();
    _sugarCtrl.dispose();
    _batchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final provider = context.read<ChaiHotelProvider>();
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.tune_rounded, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              AppStrings.advancedRecipeTitle(lang),
              style: AppFonts.title(context, weight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.advancedRecipeDesc(lang),
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('recipe_milk_ml_input'),
              controller: _milkCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: AppStrings.milkMlPerCupLabel(lang), suffixText: 'ml'),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('recipe_patti_g_input'),
              controller: _pattiCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: AppStrings.pattiGramsPerCupLabel(lang), suffixText: 'g'),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('recipe_sugar_g_input'),
              controller: _sugarCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: AppStrings.sugarGramsPerCupLabel(lang), suffixText: 'g'),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('recipe_pateela_cups_input'),
              controller: _batchCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: AppStrings.pateelaCupsBatchLabel(lang)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('recipe_reset_btn'),
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await provider.resetAdvancedRecipeSettings();
            if (!context.mounted) return;
            Navigator.pop(context);
            messenger.showSnackBar(
              SnackBar(content: Text(AppStrings.recipeSavedMsg(lang)), backgroundColor: AppColors.positive),
            );
          },
          child: Text(AppStrings.resetDefaultsBtn(lang)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(lang)),
        ),
        ElevatedButton(
          key: const Key('recipe_save_btn'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
          onPressed: () async {
            final milkMl = double.tryParse(_milkCtrl.text.trim()) ?? 0.0;
            final pattiG = double.tryParse(_pattiCtrl.text.trim()) ?? -1.0;
            final sugarG = double.tryParse(_sugarCtrl.text.trim()) ?? -1.0;
            final batch = int.tryParse(_batchCtrl.text.trim()) ?? 0;
            if (milkMl < 50 || pattiG <= 0 || sugarG < 0 || batch < 1) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
              );
              return;
            }
            final messenger = ScaffoldMessenger.of(context);
            await provider.setAdvancedRecipeSettings(
              milkMlPerCup: milkMl,
              pattiGramsPerCup: pattiG,
              sugarGramsPerCup: sugarG,
              pateelaCupsBatch: batch,
            );
            if (!context.mounted) return;
            Navigator.pop(context);
            messenger.showSnackBar(
              SnackBar(content: Text(AppStrings.recipeSavedMsg(lang)), backgroundColor: AppColors.positive),
            );
          },
          child: Text(AppStrings.save(lang)),
        ),
      ],
    );
  }
}

class _OrderFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OrderFilterChip({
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

class _DualRow extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _DualRow({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppFonts.body(context, color: AppColors.textPrimary).copyWith(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            'Rs. ${amount.toStringAsFixed(0)}',
            style: AppFonts.tabularFigures(fontSize: 15, weight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
