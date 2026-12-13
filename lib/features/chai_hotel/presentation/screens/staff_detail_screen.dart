import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';
import '../chai_hotel_strings.dart';
import '../widgets/staff_dialogs.dart';

/// Employee Detail & Salary Page: Profile, Days/Attendance Breakdown, Peshgi & Salary Settlement.
class StaffDetailScreen extends StatelessWidget {
  final String staffId;

  const StaffDetailScreen({super.key, required this.staffId});

  String _formatDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;
    final isUrdu = langProvider.isUrdu;

    HotelStaffEntry? member;
    for (final s in provider.staff) {
      if (s.id == staffId) {
        member = s;
        break;
      }
    }

    if (member == null) {
      return Scaffold(
        appBar: AppBar(title: Text(ChaiHotelStrings.staffDetailTitle(lang))),
        body: Center(child: Text(AppStrings.noStaffYet(lang))),
      );
    }

    final currentMember = member;
    final displayName = BilingualTranslator.localize(currentMember.name, isUrdu: isUrdu);
    final breakdown = provider.salaryBreakdownFor(currentMember);
    final todayAtt = provider.todayAttendanceFor(currentMember.id);
    final attHistory = provider.attendanceHistoryForStaff(currentMember.id);
    final advances = provider.advancesForStaff(currentMember.id);

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        title: Text(displayName),
        actions: [
          IconButton(
            tooltip: ChaiHotelStrings.editEmployeeBtn(lang),
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => StaffUiHelpers.showAddOrEditStaffDialog(
              context,
              provider: provider,
              lang: lang,
              existing: currentMember,
            ),
          ),
          IconButton(
            tooltip: ChaiHotelStrings.deleteEmployeeBtn(lang),
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.negative),
            onPressed: () async {
              final deleted = await StaffUiHelpers.confirmAndDeleteStaff(
                context,
                provider: provider,
                member: currentMember,
                lang: lang,
                isUrdu: isUrdu,
              );
              if (deleted && context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Profile Summary Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primary.withAlpha(28),
                    child: Text(
                      displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: AppFonts.headline(context).copyWith(fontSize: 18),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${ChaiHotelStrings.roleDisplay(lang, currentMember.role)} • ${ChaiHotelStrings.dailyWagePerDay(lang, currentMember.wageRate)}',
                          style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 13),
                        ),
                        if (currentMember.phone != null && currentMember.phone!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            currentMember.phone!,
                            style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 2. Today's Attendance Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ChaiHotelStrings.todayChipLabel(lang),
                        style: AppFonts.title(context, weight: FontWeight.bold),
                      ),
                      StaffUiHelpers.buildAttendanceStatusBadge(
                        context,
                        lang: lang,
                        attendance: todayAtt,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _QuickAttBtn(
                        label: AppStrings.presentBtn(lang),
                        color: AppColors.positive,
                        selected: todayAtt?.status == 'present',
                        onTap: () => provider.markDailyStaffAttendance(
                          staffId: currentMember.id,
                          status: 'present',
                        ),
                      ),
                      _QuickAttBtn(
                        label: AppStrings.halfDayBtn(lang),
                        color: AppColors.info,
                        selected: todayAtt?.status == 'half_day',
                        onTap: () => provider.markDailyStaffAttendance(
                          staffId: currentMember.id,
                          status: 'half_day',
                        ),
                      ),
                      _QuickAttBtn(
                        label: AppStrings.leaveBtn(lang),
                        color: AppColors.primaryVibrant,
                        selected: todayAtt?.status == 'paid_leave',
                        onTap: () => provider.markDailyStaffAttendance(
                          staffId: currentMember.id,
                          status: 'paid_leave',
                        ),
                      ),
                      _QuickAttBtn(
                        label: AppStrings.absentBtn(lang),
                        color: AppColors.negative,
                        selected: todayAtt?.status == 'absent' || todayAtt?.status == 'leave',
                        onTap: () => provider.markDailyStaffAttendance(
                          staffId: currentMember.id,
                          status: 'absent',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 3. Salary Breakdown Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ChaiHotelStrings.salaryBreakdownTitle(lang),
                    style: AppFonts.title(context, weight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _StatPill(
                        label: '${AppStrings.presentBtn(lang)}: ${breakdown.presentDays}',
                        color: AppColors.positive,
                      ),
                      _StatPill(
                        label: '${AppStrings.halfDayBtn(lang)}: ${breakdown.halfDays}',
                        color: AppColors.info,
                      ),
                      _StatPill(
                        label: '${AppStrings.leaveBtn(lang)}: ${breakdown.paidLeaveDays}',
                        color: AppColors.primaryVibrant,
                      ),
                      _StatPill(
                        label: '${AppStrings.absentBtn(lang)}: ${breakdown.absentDays}',
                        color: AppColors.negative,
                      ),
                    ],
                  ),
                  const Divider(height: 22),
                  _KVRow(
                    label: AppStrings.daysWorkedLabel(lang),
                    value: breakdown.totalDaysWorked.toStringAsFixed(1),
                  ),
                  _KVRow(
                    label: AppStrings.grossEarnedLabel(lang),
                    value: 'Rs. ${breakdown.grossEarned.toStringAsFixed(0)}',
                  ),
                  _KVRow(
                    label: AppStrings.advanceDeductedLabel(lang),
                    value: '- Rs. ${breakdown.pendingPeshgi.toStringAsFixed(0)}',
                    valueColor: AppColors.warmAmber,
                  ),
                  const Divider(height: 16),
                  _KVRow(
                    label: AppStrings.netPayableLabel(lang),
                    value: 'Rs. ${breakdown.netPayable.toStringAsFixed(0)}',
                    highlight: true,
                    valueColor: AppColors.positive,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => StaffUiHelpers.showPeshgiDialog(
                            context,
                            provider: provider,
                            member: currentMember,
                            lang: lang,
                          ),
                          icon: const Icon(Icons.payments_outlined, size: 18),
                          label: Text(AppStrings.peshgiBtn(lang)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => StaffUiHelpers.showSettlementDialog(
                            context,
                            provider: provider,
                            member: currentMember,
                            lang: lang,
                          ),
                          icon: const Icon(Icons.check_circle_outline, size: 18),
                          label: Text(AppStrings.settlementBtn(lang)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 4. Attendance History
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ChaiHotelStrings.attendanceHistoryTitle(lang),
                    style: AppFonts.title(context, weight: FontWeight.bold),
                  ),
                  const Divider(),
                  if (attHistory.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        ChaiHotelStrings.noAttendanceHistory(lang),
                        style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 13),
                      ),
                    )
                  else
                    ...attHistory.map((entry) {
                      final color = StaffUiHelpers.statusColor(entry.status);
                      final label = ChaiHotelStrings.attendanceStatusLabel(lang, entry.status);
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(StaffUiHelpers.statusIcon(entry.status), color: color, size: 20),
                        title: Text(
                          '${_formatDate(entry.date)} • $label',
                          style: AppFonts.title(context, weight: FontWeight.w600).copyWith(fontSize: 13),
                        ),
                        subtitle: entry.notes == 'auto_present'
                            ? Text(
                                ChaiHotelStrings.autoMarkedTag(lang),
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              )
                            : null,
                        trailing: PopupMenuButton<String>(
                          icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                          onSelected: (newStatus) => provider.markDailyStaffAttendance(
                            staffId: currentMember.id,
                            status: newStatus,
                            date: entry.date,
                          ),
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 'present', child: Text(AppStrings.presentBtn(lang))),
                            PopupMenuItem(value: 'half_day', child: Text(AppStrings.halfDayBtn(lang))),
                            PopupMenuItem(value: 'paid_leave', child: Text(AppStrings.leaveBtn(lang))),
                            PopupMenuItem(value: 'absent', child: Text(AppStrings.absentBtn(lang))),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 5. Peshgi Advances History
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ChaiHotelStrings.advancesHistoryTitle(lang),
                    style: AppFonts.title(context, weight: FontWeight.bold),
                  ),
                  const Divider(),
                  if (advances.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        ChaiHotelStrings.noAdvancesHistory(lang),
                        style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 13),
                      ),
                    )
                  else
                    ...advances.map((adv) {
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Rs. ${adv.amount.toStringAsFixed(0)} • ${_formatDate(adv.date)}',
                          style: AppFonts.title(context, weight: FontWeight.w600).copyWith(fontSize: 13),
                        ),
                        subtitle: adv.reason != null && adv.reason!.isNotEmpty ? Text(adv.reason!) : null,
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: (adv.isDeducted ? AppColors.textSecondary : AppColors.warmAmber)
                                .withAlpha(26),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            adv.isDeducted
                                ? ChaiHotelStrings.deductedChip(lang)
                                : ChaiHotelStrings.pendingDeductionChip(lang),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: adv.isDeducted ? AppColors.textSecondary : AppColors.warmAmber,
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAttBtn extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _QuickAttBtn({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color : color.withAlpha(24),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? color : color.withAlpha(110)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}

class _KVRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  final Color? valueColor;

  const _KVRow({
    required this.label,
    required this.value,
    this.highlight = false,
    this.valueColor,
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
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
