import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// Full Customer / Supplier 360° Khata History Detail Screen:
/// - Shows every item/bill/payment/note with exact Date & Time
/// - Allows adding new items/notes or payments right from this page
/// - Automatically shows an option to clear records older than 2 months when history reaches 8+ months
class ContactKhataDetailScreen extends StatelessWidget {
  final String contactId;

  const ContactKhataDetailScreen({super.key, required this.contactId});

  String _txTypeLabel(String txType, AppLanguage lang) {
    switch (txType) {
      case 'SUPPLIER_BILL':
        return AppStrings.txTypeSupplierBill(lang);
      case 'SUPPLIER_PAY':
        return AppStrings.txTypeSupplierPay(lang);
      case 'SETTLED_DEBIT':
        return AppStrings.txTypeSettledDebit(lang);
      case 'SETTLED_BILL':
        return AppStrings.txTypeSettledBill(lang);
      case 'CREDIT':
        return AppStrings.txTypeCustomerCredit(lang);
      default:
        return AppStrings.txTypeCustomerDebit(lang);
    }
  }

  Color _txTypeColor(String txType) {
    switch (txType) {
      case 'SUPPLIER_PAY':
      case 'CREDIT':
      case 'SETTLED_DEBIT':
      case 'SETTLED_BILL':
        return AppColors.positive;
      default:
        return AppColors.negative;
    }
  }

  Future<void> _showAdjustUdhaarDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    ContactEntry contact,
    LedgerTransactionEntry tx, {
    required bool isIncrease,
    required AppLanguage lang,
  }) async {
    final amountCtrl = TextEditingController();
    final title = isIncrease
        ? AppStrings.increaseUdhaarTitle(lang)
        : AppStrings.decreaseUdhaarTitle(lang);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('$title — ${contact.name}', style: AppFonts.title(ctx, weight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${AppStrings.remainingDueLabel(lang)}: Rs. ${tx.amount.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.negative),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('khata_adjust_amount_input'),
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
              decoration: InputDecoration(
                prefixText: 'Rs. ',
                labelText: AppStrings.khataEntryAmountLabel(lang),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            key: const Key('khata_adjust_save_btn'),
            style: ElevatedButton.styleFrom(
              backgroundColor: isIncrease ? AppColors.negative : AppColors.positive,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
              if (amt <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
                );
                return;
              }
              final dtLabel = AppStrings.formatOrderDateTime(DateTime.now());
              final auditTag = isIncrease
                  ? '+Rs. ${amt.toStringAsFixed(0)} ($dtLabel)'
                  : '-Rs. ${amt.toStringAsFixed(0)} ($dtLabel)';
              final messenger = ScaffoldMessenger.of(context);
              await provider.adjustKhataUdhaarInPlace(
                txId: tx.id,
                deltaAmount: amt,
                isIncrease: isIncrease,
                auditLabel: auditTag,
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              final newAmt = isIncrease ? (tx.amount + amt) : (tx.amount - amt).clamp(0.0, double.infinity);
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    newAmt <= 0.01
                        ? AppStrings.entrySettledMsg(lang, tx.amount)
                        : AppStrings.udhaarAdjustedMsg(lang, newAmt),
                  ),
                  backgroundColor: AppColors.positive,
                ),
              );
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddOrEditEntryDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    ContactEntry contact, {
    required String txType,
    required String title,
    required AppLanguage lang,
    LedgerTransactionEntry? existingTx,
    bool allowRecordModeSwitch = false,
  }) async {
    final amountCtrl = TextEditingController(
      text: existingTx != null ? existingTx.amount.toStringAsFixed(0) : '',
    );
    final notesCtrl = TextEditingController(
      text: existingTx?.notes ?? '',
    );
    final loggedTimeStr = AppStrings.formatOrderDateTime(existingTx?.createdAt ?? DateTime.now());
    final isSupplier = contact.contactType == 'DISTRIBUTOR' || contact.contactType == 'BOTH';
    String selectedTxType = txType;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('$title — ${contact.name}', style: AppFonts.title(modalCtx, weight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.loggedAtLabel(lang, loggedTimeStr),
                  style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600),
                ),
                if (existingTx == null && allowRecordModeSwitch) ...[
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.entryStatusChoiceLabel(lang),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        key: const Key('khata_mode_udhaar_chip'),
                        label: Text(AppStrings.entryStatusUdhaarOption(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        selected: selectedTxType == (isSupplier ? 'SUPPLIER_BILL' : 'DEBIT'),
                        selectedColor: AppColors.negativeLight,
                        onSelected: (_) => setModalState(
                          () => selectedTxType = isSupplier ? 'SUPPLIER_BILL' : 'DEBIT',
                        ),
                      ),
                      ChoiceChip(
                        key: const Key('khata_mode_settled_chip'),
                        label: Text(AppStrings.entryStatusSettledOption(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        selected: selectedTxType == (isSupplier ? 'SETTLED_BILL' : 'SETTLED_DEBIT'),
                        selectedColor: AppColors.positiveLight,
                        onSelected: (_) => setModalState(
                          () => selectedTxType = isSupplier ? 'SETTLED_BILL' : 'SETTLED_DEBIT',
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  key: const Key('khata_detail_amount_input'),
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  autofocus: true,
                  decoration: InputDecoration(
                    prefixText: 'Rs. ',
                    labelText: AppStrings.khataEntryAmountLabel(lang),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('khata_detail_notes_input'),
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
          ),
          actions: [
            if (existingTx != null)
              TextButton(
                key: const Key('khata_detail_delete_tx_btn'),
                onPressed: () async {
                  await provider.deleteKhataTransaction(existingTx.id);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(AppStrings.entryDeletedMsg(lang)), backgroundColor: AppColors.warmAmber),
                    );
                  }
                },
                child: Text(AppStrings.delete(lang), style: const TextStyle(color: AppColors.negative)),
              ),
            if (existingTx != null && (existingTx.txType == 'DEBIT' || existingTx.txType == 'SUPPLIER_BILL'))
              TextButton(
                key: const Key('khata_detail_settle_tx_btn'),
                onPressed: () async {
                  await provider.markKhataTxSettledInPlace(
                    existingTx.id,
                    settleNote: '${AppStrings.completelySettledLabel(lang)} (${AppStrings.formatOrderDateTime(DateTime.now())})',
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppStrings.entrySettledMsg(lang, existingTx.amount)),
                        backgroundColor: AppColors.positive,
                      ),
                    );
                  }
                },
                child: Text(AppStrings.markEntrySettledBtn(lang), style: const TextStyle(color: AppColors.positive, fontWeight: FontWeight.bold)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppStrings.cancel(lang)),
            ),
            ElevatedButton(
              key: const Key('khata_detail_save_tx_btn'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () async {
                final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
                if (amt <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
                  );
                  return;
                }
                if (existingTx != null) {
                  await provider.updateKhataTransaction(
                    txId: existingTx.id,
                    newAmount: amt,
                    newNotes: notesCtrl.text,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(AppStrings.entryUpdatedMsg(lang)), backgroundColor: AppColors.positive),
                    );
                  }
                } else {
                  await provider.addKhataTransaction(
                    contactId: contact.id,
                    txType: selectedTxType,
                    amount: amt,
                    notes: notesCtrl.text.trim().isNotEmpty ? notesCtrl.text.trim() : null,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
              child: Text(AppStrings.save(lang)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditContactDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    ContactEntry contact,
    AppLanguage lang,
  ) async {
    final nameCtrl = TextEditingController(text: contact.name);
    final phoneCtrl = TextEditingController(text: contact.phone ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.editContactBtn(lang), style: AppFonts.title(ctx, weight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('khata_edit_contact_name_input'),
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
              key: const Key('khata_edit_contact_phone_input'),
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              maxLength: 11,
              inputFormatters: const [PakistanPhoneInputFormatter()],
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
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            key: const Key('khata_edit_contact_save_btn'),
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
              await provider.updateKhataContact(
                contactId: contact.id,
                name: name,
                phone: phone.isNotEmpty ? phone : null,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.contactUpdatedMsg(lang)), backgroundColor: AppColors.positive),
                );
              }
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  String? _activeShopName(BuildContext context) {
    try {
      return context.read<KarobarProvider>().activeBusiness?.name;
    } catch (_) {
      return null;
    }
  }

  /// Monthly Khata Statement Preview & 1-Tap WhatsApp/Copy Share (§10.2 & §15.6)
  Future<void> _showMonthlyStatementDialog(
    BuildContext context,
    ChaiHotelProvider provider,
    ContactEntry contact,
    AppLanguage lang,
  ) async {
    final now = DateTime.now();
    int year = now.year;
    int month = now.month;
    final shopName = _activeShopName(context);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StreamBuilder<List<LedgerTransactionEntry>>(
        stream: provider.watchContactHistory(contact.id),
        builder: (streamCtx, snapshot) {
          final allTxs = snapshot.data ?? const <LedgerTransactionEntry>[];
          return StatefulBuilder(
            builder: (modalCtx, setSheetState) {
              final report = provider.buildMonthlyStatement(
                contact: contact,
                allContactTxs: allTxs,
                year: year,
                month: month,
                lang: lang,
                shopName: shopName,
              );
              final monthTitle = '$year-${month.toString().padLeft(2, '0')}';

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.description_rounded, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${AppStrings.monthlyStatementTitle(lang)} — ${contact.name}',
                          style: AppFonts.title(modalCtx, weight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        key: const Key('statement_prev_month_btn'),
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: () {
                          setSheetState(() {
                            if (month == 1) {
                              year--;
                              month = 12;
                            } else {
                              month--;
                            }
                          });
                        },
                      ),
                      Text(
                        monthTitle,
                        style: AppFonts.tabularFigures(fontSize: 16, weight: FontWeight.bold, color: AppColors.primary),
                      ),
                      IconButton(
                        key: const Key('statement_next_month_btn'),
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: (year == now.year && month == now.month)
                            ? null
                            : () {
                                setSheetState(() {
                                  if (month == 12) {
                                    year++;
                                    month = 1;
                                  } else {
                                    month++;
                                  }
                                });
                              },
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.surfaceBorder),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: SelectableText(
                          report.formattedText,
                          style: const TextStyle(fontSize: 12, height: 1.45, color: AppColors.textPrimary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('statement_copy_btn'),
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: Text(AppStrings.copyTextBtn(lang)),
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: report.formattedText));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(AppStrings.copiedToClipboardMsg(lang)),
                                  backgroundColor: AppColors.positive,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          key: const Key('statement_whatsapp_btn'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            foregroundColor: Colors.white,
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.chat_rounded, size: 16),
                          label: Text(AppStrings.sendWhatsappBtn(lang)),
                          onPressed: () async {
                            final sent = await ShareService.sendViaWhatsApp(
                              text: report.formattedText,
                              phone: contact.phone,
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (context.mounted && !sent) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(AppStrings.copiedToClipboardMsg(lang)),
                                  backgroundColor: AppColors.primary,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmPruneOldRecords(
    BuildContext context,
    ChaiHotelProvider provider,
    String contactName,
    int olderCount,
    AppLanguage lang,
  ) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.cleaning_services_rounded, color: AppColors.negative),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppStrings.confirmPruneTitle(lang),
                style: AppFonts.title(ctx, weight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          '$contactName\n\n${AppStrings.eightMonthsArchiveDesc(lang, olderCount)}',
          style: AppFonts.body(ctx),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel(lang)),
          ),
          ElevatedButton(
            key: const Key('khata_prune_confirm_btn'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.negative, foregroundColor: Colors.white),
            onPressed: () async {
              final removed = await provider.clearOldKhataRecordsKeepLast2Months(contactId);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.prunedRecordsSuccessMsg(lang, removed)),
                    backgroundColor: AppColors.positive,
                  ),
                );
              }
            },
            child: Text(AppStrings.delete(lang)),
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

    final acct = provider.khataAccounts.where((k) => k.contact.id == contactId).firstOrNull;
    final contact = acct?.contact ?? provider.getContactById(contactId);

    if (contact == null) {
      return Scaffold(
        appBar: AppBar(title: Text(AppStrings.contactHistoryTitle(lang))),
        body: Center(child: Text(AppStrings.noContactsYet(lang))),
      );
    }

    final isSupplier = contact.contactType == 'DISTRIBUTOR' || contact.contactType == 'BOTH';
    final bal = acct?.ledger.currentBalance ?? 0.0;
    final isRec = bal > 0;
    final isPay = bal < 0;
    final balColor = isRec ? AppColors.positive : (isPay ? AppColors.negative : AppColors.textSecondary);
    final balLabel = isRec
        ? AppStrings.receivableLabel(lang)
        : (isPay ? AppStrings.payableLabel(lang) : AppStrings.clearBalanceLabel(lang));

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceCard,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          BilingualTranslator.localize(contact.name, isUrdu: lang == AppLanguage.urdu),
          style: AppFonts.headline(context, color: AppColors.textPrimary).copyWith(fontSize: 19),
        ),
        actions: [
          IconButton(
            key: const Key('khata_edit_contact_btn'),
            tooltip: AppStrings.editContactBtn(lang),
            icon: Icon(AdaptiveIcons.edit(context), color: AppColors.primary),
            onPressed: () => _showEditContactDialog(context, provider, contact, lang),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: OverdueRedBlinkCard(
              isOverdue: (acct?.isOverdue20Days ?? false) && !isSupplier,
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
                              BilingualTranslator.localize(contact.name, isUrdu: lang == AppLanguage.urdu),
                              style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 17),
                            ),
                            if (contact.phone != null && contact.phone!.isNotEmpty)
                              Text(
                                contact.phone!,
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            Text(
                              isSupplier ? AppStrings.suppliersTab(lang) : AppStrings.customersTab(lang),
                              style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Rs. ${bal.abs().toStringAsFixed(0)}',
                            style: AppFonts.tabularFigures(fontSize: 21, weight: FontWeight.bold, color: balColor),
                          ),
                          Text(
                            balLabel,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: balColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if ((acct?.isOverdue20Days ?? false) && !isSupplier) ...[
                    const SizedBox(height: 8),
                    OverdueBlinkBadge(label: AppStrings.overdue20DaysBadge(lang, acct!.daysSinceLastTx)),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('khata_detail_add_entry_btn'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isSupplier ? AppColors.negative : AppColors.primary,
                            side: BorderSide(color: isSupplier ? AppColors.negative : AppColors.primary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: Icon(AdaptiveIcons.add(context), size: 16),
                          label: Text(
                            AppStrings.addNewRecordBtn(lang),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          onPressed: () => _showAddOrEditEntryDialog(
                            context,
                            provider,
                            contact,
                            txType: isSupplier ? 'SUPPLIER_BILL' : 'DEBIT',
                            title: AppStrings.addNewRecordBtn(lang),
                            lang: lang,
                            allowRecordModeSwitch: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          key: const Key('khata_detail_new_udhaar_btn'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.negative,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                          label: Text(
                            isSupplier ? AppStrings.logSupplierPurchaseBtn(lang) : AppStrings.newUdhaarBtn(lang),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          onPressed: () => _showAddOrEditEntryDialog(
                            context,
                            provider,
                            contact,
                            txType: isSupplier ? 'SUPPLIER_BILL' : 'DEBIT',
                            title: isSupplier ? AppStrings.logSupplierPurchaseBtn(lang) : AppStrings.newUdhaarBtn(lang),
                            lang: lang,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.positive,
                            side: const BorderSide(color: AppColors.positive),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.payments_rounded, size: 16),
                          label: Text(
                            isSupplier ? AppStrings.txTypeSupplierPay(lang) : AppStrings.receivePaymentBtn(lang),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          onPressed: () => _showAddOrEditEntryDialog(
                            context,
                            provider,
                            contact,
                            txType: isSupplier ? 'SUPPLIER_PAY' : 'CREDIT',
                            title: isSupplier ? AppStrings.txTypeSupplierPay(lang) : AppStrings.receivePaymentBtn(lang),
                            lang: lang,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('khata_monthly_statement_btn'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.description_outlined, size: 16),
                          label: Text(
                            AppStrings.monthlyStatementBtn(lang),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          onPressed: () => _showMonthlyStatementDialog(context, provider, contact, lang),
                        ),
                      ),
                      if (acct != null && !isSupplier && bal > 0) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            key: const Key('khata_whatsapp_reminder_btn'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF16A34A),
                              side: const BorderSide(color: Color(0xFF16A34A)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.chat_outlined, size: 16),
                            label: Text(
                              AppStrings.whatsappReminderBtn(lang),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            onPressed: () async {
                              final msg = provider.buildWhatsappReminderText(
                                account: acct,
                                lang: lang,
                                shopName: _activeShopName(context),
                              );
                              final launched = await ShareService.sendViaWhatsApp(
                                text: msg,
                                phone: contact.phone,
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
                        ),
                      ],
                    ],
                  ),
                  if (bal.abs() > 0) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const Key('khata_settle_full_btn'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.positive,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                        label: Text(
                          AppStrings.settleFullBalanceBtn(lang),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () async {
                          final settledAmt = bal.abs();
                          await provider.settleAllKhataPendingForContact(
                            contact.id,
                            settleNote: '${AppStrings.completelySettledLabel(lang)} (${AppStrings.formatOrderDateTime(DateTime.now())})',
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(AppStrings.entrySettledMsg(lang, settledAmt)),
                                backgroundColor: AppColors.positive,
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<LedgerTransactionEntry>>(
              stream: provider.watchContactHistory(contactId),
              builder: (context, snap) {
                final txs = snap.data ?? [];
                if (txs.isEmpty) {
                  return Center(
                    child: Text(
                      AppStrings.noTransactionsHistoryYet(lang),
                      style: AppFonts.body(context, color: AppColors.textSecondary),
                    ),
                  );
                }

                // Txs are ordered newest -> oldest
                final oldestTx = txs.last;
                final has8MonthOldData = ChaiHotelProvider.isOlderThan8Months(oldestTx.createdAt);
                final cutoff2Months = ChaiHotelProvider.twoMonthsCutoff();
                final olderThan2MonthsCount =
                    txs.where((t) => t.createdAt.isBefore(cutoff2Months)).length;

                return ListView(
                  physics: AdaptivePlatform.scrollPhysics(context),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    if (has8MonthOldData && olderThan2MonthsCount > 0)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.negativeLight,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.negative),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              AppStrings.eightMonthsArchiveTitle(lang),
                              style: AppFonts.title(context, weight: FontWeight.bold).copyWith(
                                fontSize: 14,
                                color: AppColors.negative,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppStrings.eightMonthsArchiveDesc(lang, olderThan2MonthsCount),
                              style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              key: const Key('khata_prune_8m_btn'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.negative,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              icon: const Icon(Icons.cleaning_services_rounded, size: 17),
                              label: Text(
                                AppStrings.clearOldRecordsKeep2MonthsBtn(lang),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                              onPressed: () => _confirmPruneOldRecords(
                                context,
                                provider,
                                contact.name,
                                olderThan2MonthsCount,
                                lang,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ...txs.map((tx) {
                      final color = _txTypeColor(tx.txType);
                      final isPendingUdhaar = tx.txType == 'DEBIT' || tx.txType == 'SUPPLIER_BILL';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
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
                                        _txTypeLabel(tx.txType, lang),
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
                                      ),
                                      if (tx.notes != null && tx.notes!.trim().isNotEmpty) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          BilingualTranslator.localize(tx.notes!, isUrdu: lang == AppLanguage.urdu),
                                          style: AppFonts.body(context, color: AppColors.textPrimary).copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.schedule_rounded, size: 12, color: AppColors.textSecondary),
                                          const SizedBox(width: 4),
                                          Text(
                                            AppStrings.formatOrderDateTime(tx.createdAt),
                                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Rs. ${tx.amount.toStringAsFixed(0)}',
                                      style: AppFonts.tabularFigures(fontSize: 15, weight: FontWeight.bold, color: color),
                                    ),
                                    IconButton(
                                      key: Key('khata_tx_edit_${tx.id}'),
                                      tooltip: AppStrings.editEntryTitle(lang),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(minWidth: 30, minHeight: 28),
                                      icon: Icon(AdaptiveIcons.edit(context), size: 16, color: AppColors.primary),
                                      onPressed: () => _showAddOrEditEntryDialog(
                                        context,
                                        provider,
                                        contact,
                                        txType: tx.txType,
                                        title: AppStrings.editEntryTitle(lang),
                                        lang: lang,
                                        existingTx: tx,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (isPendingUdhaar) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  OutlinedButton(
                                    key: Key('khata_tx_inc_${tx.id}'),
                                    style: OutlinedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      foregroundColor: AppColors.negative,
                                      side: const BorderSide(color: AppColors.negative),
                                    ),
                                    onPressed: () => _showAdjustUdhaarDialog(
                                      context,
                                      provider,
                                      contact,
                                      tx,
                                      isIncrease: true,
                                      lang: lang,
                                    ),
                                    child: Text(AppStrings.increaseUdhaarBtn(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                  OutlinedButton(
                                    key: Key('khata_tx_dec_${tx.id}'),
                                    style: OutlinedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      foregroundColor: AppColors.primary,
                                      side: BorderSide(color: AppColors.primary),
                                    ),
                                    onPressed: () => _showAdjustUdhaarDialog(
                                      context,
                                      provider,
                                      contact,
                                      tx,
                                      isIncrease: false,
                                      lang: lang,
                                    ),
                                    child: Text(AppStrings.decreaseUdhaarBtn(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                  ElevatedButton.icon(
                                    key: Key('khata_tx_settle_${tx.id}'),
                                    style: ElevatedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      backgroundColor: AppColors.positive,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                    ),
                                    icon: const Icon(Icons.check_circle_outline_rounded, size: 14),
                                    label: Text(AppStrings.markEntrySettledBtn(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    onPressed: () async {
                                      await provider.markKhataTxSettledInPlace(
                                        tx.id,
                                        settleNote: '${AppStrings.completelySettledLabel(lang)} (${AppStrings.formatOrderDateTime(DateTime.now())})',
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(AppStrings.entrySettledMsg(lang, tx.amount)),
                                            backgroundColor: AppColors.positive,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
