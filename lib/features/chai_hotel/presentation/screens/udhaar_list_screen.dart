import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/services/share_service.dart';
import '../../../../core/services/voice_input_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/typography/app_fonts.dart';
import '../../../multi_karobar/presentation/karobar_provider.dart';
import '../chai_hotel_provider.dart';
import '../widgets/overdue_blink_badge.dart';
import 'contact_khata_detail_screen.dart';

/// Dedicated Udhaar Customers List Screen:
/// - Defaults cleanly to `Due Only` (`bal > 0`) so settled customers do not mix in
/// - Supports search by Name or 11-digit Phone
/// - Blinks red on customers overdue >= 20 days
/// - Supports partial due payment (Cash / Digital QR) & adding more Udhaar
class UdhaarListScreen extends StatefulWidget {
  const UdhaarListScreen({super.key});

  @override
  State<UdhaarListScreen> createState() => _UdhaarListScreenState();
}

class _UdhaarListScreenState extends State<UdhaarListScreen> {
  String _filter = 'pending'; // 'pending' (default), 'settled', 'all'
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showPayPartialDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    KhataAccountView acct,
    AppLanguage lang,
  ) async {
    final currentDue = acct.ledger.currentBalance;
    final amountController = TextEditingController(
      text: currentDue > 0 ? currentDue.toStringAsFixed(0) : '',
    );
    String paymentMethod = 'paid_cash';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            '${AppStrings.payPartialTitle(lang)} (${acct.contact.name})',
            style: AppFonts.title(modalCtx, weight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${AppStrings.remainingDueLabel(lang)}: Rs. ${currentDue.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.negative),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('udhaar_partial_pay_amount_input'),
                controller: amountController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  prefixText: 'Rs. ',
                  labelText: AppStrings.khataEntryAmountLabel(lang),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                AppStrings.paymentModeLabel(lang),
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    key: const Key('udhaar_partial_mode_cash'),
                    label: Text(
                      AppStrings.statusPaidCashLabel(lang),
                      style: TextStyle(
                        color: paymentMethod == 'paid_cash' ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    selected: paymentMethod == 'paid_cash',
                    selectedColor: AppColors.positive,
                    onSelected: (_) => setModalState(() => paymentMethod = 'paid_cash'),
                  ),
                  ChoiceChip(
                    key: const Key('udhaar_partial_mode_digital'),
                    label: Text(
                      AppStrings.statusPaidDigitalLabel(lang),
                      style: TextStyle(
                        color: paymentMethod == 'paid_digital' ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    selected: paymentMethod == 'paid_digital',
                    selectedColor: AppColors.info,
                    onSelected: (_) => setModalState(() => paymentMethod = 'paid_digital'),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppStrings.cancel(lang)),
            ),
            ElevatedButton(
              key: const Key('udhaar_partial_save_btn'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.positive,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final amt = double.tryParse(amountController.text.trim()) ?? 0.0;
                if (amt <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
                  );
                  return;
                }
                if (amt > currentDue + 0.01) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.dueAmountExceededMsg(lang, currentDue)),
                      backgroundColor: AppColors.negative,
                    ),
                  );
                  return;
                }
                await provider.payPartialUdhaar(
                  contactId: acct.contact.id,
                  amount: amt,
                  paymentStatus: paymentMethod,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.udhaarDueRecordedMsg(lang, amt)),
                      backgroundColor: AppColors.positive,
                    ),
                  );
                }
              },
              child: Text(AppStrings.save(lang)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddMoreUdhaarDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    KhataAccountView acct,
    AppLanguage lang,
  ) async {
    final amountController = TextEditingController();
    final notesController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          '${AppStrings.addMoreUdhaarTitle(lang)} (${acct.contact.name})',
          style: AppFonts.title(ctx, weight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('udhaar_add_more_amount_input'),
              controller: amountController,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(
                prefixText: 'Rs. ',
                labelText: AppStrings.khataEntryAmountLabel(lang),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('udhaar_add_more_notes_input'),
              controller: notesController,
              decoration: InputDecoration(
                labelText: AppStrings.khataEntryNotesLabel(lang),
                suffixIcon: VoiceMicSuffixButton(
                  controller: notesController,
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
            key: const Key('udhaar_add_more_save_btn'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.negative,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final amt = double.tryParse(amountController.text.trim()) ?? 0.0;
              if (amt <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
                );
                return;
              }
              await provider.addMoreUdhaar(
                contactId: acct.contact.id,
                amount: amt,
                notes: notesController.text.trim().isNotEmpty ? notesController.text.trim() : null,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.udhaarAddedMoreMsg(lang, amt)),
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

  @override
  Widget build(BuildContext context) {
    context.watch<AppThemeProvider>();
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    final provider = context.watch<ChaiHotelProvider>();

    final allCustomers = provider.customerKhataAccounts;
    final dueCustomers = allCustomers.where((v) => v.ledger.currentBalance > 0).toList();
    final settledCustomers = allCustomers.where((v) => v.ledger.currentBalance <= 0).toList();

    final baseList = _filter == 'pending'
        ? dueCustomers
        : (_filter == 'settled' ? settledCustomers : allCustomers);

    final q = _searchQuery.trim().toLowerCase();
    final accounts = (q.isEmpty
            ? List<KhataAccountView>.from(baseList)
            : baseList.where((acct) {
                final nameMatch = acct.contact.name.toLowerCase().contains(q);
                final phoneMatch = (acct.contact.phone ?? '').contains(q);
                return nameMatch || phoneMatch;
              }).toList())
      ..sort((a, b) {
        if (a.isOverdue20Days != b.isOverdue20Days) {
          return a.isOverdue20Days ? -1 : 1;
        }
        return b.ledger.currentBalance.compareTo(a.ledger.currentBalance);
      });

    final overdueCount = provider.overdue20UdhaarCount;

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceCard,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          AppStrings.udhaarListPageTitle(lang),
          style: AppFonts.headline(context, color: AppColors.textPrimary).copyWith(fontSize: 19),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.surfaceBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.dueCustomersCount(lang, dueCustomers.length),
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Rs. ${provider.totalShopReceivables.toStringAsFixed(0)}',
                          style: AppFonts.tabularFigures(fontSize: 20, weight: FontWeight.bold, color: AppColors.negative),
                        ),
                      ],
                    ),
                  ),
                ),
                if (overdueCount > 0) ...[
                  const SizedBox(width: 10),
                  OverdueBlinkBadge(label: '20+d: $overdueCount'),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
            child: TextField(
              key: const Key('udhaar_search_input'),
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                isDense: true,
                fillColor: AppColors.surfaceCard,
                hintText: AppStrings.searchCustomerHint(lang),
                prefixIcon: const Icon(Icons.search_rounded, size: 19, color: AppColors.textSecondary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Row(
              children: [
                ChoiceChip(
                  key: const Key('udhaar_filter_pending'),
                  label: Text(
                    '${AppStrings.udhaarFilterPending(lang)} (${dueCustomers.length})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _filter == 'pending' ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  selected: _filter == 'pending',
                  selectedColor: AppColors.negative,
                  backgroundColor: AppColors.surfaceCard,
                  onSelected: (_) => setState(() => _filter = 'pending'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  key: const Key('udhaar_filter_settled'),
                  label: Text(
                    '${AppStrings.udhaarFilterSettled(lang)} (${settledCustomers.length})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _filter == 'settled' ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  selected: _filter == 'settled',
                  selectedColor: AppColors.positive,
                  backgroundColor: AppColors.surfaceCard,
                  onSelected: (_) => setState(() => _filter = 'settled'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  key: const Key('udhaar_filter_all'),
                  label: Text(
                    '${AppStrings.udhaarFilterAll(lang)} (${allCustomers.length})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _filter == 'all' ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  selected: _filter == 'all',
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surfaceCard,
                  onSelected: (_) => setState(() => _filter = 'all'),
                ),
              ],
            ),
          ),
          Expanded(
            child: accounts.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        _filter == 'pending' && dueCustomers.isEmpty
                            ? AppStrings.noPendingUdhaarMsg(lang)
                            : AppStrings.noUdhaarCustomers(lang),
                        textAlign: TextAlign.center,
                        style: AppFonts.body(context, color: AppColors.textSecondary),
                      ),
                    ),
                  )
                : ListView.separated(
                    physics: AdaptivePlatform.scrollPhysics(context),
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    itemCount: accounts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final acct = accounts[idx];
                      final bal = acct.ledger.currentBalance;
                      final hasDue = bal > 0;

                      return OverdueRedBlinkCard(
                        key: ValueKey('${_filter}_${acct.contact.id}'),
                        isOverdue: acct.isOverdue20Days,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                        style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 15),
                                      ),
                                      if (acct.contact.phone != null && acct.contact.phone!.isNotEmpty)
                                        Text(
                                          acct.contact.phone!,
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                      if (acct.ledger.lastTxDate != null)
                                        Text(
                                          AppStrings.formatOrderDateTime(acct.ledger.lastTxDate!),
                                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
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
                                        fontSize: 17,
                                        weight: FontWeight.bold,
                                        color: hasDue ? AppColors.negative : AppColors.positive,
                                      ),
                                    ),
                                    Text(
                                      hasDue ? AppStrings.remainingDueLabel(lang) : AppStrings.settledLabel(lang),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: hasDue ? AppColors.negative : AppColors.positive,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (acct.isOverdue20Days) ...[
                              const SizedBox(height: 8),
                              OverdueBlinkBadge(
                                label: AppStrings.overdue20DaysBadge(lang, acct.daysSinceLastTx),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                if (hasDue)
                                  ElevatedButton.icon(
                                    key: Key('udhaar_pay_due_${acct.contact.id}'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.positive,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      visualDensity: VisualDensity.compact,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    icon: const Icon(Icons.payments_rounded, size: 15),
                                    label: Text(AppStrings.payPartialUdhaarBtn(lang), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                    onPressed: () => _showPayPartialDialog(context, provider, acct, lang),
                                  ),
                                OutlinedButton.icon(
                                  key: Key('udhaar_add_more_${acct.contact.id}'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.negative,
                                    side: const BorderSide(color: AppColors.negative),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    visualDensity: VisualDensity.compact,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  icon: Icon(AdaptiveIcons.add(context), size: 15),
                                  label: Text(AppStrings.addMoreUdhaarBtn(lang), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  onPressed: () => _showAddMoreUdhaarDialog(context, provider, acct, lang),
                                ),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  icon: const Icon(Icons.history_rounded, size: 15),
                                  label: Text(AppStrings.viewHistoryBtn(lang), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  onPressed: () => AdaptivePlatform.adaptivePush(
                                    context,
                                    ContactKhataDetailScreen(contactId: acct.contact.id),
                                  ),
                                ),
                                if (hasDue)
                                  TextButton.icon(
                                    key: Key('udhaar_whatsapp_${acct.contact.id}'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: const Color(0xFF16A34A),
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    icon: const Icon(Icons.chat_rounded, size: 15),
                                    label: Text(AppStrings.whatsappReminderBtn(lang), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                    onPressed: () async {
                                      String? shopName;
                                      try {
                                        shopName = context.read<KarobarProvider>().activeBusiness?.name;
                                      } catch (_) {}
                                      final msg = provider.buildWhatsappReminderText(
                                        account: acct,
                                        lang: lang,
                                        shopName: shopName,
                                      );
                                      final launched = await ShareService.sendViaWhatsApp(
                                        text: msg,
                                        phone: acct.contact.phone,
                                      );
                                      if (context.mounted && !launched) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(AppStrings.copiedToClipboardMsg(lang)),
                                            backgroundColor: const Color(0xFF16A34A),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                              ],
                            ),
                            StreamBuilder<List<LedgerTransactionEntry>>(
                              stream: provider.watchContactHistory(acct.contact.id),
                              builder: (ctx, snap) {
                                final txs = snap.data ?? [];
                                if (txs.isEmpty) return const SizedBox.shrink();
                                final latest = txs.first;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    '${latest.txType} • Rs. ${latest.amount.toStringAsFixed(0)}${latest.notes != null && latest.notes!.isNotEmpty ? ' • ${BilingualTranslator.localize(latest.notes!, isUrdu: lang == AppLanguage.urdu)}' : ''}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
