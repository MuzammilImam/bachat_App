import 'app_language_provider.dart';

/// Central Bilingual String Dictionary for Bachat App
/// Designed by Sara with clear, friendly, non-jargon merchant terms in Urdu & English.
class AppStrings {
  AppStrings._();

  // App Title & Splash
  static String appTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'بچت ایپ' : 'Bachat App';

  static String splashTagline(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'دکاندار کا بااعتماد اور آسان ساتھی'
      : 'The Trusted & Effortless Merchant Companion';

  static String splashSub(AppLanguage lang) => lang == AppLanguage.urdu
      ? '100% آف لائن • محفوظ کھاتہ'
      : '100% Offline • Secure Accounts';

  // Language Selection
  static String selectLanguage(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'اپنی پسندیدہ زبان منتخب کریں' : 'Choose Your Preferred Language';

  static String languageSubtitle(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'آپ ایپ میں کبھی بھی ایک سیکنڈ میں زبان تبدیل کر سکتے ہیں'
      : 'You can change the language anytime with 1 tap';

  static String urduTitle(AppLanguage lang) => 'اردو (Urdu)';
  static String urduSubtitle(AppLanguage lang) =>
      'آسان اردو، نستعلیق انداز اور روایتی کھاتہ';

  static String englishTitle(AppLanguage lang) => 'English';
  static String englishSubtitle(AppLanguage lang) =>
      'Simple, clear, and modern business interface';

  static String continueBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'آگے بڑھیں' : 'Continue';

  // Multi-Karobar Portfolio Setup Wizard
  static String setupShopTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کاروبار کی سیٹ اپ' : 'Business Setup';

  static String step1Title(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کاروبار کی قسم منتخب کریں' : 'Select Business Type';

  static String step1Subtitle(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'آپ کس قسم کا کاروبار یا ہوٹل چلاتے ہیں؟'
      : 'What type of business or hotel do you run?';

  static String step2Title(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'آپ کی کل کتنی دکانیں ہیں؟' : 'How Many Shops Do You Operate?';

  static String step2Subtitle(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'ایک یا زیادہ دکانوں کا آزادانہ حساب رکھیں'
      : 'Track one or multiple branches independently';

  static String oneShop(AppLanguage lang) =>
      lang == AppLanguage.urdu ? '1 دکان (واحد کاروبار)' : '1 Shop (Single Business)';

  static String twoShops(AppLanguage lang) =>
      lang == AppLanguage.urdu ? '2 دکانیں (دو شاخیں یا یونٹ)' : '2 Shops (Two Branches)';

  static String multipleShops(AppLanguage lang) =>
      lang == AppLanguage.urdu ? '3 یا زائد دکانیں (پورٹ فولیو)' : '3+ Shops (Multi-Branch Portfolio)';

  static String step3Title(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'دکانوں کا باہمی تعلق' : 'Shop Relationship';

  static String step3Subtitle(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'کیا آپ کی دکانیں ایک ہی جیسی ہیں یا مختلف نوعیت کی؟'
      : 'Are your shops of the same type or different businesses?';

  static String sameCategoryBranches(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'ایک ہی نوعیت کی شاخیں (جیسے 2 چائے ہوٹل)'
      : 'Same-Type Branches (e.g., 2 Chai Hotels)';

  static String sameCategoryDesc(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'مشترکہ مینو/کیٹلاگ، الگ الگ گلہ اور الگ اسٹاک'
      : 'Shared master catalog with isolated drawer cash & stock';

  static String differentBusinesses(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'مختلف نوعیت کے کاروبار (جیسے چائے ہوٹل + کریانہ)'
      : 'Different Businesses (e.g., Chai Hotel + Grocery)';

  static String differentBusinessesDesc(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'مکمل طور پر الگ الگ کیٹلاگ، کھاتہ اور نفع نقصان'
      : 'Completely separated catalog, accounts, and P&L';

  static String step4Title(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'دکان کی تفصیل درج کریں' : 'Shop Details';

  static String shopNameLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'دکان / کاروبار کا نام' : 'Shop / Business Name';

  static String shopNameHint(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'مثلاً المدینہ چائے ہوٹل یا خان کریانہ'
      : 'e.g., Al-Madina Chai Hotel or Khan Grocery';

  static String phoneLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'موبائل نمبر (اختیاری)' : 'Phone Number (Optional)';

  static String addressLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'پتہ / مارکیٹ (اختیاری)' : 'Address / Market (Optional)';

  static String nextStepBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'اگلا مرحلہ' : 'Next Step';

  static String backBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'واپس' : 'Back';

  static String createShopBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'سیٹ اپ مکمل کریں اور شروع کریں' : 'Finish Setup & Start';

  // Categories
  static String catChaiHotel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'چائے ہوٹل و ڈھابہ' : 'Chai Hotel & Dhaba';

  static String catGrocery(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کریانہ و جنرل سٹور' : 'Grocery & Karyana';

  static String catBookshop(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'بک ڈپو و اسٹیشنری' : 'Bookshop & Stationery';

  static String catTandoor(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'تندور و نان بائی' : 'Tandoor & Roti';

  static String catCustom(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'دیگر کاروبار' : 'Other Business';

  // 4 Main Focused Tabs of Chai Hotel
  static String tabCounter(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کاؤنٹر بلنگ' : 'Counter';

  static String tabMilk(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'دودھ کا کھاتہ' : 'Milk Ledger';

  static String tabRoti(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'بیرونی روٹی' : 'Outsourced Roti';

  static String tabBachat(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'روزانہ بچت' : 'Daily Bachat';

  // Dashboard & PnL Metrics
  static String todaySales(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'آج کی کل کمائی' : 'Today\'s Sales';

  static String cashInDrawer(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'گلے میں کیش' : 'Drawer Cash';

  static String customerUdhaar(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'مارکیٹ کا ادھار' : 'Customer Udhaar';

  static String totalExpenses(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'آج کا کل خرچہ' : 'Today\'s Expenses';

  static String netProfit(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'خالص بچت / نفع' : 'Net Take-Home Bachat';

  static String noSalesYet(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'آج ابھی تک کوئی سیل نہیں ہوئی۔ آئٹم پر ٹیپ کر کے بل بنائیں!'
      : 'No sales recorded yet. Tap any item to start a bill!';

  // Quick Action Buttons
  static String newBillBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'نیا بل بنائیں' : 'New Bill';

  static String udhaarKhataBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'ادھار کھاتہ' : 'Udhaar Khata';

  static String recordExpenseBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'خرچہ درج کریں' : 'Record Expense';

  static String gallaBandiBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'شام کی گلہ بندی' : 'Close Drawer';

  // Zero-Friction Milk Ledger (2-Step Dhaba Flow)
  static String morningMilkTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? '1. صبح کا دودھ (انفلو)' : '1. Morning Milk (Inflow)';

  static String morningMilkSubtitle(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'صبح کتنا دودھ آیا اور کتنے کا آیا؟'
      : 'How much milk arrived this morning and at what cost?';

  static String nightMilkTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? '2. شام / رات کا بچا دودھ' : '2. Evening Remaining Milk';

  static String nightMilkSubtitle(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'دن کے اختتام پر پتیلے میں کتنا دودھ باقی ہے؟'
      : 'How much milk is left at day closing?';

  static String milkLitresLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کل دودھ (لیٹر)' : 'Total Milk (Litres)';

  static String milkCostLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کل قیمت خرید (روپے)' : 'Total Cost (PKR)';

  static String leftoverMilkLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'بچا ہوا دودھ (لیٹر)' : 'Leftover Milk (Litres)';

  static String consumedMilkStat(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'استعمال شدہ دودھ' : 'Milk Consumed Today';

  static String milkCostTodayStat(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'دودھ کی لاگت' : 'Today\'s Milk Cost';

  static String teaGrossProfitStat(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'چائے پر خالص منافع' : 'Gross Profit on Tea';

  // Outsourced Roti Subsystem
  static String rotiSubsystemTitle(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'بیرونی تندور روٹی کا حساب' : 'Outsourced Tandoor Accounts';

  static String rotiSubsystemSubtitle(AppLanguage lang) => lang == AppLanguage.urdu
      ? 'گاہکوں کے کھانوں کے ساتھ باہر سے منگوائی گئی روٹیاں'
      : 'Pass-through rotis fetched from external tandoor for dining orders';

  static String rotisOrderedToday(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'کل آرڈر شدہ روٹیاں' : 'Rotis Ordered Today';

  static String rotiRateLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'تندور والے کا فی روٹی ریٹ' : 'Vendor Rate per Roti';

  static String totalPayableToVendor(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'تندور والے کو واجب الادا رقم' : 'Total Payable to Roti Wala';

  static String markVendorPaidBtn(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'رقم ادا کردی گئی' : 'Mark Vendor Paid';

  // Menu Catalog & Counter
  static String menuCatalog(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'مینو کیٹلاگ' : 'Menu Catalog';

  static String addNewItem(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'نیا آئٹم شامل کریں' : 'Add New Item';

  static String loadStarterMenu(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'بنیادی مینو لوڈ کریں' : 'Load Starter Menu';

  static String itemNameUrdu(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'آئٹم کا اردو نام' : 'Item Name (Urdu)';

  static String itemNameEnglish(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'آئٹم کا انگریزی نام' : 'Item Name (English)';

  static String salePriceLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'فروخت کی قیمت (روپے)' : 'Sale Price (PKR)';

  static String costPriceLabel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'لاگت قیمت (اختیاری)' : 'Cost Price (Optional)';

  // Switcher & Dialogs
  static String switchShop(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'دکان تبدیل کریں' : 'Switch Shop';

  static String addNewShop(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'نئی دکان شامل کریں' : 'Add New Shop';

  static String allShops(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'تمام دکانیں' : 'All Shops';

  static String cancel(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'منسوخ' : 'Cancel';

  static String save(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'محفوظ کریں' : 'Save';

  static String delete(AppLanguage lang) =>
      lang == AppLanguage.urdu ? 'حذف کریں' : 'Delete';
}
