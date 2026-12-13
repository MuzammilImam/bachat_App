import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/bilingual_translator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';
import '../chai_hotel_strings.dart';
import '../widgets/staff_dialogs.dart';
import 'staff_attendance_screen.dart';
import 'staff_detail_screen.dart';

/// Employees List Screen: Overview, Today's Attendance Status, Net Salary Due, Add/Delete/Detail navigation.
class StaffListScreen extends StatefulWidget {
  const StaffListScreen({super.key});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen> {
  String _roleFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;
    final isUrdu = langProvider.isUrdu;

    final allStaff = provider.staff;
    final filteredStaff = _roleFilter == 'all'
        ? allStaff
        : allStaff.where((s) => s.role == _roleFilter).toList();

    final markedToday = provider.markedStaffCountForDate(DateTime.now());
    final totalNetPayroll = allStaff.fold<double>(
      0.0,
      (sum, m) => sum + provider.salaryBreakdownFor(m).netPayable,
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        title: Text(ChaiHotelStrings.employeesListTitle(lang)),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider.value(
                  value: provider,
                  child: const StaffAttendanceScreen(),
                ),
              ),
            ),
            icon: const Icon(Icons.fact_check_outlined, size: 18),
            label: Text(ChaiHotelStrings.attendanceBtn(lang)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => StaffUiHelpers.showAddOrEditStaffDialog(
          context,
          provider: provider,
          lang: lang,
        ),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(AppStrings.addStaffBtn(lang)),
      ),
      body: Column(
        children: [
          // Payroll & Today's Marked Attendance Banner
          Container(
            color: AppColors.surfaceCard,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _HeaderMetric(
                        label: ChaiHotelStrings.markedStatusCount(lang, markedToday, allStaff.length),
                        value: '${allStaff.length}',
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _HeaderMetric(
                        label: ChaiHotelStrings.totalPayrollPendingLabel(lang),
                        value: 'Rs. ${totalNetPayroll.toStringAsFixed(0)}',
                        color: AppColors.positive,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _RoleFilterChip(
                        label: ChaiHotelStrings.allRolesFilter(lang),
                        selected: _roleFilter == 'all',
                        onTap: () => setState(() => _roleFilter = 'all'),
                      ),
                      const SizedBox(width: 8),
                      _RoleFilterChip(
                        label: AppStrings.staffRoleKarigar(lang),
                        selected: _roleFilter == 'karigar',
                        onTap: () => setState(() => _roleFilter = 'karigar'),
                      ),
                      const SizedBox(width: 8),
                      _RoleFilterChip(
                        label: AppStrings.staffRoleHelper(lang),
                        selected: _roleFilter == 'helper',
                        onTap: () => setState(() => _roleFilter = 'helper'),
                      ),
                      const SizedBox(width: 8),
                      _RoleFilterChip(
                        label: AppStrings.staffRoleCook(lang),
                        selected: _roleFilter == 'cook',
                        onTap: () => setState(() => _roleFilter = 'cook'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.surfaceBorder),
          Expanded(
            child: filteredStaff.isEmpty
                ? Center(
                    child: Text(
                      AppStrings.noStaffYet(lang),
                      style: AppFonts.body(context, color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: filteredStaff.length,
                    itemBuilder: (ctx, idx) {
                      final member = filteredStaff[idx];
                      final displayName = BilingualTranslator.localize(member.name, isUrdu: isUrdu);
                      final todayAtt = provider.todayAttendanceFor(member.id);
                      final salary = provider.salaryBreakdownFor(member);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChangeNotifierProvider.value(
                                value: provider,
                                child: StaffDetailScreen(staffId: member.id),
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            displayName,
                                            style: AppFonts.title(context, weight: FontWeight.bold)
                                                .copyWith(fontSize: 16),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${ChaiHotelStrings.roleDisplay(lang, member.role)} • ${ChaiHotelStrings.dailyWagePerDay(lang, member.wageRate)}',
                                            style: AppFonts.body(context, color: AppColors.textSecondary)
                                                .copyWith(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: ChaiHotelStrings.deleteEmployeeBtn(lang),
                                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.negative, size: 20),
                                      onPressed: () => StaffUiHelpers.confirmAndDeleteStaff(
                                        context,
                                        provider: provider,
                                        member: member,
                                        lang: lang,
                                        isUrdu: isUrdu,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                StaffUiHelpers.buildAttendanceStatusBadge(
                                  context,
                                  lang: lang,
                                  attendance: todayAtt,
                                ),
                                const Divider(height: 18),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${AppStrings.daysWorkedLabel(lang)}: ${salary.totalDaysWorked.toStringAsFixed(1)}',
                                      style: AppFonts.body(context).copyWith(fontSize: 12),
                                    ),
                                    Text(
                                      '${AppStrings.peshgiBtn(lang)}: Rs. ${salary.pendingPeshgi.toStringAsFixed(0)}',
                                      style: AppFonts.body(context, color: AppColors.warmAmber).copyWith(fontSize: 12),
                                    ),
                                    Text(
                                      '${ChaiHotelStrings.netSalaryLabel(lang)}: Rs. ${salary.netPayable.toStringAsFixed(0)}',
                                      style: AppFonts.tabularFigures(
                                        fontSize: 13,
                                        weight: FontWeight.bold,
                                        color: AppColors.positive,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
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

class _HeaderMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _HeaderMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppFonts.tabularFigures(fontSize: 17, weight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

class _RoleFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RoleFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
