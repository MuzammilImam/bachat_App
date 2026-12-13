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
import 'staff_detail_screen.dart';

/// Separate Daily Staff Attendance Page with Marked-Status Visibility & Absent-Only Auto-Present Mode.
class StaffAttendanceScreen extends StatefulWidget {
  const StaffAttendanceScreen({super.key});

  @override
  State<StaffAttendanceScreen> createState() => _StaffAttendanceScreenState();
}

class _StaffAttendanceScreenState extends State<StaffAttendanceScreen> {
  DateTime _selectedDate = DateTime.now();

  bool get _isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  String _formatDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _markStatus(
    ChaiHotelProvider provider,
    AppLanguage lang,
    bool isUrdu,
    String staffId,
    String rawName,
    String status,
  ) async {
    await provider.markDailyStaffAttendance(
      staffId: staffId,
      status: status,
      date: _selectedDate,
    );
    if (!mounted) return;
    final name = BilingualTranslator.localize(rawName, isUrdu: isUrdu);
    final statusLabel = ChaiHotelStrings.attendanceStatusLabel(lang, status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name • $statusLabel'),
        backgroundColor: StaffUiHelpers.statusColor(status),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _markRemainingPresent(ChaiHotelProvider provider, AppLanguage lang) async {
    final count = await provider.markRemainingStaffPresent(date: _selectedDate);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count > 0
              ? ChaiHotelStrings.remainingMarkedPresentMsg(lang, count)
              : ChaiHotelStrings.noRemainingUnmarkedMsg(lang),
        ),
        backgroundColor: count > 0 ? AppColors.positive : AppColors.info,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;
    final isUrdu = langProvider.isUrdu;

    final staffList = provider.staff;
    final markedCount = provider.markedStaffCountForDate(_selectedDate);
    final totalCount = staffList.length;

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        title: Text(ChaiHotelStrings.dailyAttendanceTitle(lang)),
        actions: [
          if (!_isToday)
            TextButton(
              onPressed: () => setState(() => _selectedDate = DateTime.now()),
              child: Text(
                ChaiHotelStrings.todayChipLabel(lang),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Date Navigation & Marked Counter Header
          Container(
            color: AppColors.surfaceCard,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(
                        () => _selectedDate = _selectedDate.subtract(const Duration(days: 1)),
                      ),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primary),
                              const SizedBox(width: 8),
                              Text(
                                _isToday
                                    ? '${ChaiHotelStrings.todayChipLabel(lang)} • ${_formatDate(_selectedDate)}'
                                    : _formatDate(_selectedDate),
                                style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _isToday
                          ? null
                          : () => setState(
                                () => _selectedDate = _selectedDate.add(const Duration(days: 1)),
                              ),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: markedCount == totalCount && totalCount > 0
                            ? AppColors.positive.withAlpha(24)
                            : AppColors.warmAmberLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        ChaiHotelStrings.markedStatusCount(lang, markedCount, totalCount),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: markedCount == totalCount && totalCount > 0
                              ? AppColors.positive
                              : AppColors.warmAmber,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (staffList.isNotEmpty)
                      ElevatedButton.icon(
                        onPressed: markedCount < totalCount
                            ? () => _markRemainingPresent(provider, lang)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.positive,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        icon: const Icon(Icons.done_all_rounded, size: 16),
                        label: Text(ChaiHotelStrings.markRemainingPresentBtn(lang)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Material(
                  color: AppColors.surfaceBackground,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.surfaceBorder),
                  ),
                  child: SwitchListTile.adaptive(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    title: Text(
                      ChaiHotelStrings.autoPresentSwitchTitle(lang),
                      style: AppFonts.title(context, weight: FontWeight.w600).copyWith(fontSize: 13),
                    ),
                    subtitle: Text(
                      ChaiHotelStrings.autoPresentSwitchSubtitle(lang),
                      style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 11),
                    ),
                    value: provider.autoPresentAttendanceEnabled,
                    onChanged: (v) => provider.setAutoPresentAttendanceEnabled(v),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.surfaceBorder),

          // Staff Attendance List
          Expanded(
            child: staffList.isEmpty
                ? Center(
                    child: Text(
                      AppStrings.noStaffYet(lang),
                      style: AppFonts.body(context, color: AppColors.textSecondary),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: staffList.length,
                    itemBuilder: (ctx, idx) {
                      final member = staffList[idx];
                      final entry = provider.staffAttendanceForDate(member.id, _selectedDate);
                      final currentStatus = entry?.status;
                      final displayName = BilingualTranslator.localize(member.name, isUrdu: isUrdu);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ChangeNotifierProvider.value(
                                            value: provider,
                                            child: StaffDetailScreen(staffId: member.id),
                                          ),
                                        ),
                                      ),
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
                                  ),
                                  StaffUiHelpers.buildAttendanceStatusBadge(
                                    context,
                                    lang: lang,
                                    attendance: entry,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _AttendanceChoiceChip(
                                    label: AppStrings.presentBtn(lang),
                                    color: AppColors.positive,
                                    selected: currentStatus == 'present',
                                    onTap: () => _markStatus(
                                      provider,
                                      lang,
                                      isUrdu,
                                      member.id,
                                      member.name,
                                      'present',
                                    ),
                                  ),
                                  _AttendanceChoiceChip(
                                    label: AppStrings.halfDayBtn(lang),
                                    color: AppColors.info,
                                    selected: currentStatus == 'half_day',
                                    onTap: () => _markStatus(
                                      provider,
                                      lang,
                                      isUrdu,
                                      member.id,
                                      member.name,
                                      'half_day',
                                    ),
                                  ),
                                  _AttendanceChoiceChip(
                                    label: AppStrings.leaveBtn(lang),
                                    color: AppColors.primaryVibrant,
                                    selected: currentStatus == 'paid_leave',
                                    onTap: () => _markStatus(
                                      provider,
                                      lang,
                                      isUrdu,
                                      member.id,
                                      member.name,
                                      'paid_leave',
                                    ),
                                  ),
                                  _AttendanceChoiceChip(
                                    label: AppStrings.absentBtn(lang),
                                    color: AppColors.negative,
                                    selected: currentStatus == 'absent' || currentStatus == 'leave',
                                    onTap: () => _markStatus(
                                      provider,
                                      lang,
                                      isUrdu,
                                      member.id,
                                      member.name,
                                      'absent',
                                    ),
                                  ),
                                ],
                              ),
                            ],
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

class _AttendanceChoiceChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _AttendanceChoiceChip({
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
          color: selected ? color : color.withAlpha(22),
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
