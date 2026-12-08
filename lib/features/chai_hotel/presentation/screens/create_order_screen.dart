import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/voice_input_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_provider.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';
import '../widgets/active_order_bar.dart';
import '../widgets/chai_catalog_grid.dart';

/// Builds a standardized Order Identity label for Dine-In Table (`Table 1`, `Table 30`) or Takeaway Customer.
String formatOrderIdentity({
  required bool isTakeaway,
  required String rawInput,
}) {
  final cleaned = rawInput.trim();
  if (isTakeaway) {
    if (cleaned.isEmpty) return 'Takeaway';
    if (cleaned.toLowerCase().startsWith('takeaway')) return cleaned;
    return 'Takeaway: $cleaned';
  }
  if (cleaned.isEmpty) return 'Table 1';
  if (cleaned.toLowerCase().startsWith('table')) return cleaned;
  return 'Table $cleaned';
}

/// Dedicated Order Builder Screen (opened strictly via Navigation Drawer -> Add New Order)
class CreateOrderScreen extends StatefulWidget {
  final HotelCustomerBillEntry? existingOrder;

  const CreateOrderScreen({super.key, this.existingOrder});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  bool _isTakeaway = false;
  late final TextEditingController _identityController;
  final TextEditingController _totalTablesSetupController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final existing = widget.existingOrder;
    if (existing != null) {
      _isTakeaway = existing.tableOrToken.toLowerCase().startsWith('takeaway');
      _identityController = TextEditingController(text: existing.tableOrToken);
    } else {
      _identityController = TextEditingController(text: '1');
    }
  }

  @override
  void dispose() {
    _identityController.dispose();
    _totalTablesSetupController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppThemeProvider>();
    final lang = context.watch<AppLanguageProvider>().currentLanguage;
    final provider = context.watch<ChaiHotelProvider>();
    final targetOrder = provider.targetOrder ?? widget.existingOrder;

    final maxTables = provider.totalTables;
    final rawInput = _identityController.text.trim();
    final isNumericFormatValid = _isTakeaway || ChaiHotelProvider.isValidTableCode(rawInput);
    final isWithinTableLimit = _isTakeaway || ChaiHotelProvider.isValidTableCode(rawInput, maxTables: maxTables);

    final resolvedIdentity = targetOrder != null
        ? targetOrder.tableOrToken
        : formatOrderIdentity(
            isTakeaway: _isTakeaway,
            rawInput: rawInput,
          );

    final isTableReserved = targetOrder == null &&
        !_isTakeaway &&
        provider.hasConfiguredTotalTables &&
        isWithinTableLimit &&
        provider.isTableReserved(resolvedIdentity);

    String? validationError;
    if (targetOrder == null && !_isTakeaway) {
      if (!provider.hasConfiguredTotalTables) {
        validationError = AppStrings.setTotalTablesFirstMsg(lang);
      } else if (!isNumericFormatValid) {
        validationError = AppStrings.invalidTableIdMsg(lang);
      } else if (!isWithinTableLimit && maxTables != null) {
        validationError = AppStrings.tableExceedsTotalMsg(lang, maxTables);
      } else if (isTableReserved) {
        validationError = AppStrings.tableReservedMsg(lang, resolvedIdentity);
      }
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceCard,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          targetOrder != null ? AppStrings.addItemsPageTitle(lang) : AppStrings.newOrderPageTitle(lang),
          style: AppFonts.headline(context, color: AppColors.textPrimary).copyWith(fontSize: 19),
        ),
      ),
      body: Column(
        children: [
          if (targetOrder != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary),
              ),
              child: Row(
                children: [
                  Icon(Icons.playlist_add_rounded, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.addingToExistingOrder(
                        lang,
                        '${targetOrder.billNumber} (${targetOrder.tableOrToken})',
                      ),
                      style: AppFonts.body(context, color: AppColors.primaryDark)
                          .copyWith(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: validationError != null ? AppColors.negative : AppColors.surfaceBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.orderIdentitySectionLabel(lang),
                    style: AppFonts.body(context, color: AppColors.textSecondary).copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        avatar: Icon(
                          Icons.table_restaurant_rounded,
                          size: 16,
                          color: !_isTakeaway ? Colors.white : AppColors.textPrimary,
                        ),
                        label: Text(
                          AppStrings.orderTypeDineIn(lang),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: !_isTakeaway ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        selected: !_isTakeaway,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surfaceBackground,
                        onSelected: (_) => setState(() {
                          _isTakeaway = false;
                          if (!ChaiHotelProvider.isValidTableCode(_identityController.text)) {
                            _identityController.text = '1';
                          }
                        }),
                      ),
                      ChoiceChip(
                        avatar: Icon(
                          Icons.shopping_bag_rounded,
                          size: 16,
                          color: _isTakeaway ? Colors.white : AppColors.textPrimary,
                        ),
                        label: Text(
                          AppStrings.orderTypeTakeaway(lang),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _isTakeaway ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        selected: _isTakeaway,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surfaceBackground,
                        onSelected: (_) => setState(() {
                          _isTakeaway = true;
                          if (ChaiHotelProvider.isValidTableCode(_identityController.text)) {
                            _identityController.clear();
                          }
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (!_isTakeaway && !provider.hasConfiguredTotalTables)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withAlpha(110)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            AppStrings.totalTablesSetupTitle(lang),
                            style: AppFonts.title(context, weight: FontWeight.bold).copyWith(fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.totalTablesSetupDesc(lang),
                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  key: const Key('create_order_total_tables_input'),
                                  controller: _totalTablesSetupController,
                                  keyboardType: TextInputType.number,
                                  maxLength: 3,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(3),
                                  ],
                                  decoration: InputDecoration(
                                    isDense: true,
                                    counterText: '',
                                    labelText: AppStrings.totalTablesLabel(lang),
                                    hintText: AppStrings.totalTablesHint(lang),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () async {
                                  final parsed = int.tryParse(_totalTablesSetupController.text.trim()) ?? 0;
                                  if (parsed < 1 || parsed > 999) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(AppStrings.totalTablesRangeError(lang)),
                                        backgroundColor: AppColors.negative,
                                      ),
                                    );
                                    return;
                                  }
                                  await provider.setTotalTables(parsed);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(AppStrings.totalTablesSavedMsg(lang, parsed)),
                                      backgroundColor: AppColors.positive,
                                    ),
                                  );
                                },
                                child: Text(AppStrings.saveTablesBtn(lang)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  else
                    TextField(
                      key: const Key('order_identity_input'),
                      controller: _identityController,
                      keyboardType: _isTakeaway ? TextInputType.text : TextInputType.number,
                      maxLength: _isTakeaway ? 32 : 3,
                      inputFormatters: _isTakeaway
                          ? null
                          : [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        isDense: true,
                        counterText: '',
                        prefixIcon: Icon(
                          _isTakeaway ? Icons.person_outline_rounded : Icons.table_restaurant_rounded,
                          color: validationError != null ? AppColors.negative : AppColors.primary,
                          size: 19,
                        ),
                        suffixIcon: _isTakeaway
                            ? VoiceMicSuffixButton(
                                controller: _identityController,
                                prompt: AppStrings.speakHintLabel(lang),
                              )
                            : null,
                        labelText: _isTakeaway
                            ? AppStrings.takeawayCustomerLabel(lang)
                            : '${AppStrings.tableNumberLabel(lang)} (1-${maxTables ?? 999})',
                        hintText: _isTakeaway
                            ? AppStrings.takeawayCustomerHint(lang)
                            : AppStrings.tableIdFormatHint(lang, maxTables),
                      ),
                    ),
                  if (validationError != null && (_isTakeaway || provider.hasConfiguredTotalTables)) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.negativeLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.negative.withAlpha(120)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lock_clock_rounded, size: 16, color: AppColors.negative),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              validationError,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.negative,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (_isTakeaway) ...[
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.takeawayPaymentNote(lang),
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
          const Expanded(
            child: ChaiCatalogGrid(orderModeOnly: true),
          ),
          ActiveOrderBar(
            defaultTableOrToken: resolvedIdentity,
            hasPresetIdentity: targetOrder == null,
            isTakeawayPreset: _isTakeaway,
            blockedMessage: validationError,
            onOrderSaved: () {
              if (mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
