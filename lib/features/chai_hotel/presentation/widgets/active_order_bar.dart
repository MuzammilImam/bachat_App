import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/voice_input_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';

/// Floating Checkout Bar: Supports Cash, Digital QR, Udhaar Khata, and Table/Charpai Running Tabs (§10.2)
class ActiveOrderBar extends StatelessWidget {
  final String? defaultTableOrToken;
  final VoidCallback? onOrderSaved;
  final bool hasPresetIdentity;
  final bool isTakeawayPreset;
  final String? blockedMessage;

  const ActiveOrderBar({
    super.key,
    this.defaultTableOrToken,
    this.onOrderSaved,
    this.hasPresetIdentity = false,
    this.isTakeawayPreset = false,
    this.blockedMessage,
  });

  String get _resolvedIdentity {
    final trimmed = defaultTableOrToken?.trim() ?? '';
    return trimmed.isNotEmpty ? trimmed : 'Counter';
  }

  bool _guardCanSubmit(BuildContext context) {
    final msg = blockedMessage?.trim();
    if (msg == null || msg.isEmpty) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.negative,
      ),
    );
    return false;
  }

  void _showUdhaarDialog(BuildContext context, ChaiHotelProvider provider, double total) {
    final lang = context.read<AppLanguageProvider>().currentLanguage;
    final customerController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(AdaptiveIcons.receipt(context), color: AppColors.negative),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppStrings.udhaarDialogTitle(lang),
                style: AppFonts.title(context, weight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: TextField(
          controller: customerController,
          autofocus: true,
          decoration: InputDecoration(
            labelText: AppStrings.customerNameLabel(lang),
            hintText: AppStrings.customerNameHint(lang),
            suffixIcon: VoiceMicSuffixButton(
              controller: customerController,
              prompt: AppStrings.speakHintLabel(lang),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.cancel(lang)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.negative,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final customer = customerController.text.trim();
              if (customer.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.invalidInputMsg(lang)),
                    backgroundColor: AppColors.negative,
                  ),
                );
                return;
              }
              await provider.checkoutBill(
                paymentStatus: 'unpaid_udhaar',
                tableOrToken: customer,
                defaultVendorLabel: AppStrings.rotiTitle(lang),
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.billCreatedUdhaar(lang, total, customer)),
                    backgroundColor: AppColors.warmAmber,
                  ),
                );
              }
              onOrderSaved?.call();
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  void _showRunningTabDialog(BuildContext context, ChaiHotelProvider provider) {
    final lang = context.read<AppLanguageProvider>().currentLanguage;
    final tabController = TextEditingController(
      text: (defaultTableOrToken != null && defaultTableOrToken!.trim().isNotEmpty)
          ? defaultTableOrToken!.trim()
          : '',
    );
    final openTabs = provider.openTableTabs;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppStrings.addToTabTitle(lang), style: AppFonts.title(context, weight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: tabController,
                autofocus: openTabs.isEmpty,
                decoration: InputDecoration(
                  labelText: AppStrings.newTabLabel(lang),
                  hintText: AppStrings.newTabHint(lang),
                ),
              ),
              if (openTabs.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  AppStrings.existingTabsLabel(lang),
                  style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: openTabs.map((tab) {
                    return ActionChip(
                      backgroundColor: AppColors.primaryLight,
                      label: Text(
                        '${tab.tableOrToken} (Rs. ${tab.netAmount.toStringAsFixed(0)})',
                        style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () async {
                        await provider.addToRunningTab(
                          existingBillId: tab.id,
                          tableOrToken: tab.tableOrToken,
                          defaultVendorLabel: AppStrings.rotiTitle(lang),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(AppStrings.tabUpdatedMsg(lang, tab.tableOrToken)),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        }
                        onOrderSaved?.call();
                      },
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final tabName = tabController.text.trim();
              if (tabName.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.invalidInputMsg(lang)), backgroundColor: AppColors.negative),
                );
                return;
              }
              await provider.addToRunningTab(
                tableOrToken: tabName,
                defaultVendorLabel: AppStrings.rotiTitle(lang),
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.tabUpdatedMsg(lang, tabName)),
                    backgroundColor: AppColors.primary,
                  ),
                );
              }
              onOrderSaved?.call();
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    context.watch<AppThemeProvider>();
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    final count = provider.cartItemCount;
    final total = provider.cartTotal;

    if (count == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        border: const Border(top: BorderSide(color: AppColors.surfaceBorder)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(16),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.itemsSelected(lang, count),
                        style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
                      ),
                      Text(
                        'Rs. ${total.toStringAsFixed(0)}',
                        style: AppFonts.tabularFigures(
                          fontSize: 21,
                          weight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: AppStrings.clearCart(lang),
                  onPressed: () => provider.clearCart(),
                  icon: Icon(AdaptiveIcons.delete(context), color: AppColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (provider.targetOrder != null)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: Icon(AdaptiveIcons.add(context), size: 18),
                      label: Text(
                        '${AppStrings.addToThisOrderBtn(lang)} (${provider.targetOrder!.tableOrToken})',
                      ),
                      onPressed: () async {
                        final target = provider.targetOrder!;
                        await provider.addToRunningTab(
                          existingBillId: target.id,
                          tableOrToken: target.tableOrToken,
                          defaultVendorLabel: AppStrings.rotiTitle(lang),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(AppStrings.tabUpdatedMsg(lang, target.tableOrToken)),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        }
                        onOrderSaved?.call();
                      },
                    ),
                  ),
                ],
              )
            else if (hasPresetIdentity)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('place_order_submit_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
                  label: Text(
                    AppStrings.placeOrderBtn(lang),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () async {
                    if (!_guardCanSubmit(context)) return;
                    AdaptivePlatform.tapFeedback(context);
                    await provider.checkoutBill(
                      paymentStatus: 'open_tab',
                      tableOrToken: _resolvedIdentity,
                      defaultVendorLabel: AppStrings.rotiTitle(lang),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(AppStrings.orderCreatedPendingMsg(lang, _resolvedIdentity)),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    }
                    onOrderSaved?.call();
                  },
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: Icon(AdaptiveIcons.check(context), size: 16),
                      label: Text(AppStrings.billCashBtn(lang)),
                      onPressed: () async {
                        if (!_guardCanSubmit(context)) return;
                        AdaptivePlatform.tapFeedback(context);
                        await provider.checkoutBill(
                          paymentStatus: 'paid_cash',
                          tableOrToken: _resolvedIdentity,
                          defaultVendorLabel: AppStrings.rotiTitle(lang),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(AppStrings.billCreatedCash(lang, total)),
                              backgroundColor: AppColors.positive,
                            ),
                          );
                        }
                        onOrderSaved?.call();
                      },
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.info,
                        side: const BorderSide(color: AppColors.info),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.qr_code_rounded, size: 16),
                      label: Text(AppStrings.billDigitalBtn(lang)),
                      onPressed: () async {
                        if (!_guardCanSubmit(context)) return;
                        await provider.checkoutBill(
                          paymentStatus: 'paid_digital',
                          tableOrToken: _resolvedIdentity,
                          defaultVendorLabel: AppStrings.rotiTitle(lang),
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(AppStrings.billCreatedDigital(lang, total)),
                              backgroundColor: AppColors.info,
                            ),
                          );
                        }
                        onOrderSaved?.call();
                      },
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.warmAmber,
                        side: BorderSide(color: AppColors.warmAmber),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () async {
                        if (!_guardCanSubmit(context)) return;
                        if (hasPresetIdentity) {
                          await provider.checkoutBill(
                            paymentStatus: 'open_tab',
                            tableOrToken: _resolvedIdentity,
                            defaultVendorLabel: AppStrings.rotiTitle(lang),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(AppStrings.tabUpdatedMsg(lang, _resolvedIdentity)),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          }
                          onOrderSaved?.call();
                        } else {
                          _showRunningTabDialog(context, provider);
                        }
                      },
                      child: Text(
                        hasPresetIdentity ? AppStrings.saveOpenOrderBtn(lang) : AppStrings.openTabBtn(lang),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.negative,
                        side: const BorderSide(color: AppColors.negative),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        if (!_guardCanSubmit(context)) return;
                        _showUdhaarDialog(context, provider, total);
                      },
                      child: Text(AppStrings.billUdhaarBtn(lang)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
