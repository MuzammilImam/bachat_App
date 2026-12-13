import 'package:flutter/material.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/share_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../../domain/usecases/daily_closing_audit_usecase.dart';
import '../../domain/usecases/periodic_stock_usecase.dart';
import '../pansari_viewmodel.dart';
import 'pansari_dialogs.dart';

/// Smart Buy List (Mandi List), Periodic Stock Audit (§8), Two-Tier OpEx (§9)
/// & 3-Minute Evening Closing Audit (§10).
class BuyListAuditTab extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;
  final String shopName;

  const BuyListAuditTab({
    super.key,
    required this.vm,
    required this.lang,
    required this.shopName,
  });

  @override
  State<BuyListAuditTab> createState() => _BuyListAuditTabState();
}

class _BuyListAuditTabState extends State<BuyListAuditTab> {
  // Periodic Stock Audit State
  String? _auditVariantId;
  final TextEditingController _beginStockCtrl = TextEditingController(text: '0');
  final TextEditingController _recvStockCtrl = TextEditingController(text: '0');
  final TextEditingController _shelfStockCtrl = TextEditingController(text: '0');
  PeriodicStockAuditResult? _periodicPreview;

  // 3-Minute Closing Audit State
  final TextEditingController _openingGallaCtrl =
      TextEditingController(text: '0');
  final TextEditingController _physicalCashCtrl =
      TextEditingController(text: '0');
  final TextEditingController _recoveriesCtrl =
      TextEditingController(text: '0');
  final Map<String, TextEditingController> _stapleCtrls = {};
  DailyClosingAuditResult? _lastLockedAudit;
  bool _showMonthlyPnl = false;

  @override
  void dispose() {
    _beginStockCtrl.dispose();
    _recvStockCtrl.dispose();
    _shelfStockCtrl.dispose();
    _openingGallaCtrl.dispose();
    _physicalCashCtrl.dispose();
    _recoveriesCtrl.dispose();
    for (final c in _stapleCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _stapleControllerFor(String variantId, double initial) {
    return _stapleCtrls.putIfAbsent(
      variantId,
      () => TextEditingController(text: initial.toStringAsFixed(0)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final lang = widget.lang;
    final isUrdu = lang == AppLanguage.urdu;
    final staples = vm.keyStaples;

    final Map<String, double> stapleCounts = {};
    for (final s in staples) {
      final ctrl =
          _stapleControllerFor(s.variant.id, s.variant.currentStock);
      stapleCounts[s.variant.id] =
          double.tryParse(ctrl.text.trim()) ?? s.variant.currentStock;
    }

    final openingGalla = double.tryParse(_openingGallaCtrl.text.trim()) ?? 0.0;
    final physicalCash = double.tryParse(_physicalCashCtrl.text.trim()) ?? 0.0;
    final recoveries = double.tryParse(_recoveriesCtrl.text.trim()) ?? 0.0;

    final liveAudit = vm.previewDailyClosing(
      openingGalla: openingGalla,
      physicalCashCounted: physicalCash,
      khataRecoveriesToday: recoveries,
      stapleClosingCounts: stapleCounts,
      includeStapleAuditInPnl: false,
    );

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // 1. Smart Buy List (Mandi List)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.pansariBuyListTitle(lang),
                        style: AppFonts.title(context),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_rounded),
                      color: AppColors.primary,
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) =>
                            PansariAddBuyListDialog(vm: vm, lang: lang),
                      ),
                    ),
                  ],
                ),
                if (vm.lowStockItems.isNotEmpty) ...[
                  Text(
                    isUrdu ? 'کم اسٹاک آئٹمز (1 ٹیپ شامل کریں):' : 'Low Stock (1-Tap Add):',
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: vm.lowStockItems.map((item) {
                      return ActionChip(
                        label: Text(
                            '+ ${item.product.productName} (${item.variant.currentStock.toStringAsFixed(0)} ${item.variant.unit})'),
                        onPressed: () => vm.addBuyListItem(
                          variantId: item.variant.id,
                          itemName: item.product.productName,
                          neededQtyLabel:
                              '${(item.variant.minReorderLevel * 2).toStringAsFixed(0)} ${item.variant.unit}',
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 8),
                ...vm.buyListItems.map((b) => CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: b.isOrdered,
                      onChanged: (v) =>
                          vm.toggleBuyListOrdered(b.id, v ?? false),
                      title: Text(
                        '${b.itemName} — ${b.neededQtyLabel}',
                        style: TextStyle(
                          decoration: b.isOrdered
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      secondary: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        onPressed: () => vm.deleteBuyListItem(b.id),
                      ),
                    )),
                if (vm.buyListItems.isNotEmpty)
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      key: const Key('pansari_whatsapp_buy_list_btn'),
                      onPressed: () async {
                        final txt = vm.buildBuyListWhatsAppText(
                          shopName: widget.shopName,
                          isUrdu: isUrdu,
                        );
                        await ShareService.sendViaWhatsApp(text: txt);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text(AppStrings.copiedToClipboardMsg(lang)),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.chat_rounded),
                      label: Text(AppStrings.pansariWhatsAppOrderBtn(lang)),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 2. Periodic Stock Calculation Engine (Beginning + Bought - Remaining = Sold)
        if (vm.catalogItems.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.pansariPeriodicAuditTitle(lang),
                    style: AppFonts.title(context),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _auditVariantId ??
                        vm.catalogItems.first.variant.id,
                    isExpanded: true,
                    items: vm.catalogItems
                        .map((c) => DropdownMenuItem(
                              value: c.variant.id,
                              child: Text(c.displayName(isUrdu),
                                  overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (val) {
                      final cat = vm.catalogItems
                          .where((c) => c.variant.id == val)
                          .firstOrNull;
                      setState(() {
                        _auditVariantId = val;
                        if (cat != null) {
                          _beginStockCtrl.text =
                              cat.variant.beginningStock.toStringAsFixed(0);
                          _recvStockCtrl.text = cat
                              .variant.stockReceivedInPeriod
                              .toStringAsFixed(0);
                          _shelfStockCtrl.text =
                              cat.variant.currentStock.toStringAsFixed(0);
                        }
                        _periodicPreview = null;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _beginStockCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText: isUrdu ? 'ابتدائی' : 'Beginning',
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _recvStockCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText: isUrdu ? 'آمد' : 'Received',
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: TextField(
                          controller: _shelfStockCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: InputDecoration(
                            labelText: isUrdu ? 'شیلف باقی' : 'On Shelf',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () {
                              final vid = _auditVariantId ??
                                  vm.catalogItems.first.variant.id;
                              final cat = vm.catalogItems
                                  .firstWhere((c) => c.variant.id == vid);
                              setState(() {
                                _periodicPreview = vm.previewPeriodicAudit(
                                  beginningStock: double.tryParse(
                                          _beginStockCtrl.text.trim()) ??
                                      0,
                                  stockReceived: double.tryParse(
                                          _recvStockCtrl.text.trim()) ??
                                      0,
                                  currentShelfStock: double.tryParse(
                                          _shelfStockCtrl.text.trim()) ??
                                      0,
                                  unitCost: cat.variant.purchasePrice,
                                  retailSalePrice: cat.variant.salePrice,
                                );
                              });
                            },
                            child: Text(isUrdu ? 'حساب دیکھیں' : 'Calculate Sold'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () async {
                              final vid = _auditVariantId ??
                                  vm.catalogItems.first.variant.id;
                              final shelf = double.tryParse(
                                      _shelfStockCtrl.text.trim()) ??
                                  0;
                              await vm.commitPeriodicStockCalibration(
                                  vid, shelf);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(isUrdu
                                        ? 'اسٹاک کیلیبریٹ ہو گیا'
                                        : 'Periodic shelf stock calibrated'),
                                  ),
                                );
                              }
                            },
                            child: Text(isUrdu ? 'اسٹاک محفوظ' : 'Calibrate'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_periodicPreview != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.positiveLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Sold: ${_periodicPreview!.unitsSold.toStringAsFixed(1)} | Revenue: Rs.${_periodicPreview!.salesRevenue.toStringAsFixed(0)} | COGS: Rs.${_periodicPreview!.cogs.toStringAsFixed(0)} | Gross Profit: +Rs.${_periodicPreview!.grossProfit.toStringAsFixed(0)} (${_periodicPreview!.marginPct.toStringAsFixed(1)}%)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),

        // 3. Two-Tier OpEx & Monthly Overhead Setup
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warmAmber,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) =>
                        PansariPettyExpenseDialog(vm: vm, lang: lang),
                  ),
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(AppStrings.pansariExpenseQuickBtn(lang)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  key: const Key('pansari_overhead_config_btn'),
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) =>
                        PansariOverheadConfigDialog(vm: vm, lang: lang),
                  ),
                  icon: const Icon(Icons.home_work_outlined),
                  label: Text(isUrdu ? 'ماہانہ کرایہ/بل' : 'Fixed Costs /30'),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 4. 3-Minute Evening Closing Audit (Rozana Sham Ka Audit)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.pansariClosingAuditTitle(lang),
                  style: AppFonts.title(context),
                ),
                const SizedBox(height: 8),
                // Step 1: Galla Count
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('pansari_opening_galla_input'),
                        controller: _openingGallaCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: isUrdu ? 'صبح گلہ' : 'Opening Galla',
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        key: const Key('pansari_recoveries_input'),
                        controller: _recoveriesCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: isUrdu ? 'وصولی' : 'Recoveries',
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        key: const Key('pansari_physical_cash_input'),
                        controller: _physicalCashCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: isUrdu ? 'گنتی نقد' : 'Counted Cash',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: liveAudit.gallaStatus == 'matched'
                        ? AppColors.positiveLight
                        : (liveAudit.gallaVariance.abs() > 500
                            ? Colors.amber.shade200
                            : AppColors.negativeLight),
                    borderRadius: BorderRadius.circular(10),
                    border: liveAudit.gallaVariance.abs() > 500
                        ? Border.all(color: Colors.amber.shade900, width: 1.5)
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Expected Galla: Rs. ${liveAudit.expectedCash.toStringAsFixed(0)} | Variance: Rs. ${liveAudit.gallaVariance.toStringAsFixed(0)} (${liveAudit.gallaStatus.toUpperCase()})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (liveAudit.gallaVariance.abs() > 500) ...[
                        const SizedBox(height: 4),
                        Text(
                          isUrdu
                              ? '⚠️ گلے میں Rs. 500 سے زیادہ فرق ہے — براہ کرم کوئی چھوٹا خرچہ یا وین کو نقد ادائیگی چیک کریں۔'
                              : '⚠️ Variance exceeds Rs. 500 — verify if any petty cash expense or van cash payment was missed.',
                          key: const Key('pansari_galla_amber_alert'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (staples.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    isUrdu
                        ? 'اسٹیج 2: اہم اسٹیپلز گنتی'
                        : 'Step 2: Key Staples Quick Count',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  ...staples.map((s) {
                    final ctrl = _stapleControllerFor(
                        s.variant.id, s.variant.currentStock);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(s.displayName(isUrdu)),
                          ),
                          Expanded(
                            child: TextField(
                              controller: ctrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                isDense: true,
                                labelText: s.variant.unit,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
                const Divider(height: 16),
                // Step 3: 3-Level P&L Statement (Daily | Monthly Toggle)
                Row(
                  children: [
                    ChoiceChip(
                      key: const Key('pansari_pnl_daily_toggle'),
                      label: Text(isUrdu ? 'آج کا حساب' : 'Daily'),
                      selected: !_showMonthlyPnl,
                      onSelected: (_) => setState(() => _showMonthlyPnl = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      key: const Key('pansari_pnl_monthly_toggle'),
                      label: Text(isUrdu ? 'ماہانہ حساب' : 'Monthly'),
                      selected: _showMonthlyPnl,
                      onSelected: (_) => setState(() => _showMonthlyPnl = true),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (!_showMonthlyPnl) ...[
                  _pnlLine(isUrdu ? 'کل بکری (Sales)' : 'Total Sales',
                      liveAudit.totalSales),
                  _pnlLine(isUrdu ? 'خرید لاگت (COGS)' : 'Less COGS',
                      -liveAudit.totalCogs),
                  _pnlLine(isUrdu ? 'گراس منافع' : 'Gross Profit',
                      liveAudit.grossProfit,
                      bold: true),
                  _pnlLine(
                      isUrdu ? 'روزانہ اخراجات (Petty OpEx)' : 'Less Petty OpEx',
                      -liveAudit.pettyOpEx),
                  _pnlLine(
                      isUrdu
                          ? 'ماہانہ کرایہ و بجلی حصہ (/30)'
                          : 'Less Prorated Rent & Elec (/30)',
                      -liveAudit.totalProratedOverhead),
                  const Divider(height: 10),
                  _pnlLine(
                    isUrdu ? 'آج کا خالص منافع' : 'Net Take-Home Profit',
                    liveAudit.netOperatingProfit,
                    bold: true,
                    color: liveAudit.netOperatingProfit >= 0
                        ? AppColors.positive
                        : AppColors.negative,
                  ),
                ] else ...[
                  _pnlLine(isUrdu ? 'ماہانہ کل بکری' : 'Monthly Sales',
                      vm.monthlyBilledSales),
                  _pnlLine(isUrdu ? 'ماہانہ خرید لاگت (COGS)' : 'Less Monthly COGS',
                      -vm.monthlyBilledCogs),
                  _pnlLine(isUrdu ? 'ماہانہ گراس منافع' : 'Monthly Gross Profit',
                      vm.monthlyGrossProfit,
                      bold: true),
                  _pnlLine(
                      isUrdu ? 'ماہانہ اخراجات (Petty OpEx)' : 'Less Monthly Petty OpEx',
                      -vm.monthlyPettyExpenses),
                  _pnlLine(
                      isUrdu ? 'ماہانہ مقررہ اخراجات' : 'Less Monthly Overhead',
                      -vm.monthlyOverheadCost),
                  const Divider(height: 10),
                  _pnlLine(
                    isUrdu ? 'ماہانہ خالص منافع' : 'Monthly Net Profit',
                    vm.monthlyNetOperatingProfit,
                    bold: true,
                    color: vm.monthlyNetOperatingProfit >= 0
                        ? AppColors.positive
                        : AppColors.negative,
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          key: const Key('pansari_lock_day_btn'),
                          onPressed: () async {
                            final res = await vm.lockDailyClosing(
                              openingGalla: openingGalla,
                              physicalCashCounted: physicalCash,
                              khataRecoveriesToday: recoveries,
                              stapleClosingCounts: stapleCounts,
                            );
                            if (mounted) {
                              setState(() => _lastLockedAudit = res);
                            }
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isUrdu
                                      ? 'دن لاک ہو گیا اور منڈی لسٹ اپ ڈیٹ ہو گئی'
                                      : 'Day locked & low staples added to Buy List'),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.lock_outline_rounded),
                          label: Text(AppStrings.pansariLockDayBtn(lang)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          key: const Key('pansari_whatsapp_audit_btn'),
                          onPressed: () async {
                            final slip = vm.buildDailyAuditWhatsAppSlip(
                              _lastLockedAudit ?? liveAudit,
                              shopName: widget.shopName,
                              isUrdu: isUrdu,
                              khataRecoveriesToday: recoveries,
                            );
                            await ShareService.sendViaWhatsApp(text: slip);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      AppStrings.copiedToClipboardMsg(lang)),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.chat_rounded),
                          label: Text(AppStrings.pansariWhatsAppAuditBtn(lang)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _pnlLine(String label, double amount,
      {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            'Rs. ${amount.toStringAsFixed(0)}',
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
