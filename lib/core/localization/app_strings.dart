import 'package:flutter/services.dart';
import 'app_language_provider.dart';

/// Central Bilingual String Dictionary for Bachat App
/// Strict Zero-Leak Rule: English mode displays pure English; Urdu mode displays pure Urdu.
class AppStrings {
  AppStrings._();

  static String pick(AppLanguage lang, String urdu, String english) =>
      lang == AppLanguage.urdu ? urdu : english;

  // App Title & Splash
  static String appTitle(AppLanguage lang) => pick(lang, 'بچت ایپ', 'Bachat App');
  static String splashTagline(AppLanguage lang) => pick(
        lang,
        'کاروبار اور کھاتے کا آسان ڈیجیٹل ساتھی',
        'Simple & Reliable Business Companion',
      );
  static String splashSub(AppLanguage lang) => pick(
        lang,
        'آف لائن • محفوظ • تیز رفتار',
        '100% Offline • Secure • Fast',
      );

  // Language Selection
  static String selectLanguage(AppLanguage lang) => pick(
        lang,
        'اپنی زبان منتخب کریں',
        'Choose Your Language',
      );
  static String languageSubtitle(AppLanguage lang) => pick(
        lang,
        'آپ کسی بھی وقت ایک ٹیپ سے زبان بدل سکتے ہیں',
        'Switch between English and Urdu anytime with 1 tap',
      );
  static String urduTitle(AppLanguage lang) => 'اردو (Urdu)';
  static String urduSubtitle(AppLanguage lang) => pick(
        lang,
        'آسان اور واضح اردو انٹرفیس',
        'Clean Urdu interface & Nastaliq script',
      );
  static String englishTitle(AppLanguage lang) => 'English';
  static String englishSubtitle(AppLanguage lang) => pick(
        lang,
        'جدید اور آسان انگریزی انٹرفیس',
        'Clean and modern English interface',
      );
  static String continueBtn(AppLanguage lang) => pick(lang, 'آگے بڑھیں', 'Continue');

  // Multi-Karobar Portfolio Setup Wizard
  static String setupShopTitle(AppLanguage lang) => pick(lang, 'کاروبار سیٹ اپ', 'Business Setup');
  static String step1Title(AppLanguage lang) =>
      pick(lang, 'کاروبار کی قسم منتخب کریں', 'Select Business Type');
  static String step1Subtitle(AppLanguage lang) => pick(
        lang,
        'آپ کس قسم کی دکان یا ہوٹل چلاتے ہیں؟',
        'What type of business or shop do you operate?',
      );
  static String step2Title(AppLanguage lang) =>
      pick(lang, 'آپ کی کل کتنی دکانیں ہیں؟', 'How Many Shops Do You Have?');
  static String step2Subtitle(AppLanguage lang) => pick(
        lang,
        'ایک یا زائد دکانوں کا الگ الگ حساب رکھیں',
        'Manage one or multiple branches independently',
      );
  static String oneShop(AppLanguage lang) => pick(lang, '1 دکان (واحد کاروبار)', '1 Shop (Single Business)');
  static String oneShopSub(AppLanguage lang) => pick(lang, 'صرف ایک دکان یا ہوٹل', 'Only one shop or hotel');
  static String twoShops(AppLanguage lang) => pick(lang, '2 دکانیں (دو شاخیں)', '2 Shops (Two Branches)');
  static String twoShopsSub(AppLanguage lang) =>
      pick(lang, 'دو شاخیں یا دو کاروبار', 'Two branches or two shops');
  static String multipleShops(AppLanguage lang) =>
      pick(lang, '3 یا زائد دکانیں', '3+ Shops (Multi-Branch)');
  static String multipleShopsSub(AppLanguage lang) =>
      pick(lang, 'مکمل کاروباری پورٹ فولیو', 'Full multi-branch portfolio');

  static String step3Title(AppLanguage lang) => pick(lang, 'دکانوں کی نوعیت', 'Shop Relationship');
  static String step3Subtitle(AppLanguage lang) => pick(
        lang,
        'کیا آپ کی دکانیں ایک ہی جیسی ہیں یا مختلف؟',
        'Are your shops the same type or different businesses?',
      );
  static String sameCategoryBranches(AppLanguage lang) => pick(
        lang,
        'ایک ہی قسم کی شاخیں (مثلاً 2 چائے ہوٹل)',
        'Same-Type Branches (e.g., 2 Chai Hotels)',
      );
  static String sameCategoryDesc(AppLanguage lang) => pick(
        lang,
        'مشترکہ مینو، مگر الگ گلہ اور الگ حساب',
        'Shared menu catalog with separate cash drawer & stock',
      );
  static String differentBusinesses(AppLanguage lang) => pick(
        lang,
        'مختلف کاروبار (مثلاً چائے ہوٹل + کریانہ)',
        'Different Businesses (e.g., Chai Hotel + Grocery)',
      );
  static String differentBusinessesDesc(AppLanguage lang) => pick(
        lang,
        'ہر کاروبار کا مکمل الگ مینو اور نفع نقصان',
        'Completely isolated catalog, ledger, and P&L',
      );

  static String step4Title(AppLanguage lang) => pick(lang, 'دکان کی تفصیل درج کریں', 'Shop Details');
  static String step4Subtitle(AppLanguage lang) => pick(
        lang,
        'اپنی دکان یا ہوٹل کا نام درج کریں',
        'Enter the name and optional details for your shop',
      );
  static String shopNameLabel(AppLanguage lang) => pick(lang, 'دکان / ہوٹل کا نام *', 'Shop / Hotel Name *');
  static String shopNameHint(AppLanguage lang) =>
      pick(lang, 'مثلاً المدینہ چائے ہوٹل', 'e.g., Al-Madina Chai Hotel');
  static String shopNameRequired(AppLanguage lang) =>
      pick(lang, 'براہ کرم دکان کا نام درج کریں', 'Please enter your shop name');
  static String phoneLabel(AppLanguage lang) => pick(lang, 'فون نمبر (اختیاری)', 'Phone Number (Optional)');
  static String phoneHint(AppLanguage lang) => pick(lang, '0300-0000000', '0300-0000000');
  static String addressLabel(AppLanguage lang) => pick(lang, 'پتہ / علاقہ (اختیاری)', 'Address / Area (Optional)');
  static String addressHint(AppLanguage lang) =>
      pick(lang, 'مثلاً مین بازار، لاہور', 'e.g., Main Market');
  static String branch2DefaultName(AppLanguage lang) => pick(lang, 'دوسری دکان', 'Second Shop');
  static String branchSuffix(AppLanguage lang, int n) => pick(lang, 'برانچ $n', 'Branch $n');
  static String branchAddress(AppLanguage lang, int n) => pick(lang, 'شاخ نمبر $n', 'Branch #$n');

  static String nextStepBtn(AppLanguage lang) => pick(lang, 'اگلا مرحلہ', 'Next');
  static String backBtn(AppLanguage lang) => pick(lang, 'واپس', 'Back');
  static String createShopBtn(AppLanguage lang) =>
      pick(lang, 'سیٹ اپ مکمل کریں', 'Complete Setup');

  // Business Categories
  static String catChaiHotel(AppLanguage lang) => pick(lang, 'چائے ہوٹل و ڈھابہ', 'Chai Hotel & Dhaba');
  static String catChaiHotelSub(AppLanguage lang) =>
      pick(lang, 'چائے، ناشتہ، دودھ اور تندور حساب', 'Tea, breakfast, milk ledger & tandoor');
  static String catGrocery(AppLanguage lang) => pick(lang, 'کریانہ و پنساری', 'Grocery & Karyana');
  static String catGrocerySub(AppLanguage lang) =>
      pick(lang, 'راشن، کھلا مال اور گاہک ادھار', 'Packaged goods, loose stock & credit');
  static String catBookshop(AppLanguage lang) => pick(lang, 'بک ڈپو و اسٹیشنری', 'Bookshop & Stationery');
  static String catBookshopSub(AppLanguage lang) =>
      pick(lang, 'کتابیں، کاپیاں اور فوٹو کاپی', 'Textbooks, notebooks & print counter');
  static String catTandoor(AppLanguage lang) => pick(lang, 'تندور و نان بائی', 'Tandoor & Roti');
  static String catTandoorSub(AppLanguage lang) =>
      pick(lang, 'روٹی، نان اور آٹے کا حساب', 'Roti, naan & flour sack tracking');
  static String catCustom(AppLanguage lang) => pick(lang, 'دیگر کاروبار', 'Custom Business');
  static String catCustomSub(AppLanguage lang) =>
      pick(lang, 'کسی بھی عام دکان یا سروس کے لیے', 'Flexible retail or service setup');

  // Header & Multi-Karobar Switcher
  static String selectShop(AppLanguage lang) => pick(lang, 'دکان منتخب کریں', 'Select Shop');
  static String chooseBusiness(AppLanguage lang) => pick(lang, 'کاروبار منتخب کریں', 'Switch Business');
  static String totalShopsCount(AppLanguage lang, int count) =>
      pick(lang, 'کل دکانیں: $count', '$count Shops');
  static String switchShop(AppLanguage lang) => pick(lang, 'دکان تبدیل کریں', 'Switch Shop');
  static String addNewShop(AppLanguage lang) => pick(lang, 'نئی دکان شامل کریں', 'Add New Shop');
  static String addNewShopSub(AppLanguage lang) =>
      pick(lang, 'نیا چائے ہوٹل، کریانہ یا شاخ شامل کریں', 'Create a new branch or business');
  static String backupTooltip(AppLanguage lang) => pick(lang, 'بیک اپ محفوظ کریں', 'Create Backup');
  static String backupSuccess(AppLanguage lang, String path) =>
      pick(lang, 'بیک اپ محفوظ ہوگیا:\n$path', 'Backup saved:\n$path');
  static String backupFailed(AppLanguage lang) =>
      pick(lang, 'بیک اپ محفوظ نہیں ہو سکا', 'Could not create backup');
  static String portfolioOverview(AppLanguage lang) => pick(lang, 'پورٹ فولیو جائزہ', 'Portfolio Overview');
  static String languageToggleTooltip(AppLanguage lang) =>
      pick(lang, 'انگریزی میں دیکھیں', 'Switch to Urdu');

  // 4 Chai Hotel Navigation Tabs
  static String tabCounter(AppLanguage lang) => pick(lang, 'کاؤنٹر', 'Counter');
  static String tabSupplies(AppLanguage lang) => pick(lang, 'دودھ و روٹی', 'Milk & Roti');
  static String tabBachat(AppLanguage lang) => pick(lang, 'بچت و گلہ', 'Cash & P&L');
  static String tabTeamStock(AppLanguage lang) => pick(lang, 'اسٹاف و اسٹاک', 'Staff & Stock');

  // Counter & Menu Categories
  static String catAll(AppLanguage lang) => pick(lang, 'سب', 'All');
  static String catBeverages(AppLanguage lang) => pick(lang, 'چائے و مشروبات', 'Beverages');
  static String catKitchen(AppLanguage lang) => pick(lang, 'کچن و ناشتہ', 'Kitchen');
  static String catRoti(AppLanguage lang) => pick(lang, 'تندور روٹی', 'Tandoor Roti');
  static String catBakery(AppLanguage lang) => pick(lang, 'بیکری', 'Bakery');
  static String searchMenuHint(AppLanguage lang) => pick(lang, 'آئٹم تلاش کریں...', 'Search menu items...');

  static String emptyMenuTitle(AppLanguage lang) =>
      pick(lang, 'ابھی تک کوئی آئٹم شامل نہیں', 'No Menu Items Yet');
  static String emptyMenuDesc(AppLanguage lang) => pick(
        lang,
        'اپنے ہوٹل کے ریٹس کے مطابق نیا آئٹم شامل کریں یا بنیادی لسٹ لوڈ کریں',
        'Add your custom items with your own rates, or load basic Chai Hotel items',
      );
  static String addNewItem(AppLanguage lang) => pick(lang, 'نیا آئٹم', 'Add Item');
  static String editItem(AppLanguage lang) => pick(lang, 'آئٹم تبدیل کریں', 'Edit Item');
  static String loadStarterMenu(AppLanguage lang) =>
      pick(lang, 'بنیادی مینو لوڈ کریں', 'Load Basic Menu');
  static String itemPrimaryName(AppLanguage lang) =>
      pick(lang, 'آئٹم کا نام *', 'Item Name *');
  static String itemPrimaryNameHint(AppLanguage lang) =>
      pick(lang, 'مثلاً کڑک چائے', 'e.g., Karak Chai');
  static String itemSecondaryName(AppLanguage lang) =>
      pick(lang, 'دوسری زبان میں نام (اختیاری)', 'Alternate Language Name (Optional)');
  static String itemSecondaryNameHint(AppLanguage lang) =>
      pick(lang, 'e.g., Karak Chai', 'مثلاً کڑک چائے');
  static String categoryLabel(AppLanguage lang) => pick(lang, 'کیٹگری', 'Category');
  static String salePriceLabel(AppLanguage lang) => pick(lang, 'فروخت قیمت (Rs) *', 'Sale Price (PKR) *');
  static String costPriceLabel(AppLanguage lang) => pick(lang, 'لاگت قیمت (Rs)', 'Cost Price (PKR)');
  static String vendorNameLabel(AppLanguage lang) =>
      pick(lang, 'تندور / وینڈر کا نام (اختیاری)', 'Vendor Name (Optional)');
  static String vendorNameHint(AppLanguage lang) =>
      pick(lang, 'مثلاً قریبی تندور والا', 'e.g., Nearby Tandoor');
  static String priceHint(AppLanguage lang) => '0';

  // Active Order Bar & Checkout
  static String itemsSelected(AppLanguage lang, int count) =>
      pick(lang, '$count آئٹمز منتخب', '$count items selected');
  static String clearCart(AppLanguage lang) => pick(lang, 'صاف کریں', 'Clear');
  static String billCashBtn(AppLanguage lang) => pick(lang, 'نقد بل', 'Cash Bill');
  static String billUdhaarBtn(AppLanguage lang) => pick(lang, 'ادھار', 'Udhaar');
  static String udhaarDialogTitle(AppLanguage lang) => pick(lang, 'ادھار بل درج کریں', 'Record Udhaar Bill');
  static String customerNameLabel(AppLanguage lang) => pick(lang, 'گاہک کا نام / ٹیبل *', 'Customer Name / Table *');
  static String customerNameHint(AppLanguage lang) => pick(lang, 'مثلاً اسلم بھائی / ٹیبل 3', 'e.g., Aslam / Table 3');
  static String billCreatedCash(AppLanguage lang, double total) => pick(
        lang,
        'نقد بل محفوظ ہوگیا: Rs. ${total.toStringAsFixed(0)}',
        'Cash bill saved: Rs. ${total.toStringAsFixed(0)}',
      );
  static String billCreatedUdhaar(AppLanguage lang, double total, String customer) => pick(
        lang,
        '$customer کے نام ادھار بل محفوظ ہوگیا: Rs. ${total.toStringAsFixed(0)}',
        'Udhaar bill saved for $customer: Rs. ${total.toStringAsFixed(0)}',
      );
  static String todayBillsTitle(AppLanguage lang) => pick(lang, 'آج کے بلز', 'Today\'s Bills');
  static String noBillsToday(AppLanguage lang) =>
      pick(lang, 'آج ابھی تک کوئی بل نہیں بنا', 'No bills recorded today');
  static String paidLabel(AppLanguage lang) => pick(lang, 'ادا شدہ', 'Paid');
  static String unpaidLabel(AppLanguage lang) => pick(lang, 'بقایا ادھار', 'Unpaid Udhaar');
  static String markReceivedBtn(AppLanguage lang) => pick(lang, 'وصول ہوگئے', 'Mark Paid');
  static String billSettledMsg(AppLanguage lang) =>
      pick(lang, 'ادھار رقم وصول کر لی گئی', 'Udhaar bill marked as paid');

  // Milk Ledger
  static String milkTitle(AppLanguage lang) => pick(lang, 'روزانہ دودھ کا حساب', 'Daily Milk Ledger');
  static String milkTodayBadge(AppLanguage lang) => pick(lang, 'آج کا کھاتہ', 'Today');
  static String milkInLabel(AppLanguage lang) => pick(lang, 'صبح دودھ آیا', 'Morning In');
  static String milkLeftLabel(AppLanguage lang) => pick(lang, 'شام بچا دودھ', 'Evening Left');
  static String milkConsumedLabel(AppLanguage lang) => pick(lang, 'کل استعمال', 'Consumed');
  static String milkNotRecorded(AppLanguage lang) => pick(lang, 'درج نہیں', 'Not set');
  static String milkPending(AppLanguage lang) => pick(lang, 'باقی ہے', 'Pending');
  static String milkEstimatedYield(AppLanguage lang, int cups, double cost) => pick(
        lang,
        'تخمینی چائے: $cups کپ • دودھ لاگت: Rs. ${cost.toStringAsFixed(0)}',
        'Est. Yield: $cups cups • Milk Cost: Rs. ${cost.toStringAsFixed(0)}',
      );
  static String addMorningMilkBtn(AppLanguage lang) => pick(lang, 'صبح کا دودھ', 'Morning Milk');
  static String addEveningMilkBtn(AppLanguage lang) => pick(lang, 'شام کا بچا دودھ', 'Evening Leftover');
  static String morningMilkDialogTitle(AppLanguage lang) =>
      pick(lang, 'صبح کا دودھ درج کریں', 'Record Morning Milk');
  static String eveningMilkDialogTitle(AppLanguage lang) =>
      pick(lang, 'شام کو بچا دودھ درج کریں', 'Record Evening Leftover');
  static String milkLitresLabel(AppLanguage lang) => pick(lang, 'مقدار (لیٹر) *', 'Quantity (Litres) *');
  static String milkLitresHint(AppLanguage lang) => pick(lang, 'مثلاً 25', 'e.g., 25');
  static String milkCostLabel(AppLanguage lang) => pick(lang, 'کل رقم (روپے) *', 'Total Cost (PKR) *');
  static String milkCostHint(AppLanguage lang) => pick(lang, 'مثلاً 5500', 'e.g., 5500');
  static String leftoverMilkLabel(AppLanguage lang) =>
      pick(lang, 'بچا ہوا دودھ (لیٹر) *', 'Leftover Milk (Litres) *');
  static String milkLeftHint(AppLanguage lang) => pick(lang, 'مثلاً 3', 'e.g., 3');
  static String milkSavedMsg(AppLanguage lang) =>
      pick(lang, 'دودھ کا اندراج محفوظ ہوگیا', 'Milk entry saved');

  // Outsourced Roti
  static String rotiTitle(AppLanguage lang) => pick(lang, 'بیرونی تندور روٹی', 'Outsourced Roti');
  static String rotisOrderedToday(AppLanguage lang) =>
      pick(lang, 'کل آرڈر شدہ روٹیاں', 'Total Rotis Fetched');
  static String rotiPayableTitle(AppLanguage lang) =>
      pick(lang, 'تندور والے کو دینا ہے', 'Payable to Roti Vendor');
  static String rotiBatchBtn(AppLanguage lang) => pick(lang, 'روٹیاں درج کریں', 'Log Rotis');
  static String rotiCountLabel(AppLanguage lang) => pick(lang, 'تعداد (روٹیاں) *', 'Roti Count *');
  static String rotiCountHint(AppLanguage lang) => pick(lang, 'مثلاً 50', 'e.g., 50');
  static String rotiRateLabel(AppLanguage lang) => pick(lang, 'فی روٹی ریٹ (Rs) *', 'Rate per Roti (PKR) *');
  static String rotiRateHint(AppLanguage lang) => pick(lang, 'مثلاً 20', 'e.g., 20');
  static String rotiSummaryLine(AppLanguage lang, int count) =>
      pick(lang, 'کل لائی گئی روٹیاں: $count', 'Total rotis fetched: $count');
  static String payVendorBtn(AppLanguage lang, double amount) => pick(
        lang,
        'Rs. ${amount.toStringAsFixed(0)} ادا کریں',
        'Pay Rs. ${amount.toStringAsFixed(0)}',
      );
  static String viewDetails(AppLanguage lang) => pick(lang, 'مکمل تفصیل دیکھیں', 'View History');
  static String vendorPaidMsg(AppLanguage lang, double amount) => pick(
        lang,
        'تندور والے کو Rs. ${amount.toStringAsFixed(0)} ادا کر دیے گئے',
        'Paid Rs. ${amount.toStringAsFixed(0)} to roti vendor',
      );
  static String filterToday(AppLanguage lang) => pick(lang, 'آج', 'Today');
  static String filterWeek(AppLanguage lang) => pick(lang, 'اس ہفتے', 'This Week');
  static String filterMonth(AppLanguage lang) => pick(lang, 'اس مہینے', 'This Month');
  static String noRotiRecords(AppLanguage lang) =>
      pick(lang, 'ابھی کوئی روٹی ریکارڈ موجود نہیں', 'No outsourced roti records yet');
  static String clearedLabel(AppLanguage lang) => pick(lang, 'کلیئر', 'Cleared');
  static String rotisUnit(AppLanguage lang, int n) => pick(lang, '$n روٹیاں', '$n Rotis');

  // Cash, Expenses & P&L (Tab 3)
  static String todayPnlTitle(AppLanguage lang) => pick(lang, 'آج کا حساب و نفع', 'Today\'s Summary & P&L');
  static String todaySales(AppLanguage lang) => pick(lang, 'کل سیل', 'Total Sales');
  static String cashInDrawer(AppLanguage lang) => pick(lang, 'گلے میں کیش', 'Drawer Cash');
  static String totalExpenses(AppLanguage lang) => pick(lang, 'کل خرچہ', 'Expenses');
  static String netProfit(AppLanguage lang) => pick(lang, 'خالص بچت', 'Net Bachat');
  static String customerUdhaar(AppLanguage lang) => pick(lang, 'باقی ادھار', 'Pending Udhaar');
  static String recordExpenseBtn(AppLanguage lang) => pick(lang, 'خرچہ درج کریں', 'Add Expense');
  static String gallaBandiBtn(AppLanguage lang) => pick(lang, 'گلہ بندی', 'Close Drawer');
  static String todayExpensesList(AppLanguage lang) => pick(lang, 'آج کے اخراجات', 'Today\'s Expenses');
  static String noExpensesToday(AppLanguage lang) =>
      pick(lang, 'آج ابھی کوئی خرچہ درج نہیں ہوا', 'No expenses recorded today');
  static String expenseDialogTitle(AppLanguage lang) => pick(lang, 'نیا خرچہ درج کریں', 'Record Expense');
  static String expenseTitleLabel(AppLanguage lang) => pick(lang, 'خرچے کی تفصیل *', 'Expense Description *');
  static String expenseTitleHint(AppLanguage lang) => pick(
        lang,
        'مثلاً گیس، کمیٹی/بھتہ، چالان، چوکیدار، برف',
        'e.g., Gas, Bhatta/Challan, Watchman, Ice',
      );
  static String expenseCategoryLabel(AppLanguage lang) => pick(lang, 'قسم', 'Category');
  static String amountLabel(AppLanguage lang) => pick(lang, 'رقم (Rs) *', 'Amount (PKR) *');
  static String expenseSavedMsg(AppLanguage lang) =>
      pick(lang, 'خرچہ محفوظ ہوگیا', 'Expense saved');

  // Galla Bandi Dialog & Variance
  static String gallaDialogTitle(AppLanguage lang) => pick(lang, 'شام کی گلہ بندی', 'Evening Drawer Count');
  static String gallaOpeningLabel(AppLanguage lang) =>
      pick(lang, 'صبح گلے میں اوپننگ کیش (Rs)', 'Morning Opening Cash (PKR)');
  static String gallaCountedLabel(AppLanguage lang) =>
      pick(lang, 'ابھی گنے گئے کیش کی رقم (Rs) *', 'Actual Physical Cash Counted (PKR) *');
  static String gallaSavedMsg(AppLanguage lang) =>
      pick(lang, 'گلہ بندی محفوظ ہوگئی', 'Drawer count saved');
  static String gallaExpectedLabel(AppLanguage lang) => pick(lang, 'متوقع کیش', 'Expected Cash');
  static String gallaCountedShort(AppLanguage lang) => pick(lang, 'گنا گیا کیش', 'Counted Cash');
  static String gallaVarianceLabel(AppLanguage lang) => pick(lang, 'فرق', 'Variance');
  static String gallaBalanced(AppLanguage lang) => pick(lang, 'برابر', 'Balanced');
  static String gallaSurplus(AppLanguage lang) => pick(lang, 'اضافی', 'Surplus');
  static String gallaShortage(AppLanguage lang) => pick(lang, 'کمی', 'Shortage');

  // Staff, Peshgi, Raw Stock & Assets (Tab 4)
  static String staffSectionTitle(AppLanguage lang) =>
      pick(lang, 'عملہ، حاضری اور پیشگی', 'Staff, Attendance & Advances');
  static String addStaffBtn(AppLanguage lang) => pick(lang, 'نیا ملازم', 'Add Staff');
  static String noStaffYet(AppLanguage lang) =>
      pick(lang, 'ابھی کوئی ملازم شامل نہیں کیا گیا', 'No staff members added yet');
  static String staffNameLabel(AppLanguage lang) => pick(lang, 'ملازم کا نام *', 'Staff Name *');
  static String staffNameHint(AppLanguage lang) => pick(lang, 'مثلاً اکرم کاریگر', 'e.g., Akram');
  static String staffRoleLabel(AppLanguage lang) => pick(lang, 'عہدہ / کام', 'Role');
  static String staffRoleKarigar(AppLanguage lang) => pick(lang, 'کاریگر / چائے والا', 'Tea Maker');
  static String staffRoleHelper(AppLanguage lang) => pick(lang, 'ہیلپر / چھوٹا', 'Helper');
  static String staffRoleCook(AppLanguage lang) => pick(lang, 'کک / تندورچی', 'Cook');
  static String dailyWageLabel(AppLanguage lang) => pick(lang, 'یومیہ اجرت (Rs) *', 'Daily Wage (PKR) *');
  static String presentBtn(AppLanguage lang) => pick(lang, 'حاضر', 'Present');
  static String absentBtn(AppLanguage lang) => pick(lang, 'غیر حاضر', 'Absent');
  static String peshgiBtn(AppLanguage lang) => pick(lang, 'پیشگی', 'Advance');
  static String settlementBtn(AppLanguage lang) => pick(lang, 'حساب دیکھیں', 'Settle');
  static String attendanceMarkedMsg(AppLanguage lang, String name) =>
      pick(lang, '$name کی حاضری درج ہوگئی', 'Attendance logged for $name');
  static String peshgiDialogTitle(AppLanguage lang) => pick(lang, 'پیشگی (ایڈوانس) درج کریں', 'Give Staff Advance');
  static String peshgiReasonLabel(AppLanguage lang) => pick(lang, 'وجہ (اختیاری)', 'Reason (Optional)');
  static String peshgiSavedMsg(AppLanguage lang) =>
      pick(lang, 'پیشگی رقم محفوظ ہوگئی', 'Advance recorded');
  static String salarySummaryTitle(AppLanguage lang) => pick(lang, 'تنخواہ کا حساب', 'Salary Settlement');
  static String daysWorkedLabel(AppLanguage lang) => pick(lang, 'کل حاضر دن', 'Days Worked');
  static String grossEarnedLabel(AppLanguage lang) => pick(lang, 'کل کمائی', 'Gross Earned');
  static String advanceDeductedLabel(AppLanguage lang) => pick(lang, 'پیشگی کٹوتی', 'Advances');
  static String netPayableLabel(AppLanguage lang) => pick(lang, 'باقی واجب الادا تنخواہ', 'Net Payable');

  // Stock & Fixed Assets
  static String stockSectionTitle(AppLanguage lang) =>
      pick(lang, 'کچن اسٹاک اور آڈٹ', 'Kitchen Stock & Audit');
  static String addStockBtn(AppLanguage lang) => pick(lang, 'اسٹاک شامل کریں', 'Add Stock');
  static String noStockYet(AppLanguage lang) =>
      pick(lang, 'ابھی کوئی خام مال درج نہیں (مثلاً پتی، چینی، گیس)', 'No raw stock tracked yet (e.g. Tea, Sugar, Gas)');
  static String materialNameLabel(AppLanguage lang) => pick(lang, 'چیز کا نام *', 'Material Name *');
  static String materialNameHint(AppLanguage lang) => pick(lang, 'مثلاً چائے کی پتی', 'e.g., Tea Leaves');
  static String unitLabel(AppLanguage lang) => pick(lang, 'یونٹ (kg, liters, pcs)', 'Unit (kg, liters, pcs)');
  static String currentQtyLabel(AppLanguage lang) => pick(lang, 'موجودہ مقدار *', 'Current Quantity *');
  static String unitPriceLabel(AppLanguage lang) => pick(lang, 'فی یونٹ قیمت (Rs) *', 'Price per Unit (PKR) *');
  static String auditStockBtn(AppLanguage lang) => pick(lang, 'اسٹاک چیک', 'Verify Count');
  static String auditDialogTitle(AppLanguage lang) => pick(lang, 'فزیکل اسٹاک چیک', 'Physical Stock Check');
  static String actualCountLabel(AppLanguage lang) =>
      pick(lang, 'گودام میں اصل باقی مقدار *', 'Actual Physical Count *');
  static String auditSavedMsg(AppLanguage lang, double variance) => pick(
        lang,
        'اسٹاک درست کر دیا گیا (فرق: ${variance.toStringAsFixed(1)})',
        'Stock calibrated (Variance: ${variance.toStringAsFixed(1)})',
      );

  static String assetsSectionTitle(AppLanguage lang) =>
      pick(lang, 'برتن اور سامان (ٹوٹ پھوٹ)', 'Equipment & Breakage');
  static String addAssetBtn(AppLanguage lang) => pick(lang, 'سامان شامل کریں', 'Add Equipment');
  static String noAssetsYet(AppLanguage lang) =>
      pick(lang, 'ابھی کوئی کیٹل، کپ یا چولہا درج نہیں', 'No equipment or crockery registered yet');
  static String logBreakageBtn(AppLanguage lang) => pick(lang, 'ٹوٹ پھوٹ / مرمت', 'Log Breakage');

  // Portfolio Dashboard (Dynamic)
  static String allShopsSummary(AppLanguage lang) =>
      pick(lang, 'تمام دکانوں کا مجموعی حساب', 'Consolidated Portfolio');
  static String branchComparison(AppLanguage lang) =>
      pick(lang, 'شاخوں کا موازنہ', 'Shop Comparison');
  static String combinedSales(AppLanguage lang) => pick(lang, 'مشترکہ سیل', 'Combined Sales');
  static String combinedProfit(AppLanguage lang) => pick(lang, 'مشترکہ نفع', 'Combined Profit');
  static String noShopsYet(AppLanguage lang) =>
      pick(lang, 'ابھی کوئی دکان موجود نہیں', 'No businesses found');

  // Common Actions
  static String allShops(AppLanguage lang) => pick(lang, 'تمام دکانیں', 'All Shops');
  static String cancel(AppLanguage lang) => pick(lang, 'منسوخ', 'Cancel');
  static String save(AppLanguage lang) => pick(lang, 'محفوظ کریں', 'Save');
  static String delete(AppLanguage lang) => pick(lang, 'حذف کریں', 'Delete');
  static String close(AppLanguage lang) => pick(lang, 'بند کریں', 'Close');
  static String ok(AppLanguage lang) => pick(lang, 'ٹھیک ہے', 'OK');
  static String invalidInputMsg(AppLanguage lang) =>
      pick(lang, 'براہ کرم درست معلومات درج کریں', 'Please fill required fields properly');

  // --- Full Spec Additions (Cold Drinks, Availability, Running Tabs, Digital Pay, Spoilage, Inflation, Smart Buy, 3-Tier Dual P&L) ---
  static String catColdDrinks(AppLanguage lang) => pick(lang, 'ٹھنڈے مشروبات', 'Cold Drinks');
  static String itemAvailableLabel(AppLanguage lang) => pick(lang, 'دستیاب / اسٹاک میں ہے', 'Available on Menu');
  static String outOfStockBadge(AppLanguage lang) => pick(lang, 'ختم', 'Unavailable');
  static String showUnavailableToggle(AppLanguage lang) => pick(lang, 'بند آئٹمز دکھائیں', 'Show Unavailable');

  static String billDigitalBtn(AppLanguage lang) => pick(lang, 'ڈیجیٹل / QR', 'Digital');
  static String openTabBtn(AppLanguage lang) => pick(lang, 'ٹیبل / چارپائی کھاتہ', 'Table Tab');
  static String openTabsTitle(AppLanguage lang) => pick(lang, 'چلتی ٹیبلز', 'Open Tabs');
  static String addToTabTitle(AppLanguage lang) => pick(lang, 'ٹیبل یا چارپائی میں شامل کریں', 'Add to Table / Charpai Tab');
  static String newTabLabel(AppLanguage lang) => pick(lang, 'نیا ٹیبل / ٹوکن نمبر *', 'New Table / Charpai *');
  static String newTabHint(AppLanguage lang) => pick(lang, 'مثلاً ٹیبل 4 یا چارپائی 2', 'e.g., Table 4 or Charpai 2');
  static String existingTabsLabel(AppLanguage lang) => pick(lang, 'یا چلتی ٹیبل منتخب کریں', 'Or append to open tab');
  static String tabUpdatedMsg(AppLanguage lang, String tab) => pick(
        lang,
        '$tab میں آرڈر شامل ہوگیا',
        'Added order round to $tab',
      );
  static String billCreatedDigital(AppLanguage lang, double total) => pick(
        lang,
        'ڈیجیٹل ادائیگی محفوظ: Rs. ${total.toStringAsFixed(0)}',
        'Digital payment saved: Rs. ${total.toStringAsFixed(0)}',
      );
  static String billDetailsTitle(AppLanguage lang) => pick(lang, 'بل کی مکمل تفصیل', 'Bill Breakdown');
  static String billProfitLabel(AppLanguage lang) => pick(lang, 'بل کا منافع', 'Bill Profit');

  static String milkSpoilageBtn(AppLanguage lang) => pick(lang, 'دودھ خراب (ضائع)', 'Milk Spoiled');
  static String milkSpoilageTitle(AppLanguage lang) => pick(lang, 'دودھ پھٹنا / ضائع ہونا درج کریں', 'Record Milk Spoilage');
  static String milkSpoilageLitresLabel(AppLanguage lang) => pick(lang, 'ضائع دودھ (لیٹر) *', 'Spoiled Milk (Litres) *');
  static String milkSpoilageSavedMsg(AppLanguage lang) => pick(lang, 'دودھ کا نقصان ریکارڈ ہوگیا', 'Milk spoilage logged');
  static String enableOutsourcedRotiLabel(AppLanguage lang) => pick(lang, 'بیرونی تندور روٹی فعال ہے', 'Enable Outsourced Roti');

  static String lowStockBadge(AppLanguage lang) => pick(lang, 'کم اسٹاک', 'Low Stock');
  static String minThresholdLabel(AppLanguage lang) => pick(lang, 'کم از کم حد', 'Min Threshold');
  static String buyStockBtn(AppLanguage lang) => pick(lang, 'خریداری / نرخ', 'Restock');
  static String restockDialogTitle(AppLanguage lang) => pick(lang, 'نئی خریداری اور قیمت درج کریں', 'Record Purchase & Price');
  static String qtyBoughtLabel(AppLanguage lang) => pick(lang, 'خریدی گئی مقدار *', 'Quantity Bought *');
  static String smartBuyListBtn(AppLanguage lang) => pick(lang, 'خریداری لسٹ', 'Smart Buy List');
  static String smartBuyEmpty(AppLanguage lang) => pick(lang, 'تمام خام مال مناسب مقدار میں موجود ہے', 'All raw materials are adequately stocked');
  static String suggestedBuyLabel(AppLanguage lang) => pick(lang, 'تجویز کردہ خرید', 'Suggested Buy');
  static String estCashRequired(AppLanguage lang) => pick(lang, 'تخمینی رقم درکار', 'Est. Cash Needed');
  static String inflationBadge(AppLanguage lang, double pct) =>
      pick(lang, 'مہنگائی +${pct.toStringAsFixed(1)}%', 'Inflation +${pct.toStringAsFixed(1)}%');
  static String inflationAlertBanner(AppLanguage lang, String item, double pct) => pick(
        lang,
        '$item کی قیمت ${pct.toStringAsFixed(1)}% بڑھ گئی — چائے/آئٹم ریٹ چیک کریں',
        '$item price rose ${pct.toStringAsFixed(1)}% — review menu margins',
      );

  static String halfDayBtn(AppLanguage lang) => pick(lang, 'نصف دن', 'Half Day');
  static String leaveBtn(AppLanguage lang) => pick(lang, 'چھٹی', 'Leave');
  static String confirmPayoutBtn(AppLanguage lang) => pick(lang, 'تنخواہ ادا و کلئیر کریں', 'Confirm Payout & Clear Advances');
  static String salaryPaidMsg(AppLanguage lang, String name, double net) => pick(
        lang,
        '$name کو Rs. ${net.toStringAsFixed(0)} ادا کر کے پیشگی کلئیر کر دی گئی',
        'Paid Rs. ${net.toStringAsFixed(0)} to $name & cleared advances',
      );

  // Structured OpEx Categories
  static String expElectricity(AppLanguage lang) => pick(lang, 'بجلی بل', 'Electricity');
  static String expGas(AppLanguage lang) => pick(lang, 'گیس / سلنڈر', 'Gas / LPG');
  static String expWater(AppLanguage lang) => pick(lang, 'پانی / ٹینکر', 'Water');
  static String expRent(AppLanguage lang) => pick(lang, 'دکان کرایہ', 'Shop Rent');
  static String expMunicipal(AppLanguage lang) =>
      pick(lang, 'کمیٹی / بھتہ / چالان / ٹیکس', 'Committee / Bhatta / Challan / Tax');
  static String expWatchman(AppLanguage lang) =>
      pick(lang, 'چوکیدار / سیکیورٹی', 'Watchman / Security');
  static String expMilkSpoilage(AppLanguage lang) =>
      pick(lang, 'دودھ پھٹنا / ضائع', 'Milk Spoilage');
  static String expBreakage(AppLanguage lang) =>
      pick(lang, 'ٹوٹ پھوٹ / مرمت', 'Breakage & Repair');
  static String expCleaningIce(AppLanguage lang) => pick(lang, 'برف، سرف و صفائی', 'Ice & Cleaning');
  static String expMisc(AppLanguage lang) => pick(lang, 'متفرق اخراجات', 'Misc Petty Cash');

  static String payModeCash(AppLanguage lang) => pick(lang, 'کیش / گلہ', 'Cash');
  static String payModeDigital(AppLanguage lang) => pick(lang, 'ڈیجیٹل / بینک', 'Digital');
  static String payModeUdhaar(AppLanguage lang) => pick(lang, 'ادھار / باقی', 'Udhaar');

  static String localizedExpenseCategory(String category, AppLanguage lang) {
    switch (category) {
      case 'electricity':
        return expElectricity(lang);
      case 'gas':
        return expGas(lang);
      case 'water':
        return expWater(lang);
      case 'rent':
        return expRent(lang);
      case 'municipal':
        return expMunicipal(lang);
      case 'security':
        return expWatchman(lang);
      case 'ice_consumables':
        return expCleaningIce(lang);
      case 'milk_spoilage':
        return expMilkSpoilage(lang);
      case 'breakage_repair':
        return expBreakage(lang);
      case 'ingredient_spoilage':
        return pick(lang, 'کچن سامان ضائع / خراب', 'Ingredient Spoilage');
      default:
        if (category.startsWith('ingredient_')) {
          return pick(lang, 'کچن سامان خرچہ', 'Kitchen Ingredient');
        }
        return expMisc(lang);
    }
  }

  // Dual-Track P&L & Analytics
  static String dualTrackTitle(AppLanguage lang) => pick(lang, 'بکڈ بمقابلہ کیش نفع (Dual-Track)', 'Booked vs Realized Cash P&L');
  static String bookedProfitLabel(AppLanguage lang) => pick(lang, 'کل کمایا نفع (بمعہ ادھار)', 'Booked Net Profit');
  static String realizedCashProfitLabel(AppLanguage lang) => pick(lang, 'جیب میں آیا کیش نفع', 'Realized Cash Profit');
  static String unrealizedUdhaarLabel(AppLanguage lang) => pick(lang, 'مارکیٹ ادھار میں پھنسا نفع', 'Locked in Udhaar');
  static String leaderboardTitle(AppLanguage lang) => pick(lang, 'آئٹم منافع و اوسط بل', 'Item Margins & Avg Ticket');
  static String avgBillSizeLabel(AppLanguage lang) => pick(lang, 'اوسط بل رقم', 'Avg Ticket');
  static String avgBillProfitLabel(AppLanguage lang) => pick(lang, 'اوسط فی بل نفع', 'Avg Profit / Bill');

  // Theme Switcher
  static String chooseTheme(AppLanguage lang) => pick(lang, 'ایپ کلر اور تھیم منتخب کریں', 'Choose App Theme');
  static String chooseThemeSub(AppLanguage lang) => pick(lang, 'پوری ایپ کا رنگ فوری تبدیل کریں', 'Switch visual color palette live');
  static String themeTooltip(AppLanguage lang) => pick(lang, 'تھیم تبدیل کریں', 'Change Theme');

  // Dynamic Multi-Karobar Onboarding Sequence
  static String howManyKarobar(AppLanguage lang) => pick(lang, 'آپ کتنے کاروبار چلا رہے ہیں؟', 'How many businesses do you run?');
  static String howManyKarobarSub(AppLanguage lang) => pick(lang, 'پہلے کاروباروں کی کل تعداد منتخب کریں', 'First choose the total number of businesses you operate');
  static String sameOrDifferentTitle(AppLanguage lang) => pick(lang, 'کیا تمام کاروبار ایک ہی قسم کے ہیں؟', 'Are all businesses the same category?');
  static String sameOrDifferentSub(AppLanguage lang) => pick(lang, 'ایک جیسی شاخیں ہیں یا مختلف دکانیں ہیں؟', 'Choose whether all shops share one category or have different types');
  static String sameCategoryTitle(AppLanguage lang) => pick(lang, 'سب ایک ہی کاروبار ہیں', 'Same Category for All');
  static String sameCategorySub(AppLanguage lang) => pick(lang, 'مثلاً تمام شاخیں چائے ہوٹل یا کریانہ ہیں', 'All branches operate in the same business category');
  static String differentCategoryTitle(AppLanguage lang) => pick(lang, 'مختلف کاروبار ہیں', 'Different Categories');
  static String differentCategorySub(AppLanguage lang) => pick(lang, 'ہر دکان کی اپنی الگ قسم اور نام ہوگا', 'Each business has its own category and workspace');
  static String shopCardHeader(AppLanguage lang, int index, int total) => pick(lang, 'کاروبار $index از $total', 'Business $index of $total');
  static String enterShopNameHint(AppLanguage lang, int index) => pick(lang, 'کاروبار #$index کا نام لکھیں', 'Enter Business #$index Name');
  static String chooseShopCategoryHint(AppLanguage lang) => pick(lang, 'کاروبار کی قسم منتخب کریں', 'Select Category');
  static String setupAllShopsBtn(AppLanguage lang, int count) => pick(lang, 'تمام $count کاروبار محفوظ کریں', 'Save All $count Businesses');
  static String shopCountPill(AppLanguage lang, int n) => pick(lang, '$n کاروبار', n == 1 ? '1 Shop' : '$n Shops');
  static String pickSharedCategoryTitle(AppLanguage lang) => pick(lang, 'تمام شاخوں کی مشترکہ قسم چنیں', 'Select Shared Category for All Shops');

  // All Shops Portfolio Switcher & General Karobar Workspace
  static String allShopsProfitBtn(AppLanguage lang) => pick(lang, 'تمام دکانوں کا نفع', 'All Shops Profit');
  static String openPortfolioProfit(AppLanguage lang) => pick(lang, 'تمام کاروبار کا کل نفع دیکھیں', 'View Combined Portfolio Profit');
  static String todayLiveSummary(AppLanguage lang) => pick(lang, 'آج کا براہِ راست حساب', 'Live Today Summary');
  static String dedicatedWorkspaceLabel(AppLanguage lang) => pick(lang, 'کاروبار کا مخصوص ڈیش بورڈ', 'Category Workspace');
  static String generalKarobarDesc(AppLanguage lang, String typeLabel) => pick(
        lang,
        'آپ اس وقت "$typeLabel" کے ڈیش بورڈ میں ہیں۔ یہاں آپ کسٹمر/سپلائر کھاتہ درج کر سکتے ہیں یا اوپر سے کسی بھی وقت دوسرا کاروبار کھول سکتے ہیں۔',
        'You are viewing the "$typeLabel" workspace. Track khata accounts below or switch businesses anytime to check profit.',
      );
  static String switchKarobarCta(AppLanguage lang) => pick(lang, 'دوسرا کاروبار کھولیں / نفع دیکھیں', 'Switch Shop / Check Profit');

  // 3-Way Production Reconciliation (§10.5)
  static String threeWayReconTitle(AppLanguage lang) => pick(lang, 'تین طرفہ چائے حساب', '3-Way Production Check');
  static String threeWayReconSub(AppLanguage lang) => pick(lang, 'دودھ، بل کپس اور کاؤنٹر گنتی کا موازنہ', 'Milk Yield vs Billed Cups vs Counter Tally');
  static String counterCupsInputLabel(AppLanguage lang) => pick(lang, 'چائے ماسٹر کاؤنٹر کپ گنتی', 'Tea Master Counter Cups');
  static String milkYieldCupsLabel(AppLanguage lang) => pick(lang, 'دودھ سے متوقع کپ', 'Milk Yield Cups');
  static String billedTeaCupsLabel(AppLanguage lang) => pick(lang, 'بل شدہ کپ', 'Billed Cups');
  static String unbilledShortageLabel(AppLanguage lang, int diff) => diff > 0
      ? pick(lang, 'غیر بل شدہ / فرق: $diff کپ', 'Unbilled / Gap: $diff cups')
      : pick(lang, 'حساب برابر (فرق: $diff)', 'Balanced (Diff: $diff)');
  static String reconMatchBadge(AppLanguage lang) => pick(lang, 'حساب مکمل درست', 'Reconciled');
  static String updateCounterTally(AppLanguage lang) => pick(lang, 'کاؤنٹر گنتی', 'Log Counter');

  // 360° Customer & Supplier Khata (§9 & §13)
  static String khataTitle(AppLanguage lang) => pick(lang, '360° کھاتہ (کسٹمر و سپلائر)', '360° Customer & Supplier Khata');
  static String customersTab(AppLanguage lang) => pick(lang, 'کسٹمر ادھار', 'Customers');
  static String suppliersTab(AppLanguage lang) => pick(lang, 'سپلائر کھاتہ', 'Suppliers');
  static String addContactBtn(AppLanguage lang) => pick(lang, 'نیا کھاتہ', 'New Account');
  static String contactNameLabel(AppLanguage lang) => pick(lang, 'نام', 'Name');
  static String contactPhoneLabel(AppLanguage lang) => pick(lang, 'فون نمبر', 'Phone');
  static String creditLimitLabel(AppLanguage lang) => pick(lang, 'ادھار کی حد (Rs.)', 'Credit Limit (Rs.)');
  static String addUdhaarBtn(AppLanguage lang) => pick(lang, 'ادھار (+)', 'Give Credit (+)');
  static String receivePaymentBtn(AppLanguage lang) => pick(lang, 'وصولی / ادائیگی (-)', 'Settle / Pay (-)');
  static String receivableLabel(AppLanguage lang) => pick(lang, 'لینا ہے', 'Receivable');
  static String payableLabel(AppLanguage lang) => pick(lang, 'دینا ہے', 'Payable');
  static String settledLabel(AppLanguage lang) => pick(lang, 'برابر', 'Settled');
  static String dormantRiskBadge(AppLanguage lang, int days) => pick(lang, '45+ دن خاموش ($days روز)', 'Dormant Risk (${days}d)');
  static String crossShopTotal(AppLanguage lang, double amt) => pick(
        lang,
        'تمام شاخوں میں کل بیلنس: Rs. ${amt.toStringAsFixed(0)}',
        'All-Shops Net Balance: Rs. ${amt.toStringAsFixed(0)}',
      );
  static String noContactsYet(AppLanguage lang) => pick(lang, 'ابھی کوئی کھاتہ موجود نہیں', 'No khata accounts recorded yet');
  static String logSupplierPurchaseBtn(AppLanguage lang) => pick(lang, 'ادھار مال (+)', 'Supplier Bill (+)');
  static String khataEntryAmountLabel(AppLanguage lang) => pick(lang, 'رقم (Rs.)', 'Amount (Rs.)');
  static String khataEntryNotesLabel(AppLanguage lang) => pick(lang, 'تفصیل / نوٹ', 'Notes');

  // Stock Material Price History (§5.5)
  static String priceHistoryBtn(AppLanguage lang) => pick(lang, 'قیمت تاریخچہ', 'Price History');
  static String priceHistoryTitle(AppLanguage lang) => pick(lang, 'خام مال قیمت تاریخچہ', 'Material Price History');
  static String noPriceHistory(AppLanguage lang) => pick(lang, 'ابھی قیمت تبدیلی کا ریکارڈ نہیں', 'No price history logged yet');
  static String priceDeltaArrow(double oldP, double newP) => 'Rs. ${oldP.toStringAsFixed(0)} -> Rs. ${newP.toStringAsFixed(0)}';

  // Setup Contact Copy & Unambiguous POS Counter Labels
  static String sameAsAboveContact(AppLanguage lang) => pick(
        lang,
        'اوپر والے کاروبار والا ہی فون اور پتہ استعمال کریں',
        'Same phone & address as Business #1 above',
      );
  static String copiedFromFirstShop(AppLanguage lang) => pick(
        lang,
        'پہلے کاروبار کا فون اور پتہ منسلک ہے',
        'Linked to Business #1 phone & address',
      );
  static String tapCardToBillHint(AppLanguage lang) => pick(
        lang,
        'کسٹمر بل میں شامل کرنے کے لیے کارڈ دبائیں',
        'Tap card below to add to customer bill',
      );
  static String manageMenuBtn(AppLanguage lang) => pick(lang, 'مینو میں نیا آئٹم', 'New Menu Item');
  static String emptyMenuCleanDesc(AppLanguage lang) => pick(
        lang,
        'اپنے کاروبار کے اصل ریٹس کے مطابق خود اپنا مینو تیار کریں',
        'Create your own custom menu items with your exact prices',
      );

  // Voice Input & Streamlined Menu Dialog
  static String speakHintLabel(AppLanguage lang) => pick(lang, 'بول کر لکھیں', 'Speak Name');
  static String speechUnavailableMsg(AppLanguage lang) => pick(
        lang,
        'اس ڈیوائس پر وائس ٹائپنگ دستیاب نہیں',
        'Voice typing is not available on this device',
      );
  static String itemNameSingleLabel(AppLanguage lang) => pick(lang, 'آئٹم کا نام *', 'Item Name *');
  static String singlePriceLabel(AppLanguage lang) => pick(lang, 'فروخت قیمت (Rs) *', 'Selling Price (PKR) *');
  static String outsourceToggleHint(AppLanguage lang) => pick(
        lang,
        'صرف تب آن کریں جب آپ باہر سے تندوری روٹی یا آئٹم منگواتے ہوں',
        'Turn ON only if you fetch roti/items from an external vendor',
      );

  // Chai Drawer & Structured Order Management (Add Menu / New Order / Existing Order Items & Status)
  static String drawerAddNewMenu(AppLanguage lang) => pick(lang, 'نیا مینو شامل کریں', 'Add New Menu');
  static String drawerAddNewMenuSub(AppLanguage lang) => pick(
        lang,
        'چائے، ناشتہ یا نیا آئٹم مینو میں ڈالیں',
        'Add tea, breakfast, or counter items to menu',
      );
  static String drawerAddNewOrder(AppLanguage lang) => pick(lang, 'نیا آرڈر بنائیں', 'Add New Order');
  static String drawerAddNewOrderSub(AppLanguage lang) => pick(
        lang,
        'کسٹمر کا نیا بل یا ٹیبل آرڈر شروع کریں',
        'Start a fresh customer or table order',
      );
  static String drawerOrdersList(AppLanguage lang) => pick(lang, 'تمام آرڈرز اور اسٹیٹس', 'Orders & Status');
  static String addingToExistingOrder(AppLanguage lang, String label) => pick(
        lang,
        'پرانے آرڈر میں آئٹم شامل کریں: $label',
        'Adding items to Order: $label',
      );
  static String addToThisOrderBtn(AppLanguage lang) => pick(lang, 'آرڈر میں شامل کریں', 'Add to Order');
  static String addNewItemToOrderBtn(AppLanguage lang) => pick(lang, 'نیا آئٹم شامل کریں', 'Add New Item');
  static String orderStatusLabel(AppLanguage lang) => pick(lang, 'اسٹیٹس', 'Status');
  static String statusOpenLabel(AppLanguage lang) => pick(lang, 'جاری / اوپن', 'Open / Active');
  static String statusPaidCashLabel(AppLanguage lang) => pick(lang, 'کیش وصول', 'Paid (Cash)');
  static String statusPaidDigitalLabel(AppLanguage lang) => pick(lang, 'آن لائن / QR', 'Paid (Digital)');
  static String statusUdhaarLabel(AppLanguage lang) => pick(lang, 'ادھار / باقی', 'Udhaar (Unpaid)');
  static String orderModeNewLabel(AppLanguage lang) => pick(
        lang,
        'نیا آرڈر: نیچے کارڈ دبا کر آئٹم شامل کریں',
        'New Order: Tap items below to add to bill',
      );

  // Separate Menu Management Page, Dedicated New Order Page, and Dine-In Table / Takeaway Identity
  static String menuListPageTitle(AppLanguage lang) => pick(lang, 'مینو لسٹ اور آئٹمز', 'Menu Items');
  static String newOrderPageTitle(AppLanguage lang) => pick(lang, 'نیا آرڈر بنائیں', 'Create New Order');
  static String addItemsPageTitle(AppLanguage lang) => pick(lang, 'آرڈر میں آئٹم شامل کریں', 'Add Items to Order');
  static String orderIdentitySectionLabel(AppLanguage lang) => pick(lang, 'آرڈر کی شناخت (ٹیبل یا ٹیک اوے)', 'Order Identity (Table or Takeaway)');
  static String orderTypeDineIn(AppLanguage lang) => pick(lang, 'ٹیبل / بیٹھنا', 'Dine-In (Table)');
  static String orderTypeTakeaway(AppLanguage lang) => pick(lang, 'ٹیک اوے / پارسل', 'Takeaway');
  static String tableNumberLabel(AppLanguage lang) => pick(lang, 'ٹیبل / چارپائی نمبر', 'Table / Seating #');
  static String tableNumberHint(AppLanguage lang) => pick(lang, 'مثال: ٹیبل 4', 'e.g. Table 4');
  static String takeawayCustomerLabel(AppLanguage lang) => pick(lang, 'کسٹمر کا نام (اختیاری)', 'Customer Name (Optional)');
  static String takeawayCustomerHint(AppLanguage lang) => pick(lang, 'مثال: بلال / واک ان', 'e.g. Bilal / Walk-in');
  static String editIdentityBtn(AppLanguage lang) => pick(lang, 'ٹیبل / ٹیک اوے بدلیں', 'Edit Identity');
  static String editIdentityTitle(AppLanguage lang) => pick(lang, 'آرڈر شناخت تبدیل کریں', 'Update Order Identity');
  static String identityUpdatedMsg(AppLanguage lang) => pick(lang, 'آرڈر کی شناخت اپ ڈیٹ ہو گئی', 'Order identity updated');
  static String emptyOrdersGuide(AppLanguage lang) => pick(
        lang,
        'اوپر بائیں مینو (☰) سے نیا آرڈر بنائیں یا مینو شامل کریں',
        'Open the top-left Menu Drawer to Add Menu or Create an Order',
      );
  static String emptyMenuOrderHint(AppLanguage lang) => pick(
        lang,
        'ابھی کوئی مینو آئٹم نہیں بنا۔ پہلے ڈراور سے "نیا مینو شامل کریں" کھولیں۔',
        'No menu items yet. Open "Add New Menu" from the Drawer first.',
      );
  static String createMenuItemEmptyHint(AppLanguage lang) => pick(
        lang,
        'نیچے (+) بٹن دبا کر اپنا مینو تیار کریں',
        'Tap the + button below to add items to your shop menu',
      );
  static String orderFilterAll(AppLanguage lang) => pick(lang, 'سب آرڈرز', 'All Orders');
  static String orderFilterOpen(AppLanguage lang) => pick(lang, 'جاری آرڈرز', 'Open');
  static String orderFilterTakeaway(AppLanguage lang) => pick(lang, 'ٹیک اوے', 'Takeaway');
  static String orderFilterTable(AppLanguage lang) => pick(lang, 'ٹیبل', 'Tables');

  // Table ID Limit, Total Tables First-Time Setup, Reservation Lock, Update Order Dialog & Takeaway Mark Paid
  static String tableIdFormatHint(AppLanguage lang, int? maxTables) => pick(
        lang,
        maxTables != null ? 'صرف نمبر لکھیں: 1 سے $maxTables' : 'صرف نمبر لکھیں: 1، 2، 3... (زیادہ سے زیادہ 3 ہندسے)',
        maxTables != null ? 'Digits only: 1 to $maxTables' : 'Digits only: 1, 2, 3... (max 3 digits)',
      );
  static String invalidTableIdMsg(AppLanguage lang) => pick(
        lang,
        'ٹیبل نمبر میں صرف ہندسے (1، 2، 3...) لکھیں، حروف نہیں (زیادہ سے زیادہ 3 ہندسے)',
        'Table ID allows digits only (1, 2, 3...), no letters, max 3 digits',
      );
  static String tableExceedsTotalMsg(AppLanguage lang, int maxTables) => pick(
        lang,
        'کل ٹیبلز کی تعداد $maxTables ہے! براہ کرم 1 سے $maxTables کے درمیان نمبر لکھیں۔',
        'Total tables limit is $maxTables! Enter Table 1 to $maxTables.',
      );
  static String setTotalTablesFirstMsg(AppLanguage lang) => pick(
        lang,
        'پہلے کاروبار کے کل ٹیبلز کی تعداد درج کریں',
        'Please enter total tables for this shop first',
      );
  static String totalTablesSetupTitle(AppLanguage lang) => pick(
        lang,
        'اس دکان میں کل کتنے ٹیبلز ہیں؟',
        'How many Total Tables in this shop?',
      );
  static String totalTablesSetupDesc(AppLanguage lang) => pick(
        lang,
        'پہلی بار کل ٹیبلز کی تعداد لکھیں (مثلاً 15 یا 30) تاکہ غلط ٹیبل نمبر نہ لگے',
        'Set your shop total table count once (e.g. 30) so invalid table numbers cannot be entered',
      );
  static String totalTablesLabel(AppLanguage lang) => pick(lang, 'کل ٹیبلز کی تعداد *', 'Total Tables *');
  static String totalTablesHint(AppLanguage lang) => pick(lang, 'مثلاً: 30', 'e.g. 30');
  static String saveTablesBtn(AppLanguage lang) => pick(lang, 'ٹیبلز محفوظ کریں', 'Save Tables');
  static String totalTablesSavedMsg(AppLanguage lang, int count) => pick(
        lang,
        'کل $count ٹیبلز محفوظ ہو گئے',
        'Total tables set to $count',
      );
  static String totalTablesRangeError(AppLanguage lang) => pick(
        lang,
        'کل ٹیبلز کی تعداد 1 سے 999 کے درمیان درج کریں',
        'Enter total tables between 1 and 999',
      );
  static String drawerTotalTables(AppLanguage lang) => pick(lang, 'کل ٹیبلز سیٹنگ', 'Total Tables');
  static String tableReservedMsg(AppLanguage lang, String tableLabel) => pick(
        lang,
        '$tableLabel پہلے سے بک (Reserve) ہے! نیا آرڈر بنانے سے پہلے پرانا آرڈر مکمل کریں۔',
        '$tableLabel is currently Reserved! Mark its active order Paid first.',
      );
  static String updateOrderBtn(AppLanguage lang) => pick(lang, 'آرڈر اپ ڈیٹ', 'Update Order');
  static String updateOrderTitle(AppLanguage lang) => pick(lang, 'آرڈر آئٹمز اپ ڈیٹ کریں', 'Update Order Items');
  static String currentOrderItemsLabel(AppLanguage lang) => pick(lang, 'موجودہ آرڈر آئٹمز', 'Current Order Items');
  static String addFromMenuLabel(AppLanguage lang) => pick(lang, 'مینو سے مزید آئٹم شامل کریں', 'Add Item from Menu');
  static String orderUpdatedMsg(AppLanguage lang) => pick(lang, 'آرڈر کے آئٹمز اپ ڈیٹ ہو گئے', 'Order items updated');
  static String totalLabel(AppLanguage lang) => pick(lang, 'کل بل', 'Total Bill');
  static String keepOneItemMsg(AppLanguage lang) => pick(lang, 'آرڈر میں کم از کم ایک آئٹم ہونا ضروری ہے', 'Order must keep at least 1 item');
  static String saveOpenOrderBtn(AppLanguage lang) => pick(lang, 'اوپن آرڈر محفوظ کریں', 'Save Open Order');
  static String placeOrderBtn(AppLanguage lang) => pick(lang, 'آرڈر محفوظ کریں', 'Place Order');
  static String orderCreatedPendingMsg(AppLanguage lang, String identity) => pick(
        lang,
        '$identity کا آرڈر درج ہو گیا',
        'Order placed for $identity',
      );
  static String settleOrderDialogTitle(AppLanguage lang) => pick(lang, 'آرڈر کی ادائیگی منتخب کریں', 'Settle Order Payment');
  static String markPaidBtn(AppLanguage lang) => pick(lang, 'ادائیگی مکمل (Paid)', 'Mark Paid');
  static String takeawayPaymentNote(AppLanguage lang) => pick(
        lang,
        'آرڈر درج کرنے کے بعد لسٹ سے کیش، آن لائن QR یا ادھار اسٹیٹس منتخب کریں',
        'Select Cash, Digital QR, or Udhaar from Orders List after placing order',
      );
  static String udhaarCustomerDialogTitle(AppLanguage lang) => pick(
        lang,
        'ادھار کسٹمر کی تفصیل',
        'Udhaar Customer Details',
      );
  static String udhaarCustomerPhoneLabel(AppLanguage lang) => pick(lang, 'فون نمبر *', 'Phone Number *');
  static String udhaarCustomerPhoneHint(AppLanguage lang) => pick(lang, 'مثلاً: 03001234567', 'e.g. 03001234567');
  static String udhaarCustomerAddressLabel(AppLanguage lang) => pick(lang, 'پتہ (اختیاری)', 'Address (Optional)');
  static String udhaarCustomerAddressHint(AppLanguage lang) => pick(lang, 'مثال: دکان نمبر 4 / مین بازار', 'e.g. Shop #4 / Street name');
  static String udhaarSavedWithCustomerMsg(AppLanguage lang, String name, String phone) => pick(
        lang,
        'ادھار محفوظ ہو گیا: $name ($phone)',
        'Saved to Udhaar: $name ($phone)',
      );

  // Order Date/Time Formatting, Udhaar Tracker, 20-Day Overdue Alert, Partial Pay & Add More Udhaar
  static String formatOrderDateTime(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final day = dt.day.toString().padLeft(2, '0');
    final mon = months[dt.month - 1];
    final hour12 = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$day $mon ${dt.year} • $hour12:$min $ampm';
  }

  static String drawerUdhaarList(AppLanguage lang) => pick(lang, 'ادھار لسٹ / بقایا', 'Udhaar List');
  static String udhaarListPageTitle(AppLanguage lang) => pick(lang, 'ادھار کسٹمر لسٹ', 'Udhaar Customers');
  static String overdue20DaysBadge(AppLanguage lang, int days) => pick(
        lang,
        '20+ دن گزر گئے ($days روز) — ادائیگی لیں!',
        'OVERDUE ($days d) — 20+ Days Pay Due!',
      );
  static String payPartialUdhaarBtn(AppLanguage lang) => pick(lang, 'رقم وصول / ادائیگی', 'Pay Due');
  static String payPartialTitle(AppLanguage lang) => pick(lang, 'ادھار رقم وصول کریں', 'Receive Due Payment');
  static String addMoreUdhaarBtn(AppLanguage lang) => pick(lang, 'مزید ادھار', '+ Add Udhaar');
  static String addMoreUdhaarTitle(AppLanguage lang) => pick(lang, 'مزید ادھار شامل کریں', 'Add More to Udhaar');
  static String dueAmountExceededMsg(AppLanguage lang, double maxDue) => pick(
        lang,
        'رقم کل بقایا Rs. ${maxDue.toStringAsFixed(0)} سے زیادہ نہیں ہو سکتی',
        'Amount cannot exceed due Rs. ${maxDue.toStringAsFixed(0)}',
      );
  static String udhaarDueRecordedMsg(AppLanguage lang, double paid) => pick(
        lang,
        'Rs. ${paid.toStringAsFixed(0)} وصول ہو گئے',
        'Payment of Rs. ${paid.toStringAsFixed(0)} recorded',
      );
  static String udhaarAddedMoreMsg(AppLanguage lang, double added) => pick(
        lang,
        'Rs. ${added.toStringAsFixed(0)} مزید ادھار شامل ہو گئے',
        'Added Rs. ${added.toStringAsFixed(0)} more to Udhaar',
      );
  static String noUdhaarCustomers(AppLanguage lang) => pick(lang, 'ابھی کوئی ادھار کسٹمر نہیں', 'No Udhaar accounts yet');
  static String remainingDueLabel(AppLanguage lang) => pick(lang, 'کل بقایا', 'Due Balance');
  static String paymentModeLabel(AppLanguage lang) => pick(lang, 'ادائیگی کا طریقہ', 'Payment Method');

  // Generic External/Outsourced Menu Toggle (no Roti hardcoding) & 360° Customer/Supplier Detail + 8-Month Archive
  static String externalSourceToggleTitle(AppLanguage lang) => pick(
        lang,
        'باہر سپلائر کا آئٹم؟ (اختیاری)',
        'External Supplier Item? (Optional)',
      );
  static String externalSourceToggleHint(AppLanguage lang) => pick(
        lang,
        'آن کریں اگر یہ آئٹم آپ کسی باہر سپلائر سے منگواتے ہیں',
        'Enable if you purchase this menu item from an external supplier',
      );
  static String externalVendorNameHint(AppLanguage lang) => pick(
        lang,
        'مثلاً: بلال بیکری / احمد ٹریڈرز',
        'e.g. Bilal Bakery / Ahmad Traders',
      );
  static String viewHistoryBtn(AppLanguage lang) => pick(lang, 'تفصیل و تاریخچہ', 'Details & History');
  static String contactHistoryTitle(AppLanguage lang) => pick(lang, 'مکمل کھاتہ و آئٹمز تاریخچہ', 'Customer / Supplier History');
  static String noTransactionsHistoryYet(AppLanguage lang) => pick(lang, 'ابھی کوئی آئٹم یا نوٹ درج نہیں ہوا', 'No items, bills, or notes recorded yet');
  static String txTypeSupplierBill(AppLanguage lang) => pick(lang, 'سپلائر سے مال لیا', 'Taken from Supplier');
  static String txTypeSupplierPay(AppLanguage lang) => pick(lang, 'سپلائر ادائیگی', 'Paid to Supplier');
  static String txTypeCustomerDebit(AppLanguage lang) => pick(lang, 'ادھار / سامان دیا', 'Udhaar / Given');
  static String txTypeCustomerCredit(AppLanguage lang) => pick(lang, 'ادائیگی وصول', 'Payment Received');
  static String eightMonthsArchiveTitle(AppLanguage lang) => pick(lang, '8 ماہ سے پرانا ریکارڈ', '8+ Months Old History');
  static String eightMonthsArchiveDesc(AppLanguage lang, int oldCount) => pick(
        lang,
        'آخری 2 ماہ کا ریکارڈ اور موجودہ بیلنس محفوظ رکھتے ہوئے پرانی $oldCount انٹریاں صاف کریں',
        'Delete $oldCount older records while preserving the last 2 months and current balance',
      );
  static String clearOldRecordsKeep2MonthsBtn(AppLanguage lang) => pick(
        lang,
        'پرانا ریکارڈ صاف کریں (آخری 2 ماہ محفوظ)',
        'Clear Old (Keep Last 2 Months)',
      );
  static String confirmPruneTitle(AppLanguage lang) => pick(lang, 'پرانا ریکارڈ صاف کریں؟', 'Clear Older History?');
  static String prunedRecordsSuccessMsg(AppLanguage lang, int removed) => pick(
        lang,
        '$removed پرانے ریکارڈ صاف ہو گئے (آخری 2 ماہ محفوظ ہیں)',
        'Cleared $removed old entries (last 2 months preserved)',
      );
  static String loggedAtLabel(AppLanguage lang, String dt) => pick(lang, 'تاریخ و وقت: $dt', 'Logged at: $dt');

  // Strict Pakistan 11-digit Phone Validation, Udhaar List Filters & 360 Khata Edit/Update
  static final RegExp pakistanPhoneRegex = RegExp(r'^03[0-9]{9}$');

  /// Normalizes pasted `+923001234567`, `923001234567`, or `0300-1234567` into 11 digits (`03XXXXXXXXX`).
  static String normalizePakistanPhone(String raw) {
    String digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('923') && digits.length >= 12) {
      digits = '0${digits.substring(2)}';
    }
    if (digits.length > 11) {
      digits = digits.substring(0, 11);
    }
    return digits;
  }

  /// Displays 11-digit mobile cleanly formatted as `03XX-XXXXXXX`.
  static String formatPakistanPhoneDisplay(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final normalized = normalizePakistanPhone(raw);
    if (normalized.length == 11) {
      return '${normalized.substring(0, 4)}-${normalized.substring(4)}';
    }
    return raw.trim();
  }

  static bool isValidPakistanPhone(String raw) {
    final normalized = raw.replaceAll(RegExp(r'[\s\-]'), '').trim();
    return pakistanPhoneRegex.hasMatch(normalized);
  }

  static String pakistanPhoneFormatHelper(AppLanguage lang) => pick(
        lang,
        'فارمیٹ: 03XX-XXXXXXX (03 سے شروع 11 ہندسے)',
        'Format: 03XX-XXXXXXX (11 digits starting with 03)',
      );

  static String invalidPakistanPhoneMsg(AppLanguage lang) => pick(
        lang,
        'صحیح 11 ہندسوں کا پاکستانی موبائل نمبر لکھیں (مثلاً 03001234567)',
        'Enter exact 11-digit Pakistan mobile number (e.g. 03001234567)',
      );
  static String udhaarFilterPending(AppLanguage lang) => pick(lang, 'وصول باقی (Due)', 'Due Only');
  static String udhaarFilterSettled(AppLanguage lang) => pick(lang, 'مکمل / کلیئر', 'Settled');
  static String udhaarFilterAll(AppLanguage lang) => pick(lang, 'سب کسٹمرز', 'All');
  static String searchCustomerHint(AppLanguage lang) => pick(
        lang,
        'نام یا 11 ہندسوں کا نمبر تلاش کریں...',
        'Search name or 11-digit phone...',
      );
  static String dueCustomersCount(AppLanguage lang, int count) => pick(
        lang,
        '$count کسٹمرز سے وصولی باقی',
        'Due from $count customers',
      );
  static String noPendingUdhaarMsg(AppLanguage lang) => pick(
        lang,
        'اس وقت کسی کسٹمر کے ذمے بقایا رقم باقی نہیں!',
        'All clear — no customers currently owe Udhaar!',
      );
  static String clearBalanceLabel(AppLanguage lang) => pick(lang, 'بیلنس برابر', 'Clear Balance');
  static String openingAmountOptionalLabel(AppLanguage lang) => pick(
        lang,
        'ابتدائی رقم / سامان بل (اختیاری)',
        'Opening Amount / Bill (Optional)',
      );
  static String editEntryTitle(AppLanguage lang) => pick(lang, 'انٹری و نوٹ تبدیل کریں', 'Update Entry & Notes');
  static String entryUpdatedMsg(AppLanguage lang) => pick(lang, 'کھاتہ انٹری اپ ڈیٹ ہو گئی', 'Entry updated');
  static String entryDeletedMsg(AppLanguage lang) => pick(lang, 'انٹری حذف ہو گئی', 'Entry deleted');

  // Monthly Statement, WhatsApp Share & Optional Advanced Recipe Tools (§3.3, §10.2, §15.6, §15.8)
  static String monthlyStatementBtn(AppLanguage lang) => pick(lang, 'ماہانہ اسٹیٹمنٹ', 'Monthly Statement');
  static String monthlyStatementTitle(AppLanguage lang) =>
      pick(lang, 'ماہانہ کھاتہ اسٹیٹمنٹ', 'Monthly Statement');
  static String whatsappReminderBtn(AppLanguage lang) => pick(lang, 'واٹس ایپ یاددہانی', 'WhatsApp Reminder');
  static String sendWhatsappBtn(AppLanguage lang) => pick(lang, 'واٹس ایپ پر بھیجیں', 'Send on WhatsApp');
  static String shareTextBtn(AppLanguage lang) => pick(lang, 'شیئر کریں', 'Share');
  static String copyTextBtn(AppLanguage lang) => pick(lang, 'کاپی کریں', 'Copy');
  static String copiedToClipboardMsg(AppLanguage lang) =>
      pick(lang, 'تحریر کاپی ہو گئی (پیسٹ کر کے بھیج سکتے ہیں)', 'Copied to clipboard — ready to paste/send');
  static String selectMonthLabel(AppLanguage lang) => pick(lang, 'مہینہ منتخب کریں', 'Select Month');
  static String statementOpeningLabel(AppLanguage lang) => pick(lang, 'پچھلا بیلنس', 'Previous Balance');
  static String statementBilledLabel(AppLanguage lang) => pick(lang, 'اس ماہ کا بل / ادھار', 'This Month Billed');
  static String statementPaidLabel(AppLanguage lang) => pick(lang, 'اس ماہ وصول / ادا', 'This Month Paid');
  static String statementClosingLabel(AppLanguage lang) => pick(lang, 'کل بقایا بیلنس', 'Net Balance Due');
  static String noEntriesInMonthMsg(AppLanguage lang) =>
      pick(lang, 'اس مہینے میں کوئی انٹری موجود نہیں', 'No transactions recorded in this month');

  static String drawerAdvancedRecipe(AppLanguage lang) =>
      pick(lang, 'ایڈوانس ریسیپی سیٹنگز', 'Advanced Recipe Tools');
  static String drawerAdvancedRecipeSub(AppLanguage lang) =>
      pick(lang, 'کپ سائز، پتی، چینی اور پتیلہ پیمانہ', 'Optional cup ml, patti grams & pateela size');
  static String advancedRecipeTitle(AppLanguage lang) =>
      pick(lang, 'اختیاری ریسیپی سیٹنگز (چائے)', 'Optional Tea Recipe Tools');
  static String advancedRecipeDesc(AppLanguage lang) => pick(
        lang,
        'عام استعمال میں تبدیلی ضروری نہیں۔ صرف بڑے ہوٹل یا حسبِ منشا پیمانے کے لیے:',
        'Optional for custom hotels. Daily milk tracking stays zero-math by default:',
      );
  static String milkMlPerCupLabel(AppLanguage lang) => pick(lang, 'دودھ فی کپ (ml)', 'Milk per Cup (ml)');
  static String pattiGramsPerCupLabel(AppLanguage lang) => pick(lang, 'چائے پتی فی کپ (گرام)', 'Tea Patti / Cup (g)');
  static String sugarGramsPerCupLabel(AppLanguage lang) => pick(lang, 'چینی فی کپ (گرام)', 'Sugar / Cup (g)');
  static String pateelaCupsBatchLabel(AppLanguage lang) =>
      pick(lang, 'پتیلہ بیچ سائز (کپ)', 'Pateela Batch (Cups)');
  static String resetDefaultsBtn(AppLanguage lang) => pick(lang, 'ڈیفالٹ بحال کریں', 'Reset Defaults');
  static String recipeSavedMsg(AppLanguage lang) => pick(lang, 'ریسیپی سیٹنگز محفوظ ہو گئیں', 'Recipe settings saved');
  static String milkLeftExceedsInMsg(AppLanguage lang) => pick(
        lang,
        'بچا ہوا دودھ صبح آئے دودھ سے زیادہ نہیں ہو سکتا',
        'Leftover milk cannot exceed morning milk received',
      );

  // Urdu Keypad, Customer 360 List-First + Mark Settled, Auto Milk Spoilage & Daily Kitchen Ingredients
  static String urduKeyboardTitle(AppLanguage lang) => pick(lang, 'اردو کی بورڈ (لکھنے کے لیے دبائیں)', 'Urdu Keypad (Tap Letters)');
  static String dailyIngredientsTitle(AppLanguage lang) => pick(lang, 'دیگر کچن سامان حساب (پراٹھا و چائے)', 'Daily Kitchen Ingredients (Atta, Oil, Patti)');
  static String dailyIngredientsSub(AppLanguage lang) => pick(
        lang,
        'آٹا، آئل/گھی، پتی اور چینی کا صبح و شام استعمال اور خرچہ خودکار نکالیں',
        'Calculate daily Atta, Oil/Ghee, Patti & Sugar consumption & cost',
      );
  static String addIngredientBtn(AppLanguage lang) => pick(lang, 'سامان شامل کریں', 'Add Ingredient');
  static String ingredientBroughtBtn(AppLanguage lang) => pick(lang, 'صبح خرید / آمد', 'Brought In');
  static String ingredientLeftoverBtn(AppLanguage lang) => pick(lang, 'شام بچا ہوا', 'Evening Left');
  static String ingredientConsumedLabel(AppLanguage lang, double qty, String unit, double cost) => pick(
        lang,
        'آج استعمال: ${qty.toStringAsFixed(1)} $unit • لاگت: Rs. ${cost.toStringAsFixed(0)}',
        'Used: ${qty.toStringAsFixed(1)} $unit • Cost: Rs. ${cost.toStringAsFixed(0)}',
      );
  static String ingredientNoItemsYet(AppLanguage lang) => pick(
        lang,
        'آٹا، آئل/گھی، پتی یا چینی شامل کریں تاکہ پراٹھا و چائے کی لاگت نکل سکے',
        'Add Atta, Oil/Ghee, Patti or Sugar to calculate daily Paratha & Tea cost',
      );
  static String ingredientQuickPresetsLabel(AppLanguage lang) => pick(lang, 'فوری منتخب کریں:', 'Quick Select:');
  static String parathaAttaPreset(AppLanguage lang) => pick(lang, 'آٹا (پراٹھا)', 'Atta (Flour)');
  static String parathaOilPreset(AppLanguage lang) => pick(lang, 'کوکنگ آئل / گھی', 'Cooking Oil / Ghee');
  static String teaPattiPreset(AppLanguage lang) => pick(lang, 'چائے کی پتی', 'Tea Leaves');
  static String sugarPreset(AppLanguage lang) => pick(lang, 'چینی', 'Sugar');
  static String totalPurchaseCostLabel(AppLanguage lang) => pick(lang, 'کل خریداری قیمت (Rs) *', 'Total Price Paid (PKR) *');
  static String autoCalculatedLossLabel(AppLanguage lang, double rate, double loss) => pick(
        lang,
        'خودکار حساب (ریٹ Rs. ${rate.toStringAsFixed(0)}/L): نقصان = Rs. ${loss.toStringAsFixed(0)}',
        'Auto Loss (@ Rs. ${rate.toStringAsFixed(0)}/L): Rs. ${loss.toStringAsFixed(0)}',
      );
  static String autoRatePerLitreLabel(AppLanguage lang, double rate) => pick(
        lang,
        'ریٹ: Rs. ${rate.toStringAsFixed(0)} / لیٹر',
        'Rate: Rs. ${rate.toStringAsFixed(0)} / L',
      );
  static String productionCheckToggle(AppLanguage lang) => pick(lang, 'کپ پیداوار و چوری چیک', 'Cup Yield & Theft Check');

  static String addCreditOrBillBtn(AppLanguage lang) => pick(lang, 'ادھار / بل', 'Credit / Bill');
  static String markEntrySettledBtn(AppLanguage lang) => pick(lang, 'کلیئر / وصولی', 'Mark Settled');
  static String settleFullBalanceBtn(AppLanguage lang) => pick(lang, 'مکمل کلیئر کریں', 'Settle Full Balance');
  static String entrySettledMsg(AppLanguage lang, double amount) => pick(
        lang,
        'Rs. ${amount.toStringAsFixed(0)} کلیئر / وصول کر لیے گئے',
        'Settled Rs. ${amount.toStringAsFixed(0)} successfully',
      );
  static String editContactBtn(AppLanguage lang) => pick(lang, 'نام و نمبر اپ ڈیٹ', 'Update Contact');
  static String contactUpdatedMsg(AppLanguage lang) => pick(lang, 'تفصیلات اپ ڈیٹ ہو گئیں', 'Contact updated');

  // Dynamic Ingredient Categories & Expense Totals
  static String addCategoryBtn(AppLanguage lang) => pick(lang, '+ نئی کیٹیگری', '+ Add Category');
  static String newCategoryTitle(AppLanguage lang) => pick(lang, 'نئی سامان کیٹیگری شامل کریں', 'Add Ingredient Category');
  static String categoryNameHint(AppLanguage lang) => pick(
        lang,
        'مثلاً پراٹھا سامان، آملیٹ، پکوڑے',
        'e.g., Paratha Items, Omelette, Snacks',
      );
  static String catAllIngredients(AppLanguage lang) => pick(lang, 'تمام کیٹیگریاں', 'All');
  static String catParathaDefault(AppLanguage lang) => pick(lang, 'پراٹھا (آٹا و آئل)', 'Paratha (Atta & Oil)');
  static String catTeaDefault(AppLanguage lang) => pick(lang, 'چائے سامان', 'Tea & Sugar');
  static String catKitchenDefault(AppLanguage lang) => pick(lang, 'سالن و کچن', 'Kitchen & Salan');
  static String categoryExpenseTotalLabel(AppLanguage lang, double amt) => pick(
        lang,
        'کیٹیگری خرچہ: Rs. ${amt.toStringAsFixed(0)}',
        'Category Expense: Rs. ${amt.toStringAsFixed(0)}',
      );
  static String logConsumedExpenseCheckbox(AppLanguage lang) => pick(
        lang,
        'استعمال شدہ قیمت آج کے خرچے میں شامل کریں',
        'Add consumed cost to Today\'s Expenses',
      );

  // In-Place Udhaar History Actions & Milk-Style Daily Ingredients
  static String addNewRecordBtn(AppLanguage lang) => pick(lang, 'نیا ریکارڈ شامل کریں', 'Add Record');
  static String newUdhaarBtn(AppLanguage lang) => pick(lang, '+ نیا ادھار', '+ New Udhaar');
  static String entryStatusChoiceLabel(AppLanguage lang) => pick(lang, 'ریکارڈ کی نوعیت منتخب کریں', 'Record Payment Type');
  static String entryStatusSettledOption(AppLanguage lang) => pick(lang, 'کلیئر / نقد ادا', 'Paid / Settled');
  static String entryStatusUdhaarOption(AppLanguage lang) => pick(lang, 'ادھار / باقی', 'Udhaar (Credit)');
  static String increaseUdhaarBtn(AppLanguage lang) => pick(lang, '+ بڑھائیں', '+ Increase');
  static String decreaseUdhaarBtn(AppLanguage lang) => pick(lang, '- کم کریں', '- Decrease');
  static String completelySettledLabel(AppLanguage lang) => pick(lang, 'مکمل کلیئر شدہ', 'Completely Settled');
  static String increaseUdhaarTitle(AppLanguage lang) => pick(lang, 'ادھار رقم بڑھائیں', 'Increase Udhaar Amount');
  static String decreaseUdhaarTitle(AppLanguage lang) => pick(lang, 'ادھار رقم کم کریں / وصولی', 'Decrease / Partial Payment');
  static String udhaarAdjustedMsg(AppLanguage lang, double amt) => pick(
        lang,
        'ریکارڈ اپ ڈیٹ ہو کر Rs. ${amt.toStringAsFixed(0)} ہو گیا',
        'Record updated to Rs. ${amt.toStringAsFixed(0)}',
      );
  static String txTypeSettledDebit(AppLanguage lang) => pick(lang, 'مکمل کلیئر (ادا شدہ)', 'Settled / Paid');
  static String txTypeSettledBill(AppLanguage lang) => pick(lang, 'سپلائر بل کلیئر', 'Supplier Bill Settled');

  static String ingBroughtLabel(AppLanguage lang) => pick(lang, 'صبح آمد', 'Brought In');
  static String ingLeftLabel(AppLanguage lang) => pick(lang, 'شام بچا', 'Evening Left');
  static String ingConsumedLabelShort(AppLanguage lang) => pick(lang, 'آج استعمال', 'Used Today');
  static String ingSpoilageBtn(AppLanguage lang) => pick(lang, 'سامان ضائع / خراب', 'Log Spoiled Qty');
  static String ingSpoilageTitle(AppLanguage lang) => pick(lang, 'ضائع / خراب سامان درج کریں', 'Record Spoiled / Damaged Qty');
  static String ingSpoilageQtyLabel(AppLanguage lang, String unit) => pick(lang, 'ضائع شدہ مقدار ($unit) *', 'Spoiled Quantity ($unit) *');
  static String ingAutoLossLabel(AppLanguage lang, double rate, String unit, double loss) => pick(
        lang,
        'خودکار حساب (ریٹ Rs. ${rate.toStringAsFixed(0)}/$unit): نقصان = Rs. ${loss.toStringAsFixed(0)}',
        'Auto Loss (@ Rs. ${rate.toStringAsFixed(0)}/$unit): Rs. ${loss.toStringAsFixed(0)}',
      );
  static String ingCategorySummaryTitle(AppLanguage lang) => pick(lang, 'کل کیٹیگری حساب (صبح آمد بمقابلہ استعمال)', 'Category Daily Summary (In vs Used)');

  // ==========================================
  // PANSARI & GROCERY STORE MODULE
  // ==========================================
  static String pansariTabPos(AppLanguage lang) => pick(lang, 'کاؤنٹر POS', 'Counter POS');
  static String pansariTabStockVan(AppLanguage lang) => pick(lang, 'اسٹاک و وین', 'Van & Deals');
  static String pansariTabKhata(AppLanguage lang) => pick(lang, 'سودا کھاتہ', 'Sauda Khata');
  static String pansariTabAudit(AppLanguage lang) => pick(lang, 'منڈی و آڈٹ', 'Buy & Audit');

  static String pansariLoadStarterBtn(AppLanguage lang) =>
      pick(lang, 'پاکستانی اسٹارٹر کیٹلاگ لوڈ کریں', 'Load Pakistani Starter Catalog');
  static String pansariStarterLoadedMsg(AppLanguage lang) =>
      pick(lang, 'اسٹارٹر کیٹلاگ لوڈ ہو گیا', 'Pakistani starter catalog loaded');
  static String pansariSpeedDialTitle(AppLanguage lang) =>
      pick(lang, 'تیز رفتار آئٹمز (1 ٹیپ)', 'Speed-Dial (1-Tap)');
  static String pansariSachetBarTitle(AppLanguage lang) =>
      pick(lang, 'ساشے و لٹکن پٹی', 'Sachet Fast Bar');
  static String pansariActiveBillTitle(AppLanguage lang) =>
      pick(lang, 'موجودہ بل', 'Active Bill');
  static String pansariEmptyCartHint(AppLanguage lang) =>
      pick(lang, 'اوپر سے آئٹم یا بنڈل منتخب کریں', 'Tap any item, sachet or bundle to bill');
  static String pansariTotalPayable(AppLanguage lang) =>
      pick(lang, 'کل بل:', 'Total:');
  static String pansariCashGivenLabel(AppLanguage lang) =>
      pick(lang, 'گاہک نے دیے (Rs)', 'Cash Given (Rs)');
  static String pansariBaqayaLabel(AppLanguage lang, double amt) =>
      pick(lang, 'بقایا واپس (Baqaya): Rs. ${amt.toStringAsFixed(0)}', 'Change (Baqaya): Rs. ${amt.toStringAsFixed(0)}');
  static String pansariModeRs(AppLanguage lang) => pick(lang, 'روپے موڈ', 'Rs. Mode');
  static String pansariModeGrams(AppLanguage lang) => pick(lang, 'گرام', 'Grams');
  static String pansariModeKg(AppLanguage lang) => pick(lang, 'کلو', 'Kg');
  static String pansari1PaaoBtn(AppLanguage lang) => pick(lang, '1 پاؤ (250g)', '1 Paao');
  static String pansari500gBtn(AppLanguage lang) => pick(lang, 'آدھا کلو', '500g');
  static String pansari1KgBtn(AppLanguage lang) => pick(lang, '1 کلو', '1 Kg');
  static String pansariEnterBtn(AppLanguage lang) => pick(lang, '+ شامل کریں', '+ ENTER');
  static String pansariCustomBypassBtn(AppLanguage lang) =>
      pick(lang, '+ کھلا / متفرق آئٹم', '+ Custom Item');
  static String pansariToalGuideLabel(AppLanguage lang, double grams) =>
      pick(lang, '👉 تول گائیڈ: ${grams.toStringAsFixed(0)} گرام', '👉 TOAL GUIDE: ${grams.toStringAsFixed(0)} GRAMS');
  static String pansariCashBtn(AppLanguage lang) => pick(lang, 'نقد بل', 'Cash');
  static String pansariUdhaarBtn(AppLanguage lang) => pick(lang, 'سودا کھاتہ', 'Khata / Udhaar');
  static String pansariHoldBtn(AppLanguage lang) => pick(lang, 'ہولڈ / اگلا گاہک', 'Hold / Park');
  static String pansariParkedTitle(AppLanguage lang, int count) =>
      pick(lang, 'روکے گئے بل ($count)', 'Parked Bills ($count)');
  static String pansariExpenseQuickBtn(AppLanguage lang) =>
      pick(lang, 'خرچہ گلہ', 'Expense Out');
  static String pansariBarcodeHint(AppLanguage lang) =>
      pick(lang, 'نام، اردو یا بارکوڈ تلاش کریں...', 'Search item, brand or barcode...');
  static String pansariNegativeStockWarn(AppLanguage lang) =>
      pick(lang, 'تنبیہ: کچھ آئٹم کا اسٹاک صفر/منفی ہے — جلد وین انٹری کریں', 'Low/Negative stock notice — reconcile on next delivery');

  static String pansariVanInwardTitle(AppLanguage lang) =>
      pick(lang, 'کمپنی وین آمد (برینڈ کے مطابق)', 'Brand-First Delivery Van Inward');
  static String pansariAddProductBtn(AppLanguage lang) =>
      pick(lang, '+ نیا آئٹم / ویرینٹ', '+ Add SKU / Product');
  static String pansariUnpackCtnBtn(AppLanguage lang) =>
      pick(lang, '+ 1 کارٹن کھولیں', '+ 1 Ctn');
  static String pansariFreeBonusBtn(AppLanguage lang) =>
      pick(lang, '+ فری بونس (Rs.0)', '+ Free Bonus');
  static String pansariDealsTitle(AppLanguage lang) =>
      pick(lang, 'ہول سیل و خاص گاہک ڈیلز', 'Wholesale & Khas Ghaak Deals');
  static String pansariAddDealBtn(AppLanguage lang) =>
      pick(lang, '+ نئی ڈیل', '+ Add Deal');
  static String pansariBundlesTitle(AppLanguage lang) =>
      pick(lang, 'بچت راشن بنڈلز', 'Bachat Rashan Bundles');
  static String pansariAddBundleBtn(AppLanguage lang) =>
      pick(lang, '+ نیا راشن بنڈل', '+ Add Bundle');

  static String pansariCustomersTab(AppLanguage lang) =>
      pick(lang, 'گاہک سودا کھاتہ', 'Customer Sauda Khata');
  static String pansariDistributorsTab(AppLanguage lang) =>
      pick(lang, 'ڈسٹریبیوٹر و واپسی', 'Distributors & Claims');
  static String pansariQuickAddCustBtn(AppLanguage lang) =>
      pick(lang, '+ 3 سیکنڈ نیا گاہک', '+ Quick Add Customer');
  static String pansariCreditLimitLabel(AppLanguage lang) =>
      pick(lang, 'ادھار حد (اختیاری Rs)', 'Credit Limit (Optional Rs)');
  static String pansariStreetLabel(AppLanguage lang) =>
      pick(lang, 'گلی / مکان نمبر (اختیاری)', 'Street / House Ref (Optional)');
  static String pansariOverLimitWarn(AppLanguage lang, String name, double bal, double lim) =>
      pick(
        lang,
        '⚠️ خبردار! $name کا ادھار Rs. ${bal.toStringAsFixed(0)} ہو گیا ہے (حد: Rs. ${lim.toStringAsFixed(0)})۔',
        '⚠️ Over Limit! $name balance is Rs. ${bal.toStringAsFixed(0)} (Limit: Rs. ${lim.toStringAsFixed(0)}).',
      );
  static String pansariAgingAll(AppLanguage lang) => pick(lang, 'سب', 'All');
  static String pansariAging30(AppLanguage lang) => pick(lang, '30+ دن', '30+ Days');
  static String pansariAging60(AppLanguage lang) => pick(lang, '60+ دن', '60+ Days');
  static String pansariAging90(AppLanguage lang) => pick(lang, '90+ دن', '90+ Days');
  static String pansariAgingOverLimit(AppLanguage lang) => pick(lang, 'حد سے زائد', 'Over Limit');
  static String pansariRecordClaimBtn(AppLanguage lang) =>
      pick(lang, 'واپسی / ٹوٹ پھوٹ کلیم', 'Log Expiry / Damage Claim');
  static String pansariWhatsAppRemindBtn(AppLanguage lang) =>
      pick(lang, 'واٹس ایپ یاددہانی', 'WhatsApp Reminder');

  static String pansariBuyListTitle(AppLanguage lang) =>
      pick(lang, 'اسمارٹ منڈی / خریداری لسٹ', 'Smart Buy List (Mandi / Van)');
  static String pansariPeriodicAuditTitle(AppLanguage lang) =>
      pick(lang, 'دورانیہ اسٹاک آڈٹ (شروع + آمد - باقی)', 'Periodic Stock Audit (Begin + In - Left)');
  static String pansariClosingAuditTitle(AppLanguage lang) =>
      pick(lang, 'روزانہ شام کا 3 منٹ آڈٹ', '3-Minute Daily Closing Audit');
  static String pansariOverheadTitle(AppLanguage lang) =>
      pick(lang, 'ماہانہ کرایہ و بل (روزانہ تقسیم / 30)', 'Monthly Fixed Costs (Prorated / 30)');
  static String pansariLockDayBtn(AppLanguage lang) =>
      pick(lang, 'دکان بند اور دن لاک کریں', 'Close Shop & Lock Day');
  static String pansariWhatsAppAuditBtn(AppLanguage lang) =>
      pick(lang, 'واٹس ایپ آڈٹ پرچی', 'WhatsApp Daily Audit Slip');
  static String pansariWhatsAppOrderBtn(AppLanguage lang) =>
      pick(lang, 'واٹس ایپ منڈی آرڈر', 'WhatsApp Order');
}

/// Formatter ensuring pasted/typed Pakistani mobile numbers normalize to clean `03XXXXXXXXX` (max 11 digits).
class PakistanPhoneInputFormatter extends TextInputFormatter {
  const PakistanPhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final normalized = AppStrings.normalizePakistanPhone(newValue.text);
    return TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
  }
}
