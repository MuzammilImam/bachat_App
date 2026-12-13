import 'package:flutter/material.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../pansari_viewmodel.dart';
import 'pansari_dialogs.dart';

/// Zero-Scroll Fixed Counter POS & Hybrid Casio Numpad (§3 & §6).
class CounterPosTab extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;

  const CounterPosTab({
    super.key,
    required this.vm,
    required this.lang,
  });

  @override
  State<CounterPosTab> createState() => _CounterPosTabState();
}

class _CounterPosTabState extends State<CounterPosTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _cashGivenCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    _cashGivenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final lang = widget.lang;
    final isUrdu = lang == AppLanguage.urdu;

    if (vm.catalogItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.storefront_rounded,
                      size: 48, color: AppColors.primary),
                  const SizedBox(height: 12),
                  Text(
                    isUrdu
                        ? 'پنساری اور کریانہ کاؤنٹر تیار ہے'
                        : 'Pansari & Grocery Counter Ready',
                    style: AppFonts.title(context),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      key: const Key('pansari_load_starter_btn'),
                      onPressed: () async {
                        await vm.loadStarterCatalog();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text(AppStrings.pansariStarterLoadedMsg(lang)),
                          ),
                        );
                      },
                      icon: const Icon(Icons.bolt_rounded),
                      label: Text(AppStrings.pansariLoadStarterBtn(lang)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;
        final isShort = constraints.maxHeight < 520;

        return Column(
          children: [
            // Search + Barcode + Expense Out bar
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: vm.setSearchQuery,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          hintText: AppStrings.pansariBarcodeHint(lang),
                          prefixIcon: const Icon(Icons.search_rounded, size: 18),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded,
                                      size: 16),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    vm.setSearchQuery('');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      key: const Key('pansari_barcode_btn'),
                      onPressed: () async {
                        final code = await showDialog<String>(
                          context: context,
                          builder: (_) => PansariBarcodeEntryDialog(lang: lang),
                        );
                        if (code != null && code.isNotEmpty && mounted) {
                          final ok = vm.scanBarcode(code);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isUrdu
                                    ? 'بارکوڈ نہیں ملا'
                                    : 'Barcode not found'),
                              ),
                            );
                          }
                        }
                      },
                      child: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      key: const Key('pansari_expense_out_btn'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.warmAmber,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) =>
                            PansariPettyExpenseDialog(vm: vm, lang: lang),
                      ),
                      icon: const Icon(Icons.payments_outlined, size: 18),
                      label: Text(
                        AppStrings.pansariExpenseQuickBtn(lang),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Category-First Filter Chips (§2.2 Workflow 2)
            _buildCategoryFilterBar(vm, isUrdu),

            // Top Speed-Dial Strip + Category/Search Matches + Rashan Bundles
            _buildTopSpeedDialBar(context, vm, lang, isUrdu),

            // Sachet Fast Bar (Mode C) + Mode A Price-Filtered Smart Match
            if (vm.priceMatchedItems.isNotEmpty)
              _buildPriceMatchedStrip(vm, isUrdu)
            else if (vm.sachetFastBarItems.isNotEmpty && !isShort)
              _buildSachetFastStrip(vm, isUrdu),

            // Parked Bills Strip (Mode D)
            if (vm.parkedBills.isNotEmpty)
              _buildParkedBillsBar(vm, lang, isUrdu),

            // Live Toal Guide Green Banner
            if (vm.liveToalPreview != null && vm.numpadMode == 'rs')
              Container(
                key: const Key('pansari_toal_guide_banner'),
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.shade700,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.scale_rounded,
                        color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${vm.selectedVariantForInput!.product.productName}: ${AppStrings.pansariToalGuideLabel(lang, vm.liveToalPreview!.gramsToWeigh)}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              )
            else if (vm.lastToalGuideMessage != null)
              Container(
                key: const Key('pansari_last_toal_banner'),
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.shade700,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  vm.lastToalGuideMessage!,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ),

            // Negative Stock Soft Warning Banner
            if (vm.hasNegativeStockWarning)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warmAmberLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppStrings.pansariNegativeStockWarn(lang),
                  style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            // Fixed Split Counter: Active Bill Tally + Hybrid Casio Numpad
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
                child: isWide
                    ? Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: _buildActiveBillTally(
                                context, vm, lang, isUrdu),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 5,
                            child: _buildCasioNumpad(context, vm, lang),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(
                            flex: 4,
                            child: _buildActiveBillTally(
                                context, vm, lang, isUrdu),
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            flex: 6,
                            child: _buildCasioNumpad(context, vm, lang),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryFilterBar(PansariViewModel vm, bool isUrdu) {
    final cats = ['ALL', ...vm.categories];
    return SizedBox(
      height: 42,
      child: ListView.builder(
        key: const Key('pos_category_list'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: cats.length,
        itemBuilder: (ctx, i) {
          final cat = cats[i];
          final selected = vm.selectedCategoryFilter == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              key: Key('pos_category_$cat'),
              visualDensity: VisualDensity.compact,
              label: Text(
                cat == 'ALL' ? (isUrdu ? 'تمام' : 'All') : cat,
                style: const TextStyle(fontSize: 11),
              ),
              selected: selected,
              onSelected: (_) => vm.setCategoryFilter(cat),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopSpeedDialBar(
    BuildContext context,
    PansariViewModel vm,
    AppLanguage lang,
    bool isUrdu,
  ) {
    final bool useFiltered =
        vm.selectedCategoryFilter != 'ALL' || vm.searchQuery.isNotEmpty;
    final items = useFiltered
        ? vm.filteredCatalog.take(20).toList()
        : vm.speedDialItems;
    final bundles = vm.bundlesWithItems;

    return SizedBox(
      height: 50,
      child: ListView(
        key: const Key('pos_top_items_list'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        children: [
          ...items.map((item) {
            final isSelected =
                vm.selectedVariantForInput?.variant.id == item.variant.id;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: ActionChip(
                  key: Key('speed_dial_${item.variant.skuCode}'),
                  backgroundColor: isSelected
                      ? AppColors.primaryLight
                      : AppColors.surfaceCard,
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surfaceBorder,
                    width: isSelected ? 1.8 : 1,
                  ),
                  label: Text(
                    '${item.displayName(isUrdu)} · Rs.${item.variant.salePrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  onPressed: () {
                    AdaptivePlatform.tapFeedback(context);
                    vm.selectCatalogItemForPos(item);
                  },
                ),
              ),
            );
          }),
          ...bundles.map((b) {
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: ActionChip(
                  key: Key('rashan_bundle_${b.bundle.id}'),
                  backgroundColor: AppColors.positiveLight,
                  side: const BorderSide(color: AppColors.positive),
                  avatar: const Icon(Icons.inventory_2_rounded,
                      size: 16, color: AppColors.positive),
                  label: Text(
                    '${isUrdu ? b.bundle.urduName : b.bundle.bundleName} · Rs.${b.bundle.bundlePrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  onPressed: () {
                    AdaptivePlatform.tapFeedback(context);
                    vm.addRashanBundleToCart(b);
                  },
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPriceMatchedStrip(PansariViewModel vm, bool isUrdu) {
    final matches = vm.priceMatchedItems;
    return Container(
      key: const Key('pansari_price_matched_strip'),
      height: 44,
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: matches.length,
        itemBuilder: (ctx, i) {
          final item = matches[i];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ActionChip(
              backgroundColor: AppColors.infoLight,
              side: const BorderSide(color: AppColors.info),
              label: Text(
                '${item.displayName(isUrdu)} (Rs.${item.variant.salePrice.toStringAsFixed(0)})',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              onPressed: () => vm.selectCatalogItemForPos(item),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSachetFastStrip(PansariViewModel vm, bool isUrdu) {
    final sachets = vm.sachetFastBarItems;
    return SizedBox(
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: sachets.length,
        itemBuilder: (ctx, i) {
          final s = sachets[i];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ActionChip(
              key: Key('sachet_chip_${s.variant.skuCode}'),
              backgroundColor: AppColors.surfaceMuted,
              label: Text(
                '${s.product.productName} Rs.${s.variant.salePrice.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 11),
              ),
              onPressed: () => vm.addSachetFastItem(s),
            ),
          );
        },
      ),
    );
  }

  Widget _buildParkedBillsBar(
      PansariViewModel vm, AppLanguage lang, bool isUrdu) {
    final parked = vm.parkedBills;
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: parked.length,
        itemBuilder: (ctx, i) {
          final bill = parked[i];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InputChip(
              key: Key('parked_bill_${bill.id}'),
              backgroundColor: AppColors.warmAmberLight,
              label: Text(
                '${bill.billNumber} · Rs.${bill.totalAmount.toStringAsFixed(0)}',
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
              onPressed: () => vm.resumeParkedBill(bill),
              onDeleted: () => vm.discardParkedBill(bill.id),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveBillTally(
    BuildContext context,
    PansariViewModel vm,
    AppLanguage lang,
    bool isUrdu,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.pansariActiveBillTitle(lang),
                    style: AppFonts.title(context).copyWith(fontSize: 14),
                  ),
                ),
                Text(
                  '${AppStrings.pansariTotalPayable(lang)} Rs. ${vm.cartTotal.toStringAsFixed(0)}',
                  key: const Key('pansari_cart_total_text'),
                  style: AppFonts.currency(context,
                      baseSize: 16, color: AppColors.primary),
                ),
              ],
            ),
            const Divider(height: 10),
            Expanded(
              child: vm.cart.isEmpty
                  ? Center(
                      child: Text(
                        AppStrings.pansariEmptyCartHint(lang),
                        style: AppFonts.body(context).copyWith(fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      itemCount: vm.cart.length,
                      itemBuilder: (ctx, idx) {
                        final line = vm.cart[idx];
                        final qtyStr = line.toalGrams != null
                            ? '${line.toalGrams!.toStringAsFixed(0)}g'
                            : '${line.quantity.toStringAsFixed(line.quantity == line.quantity.roundToDouble() ? 0 : 2)} ${line.unitLabel}';
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${idx + 1}. ${isUrdu ? line.urduName : line.itemName} ($qtyStr)',
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                'Rs.${line.lineTotal.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(
                                    minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.close_rounded, size: 15),
                                onPressed: () => vm.removeCartItemAt(idx),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const Divider(height: 8),
            // Cash Given + Baqaya strip
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: TextField(
                      key: const Key('pansari_cash_given_input'),
                      controller: _cashGivenCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (v) =>
                          vm.setCashGiven(double.tryParse(v.trim()) ?? 0.0),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        hintText: AppStrings.pansariCashGivenLabel(lang),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    AppStrings.pansariBaqayaLabel(lang, vm.baqaya),
                    key: const Key('pansari_baqaya_text'),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.positive,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Cash / Khata / Hold buttons (48dp touch targets)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      key: const Key('pansari_checkout_cash_btn'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.positive,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      onPressed: vm.cart.isEmpty
                          ? null
                          : () async {
                              await vm.checkoutCash();
                              _cashGivenCtrl.clear();
                            },
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(AppStrings.pansariCashBtn(lang)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      key: const Key('pansari_checkout_udhaar_btn'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.negative,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      onPressed: vm.cart.isEmpty
                          ? null
                          : () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (_) => PansariUdhaarCheckoutDialog(
                                    vm: vm, lang: lang),
                              );
                              if (ok == true) _cashGivenCtrl.clear();
                            },
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(AppStrings.pansariUdhaarBtn(lang)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    key: const Key('pansari_park_bill_btn'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: vm.cart.isEmpty
                        ? null
                        : () async {
                            await vm.parkCurrentBill();
                            _cashGivenCtrl.clear();
                          },
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(AppStrings.pansariHoldBtn(lang)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCasioNumpad(
    BuildContext context,
    PansariViewModel vm,
    AppLanguage lang,
  ) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            // Mode switches + Display readout
            Row(
              children: [
                Flexible(
                  flex: 3,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _modeChip(vm, 'rs', AppStrings.pansariModeRs(lang)),
                        const SizedBox(width: 4),
                        _modeChip(vm, 'grams', AppStrings.pansariModeGrams(lang)),
                        const SizedBox(width: 4),
                        _modeChip(vm, 'kg', AppStrings.pansariModeKg(lang)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 36,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        vm.numpadBuffer.isEmpty ? '0' : vm.numpadBuffer,
                        key: const Key('pansari_numpad_display'),
                        style: AppFonts.currency(context, baseSize: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // 4 rows of Casio keys + side quick weight keys
            Expanded(
              child: Column(
                children: [
                  _padRow(context, vm, ['7', '8', '9'],
                      sideLabel: AppStrings.pansari1PaaoBtn(lang),
                      onSide: () => vm.applyWeightMultiplier(0.25)),
                  const SizedBox(height: 4),
                  _padRow(context, vm, ['4', '5', '6'],
                      sideLabel: AppStrings.pansari500gBtn(lang),
                      onSide: () => vm.applyWeightMultiplier(0.5)),
                  const SizedBox(height: 4),
                  _padRow(context, vm, ['1', '2', '3'],
                      sideLabel: AppStrings.pansari1KgBtn(lang),
                      onSide: () => vm.applyWeightMultiplier(1.0)),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Row(
                      children: [
                        _digitBtn(vm, '0'),
                        const SizedBox(width: 4),
                        _digitBtn(vm, '.'),
                        const SizedBox(width: 4),
                        Expanded(
                          child: SizedBox(
                            height: double.infinity,
                            child: OutlinedButton(
                              key: const Key('numpad_C'),
                              style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.zero),
                              onPressed: vm.clearNumpad,
                              child: const Text('C',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: double.infinity,
                            child: ElevatedButton(
                              key: const Key('numpad_ENTER'),
                              style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4)),
                              onPressed: vm.applyNumpadEnter,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(AppStrings.pansariEnterBtn(lang)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: OutlinedButton(
                key: const Key('pansari_custom_item_btn'),
                onPressed: vm.numpadNumericValue > 0
                    ? () => vm.addCasioCustomItem()
                    : null,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_circle_outline_rounded, size: 16),
                      const SizedBox(width: 6),
                      Text(AppStrings.pansariCustomBypassBtn(lang)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeChip(PansariViewModel vm, String mode, String label) {
    final selected = vm.numpadMode == mode;
    return ChoiceChip(
      key: Key('numpad_mode_$mode'),
      visualDensity: VisualDensity.compact,
      label: Text(label, style: const TextStyle(fontSize: 11)),
      selected: selected,
      onSelected: (_) => vm.setNumpadMode(mode),
    );
  }

  Widget _padRow(
    BuildContext context,
    PansariViewModel vm,
    List<String> digits, {
    required String sideLabel,
    required VoidCallback onSide,
  }) {
    return Expanded(
      child: Row(
        children: [
          ...digits.expand(
            (d) => [_digitBtn(vm, d), const SizedBox(width: 4)],
          ),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: double.infinity,
              child: FilledButton.tonal(
                key: Key('numpad_quick_${sideLabel.replaceAll(' ', '_')}'),
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4)),
                onPressed: onSide,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(sideLabel,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _digitBtn(PansariViewModel vm, String digit) {
    return Expanded(
      child: SizedBox(
        height: double.infinity,
        child: OutlinedButton(
          key: Key('numpad_$digit'),
          style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => vm.tapNumpadDigit(digit),
          child: Text(
            digit,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
