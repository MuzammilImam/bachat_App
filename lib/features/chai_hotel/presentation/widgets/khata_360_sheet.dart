import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/services/voice_input_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';
import '../screens/contact_khata_detail_screen.dart';
import 'overdue_blink_badge.dart';

/// 360° Customer & Supplier Khata Modal Sheet (§9 & §13)
class Khata360Sheet extends StatefulWidget {
  const Khata360Sheet({super.key});

  @override
  State<Khata360Sheet> createState() => _Khata360SheetState();
}

class _Khata360SheetState extends State<Khata360Sheet> {
  bool _showSuppliers = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    final list = _showSuppliers
        ? provider.supplierKhataAccounts
        : provider.customerKhataAccounts;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        child: Column(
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
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(AdaptiveIcons.khata(context), color: AppColors.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppStrings.khataTitle(lang),
                    style: AppFonts.headline(context).copyWith(fontSize: 18),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(AdaptiveIcons.add(context), size: 17),
                  label: Text(AppStrings.addContactBtn(lang), style: const TextStyle(fontSize: 12)),
                  onPressed: () => _showAddContactDialog(context, provider, lang),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Totals Row
            Row(
              children: [
                Expanded(
                  child: _MiniStatCard(
                    label: AppStrings.receivableLabel(lang),
                    amount: provider.totalShopReceivables,
                    color: AppColors.positive,
                    bgColor: AppColors.positiveLight,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniStatCard(
                    label: AppStrings.payableLabel(lang),
                    amount: provider.totalShopPayables,
                    color: AppColors.negative,
                    bgColor: AppColors.negativeLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Segmented Switch: Customers vs Suppliers
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text(AppStrings.customersTab(lang))),
                    selected: !_showSuppliers,
                    selectedColor: AppColors.primaryLight,
                    onSelected: (_) => setState(() => _showSuppliers = false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text(AppStrings.suppliersTab(lang))),
                    selected: _showSuppliers,
                    selectedColor: AppColors.primaryLight,
                    onSelected: (_) => setState(() => _showSuppliers = true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Text(
                        AppStrings.noContactsYet(lang),
                        style: AppFonts.body(context, color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      controller: scrollController,
                      physics: AdaptivePlatform.scrollPhysics(context),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final acct = list[index];
                        final bal = acct.ledger.currentBalance;
                        final isRec = bal > 0;
                        final isPay = bal < 0;
                        final statusColor = isRec
                            ? AppColors.positive
                            : (isPay ? AppColors.negative : AppColors.textSecondary);
                        final statusLabel = isRec
                            ? AppStrings.receivableLabel(lang)
                            : (isPay ? AppStrings.payableLabel(lang) : AppStrings.clearBalanceLabel(lang));

                        return OverdueRedBlinkCard(
                          isOverdue: acct.isOverdue20Days && !_showSuppliers,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          BilingualTranslator.localize(
                                            acct.contact.name,
                                            isUrdu: lang == AppLanguage.urdu,
                                          ),
                                          style: AppFonts.title(context, weight: FontWeight.bold),
                                        ),
                                        if (acct.contact.phone != null &&
                                            acct.contact.phone!.isNotEmpty)
                                          Text(
                                            acct.contact.phone!,
                                            style: AppFonts.body(context, color: AppColors.textSecondary)
                                                .copyWith(fontSize: 12),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Rs. ${bal.abs().toStringAsFixed(0)}',
                                        style: AppFonts.tabularFigures(
                                          fontSize: 16,
                                          weight: FontWeight.bold,
                                          color: statusColor,
                                        ),
                                      ),
                                      Text(
                                        statusLabel,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: statusColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (acct.consolidatedBalance.toStringAsFixed(0) !=
                                  bal.toStringAsFixed(0)) ...[
                                const SizedBox(height: 6),
                                Text(
                                  AppStrings.crossShopTotal(lang, acct.consolidatedBalance),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              if (acct.isOverdue20Days && !_showSuppliers) ...[
                                const SizedBox(height: 6),
                                OverdueBlinkBadge(
                                  label: AppStrings.overdue20DaysBadge(lang, acct.daysSinceLastTx),
                                ),
                              ] else if (acct.isDormantRisk) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.warmAmberLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    AppStrings.dormantRiskBadge(lang, acct.daysSinceLastTx),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.warmAmber,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: _showSuppliers
                                            ? AppColors.negative
                                            : AppColors.primary,
                                        side: BorderSide(
                                          color: _showSuppliers
                                              ? AppColors.negative
                                              : AppColors.primary,
                                        ),
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: () => _showTxDialog(
                                        context,
                                        provider,
                                        acct,
                                        _showSuppliers ? 'SUPPLIER_BILL' : 'DEBIT',
                                        _showSuppliers
                                            ? AppStrings.logSupplierPurchaseBtn(lang)
                                            : AppStrings.addCreditOrBillBtn(lang),
                                        lang,
                                      ),
                                      child: Text(
                                        _showSuppliers
                                            ? AppStrings.logSupplierPurchaseBtn(lang)
                                            : AppStrings.addCreditOrBillBtn(lang),
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: bal.abs() > 0 ? AppColors.positive : AppColors.primary,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      onPressed: () => _showTxDialog(
                                        context,
                                        provider,
                                        acct,
                                        _showSuppliers ? 'SUPPLIER_PAY' : 'CREDIT',
                                        AppStrings.markEntrySettledBtn(lang),
                                        lang,
                                        prefillAmount: bal.abs() > 0 ? bal.abs() : null,
                                      ),
                                      child: Text(
                                        AppStrings.markEntrySettledBtn(lang),
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                                StreamBuilder<List<LedgerTransactionEntry>>(
                                  stream: provider.watchContactHistory(acct.contact.id),
                                  builder: (ctx, snap) {
                                    final txs = snap.data ?? [];
                                    if (txs.isEmpty) return const SizedBox.shrink();
                                    final latest = txs.first;
                                    final oldest = txs.last;
                                    final canPrune8M = ChaiHotelProvider.isOlderThan8Months(oldest.createdAt);
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  '${AppStrings.formatOrderDateTime(latest.createdAt)} • ${latest.txType} Rs. ${latest.amount.toStringAsFixed(0)}${latest.notes != null && latest.notes!.isNotEmpty ? ' • ${BilingualTranslator.localize(latest.notes!, isUrdu: lang == AppLanguage.urdu)}' : ''}',
                                                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              IconButton(
                                                key: Key('khata_sheet_edit_latest_${acct.contact.id}'),
                                                tooltip: AppStrings.editEntryTitle(lang),
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                                icon: Icon(AdaptiveIcons.edit(context), size: 15, color: AppColors.primary),
                                                onPressed: () => _showEditTxDialog(context, provider, acct, latest, lang),
                                              ),
                                            ],
                                          ),
                                          if (canPrune8M)
                                            Text(
                                              AppStrings.eightMonthsArchiveTitle(lang),
                                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.negative),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: TextButton.icon(
                                    key: Key('khata_history_btn_${acct.contact.id}'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    icon: const Icon(Icons.history_rounded, size: 15),
                                    label: Text(AppStrings.viewHistoryBtn(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    onPressed: () => AdaptivePlatform.adaptivePush(
                                      context,
                                      ContactKhataDetailScreen(contactId: acct.contact.id),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddContactDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    AppLanguage lang,
  ) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String selectedType = _showSuppliers ? 'DISTRIBUTOR' : 'CUSTOMER';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(AppStrings.addContactBtn(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Text(AppStrings.customersTab(lang), style: const TextStyle(fontSize: 11)),
                        selected: selectedType == 'CUSTOMER',
                        onSelected: (_) => setDialogState(() => selectedType = 'CUSTOMER'),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ChoiceChip(
                        label: Text(AppStrings.suppliersTab(lang), style: const TextStyle(fontSize: 11)),
                        selected: selectedType == 'DISTRIBUTOR',
                        onSelected: (_) => setDialogState(() => selectedType = 'DISTRIBUTOR'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('khata_add_name_input'),
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: '${AppStrings.contactNameLabel(lang)} *',
                    suffixIcon: VoiceMicSuffixButton(
                      controller: nameCtrl,
                      prompt: AppStrings.speakHintLabel(lang),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('khata_add_phone_input'),
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 11,
                  inputFormatters: const [
                    PakistanPhoneInputFormatter(),
                  ],
                  decoration: InputDecoration(
                    counterText: '',
                    labelText: AppStrings.contactPhoneLabel(lang),
                    hintText: '03001234567',
                    helperText: AppStrings.pakistanPhoneFormatHelper(lang),
                    helperMaxLines: 2,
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
              key: const Key('khata_add_save_btn'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final phone = phoneCtrl.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
                  );
                  return;
                }
                if (phone.isNotEmpty && !AppStrings.isValidPakistanPhone(phone)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppStrings.invalidPakistanPhoneMsg(lang)), backgroundColor: AppColors.negative),
                  );
                  return;
                }

                // List-first creation: contact starts cleanly at Rs. 0; user adds Credit/Settled/Update from list
                await provider.addKhataContact(
                  name: name,
                  phone: phone.isNotEmpty ? phone : null,
                  contactType: selectedType,
                  initialBalance: 0.0,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(AppStrings.save(lang)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditTxDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    KhataAccountView acct,
    LedgerTransactionEntry tx,
    AppLanguage lang,
  ) {
    final amountCtrl = TextEditingController(text: tx.amount.toStringAsFixed(0));
    final notesCtrl = TextEditingController(text: tx.notes ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${AppStrings.editEntryTitle(lang)} — ${acct.contact.name}', style: AppFonts.title(context, weight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.loggedAtLabel(lang, AppStrings.formatOrderDateTime(tx.createdAt)),
              style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(prefixText: 'Rs. ', labelText: AppStrings.khataEntryAmountLabel(lang)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: notesCtrl,
              decoration: InputDecoration(
                labelText: AppStrings.khataEntryNotesLabel(lang),
                suffixIcon: VoiceMicSuffixButton(
                  controller: notesCtrl,
                  prompt: AppStrings.speakHintLabel(lang),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await provider.deleteKhataTransaction(tx.id);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.entryDeletedMsg(lang)), backgroundColor: AppColors.warmAmber),
                );
              }
            },
            child: Text(AppStrings.delete(lang), style: const TextStyle(color: AppColors.negative)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel(lang)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
              if (amt <= 0) return;
              await provider.updateKhataTransaction(
                txId: tx.id,
                newAmount: amt,
                newNotes: notesCtrl.text,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.entryUpdatedMsg(lang)), backgroundColor: AppColors.positive),
                );
              }
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showTxDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    KhataAccountView acct,
    String txType,
    String title,
    AppLanguage lang, {
    double? prefillAmount,
  }) {
    final amountCtrl = TextEditingController(
      text: prefillAmount != null ? prefillAmount.toStringAsFixed(0) : '',
    );
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('$title — ${acct.contact.name}', style: AppFonts.title(context, weight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppStrings.loggedAtLabel(lang, AppStrings.formatOrderDateTime(DateTime.now())),
              style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: AppStrings.khataEntryAmountLabel(lang)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: notesCtrl,
              decoration: InputDecoration(
                labelText: AppStrings.khataEntryNotesLabel(lang),
                suffixIcon: VoiceMicSuffixButton(
                  controller: notesCtrl,
                  prompt: AppStrings.speakHintLabel(lang),
                ),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
              if (amt <= 0) return;
              await provider.addKhataTransaction(
                contactId: acct.contact.id,
                txType: txType,
                amount: amt,
                notes: notesCtrl.text.trim().isNotEmpty ? notesCtrl.text.trim() : null,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final Color bgColor;

  const _MiniStatCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor.withAlpha(150),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(
            'Rs. ${amount.toStringAsFixed(0)}',
            style: AppFonts.tabularFigures(fontSize: 16, weight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
