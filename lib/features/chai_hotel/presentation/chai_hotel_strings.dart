import '../../../core/localization/app_language_provider.dart';

/// Module-scoped strings specific to `chai_hotel` so updating Chai Hotel
/// never creates merge conflicts or coupling in shared `core/localization/app_strings.dart`.
class ChaiHotelStrings {
  ChaiHotelStrings._();

  static String lowStockCounterWarning(AppLanguage lang, String namesSummary) =>
      lang == AppLanguage.urdu
          ? 'اسٹاک کم ہے: $namesSummary'
          : 'Low Stock Alert: $namesSummary';

  static String marginErosionWarning(
    AppLanguage lang, {
    required String itemName,
    required double oldMarginPct,
    required double newMarginPct,
    required double suggestedPrice,
    required double wfiPct,
  }) =>
      lang == AppLanguage.urdu
          ? 'مہنگائی انڈیکس +${wfiPct.toStringAsFixed(1)}% کی وجہ سے $itemName کا منافع ${oldMarginPct.toStringAsFixed(1)}% سے کم ہو کر ${newMarginPct.toStringAsFixed(1)}% رہ گیا ہے۔ تجویز کردہ نئی قیمت: Rs. ${suggestedPrice.toStringAsFixed(0)}'
          : 'Food Inflation +${wfiPct.toStringAsFixed(1)}% cut $itemName margin (${oldMarginPct.toStringAsFixed(1)}% -> ${newMarginPct.toStringAsFixed(1)}%). Suggested Price: Rs. ${suggestedPrice.toStringAsFixed(0)}';

  static String windowInflationSummary(
    AppLanguage lang, {
    required double d15,
    required double d30,
    required double d90,
  }) =>
      lang == AppLanguage.urdu
          ? '15دن: ${_fmtPct(d15)} • 30دن: ${_fmtPct(d30)} • 90دن: ${_fmtPct(d90)}'
          : '15d: ${_fmtPct(d15)} • 30d: ${_fmtPct(d30)} • 90d: ${_fmtPct(d90)}';

  static String _fmtPct(double v) =>
      '${v >= 0 ? '+' : ''}${v.toStringAsFixed(1)}%';

  // Staff List, Detail & Daily Attendance Strings (Chai Hotel scoped)
  static String employeesListTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'ملازمین کی فہرست' : 'Employees List';

  static String viewAllEmployeesBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'سب ملازمین' : 'Employees List';

  static String dailyAttendanceTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'روزانہ حاضری' : 'Daily Attendance';

  static String attendanceBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'حاضری' : 'Attendance';

  static String staffDetailTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'ملازم کی تفصیل اور تنخواہ' : 'Employee Detail & Salary';

  static String deleteEmployeeBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'ملازم حذف کریں' : 'Delete Employee';

  static String editEmployeeBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'ترمیم کریں' : 'Edit';

  static String confirmDeleteStaffTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'ملازم حذف کریں؟' : 'Delete Employee?';

  static String confirmDeleteStaffBody(AppLanguage lang, String name) =>
      lang == AppLanguage.urdu
          ? 'کیا آپ واقعی "$name" اور ان کا حاضری و پیشگی ریکارڈ مستقل طور پر حذف کرنا چاہتے ہیں؟'
          : 'Permanently delete "$name" along with their attendance and advance history?';

  static String employeeDeletedMsg(AppLanguage lang, String name) =>
      lang == AppLanguage.urdu ? '$name کو حذف کر دیا گیا' : '$name deleted';

  static String employeeUpdatedMsg(AppLanguage lang, String name) =>
      lang == AppLanguage.urdu ? '$name کی تفصیل اپڈیٹ ہو گئی' : '$name updated';

  static String markedStatusCount(AppLanguage lang, int marked, int total) =>
      lang == AppLanguage.urdu
          ? 'حاضری لگ چکی: $marked / $total'
          : 'Marked: $marked / $total';

  static String notMarkedYetBadge(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'حاضری باقی ہے' : 'Not Marked';

  static String markedBadgePrefix(AppLanguage lang, String statusText) =>
      lang == AppLanguage.urdu ? 'حاضری: $statusText' : 'Marked: $statusText';

  static String autoMarkedTag(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'آٹو حاضر' : 'Auto';

  static String autoPresentSwitchTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu
          ? 'غیر حاضری پر باقی سب خودکار حاضر'
          : 'Auto-Present on Marking Absent';

  static String autoPresentSwitchSubtitle(AppLanguage lang) =>
      lang == AppLanguage.urdu
          ? 'صرف غیر حاضر ملازم نشان زد کریں، باقی فعال عملہ خود بخود حاضر ہو جائے گا'
          : 'Just mark absent/half-day staff — remaining active employees are marked present automatically';

  static String markRemainingPresentBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'باقی سب حاضر کریں' : 'Mark Remaining Present';

  static String remainingMarkedPresentMsg(AppLanguage lang, int count) =>
      lang == AppLanguage.urdu
          ? '$count ملازمین کو حاضر نشان زد کر دیا گیا'
          : 'Marked $count remaining employees as Present';

  static String noRemainingUnmarkedMsg(AppLanguage lang) =>
      lang == AppLanguage.urdu
          ? 'اس تاریخ کے تمام ملازمین کی حاضری پہلے ہی لگ چکی ہے'
          : 'All employees already have attendance marked for this date';

  static String attendanceStatusLabel(AppLanguage lang, String status) {
    switch (status) {
      case 'present':
        return lang == AppLanguage.urdu ? 'حاضر (1.0)' : 'Present (1.0)';
      case 'half_day':
        return lang == AppLanguage.urdu ? 'آدھا دن (0.5)' : 'Half-Day (0.5)';
      case 'paid_leave':
        return lang == AppLanguage.urdu ? 'ادائیگی چھٹی (1.0)' : 'Paid Leave (1.0)';
      case 'absent':
      case 'leave':
        return lang == AppLanguage.urdu ? 'غیر حاضر (0.0)' : 'Absent (0.0)';
      default:
        return status;
    }
  }

  static String todayChipLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'آج' : 'Today';

  static String attendanceHistoryTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'حاضری کی تاریخ' : 'Attendance History';

  static String advancesHistoryTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'پیشگی (ایڈوانس) ریکارڈ' : 'Peshgi Advances';

  static String noAttendanceHistory(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'ابھی تک حاضری کا کوئی ریکارڈ نہیں' : 'No attendance records yet';

  static String noAdvancesHistory(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کوئی پیشگی ریکارڈ نہیں' : 'No advances recorded';

  static String salaryBreakdownTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'تنخواہ کا حساب' : 'Salary Breakdown';

  static String dailyWagePerDay(AppLanguage lang, double wage) =>
      lang == AppLanguage.urdu
          ? 'Rs. ${wage.toStringAsFixed(0)} / دن'
          : 'Rs. ${wage.toStringAsFixed(0)} / day';

  static String netSalaryLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'واجب الادا تنخواہ' : 'Net Salary';

  static String totalPayrollPendingLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کل واجب الادا تنخواہیں' : 'Total Net Payroll';

  static String allRolesFilter(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'تمام' : 'All';

  static String pendingDeductionChip(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کٹوتی باقی' : 'Pending';

  static String deductedChip(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'منہا شدہ' : 'Deducted';

  static String phoneOptionalLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'فون نمبر (اختیاری)' : 'Phone (Optional)';

  static String roleDisplay(AppLanguage lang, String role) {
    switch (role) {
      case 'karigar':
        return lang == AppLanguage.urdu ? 'کاریگر' : 'Karigar';
      case 'cook':
        return lang == AppLanguage.urdu ? 'کک / تندورچی' : 'Cook';
      case 'helper':
      default:
        return lang == AppLanguage.urdu ? 'ہیلپر / چھوٹا' : 'Helper';
    }
  }

  // Ingredient Soft-Delete, Category Preservation & Unit Verification Strings
  static String unitLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'پیمائش یونٹ' : 'Unit';

  static String unitVerificationTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'یونٹ کی تصدیق' : 'Unit Verification';

  static String piecesPerCartonLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'فی کارٹن تعداد (عدد)' : 'Pieces per Carton / Peti';

  static String eggsDozenPreset(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'انڈے (درجن)' : 'Eggs (Dozen)';

  static String eggsCartonPreset(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'انڈے (کارٹن/پیٹی)' : 'Eggs (Carton)';

  static String invalidUnitOrNumberMsg(AppLanguage lang) =>
      lang == AppLanguage.urdu
          ? 'براہِ کرم مقدار، قیمت اور کارٹن تعداد میں صرف درست نمبر اور معتبر یونٹ درج کریں'
          : 'Please enter valid numbers (not text strings) and select a valid unit';

  static String deleteIngredientBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'اجزاء حذف کریں' : 'Delete Ingredient';

  static String confirmDeleteIngredientTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'اجزاء لسٹ سے ہٹائیں؟' : 'Remove Ingredient?';

  static String confirmDeleteIngredientBody(AppLanguage lang, String name) =>
      lang == AppLanguage.urdu
          ? '"$name" فعال لسٹ سے ہٹ جائے گا، لیکن اس کی پرانی خریداری، آڈٹ اور اخراجات کا ریکارڈ محفوظ رہے گا۔'
          : 'Remove "$name" from active list? All historical purchases, audit logs, and expenses will remain preserved.';

  static String ingredientArchivedMsg(AppLanguage lang, String name) =>
      lang == AppLanguage.urdu
          ? '$name ہٹایا گیا (پرانا ریکارڈ محفوظ ہے)'
          : '$name removed (historical records preserved)';

  static String confirmDeleteCategoryTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کیٹیگری حذف کریں؟' : 'Delete Category?';

  static String confirmDeleteCategoryBody(AppLanguage lang, String catName) =>
      lang == AppLanguage.urdu
          ? 'کیٹیگری "$catName" ہٹ جائے گی، لیکن پرانے اخراجات اور تمام اجزاء کا ریکارڈ محفوظ رہے گا۔'
          : 'Delete category "$catName"? All existing ingredients and past expense records will be preserved.';

  static String categoryDeletedPreservedMsg(AppLanguage lang, String catName) =>
      lang == AppLanguage.urdu
          ? '$catName حذف ہو گئی (ریکارڈ محفوظ ہیں)'
          : '$catName deleted (records preserved)';

  static String archivedHistoryBtn(AppLanguage lang, int count) =>
      lang == AppLanguage.urdu ? 'محفوظ پرانا ریکارڈ ($count)' : 'Archived ($count)';

  static String archivedBadge(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'حذف شدہ / محفوظ' : 'Deleted (Preserved)';

  static String restoreBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'بحال کریں' : 'Restore';

  static String restoredMsg(AppLanguage lang, String name) =>
      lang == AppLanguage.urdu ? '$name بحال ہو گیا' : '$name restored';
}
