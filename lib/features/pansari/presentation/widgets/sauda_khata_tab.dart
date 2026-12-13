import 'package:flutter/material.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/share_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../pansari_viewmodel.dart';
import 'pansari_dialogs.dart';

/// 360° Customer Sauda Khata (3-sec Add, Credit Limit Alert, 30/60/90d Aging, WhatsApp)
/// & FMCG Distributor Ledger + Wapsi/Toot-Phoot Claims (§4 & §7).
class SaudaKhataTab extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;
  final String shopName;

  const SaudaKhataTab({
    super.key,
    required this.vm,
    required this.lang,
    required this.shopName,
  });

  @override
  State<SaudaKhataTab> createState() => _SaudaKhataTabState();
}

class _SaudaKhataTabState extends State<SaudaKhataTab> {
  bool _showDistributors = false;

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final lang = widget.lang;
    final isUrdu = lang == AppLanguage.urdu;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // Customer vs Distributor Toggle
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: ChoiceChip(
                  key: const Key('pansari_khata_customers_tab'),
                  label: Text(AppStrings.pansariCustomersTab(lang)),
                  selected: !_showDistributors,
                  onSelected: (_) => setState(() => _showDistributors = false),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ChoiceChip(
                  key: const Key('pansari_khata_distributors_tab'),
                  label: Text(AppStrings.pansariDistributorsTab(lang)),
                  selected: _showDistributors,
                  onSelected: (_) => setState(() => _showDistributors = true),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // KPI Summary Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUrdu ? 'کل گاہک ادھار (وصولی)' : 'Total Receivable',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        'Rs. ${vm.totalCustomerReceivable.toStringAsFixed(0)}',
                        style: AppFonts.currency(context,
                            baseSize: 18, color: AppColors.negative),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isUrdu ? 'کل وین / سپلائر ادائیگی' : 'Distributor Payable',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                      Text(
                        'Rs. ${vm.totalDistributorPayable.toStringAsFixed(0)}',
                        style: AppFonts.currency(context,
                            baseSize: 18, color: AppColors.warmAmber),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        if (!_showDistributors) ...[
          // 3-Second Add Customer + Aging Filters
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  key: const Key('pansari_quick_add_customer_btn'),
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) =>
                        PansariQuickAddContactDialog(vm: vm, lang: lang),
                  ),
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(AppStrings.pansariQuickAddCustBtn(lang)),
                ),
              ),
              _agingChip(vm, 'all', AppStrings.pansariAgingAll(lang)),
              _agingChip(vm, '30_plus', AppStrings.pansariAging30(lang)),
              _agingChip(vm, '60_plus', AppStrings.pansariAging60(lang)),
              _agingChip(vm, '90_plus', AppStrings.pansariAging90(lang)),
              _agingChip(
                  vm, 'over_limit', AppStrings.pansariAgingOverLimit(lang)),
            ],
          ),
          const SizedBox(height: 10),

          ...vm.customerKhataAccounts.map((acc) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: acc.isOverCreditLimit
                  ? Colors.amber.shade100
                  : AppColors.surfaceCard,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            acc.contact.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                        if (acc.agingBucket != 'current')
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.negativeLight,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${acc.daysSinceLastTx}d',
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.negative),
                            ),
                          ),
                        const SizedBox(width: 6),
                        Text(
                          'Rs. ${acc.ledger.currentBalance.toStringAsFixed(0)}',
                          style: AppFonts.currency(
                            context,
                            baseSize: 16,
                            color: acc.ledger.currentBalance > 0
                                ? AppColors.negative
                                : AppColors.positive,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${acc.contact.phone ?? ''} · ${isUrdu ? "مجموعی تمام دکانیں:" : "Consolidated:"} Rs. ${acc.consolidatedBalance.toStringAsFixed(0)}'
                      '${acc.ledger.creditLimit > 0 ? " · Limit Rs.${acc.ledger.creditLimit.toStringAsFixed(0)}" : ""}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                    if (acc.isOverCreditLimit) ...[
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.pansariOverLimitWarn(
                          lang,
                          acc.contact.name,
                          acc.ledger.currentBalance,
                          acc.ledger.creditLimit,
                        ),
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final amt = await showDialog<double>(
                                context: context,
                                builder: (_) => PansariAmountInputDialog(
                                  title: isUrdu
                                      ? 'وصولی درج کریں'
                                      : 'Receive Payment',
                                  hint: isUrdu ? 'رقم (Rs)' : 'Amount (Rs)',
                                  confirmLabel: AppStrings.save(lang),
                                ),
                              );
                              if (amt != null && amt > 0) {
                                await vm.recordCustomerPayment(
                                  contactId: acc.contact.id,
                                  amount: amt,
                                );
                              }
                            },
                            icon: const Icon(Icons.payments_rounded, size: 18),
                            label: Text(isUrdu ? 'وصولی / جمع' : 'Receive Cash'),
                          ),
                        ),
                        SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final msg = vm.buildCustomerWhatsAppStatement(
                                account: acc,
                                shopName: widget.shopName,
                                isUrdu: isUrdu,
                              );
                              await ShareService.sendViaWhatsApp(
                                text: msg,
                                phone: acc.contact.phone,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppStrings.copiedToClipboardMsg(lang),
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.chat_rounded, size: 18),
                            label: Text(
                                AppStrings.pansariWhatsAppRemindBtn(lang)),
                          ),
                        ),
                        SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            key: Key('pansari_cust_history_${acc.contact.id}'),
                            onPressed: () => _showCustomerHistorySheet(
                              context,
                              vm,
                              acc.contact.id,
                              acc.contact.name,
                              lang,
                            ),
                            icon: const Icon(Icons.history_rounded, size: 18),
                            label: Text(isUrdu ? 'تفصیل / تاریخ' : 'History'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ] else ...[
          // Distributors & Expiry/Damage Claims (§7)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  key: const Key('pansari_add_distributor_btn'),
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => PansariQuickAddContactDialog(
                      vm: vm,
                      lang: lang,
                      contactType: 'DISTRIBUTOR',
                    ),
                  ),
                  icon: const Icon(Icons.local_shipping_rounded),
                  label: Text(isUrdu ? '+ نیا ڈسٹریبیوٹر' : '+ Add Distributor'),
                ),
              ),
              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  key: const Key('pansari_record_claim_btn'),
                  onPressed: vm.distributorKhataAccounts.isEmpty
                      ? null
                      : () => showDialog(
                            context: context,
                            builder: (_) => PansariDistributorClaimDialog(
                                vm: vm, lang: lang),
                          ),
                  icon: const Icon(Icons.assignment_return_outlined),
                  label: Text(AppStrings.pansariRecordClaimBtn(lang)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...vm.distributorKhataAccounts.map((sup) {
            final payable = sup.ledger.currentBalance < 0
                ? sup.ledger.currentBalance.abs()
                : 0.0;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(sup.contact.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                        ),
                        Text(
                          'Payable: Rs. ${payable.toStringAsFixed(0)}',
                          style: AppFonts.currency(context,
                              baseSize: 15, color: AppColors.warmAmber),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () async {
                              final amt = await showDialog<double>(
                                context: context,
                                builder: (_) => PansariAmountInputDialog(
                                  title: isUrdu
                                      ? 'وین کو ادائیگی'
                                      : 'Pay Distributor',
                                  hint: isUrdu ? 'رقم (Rs)' : 'Amount (Rs)',
                                  confirmLabel: AppStrings.save(lang),
                                ),
                              );
                              if (amt != null && amt > 0) {
                                await vm.recordDistributorPayment(
                                  supplierId: sup.contact.id,
                                  amount: amt,
                                );
                              }
                            },
                            child: Text(isUrdu ? 'نقد ادائیگی' : 'Pay Cash'),
                          ),
                        ),
                        SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => showDialog(
                              context: context,
                              builder: (_) => PansariDistributorClaimDialog(
                                vm: vm,
                                lang: lang,
                                preselectedSupplierId: sup.contact.id,
                              ),
                            ),
                            child: Text(AppStrings.pansariRecordClaimBtn(lang)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
          if (vm.distributorClaims.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              isUrdu ? 'حالیہ انوائسز و واپسی کلیمز' : 'Recent Invoices & Claims',
              style: AppFonts.title(context),
            ),
            const SizedBox(height: 6),
            ...vm.distributorClaims.map((c) => Card(
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    title: Text(
                        'Inv #${c.invoiceNumber} (${c.paymentCycleDays == 0 ? "COD" : "${c.paymentCycleDays}d"})'),
                    subtitle: Text(
                        'Bill Rs.${c.deliveryAmount.toStringAsFixed(0)} · Claim -Rs.${c.claimAmount.toStringAsFixed(0)} ${c.claimNotes ?? ""}'),
                  ),
                )),
          ],
        ],
      ],
    );
  }

  Widget _agingChip(PansariViewModel vm, String code, String label) {
    return ChoiceChip(
      key: Key('khata_aging_$code'),
      label: Text(label),
      selected: vm.khataAgingFilter == code,
      onSelected: (_) => vm.setKhataAgingFilter(code),
    );
  }

  void _showCustomerHistorySheet(
    BuildContext context,
    PansariViewModel vm,
    String contactId,
    String contactName,
    AppLanguage lang,
  ) {
    final isUrdu = lang == AppLanguage.urdu;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollCtrl) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$contactName — ${isUrdu ? "کھاتہ ہسٹری" : "360° Ledger History"}',
                style: AppFonts.title(context),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: StreamBuilder<List<LedgerTransactionEntry>>(
                  stream: vm.watchContactTransactions(contactId),
                  builder: (ctx, snap) {
                    final txs = snap.data ?? const [];
                    if (txs.isEmpty) {
                      return Center(
                        child: Text(
                          isUrdu
                              ? 'ابھی کوئی انٹری موجود نہیں'
                              : 'No transactions recorded yet',
                        ),
                      );
                    }
                    return ListView.builder(
                      controller: scrollCtrl,
                      itemCount: txs.length,
                      itemBuilder: (_, i) {
                        final tx = txs[i];
                        final dt = tx.createdAt;
                        final dateStr =
                            '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                        final isDebit = tx.txType == 'DEBIT';
                        return Card(
                          margin: const EdgeInsets.only(bottom: 6),
                          child: ListTile(
                            title: Text(
                              '${tx.txType} · Rs. ${tx.amount.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isDebit
                                    ? AppColors.negative
                                    : AppColors.positive,
                              ),
                            ),
                            subtitle: Text(
                              '$dateStr${tx.notes != null && tx.notes!.isNotEmpty ? " · ${tx.notes}" : ""}',
                            ),
                            trailing: isDebit
                                ? SizedBox(
                                    height: 40,
                                    child: TextButton(
                                      key: Key('pansari_settle_tx_${tx.id}'),
                                      onPressed: () =>
                                          vm.markTransactionSettledInPlace(
                                        tx.id,
                                        settleNote: isUrdu
                                            ? 'وصول / کلیئر'
                                            : 'Settled',
                                      ),
                                      child: Text(
                                        AppStrings.markEntrySettledBtn(lang),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
