import 'package:flutter/material.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/services/voice_input_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';
import '../chai_hotel_strings.dart';

/// Shared UI helpers and dialogs for Chai Hotel Staff management (no duplicated dialog logic).
class StaffUiHelpers {
  StaffUiHelpers._();

  static Color statusColor(String? status) {
    switch (status) {
      case 'present':
        return AppColors.positive;
      case 'half_day':
        return AppColors.info;
      case 'paid_leave':
        return AppColors.primaryVibrant;
      case 'absent':
      case 'leave':
        return AppColors.negative;
      default:
        return AppColors.warmAmber;
    }
  }

  static IconData statusIcon(String? status) {
    switch (status) {
      case 'present':
        return Icons.check_circle_rounded;
      case 'half_day':
        return Icons.timelapse_rounded;
      case 'paid_leave':
        return Icons.event_available_rounded;
      case 'absent':
      case 'leave':
        return Icons.cancel_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  static Widget buildAttendanceStatusBadge(
    BuildContext context, {
    required AppLanguage lang,
    required HotelStaffAttendanceEntry? attendance,
  }) {
    final status = attendance?.status;
    final color = statusColor(status);
    final isMarked = attendance != null;
    final label = isMarked
        ? ChaiHotelStrings.markedBadgePrefix(lang, ChaiHotelStrings.attendanceStatusLabel(lang, status!))
        : ChaiHotelStrings.notMarkedYetBadge(lang);
    final isAuto = attendance?.notes == 'auto_present';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(110)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(status), size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            isAuto ? '$label • ${ChaiHotelStrings.autoMarkedTag(lang)}' : label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  static Future<void> showAddOrEditStaffDialog(
    BuildContext context, {
    required ChaiHotelProvider provider,
    required AppLanguage lang,
    HotelStaffEntry? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final wageCtrl = TextEditingController(
      text: existing != null ? existing.wageRate.toStringAsFixed(0) : '',
    );
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    String role = existing?.role ?? 'karigar';
    if (!['karigar', 'helper', 'cook'].contains(role)) {
      role = 'helper';
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            existing == null ? AppStrings.addStaffBtn(lang) : '${ChaiHotelStrings.editEmployeeBtn(lang)} • ${existing.name}',
            style: AppFonts.title(context, weight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: AppStrings.staffNameLabel(lang),
                    hintText: AppStrings.staffNameHint(lang),
                    suffixIcon: VoiceMicSuffixButton(
                      controller: nameCtrl,
                      prompt: AppStrings.speakHintLabel(lang),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: InputDecoration(labelText: AppStrings.staffRoleLabel(lang)),
                  items: [
                    DropdownMenuItem(value: 'karigar', child: Text(AppStrings.staffRoleKarigar(lang))),
                    DropdownMenuItem(value: 'helper', child: Text(AppStrings.staffRoleHelper(lang))),
                    DropdownMenuItem(value: 'cook', child: Text(AppStrings.staffRoleCook(lang))),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => role = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: wageCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: AppStrings.dailyWageLabel(lang),
                    hintText: AppStrings.priceHint(lang),
                    prefixText: 'Rs. ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: ChaiHotelStrings.phoneOptionalLabel(lang),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final wage = double.tryParse(wageCtrl.text.trim()) ?? 0.0;
                final phone = phoneCtrl.text.trim().isNotEmpty ? phoneCtrl.text.trim() : null;
                if (name.isEmpty || wage <= 0) return;

                if (existing == null) {
                  await provider.addStaffMember(name: name, role: role, wageRate: wage, phone: phone);
                } else {
                  await provider.updateStaffMember(
                    staffId: existing.id,
                    name: name,
                    role: role,
                    wageRate: wage,
                    phone: phone,
                  );
                }
                if (ctx.mounted) Navigator.pop(ctx);
                if (existing != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ChaiHotelStrings.employeeUpdatedMsg(lang, name)),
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
    ).whenComplete(() {
      nameCtrl.dispose();
      wageCtrl.dispose();
      phoneCtrl.dispose();
    });
  }

  static Future<bool> confirmAndDeleteStaff(
    BuildContext context, {
    required ChaiHotelProvider provider,
    required HotelStaffEntry member,
    required AppLanguage lang,
    required bool isUrdu,
  }) async {
    final displayName = BilingualTranslator.localize(member.name, isUrdu: isUrdu);
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(ChaiHotelStrings.confirmDeleteStaffTitle(lang)),
            content: Text(ChaiHotelStrings.confirmDeleteStaffBody(lang, displayName)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(AppStrings.cancel(lang)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.negative,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(ChaiHotelStrings.deleteEmployeeBtn(lang)),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return false;
    await provider.deleteStaffMember(member.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ChaiHotelStrings.employeeDeletedMsg(lang, displayName)),
          backgroundColor: AppColors.negative,
        ),
      );
    }
    return true;
  }

  static Future<void> showPeshgiDialog(
    BuildContext context, {
    required ChaiHotelProvider provider,
    required HotelStaffEntry member,
    required AppLanguage lang,
  }) async {
    final amountCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${AppStrings.peshgiDialogTitle(lang)} (${member.name})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: InputDecoration(labelText: AppStrings.amountLabel(lang), prefixText: 'Rs. '),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(labelText: AppStrings.peshgiReasonLabel(lang)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.cancel(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.warmAmber, foregroundColor: Colors.white),
            onPressed: () async {
              final amt = double.tryParse(amountCtrl.text.trim()) ?? 0.0;
              if (amt <= 0) return;
              await provider.recordStaffAdvance(
                staffId: member.id,
                amount: amt,
                reason: reasonCtrl.text.trim().isNotEmpty ? reasonCtrl.text.trim() : null,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppStrings.peshgiSavedMsg(lang)), backgroundColor: AppColors.warmAmber),
                );
              }
            },
            child: Text(AppStrings.save(lang)),
          ),
        ],
      ),
    ).whenComplete(() {
      amountCtrl.dispose();
      reasonCtrl.dispose();
    });
  }

  static Future<void> showSettlementDialog(
    BuildContext context, {
    required ChaiHotelProvider provider,
    required HotelStaffEntry member,
    required AppLanguage lang,
  }) async {
    final data = await provider.getStaffSettlement(member.id);
    if (!context.mounted) return;
    final net = data['netPayout'] ?? 0.0;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('${AppStrings.salarySummaryTitle(lang)} • ${member.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StaffSummaryRow(
              label: AppStrings.daysWorkedLabel(lang),
              value: (data['totalDays'] ?? 0).toStringAsFixed(1),
            ),
            _StaffSummaryRow(
              label: AppStrings.grossEarnedLabel(lang),
              value: 'Rs. ${(data['grossEarned'] ?? 0).toStringAsFixed(0)}',
            ),
            _StaffSummaryRow(
              label: AppStrings.advanceDeductedLabel(lang),
              value: '- Rs. ${(data['totalPeshgi'] ?? 0).toStringAsFixed(0)}',
            ),
            const Divider(),
            _StaffSummaryRow(
              label: AppStrings.netPayableLabel(lang),
              value: 'Rs. ${net.toStringAsFixed(0)}',
              highlight: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.close(lang))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            onPressed: () async {
              final paid = await provider.settleAndClearStaffSalary(
                staffId: member.id,
                staffName: member.name,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppStrings.salaryPaidMsg(lang, member.name, paid)),
                    backgroundColor: AppColors.positive,
                  ),
                );
              }
            },
            child: Text(AppStrings.confirmPayoutBtn(lang)),
          ),
        ],
      ),
    );
  }
}

class _StaffSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _StaffSummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppFonts.body(
              context,
              color: highlight ? AppColors.textPrimary : AppColors.textSecondary,
            ).copyWith(fontWeight: highlight ? FontWeight.bold : FontWeight.normal),
          ),
          Text(
            value,
            style: AppFonts.tabularFigures(
              fontSize: highlight ? 17 : 14,
              weight: FontWeight.bold,
              color: highlight ? AppColors.positive : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
