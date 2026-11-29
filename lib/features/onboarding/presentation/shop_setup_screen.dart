import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../../multi_karobar/presentation/karobar_provider.dart';

/// Dynamic, Interactive Multi-Karobar Portfolio Setup Wizard
/// Designed by Sara: Clean, intuitive, non-hectic onboarding inquiring:
/// 1. Business Category
/// 2. Number of Shops (1, 2, 3+)
/// 3. Same-Type Branches vs Different Businesses
/// 4. Shop Name & Location
class ShopSetupScreen extends StatefulWidget {
  final bool isAdditionalShop;
  final VoidCallback? onShopCreated;

  const ShopSetupScreen({
    super.key,
    this.isAdditionalShop = false,
    this.onShopCreated,
  });

  @override
  State<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends State<ShopSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  int _currentStep = 1;
  String _selectedCategory = 'CHAI_HOTEL';
  int _shopCount = 1; // 1, 2, 3
  bool _isSameCategoryBranch = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _updateDefaultName('CHAI_HOTEL');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _updateDefaultName(String category) {
    final lang = context.read<AppLanguageProvider>().currentLanguage;
    final isUrdu = lang == AppLanguage.urdu;
    switch (category) {
      case 'CHAI_HOTEL':
        _nameController.text = isUrdu ? 'المدینہ چائے ہوٹل' : 'Al-Madina Chai Hotel';
        break;
      case 'GROCERY_PANSARI':
        _nameController.text = isUrdu ? 'خان کریانہ و پنساری سٹور' : 'Khan Grocery & Pansari';
        break;
      case 'BOOKSHOP_UNIFORM':
        _nameController.text = isUrdu ? 'قومی بک ڈپو و اسٹیشنری' : 'National Book Depot';
        break;
      case 'TANDOOR_ROTI':
        _nameController.text = isUrdu ? 'مدینہ تندور و نان بائی' : 'Madina Tandoor';
        break;
      default:
        _nameController.text = isUrdu ? 'میرا کاروبار' : 'My Business';
    }
  }

  void _nextStep() {
    if (_currentStep == 1) {
      if (widget.isAdditionalShop) {
        // Additional shop setup goes directly to name entry
        setState(() => _currentStep = 4);
      } else {
        setState(() => _currentStep = 2);
      }
    } else if (_currentStep == 2) {
      if (_shopCount == 1) {
        // If single shop, skip relationship step and go to name
        setState(() => _currentStep = 4);
      } else {
        setState(() => _currentStep = 3);
      }
    } else if (_currentStep == 3) {
      setState(() => _currentStep = 4);
    }
  }

  void _previousStep() {
    if (_currentStep == 4) {
      if (widget.isAdditionalShop || _shopCount == 1) {
        setState(() => _currentStep = 1);
      } else {
        setState(() => _currentStep = 3);
      }
    } else if (_currentStep == 3) {
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      setState(() => _currentStep = 1);
    }
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    setState(() => _isLoading = true);

    try {
      final karobarProvider = context.read<KarobarProvider>();
      final lang = context.read<AppLanguageProvider>().currentLanguage;
      final isUrdu = lang == AppLanguage.urdu;

      // 1. Create primary shop
      final primaryShop = await karobarProvider.createNewShop(
        name: _nameController.text.trim(),
        businessType: _selectedCategory,
        phone: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        address: _addressController.text.trim().isNotEmpty
            ? _addressController.text.trim()
            : null,
      );

      // Pre-seed starter catalog for Chai Hotel
      if (_selectedCategory == 'CHAI_HOTEL') {
        await karobarProvider.database.seedStarterChaiMenu(primaryShop.id);
      }

      // 2. If user declared multiple shops (2 or 3+), automatically create secondary branch!
      if (!widget.isAdditionalShop && _shopCount >= 2) {
        final branch2Name = _isSameCategoryBranch
            ? '${_nameController.text.trim()} (${isUrdu ? 'برانچ 2' : 'Branch 2'})'
            : (isUrdu ? 'دوسری دکان' : 'Second Shop');

        final branch2Type = _isSameCategoryBranch ? _selectedCategory : 'GROCERY_PANSARI';

        final branch2 = await karobarProvider.createNewShop(
          name: branch2Name,
          businessType: branch2Type,
          address: isUrdu ? 'شاخ نمبر 2' : 'Branch #2',
        );

        if (_isSameCategoryBranch && branch2Type == 'CHAI_HOTEL') {
          await karobarProvider.database.seedStarterChaiMenu(branch2.id);
        }
      }

      if (mounted) {
        if (widget.onShopCreated != null) {
          widget.onShopCreated!();
        } else {
          Navigator.of(context).pop();
        }
      }
    } catch (e, stack) {
      debugPrint('[ShopSetup] Error in submit: $e\n$stack');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.udhaarRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<AppLanguageProvider>();
    final lang = langProvider.currentLanguage;

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        title: Text(
          widget.isAdditionalShop
              ? AppStrings.addNewShop(lang)
              : AppStrings.setupShopTitle(lang),
          style: AppFonts.headline(context).copyWith(
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.calmGreen,
        leading: widget.isAdditionalShop
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              )
            : (_currentStep > 1
                ? IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: _previousStep,
                  )
                : null),
        actions: [
          // 1-Tap Language Switcher pill in header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => langProvider.toggleLanguage(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(40),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withAlpha(80)),
                ),
                child: Text(
                  langProvider.isUrdu ? 'EN' : 'اردو',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Step Progress Bar
            if (!widget.isAdditionalShop)
              _StepProgressBar(
                currentStep: _currentStep,
                totalSteps: _shopCount == 1 ? 2 : 4,
              ),

            // Step Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_currentStep == 1) _buildStep1Category(lang),
                      if (_currentStep == 2) _buildStep2ShopCount(lang),
                      if (_currentStep == 3) _buildStep3Relationship(lang),
                      if (_currentStep == 4) _buildStep4ShopDetails(lang),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Navigation Buttons
            _buildBottomBar(lang),
          ],
        ),
      ),
    );
  }

  // --- Step 1: Karobar Type ---
  Widget _buildStep1Category(AppLanguage lang) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.step1Title(lang),
          style: AppFonts.headline(context).copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.step1Subtitle(lang),
          style: AppFonts.body(context, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),

        _CategoryTile(
          icon: Icons.coffee_rounded,
          iconColor: AppColors.warmAmber,
          title: AppStrings.catChaiHotel(lang),
          subtitle: lang == AppLanguage.urdu
              ? 'چائے، ناشتہ، پراٹھا، بیرونی روٹی اور دودھ کا کھاتہ'
              : 'Tea, breakfast, outsourced roti & milk ledger',
          isSelected: _selectedCategory == 'CHAI_HOTEL',
          onTap: () {
            setState(() => _selectedCategory = 'CHAI_HOTEL');
            _updateDefaultName('CHAI_HOTEL');
          },
        ),
        const SizedBox(height: 12),

        _CategoryTile(
          icon: Icons.storefront_rounded,
          iconColor: AppColors.calmGreen,
          title: AppStrings.catGrocery(lang),
          subtitle: lang == AppLanguage.urdu
              ? 'دالیں، گھی، چینی، صابن، ہول سیل اور پرچون'
              : 'Grains, oil, sugar, household retail & wholesale',
          isSelected: _selectedCategory == 'GROCERY_PANSARI',
          onTap: () {
            setState(() => _selectedCategory = 'GROCERY_PANSARI');
            _updateDefaultName('GROCERY_PANSARI');
          },
        ),
        const SizedBox(height: 12),

        _CategoryTile(
          icon: Icons.menu_book_rounded,
          iconColor: const Color(0xFF2563EB),
          title: AppStrings.catBookshop(lang),
          subtitle: lang == AppLanguage.urdu
              ? 'کورس بکس، کاپیاں، اسٹیشنری، اسکول یونیفارم'
              : 'School books, notebooks, stationery & uniforms',
          isSelected: _selectedCategory == 'BOOKSHOP_UNIFORM',
          onTap: () {
            setState(() => _selectedCategory = 'BOOKSHOP_UNIFORM');
            _updateDefaultName('BOOKSHOP_UNIFORM');
          },
        ),
        const SizedBox(height: 12),

        _CategoryTile(
          icon: Icons.bakery_dining_rounded,
          iconColor: const Color(0xFFB45309),
          title: AppStrings.catTandoor(lang),
          subtitle: lang == AppLanguage.urdu
              ? 'سادہ روٹی، خمیری نان، آٹا بوریاں اور گیس سلنڈر'
              : 'Rotis, naans, flour sacks and gas accounting',
          isSelected: _selectedCategory == 'TANDOOR_ROTI',
          onTap: () {
            setState(() => _selectedCategory = 'TANDOOR_ROTI');
            _updateDefaultName('TANDOOR_ROTI');
          },
        ),
        const SizedBox(height: 12),

        _CategoryTile(
          icon: Icons.business_center_rounded,
          iconColor: AppColors.textSecondary,
          title: AppStrings.catCustom(lang),
          subtitle: lang == AppLanguage.urdu
              ? 'کسی بھی قسم کا ذاتی کاروبار یا دکان'
              : 'Any general or custom retail establishment',
          isSelected: _selectedCategory == 'CUSTOM_GENERAL',
          onTap: () {
            setState(() => _selectedCategory = 'CUSTOM_GENERAL');
            _updateDefaultName('CUSTOM_GENERAL');
          },
        ),
      ],
    );
  }

  // --- Step 2: How many Karobar do they have? ---
  Widget _buildStep2ShopCount(AppLanguage lang) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.step2Title(lang),
          style: AppFonts.headline(context).copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.step2Subtitle(lang),
          style: AppFonts.body(context, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),

        _ChoiceCard(
          icon: Icons.store_rounded,
          title: AppStrings.oneShop(lang),
          subtitle: lang == AppLanguage.urdu
              ? 'صرف ایک ہی دکان یا ہوٹل کا حساب رکھنا ہے'
              : 'Managing single counter or standalone shop',
          isSelected: _shopCount == 1,
          onTap: () => setState(() => _shopCount = 1),
        ),
        const SizedBox(height: 14),

        _ChoiceCard(
          icon: Icons.domain_rounded,
          title: AppStrings.twoShops(lang),
          subtitle: lang == AppLanguage.urdu
              ? 'دو مختلف دکانیں یا ایک ہی کاروبار کی 2 شاخیں'
              : 'Two separate shops or two branches of same business',
          isSelected: _shopCount == 2,
          onTap: () => setState(() => _shopCount = 2),
        ),
        const SizedBox(height: 14),

        _ChoiceCard(
          icon: Icons.apartment_rounded,
          title: AppStrings.multipleShops(lang),
          subtitle: lang == AppLanguage.urdu
              ? 'پورٹ فولیو: 3 یا زیادہ دکانیں اور مشترکہ مینیجمنٹ'
              : 'Portfolio: 3 or more shops with unified switching',
          isSelected: _shopCount == 3,
          onTap: () => setState(() => _shopCount = 3),
        ),
      ],
    );
  }

  // --- Step 3: Same category branches vs different businesses ---
  Widget _buildStep3Relationship(AppLanguage lang) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.step3Title(lang),
          style: AppFonts.headline(context).copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.step3Subtitle(lang),
          style: AppFonts.body(context, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),

        _ChoiceCard(
          icon: Icons.copy_rounded,
          title: AppStrings.sameCategoryBranches(lang),
          subtitle: AppStrings.sameCategoryDesc(lang),
          isSelected: _isSameCategoryBranch,
          onTap: () => setState(() => _isSameCategoryBranch = true),
        ),
        const SizedBox(height: 14),

        _ChoiceCard(
          icon: Icons.category_rounded,
          title: AppStrings.differentBusinesses(lang),
          subtitle: AppStrings.differentBusinessesDesc(lang),
          isSelected: !_isSameCategoryBranch,
          onTap: () => setState(() => _isSameCategoryBranch = false),
        ),
      ],
    );
  }

  // --- Step 4: Shop Name & Details ---
  Widget _buildStep4ShopDetails(AppLanguage lang) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.step4Title(lang),
          style: AppFonts.headline(context).copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          lang == AppLanguage.urdu
              ? 'اپنی پہلی دکان کا نام اور معلومات درج کریں'
              : 'Enter name and details for your primary shop',
          style: AppFonts.body(context, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),

        // Shop Name Input
        Text(
          AppStrings.shopNameLabel(lang),
          style: AppFonts.urduBody(fontSize: 15, weight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _nameController,
          style: AppFonts.urduBody(fontSize: 16),
          decoration: InputDecoration(
            hintText: AppStrings.shopNameHint(lang),
            filled: true,
            fillColor: AppColors.surfaceCard,
            prefixIcon: const Icon(Icons.store, color: AppColors.calmGreen),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.surfaceBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.surfaceBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.calmGreen, width: 2),
            ),
          ),
          validator: (val) {
            if (val == null || val.trim().isEmpty) {
              return lang == AppLanguage.urdu
                  ? 'برائے مہربانی دکان کا نام درج کریں'
                  : 'Please enter shop name';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Phone Number Input
        Text(
          AppStrings.phoneLabel(lang),
          style: AppFonts.urduBody(fontSize: 15, weight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          style: AppFonts.urduBody(fontSize: 16),
          decoration: InputDecoration(
            hintText: '0300-1234567',
            filled: true,
            fillColor: AppColors.surfaceCard,
            prefixIcon: const Icon(Icons.phone, color: AppColors.calmGreen),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.surfaceBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.surfaceBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.calmGreen, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Address Input
        Text(
          AppStrings.addressLabel(lang),
          style: AppFonts.urduBody(fontSize: 15, weight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _addressController,
          style: AppFonts.urduBody(fontSize: 16),
          decoration: InputDecoration(
            hintText: lang == AppLanguage.urdu
                ? 'مین بازار، گلی نمبر 3'
                : 'Main Bazaar, Gali #3',
            filled: true,
            fillColor: AppColors.surfaceCard,
            prefixIcon: const Icon(Icons.location_on, color: AppColors.calmGreen),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.surfaceBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.surfaceBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.calmGreen, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  // --- Bottom Action Bar ---
  Widget _buildBottomBar(AppLanguage lang) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        border: const Border(top: BorderSide(color: AppColors.surfaceBorder)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 1)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.surfaceBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
              onPressed: _previousStep,
              child: Text(
                AppStrings.backBtn(lang),
                style: AppFonts.urduBody(fontSize: 16, weight: FontWeight.w600),
              ),
            ),
          if (_currentStep > 1) const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.calmGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                onPressed: _isLoading
                    ? null
                    : (_currentStep == 4 ? _submit : _nextStep),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentStep == 4
                                ? AppStrings.createShopBtn(lang)
                                : AppStrings.nextStepBtn(lang),
                            style: AppFonts.urduBody(
                              fontSize: 16,
                              color: Colors.white,
                              weight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _currentStep == 4
                                ? Icons.check_circle_rounded
                                : Icons.arrow_forward_rounded,
                            size: 20,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Visual category tile component
class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.calmGreenLight : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.calmGreen : AppColors.surfaceBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconColor.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.urduBody(
                      fontSize: 16,
                      weight: FontWeight.bold,
                      color: isSelected ? AppColors.calmGreenDark : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppFonts.urduBody(
                      fontSize: 12,
                      color: isSelected ? AppColors.calmGreen : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.calmGreen : AppColors.textDisabled,
            ),
          ],
        ),
      ),
    );
  }
}

// Choice card for steps 2 & 3
class _ChoiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _ChoiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.calmGreenLight : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.calmGreen : AppColors.surfaceBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? AppColors.calmGreen : AppColors.textSecondary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.urduBody(
                      fontSize: 16,
                      weight: FontWeight.bold,
                      color: isSelected ? AppColors.calmGreenDark : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: AppFonts.urduBody(
                      fontSize: 12,
                      color: isSelected ? AppColors.calmGreen : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: isSelected ? AppColors.calmGreen : AppColors.textDisabled,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

// Visual Step indicator
class _StepProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const _StepProgressBar({
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      color: AppColors.surfaceCard,
      child: Row(
        children: List.generate(totalSteps, (index) {
          final step = index + 1;
          final isCompleted = step < currentStep;
          final isCurrent = step == currentStep;

          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index < totalSteps - 1 ? 6 : 0),
              decoration: BoxDecoration(
                color: isCompleted || isCurrent
                    ? AppColors.calmGreen
                    : AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}
