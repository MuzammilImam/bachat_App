import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';

/// Opens a clean interactive dialog showing existing order items so the operator can
/// add new items from the menu, change quantities (+/-), or delete items atomically.
Future<void> showUpdateOrderDialog(
  BuildContext context, {
  required HotelCustomerBillEntry order,
}) async {
  final provider = context.read<ChaiHotelProvider>();
  final langProvider = context.read<AppLanguageProvider>();
  final lang = langProvider.currentLanguage;
  final isUrdu = langProvider.isUrdu;

  final existingLines = await provider.getBillItems(order.id);
  if (!context.mounted) return;

  final draftLines = existingLines
      .map(
        (e) => EditableOrderLine(
          menuItemId: e.menuItemId,
          itemName: e.itemNameSnapshot,
          unitPrice: e.unitPrice,
          unitCost: e.unitCostSnapshot,
          quantity: e.quantity,
        ),
      )
      .toList();

  final activeMenu = provider.menuItems.where((m) => m.isActive).toList();
  String menuQuery = '';

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (modalCtx, setModalState) {
        final draftTotal = draftLines.fold<double>(0.0, (s, l) => s + l.lineTotal);
        final filteredMenu = menuQuery.trim().isEmpty
            ? activeMenu
            : activeMenu.where((m) {
                final q = menuQuery.trim().toLowerCase();
                return m.name.toLowerCase().contains(q) || m.urduName.toLowerCase().contains(q);
              }).toList();

        void addMenuItem(ChaiMenuItemEntry item) {
          final displayName = BilingualTranslator.display(en: item.name, ur: item.urduName, isUrdu: isUrdu);
          final existingIdx = draftLines.indexWhere((l) => l.menuItemId == item.id);
          setModalState(() {
            if (existingIdx >= 0) {
              draftLines[existingIdx].quantity += 1;
            } else {
              draftLines.add(
                EditableOrderLine(
                  menuItemId: item.id,
                  itemName: displayName,
                  unitPrice: item.salePrice,
                  unitCost: item.vendorCostPrice,
                  quantity: 1,
                ),
              );
            }
          });
        }

        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.updateOrderTitle(lang),
                style: AppFonts.title(modalCtx, weight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                '${order.tableOrToken} • ${order.billNumber}',
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.currentOrderItemsLabel(lang),
                    style: AppFonts.body(modalCtx, color: AppColors.textSecondary)
                        .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  if (draftLines.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.negativeLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        AppStrings.keepOneItemMsg(lang),
                        style: const TextStyle(fontSize: 12, color: AppColors.negative, fontWeight: FontWeight.w600),
                      ),
                    )
                  else
                    ...List.generate(draftLines.length, (idx) {
                      final line = draftLines[idx];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    BilingualTranslator.localize(line.itemName, isUrdu: isUrdu),
                                    style: AppFonts.title(modalCtx, weight: FontWeight.bold).copyWith(fontSize: 13),
                                  ),
                                  Text(
                                    'Rs. ${line.unitPrice.toStringAsFixed(0)} × ${line.quantity} = Rs. ${line.lineTotal.toStringAsFixed(0)}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              key: Key('update_order_dec_$idx'),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                              icon: Icon(Icons.remove_circle_outline_rounded, size: 20, color: AppColors.primary),
                              onPressed: () {
                                setModalState(() {
                                  if (line.quantity > 1) {
                                    line.quantity -= 1;
                                  } else {
                                    draftLines.removeAt(idx);
                                  }
                                });
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Text(
                                '${line.quantity}',
                                style: AppFonts.tabularFigures(fontSize: 14, weight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                            ),
                            IconButton(
                              key: Key('update_order_inc_$idx'),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                              icon: Icon(Icons.add_circle_outline_rounded, size: 20, color: AppColors.primary),
                              onPressed: () => setModalState(() => line.quantity += 1),
                            ),
                            IconButton(
                              key: Key('update_order_del_$idx'),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                              icon: Icon(AdaptiveIcons.delete(modalCtx), size: 19, color: AppColors.negative),
                              onPressed: () => setModalState(() => draftLines.removeAt(idx)),
                            ),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.addFromMenuLabel(lang),
                    style: AppFonts.body(modalCtx, color: AppColors.textSecondary)
                        .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: AppStrings.searchMenuHint(lang),
                      prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    ),
                    onChanged: (v) => setModalState(() => menuQuery = v),
                  ),
                  const SizedBox(height: 8),
                  if (filteredMenu.isEmpty)
                    Text(
                      AppStrings.emptyMenuOrderHint(lang),
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: filteredMenu.map((item) {
                        final label = BilingualTranslator.display(en: item.name, ur: item.urduName, isUrdu: isUrdu);
                        return ActionChip(
                          backgroundColor: AppColors.primaryLight,
                          avatar: Icon(AdaptiveIcons.add(modalCtx), size: 15, color: AppColors.primary),
                          label: Text(
                            '$label (Rs. ${item.salePrice.toStringAsFixed(0)})',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaryDark),
                          ),
                          onPressed: () => addMenuItem(item),
                        );
                      }).toList(),
                    ),
                  const Divider(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.totalLabel(lang),
                        style: AppFonts.title(modalCtx, weight: FontWeight.bold),
                      ),
                      Text(
                        'Rs. ${draftTotal.toStringAsFixed(0)}',
                        style: AppFonts.tabularFigures(fontSize: 18, weight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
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
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (draftLines.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.keepOneItemMsg(lang)),
                      backgroundColor: AppColors.negative,
                    ),
                  );
                  return;
                }
                await provider.saveUpdatedOrderLines(
                  billId: order.id,
                  lines: draftLines,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.orderUpdatedMsg(lang)),
                      backgroundColor: AppColors.positive,
                    ),
                  );
                }
              },
              child: Text(AppStrings.save(lang)),
            ),
          ],
        );
      },
    ),
  );
}
