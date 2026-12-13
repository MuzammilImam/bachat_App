import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/pansari_entities.dart';
import '../pansari_viewmodel.dart';

/// 1-Tap Daily Petty Cash Expense Dialog (§9.2)
class PansariPettyExpenseDialog extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;

  const PansariPettyExpenseDialog({
    super.key,
    required this.vm,
    required this.lang,
  });

  @override
  State<PansariPettyExpenseDialog> createState() =>
      _PansariPettyExpenseDialogState();
}

class _PansariPettyExpenseDialogState extends State<PansariPettyExpenseDialog> {
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _titleCtrl = TextEditingController();
  String _selectedCategory = PansariExpensePreset.presets.first.key;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    return AlertDialog(
      title: Text(AppStrings.pansariExpenseQuickBtn(widget.lang)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('pansari_expense_amount_input'),
              controller: _amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isUrdu ? 'رقم (Rs) *' : 'Amount (Rs) *',
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: PansariExpensePreset.presets.map((p) {
                final selected = _selectedCategory == p.key;
                return ChoiceChip(
                  label: Text(isUrdu ? p.urduLabel : p.englishLabel),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = p.key);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: isUrdu ? 'تفصیل (اختیاری)' : 'Note (Optional)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          key: const Key('pansari_expense_save_btn'),
          onPressed: () async {
            final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
            if (amt <= 0) return;
            final preset = PansariExpensePreset.presets
                .firstWhere((p) => p.key == _selectedCategory);
            final title = _titleCtrl.text.trim().isNotEmpty
                ? _titleCtrl.text.trim()
                : (isUrdu ? preset.urduLabel : preset.englishLabel);
            await widget.vm.recordPettyExpense(
              category: _selectedCategory,
              title: title,
              amount: amt,
              deductsFromGalla: _selectedCategory != 'damaged_writeoff',
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(AppStrings.save(widget.lang)),
        ),
      ],
    );
  }
}

/// 3-Second Add Customer / Distributor Dialog (§4.1)
class PansariQuickAddContactDialog extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;
  final String contactType;

  const PansariQuickAddContactDialog({
    super.key,
    required this.vm,
    required this.lang,
    this.contactType = 'CUSTOMER',
  });

  @override
  State<PansariQuickAddContactDialog> createState() =>
      _PansariQuickAddContactDialogState();
}

class _PansariQuickAddContactDialogState
    extends State<PansariQuickAddContactDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _streetCtrl = TextEditingController();
  final TextEditingController _limitCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    final isDist = widget.contactType == 'DISTRIBUTOR';
    return AlertDialog(
      title: Text(
        isDist
            ? (isUrdu ? 'نیا ڈسٹریبیوٹر / وین' : 'Add Distributor')
            : AppStrings.pansariQuickAddCustBtn(widget.lang),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('pansari_contact_name_input'),
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: isUrdu ? 'نام *' : 'Name *',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('pansari_contact_phone_input'),
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              inputFormatters: const [PakistanPhoneInputFormatter()],
              decoration: InputDecoration(
                labelText: isUrdu ? 'موبائل / واٹس ایپ (03XXXXXXXXX) *' : 'Phone / WhatsApp (03XXXXXXXXX) *',
                hintText: '03001234567',
              ),
            ),
            if (!isDist) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _streetCtrl,
                decoration: InputDecoration(
                  labelText: AppStrings.pansariStreetLabel(widget.lang),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('pansari_contact_limit_input'),
                controller: _limitCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: AppStrings.pansariCreditLimitLabel(widget.lang),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          key: const Key('pansari_contact_save_btn'),
          onPressed: () async {
            final name = _nameCtrl.text.trim();
            final phone = _phoneCtrl.text.trim();
            if (name.isEmpty || phone.isEmpty) return;
            final limit = double.tryParse(_limitCtrl.text.trim()) ?? 0.0;
            final id = await widget.vm.quickAddContact(
              name: name,
              phone: phone,
              contactType: widget.contactType,
              streetAddress: _streetCtrl.text.trim(),
              creditLimit: limit,
            );
            if (context.mounted) Navigator.pop(context, id);
          },
          child: Text(AppStrings.save(widget.lang)),
        ),
      ],
    );
  }
}

/// Checkout to Customer Udhaar Dialog (with Over-Limit Warning & Partial Cash Paid Today)
class PansariUdhaarCheckoutDialog extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;

  const PansariUdhaarCheckoutDialog({
    super.key,
    required this.vm,
    required this.lang,
  });

  @override
  State<PansariUdhaarCheckoutDialog> createState() =>
      _PansariUdhaarCheckoutDialogState();
}

class _PansariUdhaarCheckoutDialogState
    extends State<PansariUdhaarCheckoutDialog> {
  final TextEditingController _paidTodayCtrl = TextEditingController();
  String? _selectedCustomerId;

  @override
  void initState() {
    super.initState();
    _selectedCustomerId = widget.vm.selectedCustomerId;
  }

  @override
  void dispose() {
    _paidTodayCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    final customers = widget.vm.allKhataAccounts
        .where((a) => a.contact.contactType != 'DISTRIBUTOR')
        .toList();
    final paidToday = double.tryParse(_paidTodayCtrl.text.trim()) ?? 0.0;
    final selectedAcc = _selectedCustomerId != null
        ? customers
            .where((c) => c.contact.id == _selectedCustomerId)
            .firstOrNull
        : null;
    final overLimit = _selectedCustomerId != null &&
        widget.vm.willCustomerExceedCreditLimit(
          _selectedCustomerId!,
          paidToday: paidToday,
        );

    return AlertDialog(
      title: Text(AppStrings.pansariUdhaarBtn(widget.lang)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${AppStrings.pansariTotalPayable(widget.lang)} Rs. ${widget.vm.cartTotal.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const Key('pansari_udhaar_customer_dropdown'),
              initialValue: _selectedCustomerId,
              isExpanded: true,
              hint: Text(isUrdu ? 'گاہک منتخب کریں' : 'Select Customer'),
              items: customers
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.contact.id,
                      child: Text(
                        '${c.contact.name} (Rs. ${c.ledger.currentBalance.toStringAsFixed(0)})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedCustomerId = v),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              icon: const Icon(Icons.person_add_rounded, size: 18),
              label: Text(AppStrings.pansariQuickAddCustBtn(widget.lang)),
              onPressed: () async {
                final newId = await showDialog<String>(
                  context: context,
                  builder: (_) => PansariQuickAddContactDialog(
                    vm: widget.vm,
                    lang: widget.lang,
                  ),
                );
                if (newId != null && mounted) {
                  setState(() => _selectedCustomerId = newId);
                }
              },
            ),
            TextField(
              key: const Key('pansari_udhaar_paid_today_input'),
              controller: _paidTodayCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: isUrdu
                    ? 'آج نقد جمع رقم (اختیاری Rs)'
                    : 'Cash Paid Today (Optional Rs)',
              ),
            ),
            if (overLimit && selectedAcc != null) ...[
              const SizedBox(height: 10),
              Container(
                key: const Key('pansari_over_limit_warning_box'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.shade200,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber.shade800, width: 1.5),
                ),
                child: Text(
                  AppStrings.pansariOverLimitWarn(
                    widget.lang,
                    selectedAcc.contact.name,
                    selectedAcc.ledger.currentBalance +
                        widget.vm.cartTotal -
                        paidToday,
                    selectedAcc.ledger.creditLimit,
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          key: const Key('pansari_udhaar_confirm_btn'),
          onPressed: _selectedCustomerId == null
              ? null
              : () async {
                  await widget.vm.checkoutUdhaar(
                    customerId: _selectedCustomerId!,
                    cashPaidToday: paidToday,
                  );
                  if (context.mounted) Navigator.pop(context, true);
                },
          child: Text(AppStrings.save(widget.lang)),
        ),
      ],
    );
  }
}

/// Add Product & Variant Dialog (§2)
class PansariAddProductDialog extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;

  const PansariAddProductDialog({
    super.key,
    required this.vm,
    required this.lang,
  });

  @override
  State<PansariAddProductDialog> createState() =>
      _PansariAddProductDialogState();
}

class _PansariAddProductDialogState extends State<PansariAddProductDialog> {
  final TextEditingController _brandCtrl = TextEditingController();
  final TextEditingController _catCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _urduCtrl = TextEditingController();
  final TextEditingController _sizeCtrl = TextEditingController(text: '1 Kg');
  final TextEditingController _unitCtrl = TextEditingController(text: 'pcs');
  final TextEditingController _barcodeCtrl = TextEditingController();
  final TextEditingController _packQtyCtrl = TextEditingController(text: '12');
  final TextEditingController _ctnCostCtrl = TextEditingController();
  final TextEditingController _unitCostCtrl = TextEditingController();
  final TextEditingController _salePriceCtrl = TextEditingController();
  final TextEditingController _stockCtrl = TextEditingController(text: '0');

  String _inventoryType = 'packaged';
  bool _isKeyStaple = false;
  bool _isSachet = false;
  bool _isSpeedDial = false;

  @override
  void dispose() {
    _brandCtrl.dispose();
    _catCtrl.dispose();
    _nameCtrl.dispose();
    _urduCtrl.dispose();
    _sizeCtrl.dispose();
    _unitCtrl.dispose();
    _barcodeCtrl.dispose();
    _packQtyCtrl.dispose();
    _ctnCostCtrl.dispose();
    _unitCostCtrl.dispose();
    _salePriceCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    return AlertDialog(
      title: Text(AppStrings.pansariAddProductBtn(widget.lang)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('pansari_add_brand_input'),
              controller: _brandCtrl,
              decoration: InputDecoration(
                labelText: isUrdu ? 'برینڈ (مثلاً National) *' : 'Brand (e.g. National) *',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('pansari_add_cat_input'),
              controller: _catCtrl,
              decoration: InputDecoration(
                labelText: isUrdu ? 'کیٹیگری (مثلاً Spices) *' : 'Category (e.g. Spices) *',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('pansari_add_name_input'),
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: isUrdu ? 'آئٹم نام *' : 'Product Name *',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _urduCtrl,
              decoration: InputDecoration(
                labelText: isUrdu ? 'اردو نام' : 'Urdu Name (Optional)',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Text(isUrdu ? 'پیکڈ SKU' : 'Packaged'),
                    selected: _inventoryType == 'packaged',
                    onSelected: (_) => setState(() => _inventoryType = 'packaged'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Text(isUrdu ? 'کھلا / وزن' : 'Loose (Kg/g)'),
                    selected: _inventoryType == 'loose',
                    onSelected: (_) {
                      setState(() {
                        _inventoryType = 'loose';
                        _unitCtrl.text = 'kg';
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _sizeCtrl,
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'سائز' : 'Size Label',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _unitCtrl,
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'یونٹ' : 'Unit',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _packQtyCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'کارٹن پیک' : 'Units / Ctn',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _ctnCostCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'کارٹن قیمت' : 'Carton Cost',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('pansari_add_cost_input'),
                    controller: _unitCostCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'خرید ریٹ *' : 'Unit Cost *',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: const Key('pansari_add_sale_input'),
                    controller: _salePriceCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'سیل ریٹ *' : 'Sale Price *',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _stockCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'موجودہ اسٹاک' : 'Initial Stock',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _barcodeCtrl,
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'بارکوڈ' : 'Barcode',
                    ),
                  ),
                ),
              ],
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(isUrdu ? 'اسپیڈ ڈائل میں دکھائیں' : 'Show in Top Speed-Dial'),
              value: _isSpeedDial,
              onChanged: (v) => setState(() => _isSpeedDial = v ?? false),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(isUrdu ? 'اہم اسٹیپل (شام آڈٹ)' : 'Key Staple (Daily Audit)'),
              value: _isKeyStaple,
              onChanged: (v) => setState(() => _isKeyStaple = v ?? false),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(isUrdu ? 'ساشے فاسٹ بار' : 'Sachet Fast Bar'),
              value: _isSachet,
              onChanged: (v) => setState(() => _isSachet = v ?? false),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          key: const Key('pansari_add_product_save_btn'),
          onPressed: () async {
            final brand = _brandCtrl.text.trim();
            final cat = _catCtrl.text.trim();
            final name = _nameCtrl.text.trim();
            final sale = double.tryParse(_salePriceCtrl.text.trim()) ?? 0.0;
            if (brand.isEmpty || cat.isEmpty || name.isEmpty || sale <= 0) {
              return;
            }
            final pack = double.tryParse(_packQtyCtrl.text.trim()) ?? 1.0;
            final ctnCost = double.tryParse(_ctnCostCtrl.text.trim()) ?? 0.0;
            final unitCost = double.tryParse(_unitCostCtrl.text.trim()) ??
                (pack > 0 ? ctnCost / pack : 0.0);
            final initStock = double.tryParse(_stockCtrl.text.trim()) ?? 0.0;
            final sku =
                '${brand.substring(0, brand.length >= 3 ? 3 : brand.length).toUpperCase()}-${DateTime.now().millisecondsSinceEpoch % 10000}';
            await widget.vm.addProductWithVariant(
              brandName: brand,
              category: cat,
              productName: name,
              urduName: _urduCtrl.text.trim().isNotEmpty
                  ? _urduCtrl.text.trim()
                  : name,
              inventoryType: _inventoryType,
              skuCode: sku,
              variantName: _sizeCtrl.text.trim(),
              sizeLabel: _sizeCtrl.text.trim(),
              unit: _unitCtrl.text.trim().isNotEmpty
                  ? _unitCtrl.text.trim()
                  : 'pcs',
              barcode: _barcodeCtrl.text.trim(),
              cartonPackQty: pack,
              cartonCost: ctnCost > 0 ? ctnCost : unitCost * pack,
              purchasePrice: unitCost,
              salePrice: sale,
              initialStock: initStock,
              isSachetFastBar: _isSachet,
              isKeyStaple: _isKeyStaple,
              isSpeedDial: _isSpeedDial,
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(AppStrings.save(widget.lang)),
        ),
      ],
    );
  }
}

/// Add Wholesale Tier / Khas Ghaak Custom Deal Dialog (§2.3)
class PansariAddDealDialog extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;

  const PansariAddDealDialog({
    super.key,
    required this.vm,
    required this.lang,
  });

  @override
  State<PansariAddDealDialog> createState() => _PansariAddDealDialogState();
}

class _PansariAddDealDialogState extends State<PansariAddDealDialog> {
  String? _variantId;
  String _dealType = 'quantity_tier';
  String? _customerId;
  final TextEditingController _minQtyCtrl = TextEditingController(text: '1');
  final TextEditingController _unitPriceCtrl = TextEditingController();
  final TextEditingController _labelCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.vm.catalogItems.isNotEmpty) {
      _variantId = widget.vm.catalogItems.first.variant.id;
    }
  }

  @override
  void dispose() {
    _minQtyCtrl.dispose();
    _unitPriceCtrl.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    final items = widget.vm.catalogItems;
    final customers = widget.vm.allKhataAccounts
        .where((a) => a.contact.contactType != 'DISTRIBUTOR')
        .toList();

    return AlertDialog(
      title: Text(AppStrings.pansariAddDealBtn(widget.lang)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _variantId,
              isExpanded: true,
              items: items
                  .map((c) => DropdownMenuItem(
                        value: c.variant.id,
                        child: Text(c.displayName(isUrdu),
                            overflow: TextOverflow.ellipsis),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _variantId = v),
              decoration: InputDecoration(
                labelText: isUrdu ? 'آئٹم منتخب کریں' : 'Select Variant',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Text(isUrdu ? 'ہول سیل مقدار' : 'Qty Tier'),
                    selected: _dealType == 'quantity_tier',
                    onSelected: (_) =>
                        setState(() => _dealType = 'quantity_tier'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Text(isUrdu ? 'خاص گاہک ریٹ' : 'Khas Ghaak'),
                    selected: _dealType == 'customer_custom',
                    onSelected: (_) =>
                        setState(() => _dealType = 'customer_custom'),
                  ),
                ),
              ],
            ),
            if (_dealType == 'customer_custom') ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _customerId,
                isExpanded: true,
                hint: Text(isUrdu ? 'گاہک منتخب کریں' : 'Select Customer'),
                items: customers
                    .map((c) => DropdownMenuItem(
                          value: c.contact.id,
                          child: Text(c.contact.name),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _customerId = v),
              ),
            ],
            const SizedBox(height: 8),
            TextField(
              controller: _minQtyCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isUrdu ? 'کم از کم مقدار' : 'Min Quantity',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _unitPriceCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isUrdu ? 'ڈیل یونٹ ریٹ (Rs)' : 'Deal Unit Price (Rs)',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _labelCtrl,
              decoration: InputDecoration(
                labelText: isUrdu ? 'ڈیل کا نام (مثلاً 50 کلو بوری)' : 'Deal Label',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          onPressed: _variantId == null
              ? null
              : () async {
                  final minQ = double.tryParse(_minQtyCtrl.text.trim()) ?? 1.0;
                  final price =
                      double.tryParse(_unitPriceCtrl.text.trim()) ?? 0.0;
                  if (price <= 0) return;
                  await widget.vm.saveDeal(
                    variantId: _variantId!,
                    dealType: _dealType,
                    contactId:
                        _dealType == 'customer_custom' ? _customerId : null,
                    minQuantity: minQ,
                    dealUnitPrice: price,
                    dealTotalPrice: minQ > 1 ? minQ * price : null,
                    label: _labelCtrl.text.trim().isNotEmpty
                        ? _labelCtrl.text.trim()
                        : 'Special Deal',
                  );
                  if (context.mounted) Navigator.pop(context);
                },
          child: Text(AppStrings.save(widget.lang)),
        ),
      ],
    );
  }
}

/// Distributor Invoice & Wapsi / Expiry Damage Claim Dialog (§7)
class PansariDistributorClaimDialog extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;
  final String? preselectedSupplierId;

  const PansariDistributorClaimDialog({
    super.key,
    required this.vm,
    required this.lang,
    this.preselectedSupplierId,
  });

  @override
  State<PansariDistributorClaimDialog> createState() =>
      _PansariDistributorClaimDialogState();
}

class _PansariDistributorClaimDialogState
    extends State<PansariDistributorClaimDialog> {
  String? _supplierId;
  int _cycleDays = 7;
  final TextEditingController _invCtrl = TextEditingController();
  final TextEditingController _deliveryAmtCtrl =
      TextEditingController(text: '0');
  final TextEditingController _claimAmtCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _supplierId = widget.preselectedSupplierId ??
        (widget.vm.distributorKhataAccounts.isNotEmpty
            ? widget.vm.distributorKhataAccounts.first.contact.id
            : null);
  }

  @override
  void dispose() {
    _invCtrl.dispose();
    _deliveryAmtCtrl.dispose();
    _claimAmtCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    final suppliers = widget.vm.distributorKhataAccounts;

    return AlertDialog(
      title: Text(AppStrings.pansariRecordClaimBtn(widget.lang)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _supplierId,
              isExpanded: true,
              hint: Text(isUrdu ? 'ڈسٹریبیوٹر منتخب کریں' : 'Select Distributor'),
              items: suppliers
                  .map((s) => DropdownMenuItem(
                        value: s.contact.id,
                        child: Text(s.contact.name),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _supplierId = v),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _invCtrl,
              decoration: InputDecoration(
                labelText: isUrdu ? 'انوائس نمبر *' : 'Invoice # *',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [0, 7, 15].map((days) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(days == 0 ? 'COD' : '${days}d'),
                    selected: _cycleDays == days,
                    onSelected: (_) => setState(() => _cycleDays = days),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _deliveryAmtCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isUrdu ? 'بل رقم (اختیاری Rs)' : 'Delivery Bill Amount (Optional)',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('pansari_claim_amount_input'),
              controller: _claimAmtCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isUrdu ? 'واپسی / ٹوٹ پھوٹ کلیم (Rs) *' : 'Expiry / Damage Claim (Rs) *',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesCtrl,
              decoration: InputDecoration(
                labelText: isUrdu ? 'تفصیل (مثلاً 4 ایکسپائرڈ ڈبے)' : 'Claim Notes (e.g. 4 MilkPak Expired)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          key: const Key('pansari_claim_save_btn'),
          onPressed: _supplierId == null
              ? null
              : () async {
                  final inv = _invCtrl.text.trim();
                  final delAmt =
                      double.tryParse(_deliveryAmtCtrl.text.trim()) ?? 0.0;
                  final clmAmt =
                      double.tryParse(_claimAmtCtrl.text.trim()) ?? 0.0;
                  if (inv.isEmpty || (delAmt <= 0 && clmAmt <= 0)) return;
                  await widget.vm.recordDistributorInvoiceAndClaim(
                    supplierId: _supplierId!,
                    invoiceNumber: inv,
                    paymentCycleDays: _cycleDays,
                    deliveryAmount: delAmt,
                    claimAmount: clmAmt,
                    claimNotes: _notesCtrl.text.trim(),
                  );
                  if (context.mounted) Navigator.pop(context);
                },
          child: Text(AppStrings.save(widget.lang)),
        ),
      ],
    );
  }
}

/// Simple Amount Entry Dialog (for Payment / Recovery / Buy List)
class PansariAmountInputDialog extends StatefulWidget {
  final String title;
  final String hint;
  final String confirmLabel;

  const PansariAmountInputDialog({
    super.key,
    required this.title,
    required this.hint,
    required this.confirmLabel,
  });

  @override
  State<PansariAmountInputDialog> createState() =>
      _PansariAmountInputDialogState();
}

class _PansariAmountInputDialogState extends State<PansariAmountInputDialog> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        autofocus: true,
        decoration: InputDecoration(labelText: widget.hint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final val = double.tryParse(_ctrl.text.trim());
            Navigator.pop(context, val);
          },
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Custom Buy List Item Dialog
class PansariAddBuyListDialog extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;

  const PansariAddBuyListDialog({
    super.key,
    required this.vm,
    required this.lang,
  });

  @override
  State<PansariAddBuyListDialog> createState() =>
      _PansariAddBuyListDialogState();
}

class _PansariAddBuyListDialogState extends State<PansariAddBuyListDialog> {
  final TextEditingController _itemCtrl = TextEditingController();
  final TextEditingController _qtyCtrl = TextEditingController();
  final TextEditingController _supCtrl = TextEditingController();

  @override
  void dispose() {
    _itemCtrl.dispose();
    _qtyCtrl.dispose();
    _supCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    return AlertDialog(
      title: Text(isUrdu ? 'منڈی لسٹ میں شامل کریں' : 'Add to Buy List'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _itemCtrl,
            decoration: InputDecoration(
              labelText: isUrdu ? 'آئٹم کا نام *' : 'Item Name *',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _qtyCtrl,
            decoration: InputDecoration(
              labelText: isUrdu ? 'مطلوبہ مقدار (مثلاً 2 بوریاں) *' : 'Needed Qty (e.g. 2 Cartons) *',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _supCtrl,
            decoration: InputDecoration(
              labelText: isUrdu ? 'سپلائر (اختیاری)' : 'Supplier (Optional)',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_itemCtrl.text.trim().isEmpty || _qtyCtrl.text.trim().isEmpty) {
              return;
            }
            await widget.vm.addBuyListItem(
              itemName: _itemCtrl.text.trim(),
              neededQtyLabel: _qtyCtrl.text.trim(),
              supplierName: _supCtrl.text.trim(),
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(AppStrings.save(widget.lang)),
        ),
      ],
    );
  }
}

/// Monthly Fixed Overhead Config Dialog (Tier 2 Prorated / 30 days)
class PansariOverheadConfigDialog extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;

  const PansariOverheadConfigDialog({
    super.key,
    required this.vm,
    required this.lang,
  });

  @override
  State<PansariOverheadConfigDialog> createState() =>
      _PansariOverheadConfigDialogState();
}

class _PansariOverheadConfigDialogState
    extends State<PansariOverheadConfigDialog> {
  late final TextEditingController _rentCtrl;
  late final TextEditingController _elecCtrl;
  late final TextEditingController _commCtrl;

  @override
  void initState() {
    super.initState();
    final cfg = widget.vm.overheadConfig;
    _rentCtrl = TextEditingController(
        text: cfg != null ? cfg.monthlyRent.toStringAsFixed(0) : '0');
    _elecCtrl = TextEditingController(
        text: cfg != null ? cfg.monthlyElectricity.toStringAsFixed(0) : '0');
    _commCtrl = TextEditingController(
        text: cfg != null
            ? cfg.monthlyCommitteeAndEquip.toStringAsFixed(0)
            : '0');
  }

  @override
  void dispose() {
    _rentCtrl.dispose();
    _elecCtrl.dispose();
    _commCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    return AlertDialog(
      title: Text(AppStrings.pansariOverheadTitle(widget.lang)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('pansari_ovh_rent_input'),
              controller: _rentCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isUrdu ? 'ماہانہ دکان کرایہ (Rs)' : 'Monthly Shop Rent (Rs)',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('pansari_ovh_elec_input'),
              controller: _elecCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isUrdu ? 'ماہانہ بجلی بل (Rs)' : 'Monthly Electricity (Rs)',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('pansari_ovh_comm_input'),
              controller: _commCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isUrdu ? 'کمیٹی / مرمت (Rs)' : 'Committee / Equipment (Rs)',
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isUrdu
                    ? 'ایپ ہر ماہ کے خرچے کو 30 دن پر تقسیم کر کے روزانہ خالص منافع دکھاتی ہے'
                    : 'Prorated across 30 days automatically in Daily Net Operating Profit',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          key: const Key('pansari_ovh_save_btn'),
          onPressed: () async {
            await widget.vm.saveOverheadConfig(
              monthlyRent: double.tryParse(_rentCtrl.text.trim()) ?? 0.0,
              monthlyElectricity: double.tryParse(_elecCtrl.text.trim()) ?? 0.0,
              monthlyCommitteeAndEquip:
                  double.tryParse(_commCtrl.text.trim()) ?? 0.0,
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(AppStrings.save(widget.lang)),
        ),
      ],
    );
  }
}

/// Optional Barcode Entry / Scanner Dialog (§2.2 & §12.1)
class PansariBarcodeEntryDialog extends StatefulWidget {
  final AppLanguage lang;

  const PansariBarcodeEntryDialog({super.key, required this.lang});

  @override
  State<PansariBarcodeEntryDialog> createState() =>
      _PansariBarcodeEntryDialogState();
}

class _PansariBarcodeEntryDialogState extends State<PansariBarcodeEntryDialog> {
  final TextEditingController _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    return AlertDialog(
      title: Text(isUrdu ? 'بارکوڈ / SKU اسکین' : 'Barcode / SKU Lookup'),
      content: TextField(
        controller: _codeCtrl,
        autofocus: true,
        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
        decoration: InputDecoration(
          labelText: isUrdu ? 'بارکوڈ نمبر یا SKU' : 'Enter Barcode or SKU',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _codeCtrl.text.trim()),
          child: Text(AppStrings.pansariEnterBtn(widget.lang)),
        ),
      ],
    );
  }
}

/// Create Bachat Rashan Bundle Dialog (Spec §2.3 #4)
class PansariAddBundleDialog extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;

  const PansariAddBundleDialog({
    super.key,
    required this.vm,
    required this.lang,
  });

  @override
  State<PansariAddBundleDialog> createState() => _PansariAddBundleDialogState();
}

class _PansariAddBundleDialogState extends State<PansariAddBundleDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _urduCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();
  final Map<String, double> _selectedQty = {};

  @override
  void dispose() {
    _nameCtrl.dispose();
    _urduCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  double get _computedRetailTotal {
    double total = 0.0;
    for (final c in widget.vm.catalogItems) {
      final qty = _selectedQty[c.variant.id] ?? 0.0;
      if (qty > 0) {
        total += c.variant.salePrice * qty;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    final items = widget.vm.catalogItems;
    final retail = _computedRetailTotal;

    return AlertDialog(
      title: Text(AppStrings.pansariAddBundleBtn(widget.lang)),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('pansari_bundle_name_input'),
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: isUrdu
                      ? 'بنڈل نام (مثلاً ماہانہ راشن ڈیل) *'
                      : 'Bundle Name (e.g. Rashan Deal #2) *',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _urduCtrl,
                decoration: InputDecoration(
                  labelText: isUrdu ? 'اردو نام' : 'Urdu Name (Optional)',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('pansari_bundle_price_input'),
                controller: _priceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: isUrdu ? 'ڈیل قیمت (Rs) *' : 'Deal Bundle Price (Rs) *',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${isUrdu ? "خوردہ کل قیمت:" : "Retail Total:"} Rs. ${retail.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              ...items.map((c) {
                final qty = _selectedQty[c.variant.id] ?? 0.0;
                return Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${c.displayName(isUrdu)} (Rs.${c.variant.salePrice.toStringAsFixed(0)})',
                        style: const TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      key: Key('bundle_dec_${c.variant.skuCode}'),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.remove_circle_outline, size: 20),
                      onPressed: qty > 0
                          ? () => setState(() {
                                if (qty <= 1) {
                                  _selectedQty.remove(c.variant.id);
                                } else {
                                  _selectedQty[c.variant.id] = qty - 1;
                                }
                              })
                          : null,
                    ),
                    Text(qty.toStringAsFixed(0),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(
                      key: Key('bundle_inc_${c.variant.skuCode}'),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.add_circle_outline, size: 20),
                      onPressed: () => setState(() {
                        _selectedQty[c.variant.id] = qty + 1;
                      }),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          key: const Key('pansari_bundle_save_btn'),
          onPressed: () async {
            final name = _nameCtrl.text.trim();
            final price = double.tryParse(_priceCtrl.text.trim()) ?? 0.0;
            final bundleItems = _selectedQty.entries
                .where((e) => e.value > 0)
                .map((e) => (variantId: e.key, quantity: e.value))
                .toList();
            if (name.isEmpty || price <= 0 || bundleItems.isEmpty) return;
            await widget.vm.createRashanBundle(
              bundleName: name,
              urduName: _urduCtrl.text.trim().isNotEmpty
                  ? _urduCtrl.text.trim()
                  : name,
              bundlePrice: price,
              retailTotal: retail > 0 ? retail : price,
              items: bundleItems,
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(AppStrings.save(widget.lang)),
        ),
      ],
    );
  }
}

/// Delivery Van Invoice & COD / 7 / 15-Day Payment Cycle Dialog (Spec §7.1)
class PansariVanInvoiceDialog extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;
  final PansariVariantEntry variant;

  const PansariVanInvoiceDialog({
    super.key,
    required this.vm,
    required this.lang,
    required this.variant,
  });

  @override
  State<PansariVanInvoiceDialog> createState() =>
      _PansariVanInvoiceDialogState();
}

class _PansariVanInvoiceDialogState extends State<PansariVanInvoiceDialog> {
  final TextEditingController _cartonsCtrl = TextEditingController(text: '1');
  late final TextEditingController _cartonCostCtrl;
  final TextEditingController _invoiceCtrl = TextEditingController();
  final TextEditingController _cashPaidCtrl = TextEditingController(text: '0');

  String? _supplierId;
  int _cycleDays = 0; // 0 = COD, 7, 15
  bool _isFreeBonus = false;

  @override
  void initState() {
    super.initState();
    _cartonCostCtrl = TextEditingController(
      text: widget.variant.cartonCost.toStringAsFixed(0),
    );
    if (widget.vm.distributorKhataAccounts.isNotEmpty) {
      _supplierId = widget.vm.distributorKhataAccounts.first.contact.id;
    }
  }

  @override
  void dispose() {
    _cartonsCtrl.dispose();
    _cartonCostCtrl.dispose();
    _invoiceCtrl.dispose();
    _cashPaidCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = widget.lang == AppLanguage.urdu;
    final suppliers = widget.vm.distributorKhataAccounts;

    return AlertDialog(
      title: Text(
        isUrdu ? 'وین انوائس / ادائیگی موڈ' : 'Receive Van Invoice',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              key: const Key('pansari_van_supplier_dropdown'),
              initialValue: _supplierId,
              isExpanded: true,
              hint: Text(isUrdu
                  ? 'ڈسٹریبیوٹر منتخب کریں (اختیاری)'
                  : 'Select Distributor (Optional)'),
              items: suppliers
                  .map((s) => DropdownMenuItem(
                        value: s.contact.id,
                        child: Text(s.contact.name),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _supplierId = v),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('pansari_van_invoice_no_input'),
              controller: _invoiceCtrl,
              decoration: InputDecoration(
                labelText: isUrdu ? 'انوائس نمبر' : 'Invoice Number',
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [0, 7, 15].map((days) {
                return ChoiceChip(
                  key: Key('van_cycle_$days'),
                  label: Text(days == 0 ? 'COD (0d)' : '$days Days'),
                  selected: _cycleDays == days,
                  onSelected: (_) => setState(() => _cycleDays = days),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('pansari_van_cartons_input'),
                    controller: _cartonsCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'کارٹن تعداد' : 'Cartons',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _cartonCostCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: isUrdu ? 'کارٹن قیمت' : 'Carton Cost',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('pansari_van_cash_paid_input'),
              controller: _cashPaidCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: isUrdu
                    ? 'وین کو نقد ادائیگی (Rs)'
                    : 'Cash Paid to Van (Rs)',
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(isUrdu ? 'فری بونس اسکیم (Rs.0)' : 'Free Bonus Scheme (Rs.0)'),
              value: _isFreeBonus,
              onChanged: (v) => setState(() => _isFreeBonus = v ?? false),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel(widget.lang)),
        ),
        ElevatedButton(
          key: const Key('pansari_van_invoice_save_btn'),
          onPressed: () async {
            final cartons = double.tryParse(_cartonsCtrl.text.trim()) ?? 0.0;
            final cost = double.tryParse(_cartonCostCtrl.text.trim()) ??
                widget.variant.cartonCost;
            final cashPaid = double.tryParse(_cashPaidCtrl.text.trim()) ?? 0.0;
            if (cartons <= 0) return;
            await widget.vm.receiveVanInward(
              variant: widget.variant,
              cartonsReceived: cartons,
              overrideCartonCost: cost,
              isFreeBonus: _isFreeBonus,
              supplierId: _supplierId,
              invoiceNumber: _invoiceCtrl.text.trim(),
              paymentCycleDays: _cycleDays,
              cashPaidToVan: cashPaid,
            );
            if (context.mounted) Navigator.pop(context, true);
          },
          child: Text(AppStrings.save(widget.lang)),
        ),
      ],
    );
  }
}
