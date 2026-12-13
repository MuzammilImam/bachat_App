import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../adaptive/adaptive_icons.dart';
import '../adaptive/adaptive_navigation.dart';
import '../adaptive/adaptive_platform.dart';
import '../database/app_database.dart';
import '../karobar/core_khata_provider.dart';
import '../localization/app_language_provider.dart';
import '../localization/app_strings.dart';
import '../localization/bilingual_translator.dart';
import '../services/share_service.dart';
import '../services/voice_input_service.dart';
import '../theme/app_colors.dart';
import '../typography/app_fonts.dart';
import 'overdue_blink_badge.dart';

/// Module-independent 360° Customer & Supplier Khata Modal Sheet.
/// Uses strictly `CoreKhataProvider` & `AppDatabase` so non-Chai businesses
/// never depend on `chai_hotel`.
class CoreKhata360Sheet extends StatefulWidget {
  final CoreKhataProvider khataProvider;
  final String shopName;

  const CoreKhata360Sheet({
    super.key,
    required this.khataProvider,
    required this.shopName,
  });

  @override
  State<CoreKhata360Sheet> createState() => _CoreKhata360SheetState();
}

class _CoreKhata360SheetState extends State<CoreKhata360Sheet> {
  bool _showSuppliers = false;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppLanguageProvider>().currentLanguage;

    return AnimatedBuilder(
      animation: widget.khataProvider,
      builder: (context, _) {
        final provider = widget.khataProvider;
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(AdaptiveIcons.add(context), size: 17),
                      label: Text(
                        AppStrings.addContactBtn(lang),
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () => _showAddContactDialog(context, provider, lang),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _CoreStatBox(
                        label: AppStrings.receivableLabel(lang),
                        amount: provider.totalShopReceivables,
                        color: AppColors.positive,
                        bgColor: AppColors.positiveLight,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CoreStatBox(
                        label: AppStrings.payableLabel(lang),
                        amount: provider.totalShopPayables,
                        color: AppColors.negative,
                        bgColor: AppColors.negativeLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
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
                                : (isPay
                                    ? AppStrings.payableLabel(lang)
                                    : AppStrings.clearBalanceLabel(lang));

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
                                              style: AppFonts.title(
                                                context,
                                                weight: FontWeight.bold,
                                              ),
                                            ),
                                            if (acct.contact.phone != null &&
                                                acct.contact.phone!.isNotEmpty)
                                              Text(
                                                acct.contact.phone!,
                                                style: AppFonts.body(
                                                  context,
                                                  color: AppColors.textSecondary,
                                                ).copyWith(fontSize: 12),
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
                                  if (acct.isOverdue20Days && !_showSuppliers) ...[
                                    const SizedBox(height: 6),
                                    OverdueBlinkBadge(
                                      label: AppStrings.overdue20DaysBadge(
                                        lang,
                                        acct.daysSinceLastTx,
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
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: bal.abs() > 0
                                                ? AppColors.positive
                                                : AppColors.primary,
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
                                            ),
                                            child: Text(
                                              AppStrings.markEntrySettledBtn(lang),
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      foregroundColor: AppColors.primary,
                                      side: BorderSide(
                                        color: AppColors.primary.withAlpha(110),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    icon: const Icon(Icons.history_rounded, size: 16),
                                    label: Text(
                                      AppStrings.viewHistoryBtn(lang),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    onPressed: () => adaptivePush(
                                      context,
                                      _CoreContactHistoryScreen(
                                        khataProvider: provider,
                                        contactId: acct.contact.id,
                                        shopName: widget.shopName,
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
      },
    );
  }

  Future<void> _showAddContactDialog(
    BuildContext context,
    CoreKhataProvider provider,
    AppLanguage lang,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => _CoreAddContactDialog(provider: provider, lang: lang),
    );
  }

  Future<void> _showTxDialog(
    BuildContext context,
    CoreKhataProvider provider,
    CoreKhataAccountView acct,
    String txType,
    String title,
    AppLanguage lang,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => _CoreAddTxDialog(
        provider: provider,
        acct: acct,
        initialTxType: txType,
        title: title,
        lang: lang,
      ),
    );
  }
}

class _CoreStatBox extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final Color bgColor;

  const _CoreStatBox({
    required this.label,
    required this.amount,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            'Rs. ${amount.toStringAsFixed(0)}',
            style: AppFonts.tabularFigures(fontSize: 17, weight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

class _CoreAddContactDialog extends StatefulWidget {
  final CoreKhataProvider provider;
  final AppLanguage lang;

  const _CoreAddContactDialog({required this.provider, required this.lang});

  @override
  State<_CoreAddContactDialog> createState() => _CoreAddContactDialogState();
}

class _CoreAddContactDialogState extends State<_CoreAddContactDialog> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _selectedType = 'CUSTOMER';
  String? _phoneError;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return AlertDialog(
      title: Text(AppStrings.addContactBtn(lang)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: AppStrings.contactNameLabel(lang),
              prefixIcon: const Icon(Icons.person_outline_rounded),
              suffixIcon: IconButton(
                icon: Icon(Icons.mic_rounded, color: AppColors.primary),
                onPressed: () async {
                  final spoken = await VoiceInputService.listenOnce(
                    lang: lang,
                    prompt: AppStrings.speakHintLabel(lang),
                  );
                  if (spoken != null && spoken.isNotEmpty) {
                    _nameCtrl.text = spoken;
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            inputFormatters: const [
              PakistanPhoneInputFormatter(),
            ],
            decoration: InputDecoration(
              labelText: AppStrings.contactPhoneLabel(lang),
              hintText: '03001234567',
              helperText: AppStrings.pakistanPhoneFormatHelper(lang),
              counterText: '',
              errorText: _phoneError,
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(AppStrings.customersTab(lang))),
                  selected: _selectedType == 'CUSTOMER',
                  onSelected: (_) => setState(() => _selectedType = 'CUSTOMER'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(AppStrings.suppliersTab(lang))),
                  selected: _selectedType == 'DISTRIBUTOR',
                  onSelected: (_) => setState(() => _selectedType = 'DISTRIBUTOR'),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(lang)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: _saving
              ? null
              : () async {
                  final name = _nameCtrl.text.trim();
                  if (name.isEmpty) return;
                  final normalized = AppStrings.normalizePakistanPhone(_phoneCtrl.text);
                  if (normalized.isNotEmpty && !AppStrings.isValidPakistanPhone(normalized)) {
                    setState(() => _phoneError = AppStrings.invalidPakistanPhoneMsg(lang));
                    return;
                  }
                  setState(() => _saving = true);
                  await widget.provider.addContact(
                    name: name,
                    phone: normalized.isEmpty ? null : normalized,
                    contactType: _selectedType,
                  );
                  if (context.mounted) Navigator.pop(context);
                },
          child: Text(AppStrings.save(lang)),
        ),
      ],
    );
  }
}

class _CoreAddTxDialog extends StatefulWidget {
  final CoreKhataProvider provider;
  final CoreKhataAccountView acct;
  final String initialTxType;
  final String title;
  final AppLanguage lang;

  const _CoreAddTxDialog({
    required this.provider,
    required this.acct,
    required this.initialTxType,
    required this.title,
    required this.lang,
  });

  @override
  State<_CoreAddTxDialog> createState() => _CoreAddTxDialogState();
}

class _CoreAddTxDialogState extends State<_CoreAddTxDialog> {
  final _amtCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  late String _txType;

  @override
  void initState() {
    super.initState();
    _txType = widget.initialTxType;
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return AlertDialog(
      title: Text('${widget.title} (${widget.acct.contact.name})'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.initialTxType == 'DEBIT' || widget.initialTxType == 'SUPPLIER_BILL') ...[
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Center(
                      child: Text(
                        AppStrings.entryStatusSettledOption(lang),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    selected: _txType == 'SETTLED_DEBIT' || _txType == 'SETTLED_BILL',
                    selectedColor: AppColors.positiveLight,
                    onSelected: (_) => setState(
                      () => _txType = widget.initialTxType == 'SUPPLIER_BILL'
                          ? 'SETTLED_BILL'
                          : 'SETTLED_DEBIT',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Center(
                      child: Text(
                        AppStrings.entryStatusUdhaarOption(lang),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    selected: _txType == 'DEBIT' || _txType == 'SUPPLIER_BILL',
                    selectedColor: AppColors.negativeLight,
                    onSelected: (_) => setState(() => _txType = widget.initialTxType),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          TextField(
            controller: _amtCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: AppStrings.khataEntryAmountLabel(lang)),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteCtrl,
            decoration: InputDecoration(labelText: AppStrings.khataEntryNotesLabel(lang)),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(lang)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: () async {
            final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0.0;
            if (amt <= 0) return;
            await widget.provider.addTransaction(
              contactId: widget.acct.contact.id,
              txType: _txType,
              amount: amt,
              notes: _noteCtrl.text.trim(),
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(AppStrings.save(lang)),
        ),
      ],
    );
  }
}

class _CoreContactHistoryScreen extends StatelessWidget {
  final CoreKhataProvider khataProvider;
  final String contactId;
  final String shopName;

  const _CoreContactHistoryScreen({
    required this.khataProvider,
    required this.contactId,
    required this.shopName,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppLanguageProvider>().currentLanguage;

    return AnimatedBuilder(
      animation: khataProvider,
      builder: (context, _) {
        final contact = khataProvider.getContactById(contactId);
        final acct = khataProvider.khataAccounts
            .where((a) => a.contact.id == contactId)
            .firstOrNull;
        final balance = acct?.ledger.currentBalance ?? 0.0;

        return Scaffold(
          backgroundColor: AppColors.surfaceBackground,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: Text(contact?.name ?? AppStrings.khataTitle(lang)),
            actions: [
              if ((contact?.phone ?? '').isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.share_rounded),
                  onPressed: () async {
                    await ShareService.sendViaWhatsApp(
                      phone: contact!.phone,
                      text:
                          '$shopName - ${contact.name}: Rs. ${balance.abs().toStringAsFixed(0)}',
                    );
                  },
                ),
            ],
          ),
          body: StreamBuilder<List<LedgerTransactionEntry>>(
            stream: khataProvider.watchContactTransactions(contactId),
            builder: (context, snapshot) {
              final txs = snapshot.data ?? [];
              return ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Rs. ${balance.abs().toStringAsFixed(0)}',
                            style: AppFonts.currency(
                              context,
                              color: balance >= 0 ? AppColors.positive : AppColors.negative,
                              baseSize: 22,
                            ),
                          ),
                          if (balance.abs() > 0) ...[
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.positive,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.verified_rounded, size: 18),
                              label: Text(AppStrings.markEntrySettledBtn(lang)),
                              onPressed: () => khataProvider.settleAllPendingForContact(
                                contactId,
                                settleNote: AppStrings.completelySettledLabel(lang),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...txs.map((tx) {
                    final isActiveUdhaar =
                        tx.txType == 'DEBIT' || tx.txType == 'SUPPLIER_BILL';
                    final isSettled =
                        tx.txType == 'SETTLED_DEBIT' || tx.txType == 'SETTLED_BILL';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          tx.notes?.isNotEmpty == true ? tx.notes! : tx.txType,
                          style: AppFonts.title(context, weight: FontWeight.w600)
                              .copyWith(fontSize: 13),
                        ),
                        subtitle: Text(
                          AppStrings.formatOrderDateTime(tx.createdAt),
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: Wrap(
                          spacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Rs. ${tx.amount.toStringAsFixed(0)}',
                              style: AppFonts.tabularFigures(
                                fontSize: 14,
                                weight: FontWeight.bold,
                                color: isSettled
                                    ? AppColors.positive
                                    : (isActiveUdhaar
                                        ? AppColors.negative
                                        : AppColors.positive),
                              ),
                            ),
                            if (isActiveUdhaar)
                              IconButton(
                                icon: const Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: AppColors.positive,
                                  size: 20,
                                ),
                                onPressed: () => khataProvider.markTxSettledInPlace(
                                  tx.id,
                                  settleNote: AppStrings.completelySettledLabel(lang),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
