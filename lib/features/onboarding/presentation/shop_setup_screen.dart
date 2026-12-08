import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/adaptive/adaptive_icons.dart';
import '../../../../core/adaptive/adaptive_navigation.dart';
import '../../../../core/adaptive/adaptive_platform.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/voice_input_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../../multi_karobar/presentation/karobar_provider.dart';

class _DraftShopConfig {
  String category;
  bool sameContactAsFirst = false;
  final TextEditingController nameCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController addressCtrl;

  _DraftShopConfig({String initialCategory = 'CHAI_HOTEL'})
      : category = initialCategory,
        nameCtrl = TextEditingController(),
        phoneCtrl = TextEditingController(),
        addressCtrl = TextEditingController();

  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
  }
}

class _CategoryMeta {
  final String code;
  final IconData icon;
  final Color color;

  const _CategoryMeta(this.code, this.icon, this.color);

  String label(AppLanguage lang) {
    switch (code) {
      case 'CHAI_HOTEL':
        return AppStrings.catChaiHotel(lang);
      case 'GROCERY_PANSARI':
        return AppStrings.catGrocery(lang);
      case 'BOOKSHOP_UNIFORM':
        return AppStrings.catBookshop(lang);
      case 'TANDOOR_ROTI':
        return AppStrings.catTandoor(lang);
      default:
        return AppStrings.catCustom(lang);
    }
  }
}

/// Strict Dynamic Multi-Karobar Setup Wizard:
/// 1) Number of Karobar (1..10)
/// 2) If > 1: Same Category vs Different Categories
/// 3) Category selection + Zero-Prefill Shop Details for ALL N shops
class ShopSetupScreen extends StatefulWidget {
  final bool isAdditionalShop;
  final VoidCallback? onShopCreated;
  final VoidCallback? onBackToLanguage;

  const ShopSetupScreen({
    super.key,
    this.isAdditionalShop = false,
    this.onShopCreated,
    this.onBackToLanguage,
  });

  @override
  State<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends State<ShopSetupScreen> {
  static const List<_CategoryMeta> _categories = [
    _CategoryMeta('CHAI_HOTEL', Icons.coffee_rounded, Color(0xFFD97706)),
    _CategoryMeta('GROCERY_PANSARI', Icons.shopping_basket_rounded, Color(0xFF0D9488)),
    _CategoryMeta('BOOKSHOP_UNIFORM', Icons.menu_book_rounded, Color(0xFF0F62FE)),
    _CategoryMeta('TANDOOR_ROTI', Icons.bakery_dining_rounded, Color(0xFFE11D48)),
    _CategoryMeta('CUSTOM_GENERAL', Icons.storefront_rounded, Color(0xFF7C3AED)),
  ];

  final _formKey = GlobalKey<FormState>();
  final List<_DraftShopConfig> _drafts = [_DraftShopConfig()];

  int _currentStep = 1; // 1: Count, 2: Same vs Different, 3: Categories & Shop Details
  int _shopCount = 1;
  bool _isSameCategoryForAll = true;
  String _sharedCategory = 'CHAI_HOTEL';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.isAdditionalShop) {
      _currentStep = 3;
      _shopCount = 1;
    }
    _syncDraftList();
  }

  @override
  void dispose() {
    for (final d in _drafts) {
      d.dispose();
    }
    super.dispose();
  }

  void _syncDraftList() {
    while (_drafts.length < _shopCount) {
      _drafts.add(_DraftShopConfig(initialCategory: _sharedCategory));
    }
    while (_drafts.length > _shopCount) {
      final removed = _drafts.removeLast();
      removed.dispose();
    }
  }

  void _setShopCount(int count) {
    final clamped = count.clamp(1, 10);
    setState(() {
      _shopCount = clamped;
      _syncDraftList();
    });
  }

  void _nextStep() {
    AdaptivePlatform.tapFeedback(context);
    if (_currentStep == 1) {
      setState(() => _currentStep = _shopCount > 1 ? 2 : 3);
    } else if (_currentStep == 2) {
      if (_isSameCategoryForAll) {
        for (final d in _drafts) {
          d.category = _sharedCategory;
        }
      }
      setState(() => _currentStep = 3);
    }
  }

  void _previousStep() {
    AdaptivePlatform.tapFeedback(context);
    if (_currentStep == 3) {
      setState(() => _currentStep = _shopCount > 1 ? 2 : 1);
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
      final firstCreatedIdBefore = karobarProvider.portfolioBusinesses.isEmpty;
      BusinessEntry? firstCreated;
      BusinessEntry? lastCreated;

      for (int i = 0; i < _shopCount; i++) {
        final draft = _drafts[i];
        final category = (widget.isAdditionalShop || _shopCount == 1 || _isSameCategoryForAll)
            ? _sharedCategory
            : draft.category;

        final phoneVal = (i > 0 && draft.sameContactAsFirst)
            ? _drafts[0].phoneCtrl.text.trim()
            : draft.phoneCtrl.text.trim();
        final addrVal = (i > 0 && draft.sameContactAsFirst)
            ? _drafts[0].addressCtrl.text.trim()
            : draft.addressCtrl.text.trim();

        final created = await karobarProvider.createNewShop(
          name: draft.nameCtrl.text.trim(),
          businessType: category,
          phone: phoneVal.isNotEmpty ? phoneVal : null,
          address: addrVal.isNotEmpty ? addrVal : null,
          selectAfterCreate: false,
        );
        firstCreated ??= created;
        lastCreated = created;
      }

      if (!widget.isAdditionalShop && firstCreatedIdBefore && firstCreated != null) {
        karobarProvider.selectBusiness(firstCreated);
      } else if (lastCreated != null) {
        karobarProvider.selectBusiness(lastCreated);
      }

      if (mounted) {
        if (widget.onShopCreated != null) {
          widget.onShopCreated!();
        } else {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppColors.negative),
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
    final totalSteps = _shopCount > 1 ? 3 : 2;
    final displayStep = _shopCount == 1 && _currentStep == 3 ? 2 : _currentStep;

    return PopScope(
      canPop: widget.isAdditionalShop || (_currentStep == 1 && widget.onBackToLanguage == null),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_currentStep > 1) {
          _previousStep();
        } else if (widget.onBackToLanguage != null) {
          widget.onBackToLanguage!();
        }
      },
      child: Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        title: Text(
          widget.isAdditionalShop ? AppStrings.addNewShop(lang) : AppStrings.setupShopTitle(lang),
          style: AppFonts.headline(context, color: Colors.white).copyWith(fontSize: 20),
        ),
        backgroundColor: AppColors.primary,
        leading: widget.isAdditionalShop
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).pop(),
              )
            : (_currentStep > 1
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: _previousStep,
                  )
                : (widget.onBackToLanguage != null
                    ? IconButton(
                        icon: const Icon(Icons.arrow_back_rounded),
                        onPressed: widget.onBackToLanguage,
                      )
                    : null)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => langProvider.toggleLanguage(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(35),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withAlpha(80)),
                ),
                child: Text(
                  langProvider.isUrdu ? 'EN' : 'اردو',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: AdaptiveContentContainer(
          child: Column(
            children: [
            if (!widget.isAdditionalShop)
              _StepProgressBar(
                displayStep: displayStep,
                totalSteps: totalSteps,
              ),
            Expanded(
              child: SingleChildScrollView(
                physics: AdaptivePlatform.scrollPhysics(context),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_currentStep == 1) _buildStep1ShopCount(lang),
                      if (_currentStep == 2) _buildStep2SameOrDifferent(lang),
                      if (_currentStep == 3) _buildStep3CategoriesAndDetails(lang),
                    ],
                  ),
                ),
              ),
            ),
            _buildBottomBar(lang),
          ],
        ),
        ),
      ),
      ),
    );
  }

  Widget _buildStep1ShopCount(AppLanguage lang) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.howManyKarobar(lang),
          style: AppFonts.headline(context).copyWith(fontSize: 22),
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.howManyKarobarSub(lang),
          style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 14),
        ),
        const SizedBox(height: 20),
        Row(
          children: [1, 2, 3].map((count) {
            final isSelected = _shopCount == count;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: InkWell(
                  onTap: () => _setShopCount(count),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryLight : AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.surfaceBorder,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? AppColors.primary : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppStrings.shopCountPill(lang, count),
                          style: AppFonts.body(
                            context,
                            color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
                          ).copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppStrings.totalShopsCount(lang, _shopCount),
                  style: AppFonts.title(context, weight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _shopCount > 1 ? () => _setShopCount(_shopCount - 1) : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '$_shopCount',
                      style: AppFonts.headline(context).copyWith(fontSize: 20, color: AppColors.primary),
                    ),
                  ),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                    onPressed: _shopCount < 10 ? () => _setShopCount(_shopCount + 1) : null,
                    icon: const Icon(Icons.add_rounded, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep2SameOrDifferent(AppLanguage lang) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.sameOrDifferentTitle(lang),
          style: AppFonts.headline(context).copyWith(fontSize: 22),
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.sameOrDifferentSub(lang),
          style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 14),
        ),
        const SizedBox(height: 20),
        _SelectionTileCard(
          icon: Icons.account_tree_rounded,
          title: AppStrings.sameCategoryTitle(lang),
          subtitle: AppStrings.sameCategorySub(lang),
          isSelected: _isSameCategoryForAll,
          onTap: () => setState(() => _isSameCategoryForAll = true),
        ),
        const SizedBox(height: 12),
        _SelectionTileCard(
          icon: Icons.grid_view_rounded,
          title: AppStrings.differentCategoryTitle(lang),
          subtitle: AppStrings.differentCategorySub(lang),
          isSelected: !_isSameCategoryForAll,
          onTap: () => setState(() => _isSameCategoryForAll = false),
        ),
      ],
    );
  }

  Widget _buildStep3CategoriesAndDetails(AppLanguage lang) {
    final singleOrShared = widget.isAdditionalShop || _shopCount == 1 || _isSameCategoryForAll;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (singleOrShared) ...[
          Text(
            _shopCount > 1 && !widget.isAdditionalShop
                ? AppStrings.pickSharedCategoryTitle(lang)
                : AppStrings.chooseShopCategoryHint(lang),
            style: AppFonts.headline(context).copyWith(fontSize: 20),
          ),
          const SizedBox(height: 12),
          _buildCategorySelector(
            lang: lang,
            selectedCode: _sharedCategory,
            onSelected: (code) {
              setState(() {
                _sharedCategory = code;
                for (final d in _drafts) {
                  d.category = code;
                }
              });
            },
          ),
          const SizedBox(height: 20),
        ],
        ...List.generate(_shopCount, (index) {
          final draft = _drafts[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.isAdditionalShop
                              ? AppStrings.addNewShop(lang)
                              : AppStrings.shopCardHeader(lang, index + 1, _shopCount),
                          style: AppFonts.title(context, color: AppColors.primary, weight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!singleOrShared) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _categories.firstWhere((c) => c.code == draft.category).label(lang),
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (!singleOrShared) ...[
                    const SizedBox(height: 10),
                    _buildCategorySelector(
                      lang: lang,
                      selectedCode: draft.category,
                      compact: true,
                      onSelected: (code) => setState(() => draft.category = code),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextFormField(
                    key: Key('shop_name_input_$index'),
                    controller: draft.nameCtrl,
                    decoration: InputDecoration(
                      labelText: '${AppStrings.enterShopNameHint(lang, index + 1)} *',
                      hintText: AppStrings.shopNameHint(lang),
                      prefixIcon: Icon(AdaptiveIcons.shop(context), color: AppColors.primary),
                      suffixIcon: VoiceMicSuffixButton(
                        controller: draft.nameCtrl,
                        prompt: AppStrings.enterShopNameHint(lang, index + 1),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return AppStrings.shopNameRequired(lang);
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  if (index > 0) ...[
                    Material(
                      color: draft.sameContactAsFirst ? AppColors.primaryLight : AppColors.surfaceBackground,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: draft.sameContactAsFirst ? AppColors.primary : AppColors.surfaceBorder,
                        ),
                      ),
                      child: CheckboxListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                        activeColor: AppColors.primary,
                        value: draft.sameContactAsFirst,
                        onChanged: (checked) {
                          setState(() {
                            draft.sameContactAsFirst = checked ?? false;
                            if (draft.sameContactAsFirst) {
                              draft.phoneCtrl.text = _drafts[0].phoneCtrl.text;
                              draft.addressCtrl.text = _drafts[0].addressCtrl.text;
                            }
                          });
                        },
                        title: Text(
                          AppStrings.sameAsAboveContact(lang),
                          style: AppFonts.body(
                            context,
                            color: draft.sameContactAsFirst ? AppColors.primaryDark : AppColors.textPrimary,
                          ).copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (index == 0 || !draft.sameContactAsFirst)
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: draft.phoneCtrl,
                            keyboardType: TextInputType.phone,
                            maxLength: 11,
                            inputFormatters: const [
                              PakistanPhoneInputFormatter(),
                            ],
                            validator: (val) {
                              final trimmed = val?.trim() ?? '';
                              if (trimmed.isEmpty) return null;
                              if (!AppStrings.isValidPakistanPhone(trimmed)) {
                                return AppStrings.invalidPakistanPhoneMsg(lang);
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              counterText: '',
                              labelText: AppStrings.phoneLabel(lang),
                              hintText: '03001234567',
                              helperText: AppStrings.pakistanPhoneFormatHelper(lang),
                              helperMaxLines: 2,
                              prefixIcon: Icon(Icons.phone_rounded, color: AppColors.primary, size: 19),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: draft.addressCtrl,
                            decoration: InputDecoration(
                              labelText: AppStrings.addressLabel(lang),
                              hintText: AppStrings.addressHint(lang),
                              prefixIcon: Icon(Icons.location_on_rounded, color: AppColors.primary, size: 19),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Icon(AdaptiveIcons.check(context), size: 16, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            AppStrings.copiedFromFirstShop(lang),
                            style: AppFonts.body(context, color: AppColors.primary)
                                .copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCategorySelector({
    required AppLanguage lang,
    required String selectedCode,
    required ValueChanged<String> onSelected,
    bool compact = false,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _categories.map((cat) {
        final isSelected = cat.code == selectedCode;
        return ChoiceChip(
          avatar: Icon(cat.icon, size: 17, color: isSelected ? Colors.white : cat.color),
          label: Text(
            cat.label(lang),
            style: AppFonts.body(
              context,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ).copyWith(
              fontSize: compact ? 12 : 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          selected: isSelected,
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.surfaceCard,
          side: BorderSide(color: isSelected ? AppColors.primary : AppColors.surfaceBorder),
          onSelected: (_) => onSelected(cat.code),
        );
      }).toList(),
    );
  }

  Widget _buildBottomBar(AppLanguage lang) {
    final isFinalStep = _currentStep == 3 || widget.isAdditionalShop;
    final buttonText = isFinalStep
        ? (widget.isAdditionalShop || _shopCount == 1
            ? AppStrings.createShopBtn(lang)
            : AppStrings.setupAllShopsBtn(lang, _shopCount))
        : AppStrings.continueBtn(lang);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(top: BorderSide(color: AppColors.surfaceBorder)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: _isLoading ? null : (isFinalStep ? _submit : _nextStep),
          child: _isLoading
              ? const AdaptiveProgressIndicator(color: Colors.white, size: 22)
              : Text(
                  buttonText,
                  style: AppFonts.title(context, color: Colors.white, weight: FontWeight.bold),
                ),
        ),
      ),
    );
  }
}

class _StepProgressBar extends StatelessWidget {
  final int displayStep;
  final int totalSteps;

  const _StepProgressBar({required this.displayStep, required this.totalSteps});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: List.generate(totalSteps, (index) {
          final isDoneOrActive = index < displayStep;
          return Expanded(
            child: Container(
              height: 5,
              margin: EdgeInsets.only(right: index < totalSteps - 1 ? 6 : 0),
              decoration: BoxDecoration(
                color: isDoneOrActive ? AppColors.primary : AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _SelectionTileCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectionTileCard({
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
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryLight : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.surfaceBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: isSelected ? AppColors.primary : AppColors.surfaceMuted,
              child: Icon(icon, color: isSelected ? Colors.white : AppColors.textSecondary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.title(
                      context,
                      color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
                      weight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            if (isSelected) Icon(AdaptiveIcons.check(context), color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
