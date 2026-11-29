import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';

/// Interactive menu catalog grid with category chips, dynamic empty states, and add item dialog
class ChaiCatalogGrid extends StatelessWidget {
  const ChaiCatalogGrid({super.key});

  void _showAddItemDialog(BuildContext context) {
    final provider = context.read<ChaiHotelProvider>();
    final urduNameController = TextEditingController();
    final englishNameController = TextEditingController();
    final salePriceController = TextEditingController();
    final costPriceController = TextEditingController();
    String category = 'beverage';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                const Icon(Icons.add_circle_outline, color: AppColors.emeraldPrimary),
                const SizedBox(width: 8),
                Text('نیا آئٹم شامل کریں', style: AppFonts.urduTitle(fontSize: 18, weight: FontWeight.bold)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: urduNameController,
                    decoration: InputDecoration(
                      labelText: 'نام اردو میں (مثلاً سبز چائے)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: englishNameController,
                    decoration: InputDecoration(
                      labelText: 'نام انگریزی میں (e.g. Green Tea)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: category,
                    decoration: InputDecoration(
                      labelText: 'کیٹگری (Category)',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'beverage', child: Text('گرم چائے / مشروبات (Beverages)')),
                      DropdownMenuItem(value: 'kitchen', child: Text('کچن و ناشتہ (Kitchen / Food)')),
                      DropdownMenuItem(value: 'outsourced_vendor', child: Text('بیرونی تندور روٹی (Tandoor) ')),
                      DropdownMenuItem(value: 'bakery_resale', child: Text('بیکری و بسکٹ (Bakery / Resale)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => category = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: salePriceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'فروخت ریٹ (Rs)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: costPriceController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'لاگت / خرچ (Rs)',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('منسوخ', style: AppFonts.urduBody(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emeraldPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final urdu = urduNameController.text.trim();
                  final english = englishNameController.text.trim().isNotEmpty
                      ? englishNameController.text.trim()
                      : urdu;
                  final salePrice = double.tryParse(salePriceController.text.trim()) ?? 0.0;
                  final costPrice = double.tryParse(costPriceController.text.trim()) ?? (salePrice * 0.5);

                  if (urdu.isNotEmpty && salePrice > 0) {
                    await provider.addMenuItem(
                      name: english,
                      urduName: urdu,
                      category: category,
                      salePrice: salePrice,
                      vendorCostPrice: costPrice,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  }
                },
                child: Text('شامل کریں', style: AppFonts.urduBody(color: Colors.white, weight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final items = provider.menuItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Category Filter Chips + Add Item Action
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              _FilterChip(label: 'سب آئٹمز (All)', categoryKey: 'all', selected: provider.selectedCategory == 'all'),
              _FilterChip(label: 'گرم چائے (Beverages)', categoryKey: 'beverage', selected: provider.selectedCategory == 'beverage'),
              _FilterChip(label: 'کچن و ناشتہ (Kitchen)', categoryKey: 'kitchen', selected: provider.selectedCategory == 'kitchen'),
              _FilterChip(label: 'بیرونی روٹی (Tandoor)', categoryKey: 'outsourced_vendor', selected: provider.selectedCategory == 'outsourced_vendor'),
              _FilterChip(label: 'بیکری و بسکٹ (Bakery)', categoryKey: 'bakery_resale', selected: provider.selectedCategory == 'bakery_resale'),
              const SizedBox(width: 8),
              // Add Item Action Chip
              ActionChip(
                backgroundColor: AppColors.emeraldPrimary.withAlpha(25),
                side: const BorderSide(color: AppColors.emeraldPrimary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                avatar: const Icon(Icons.add, size: 16, color: AppColors.emeraldPrimary),
                label: Text(
                  '+ نیا آئٹم',
                  style: AppFonts.urduBody(fontSize: 12, color: AppColors.emeraldPrimary, weight: FontWeight.bold),
                ),
                onPressed: () => _showAddItemDialog(context),
              ),
            ],
          ),
        ),

        // Items Grid or Clean Dynamic Empty State
        if (items.isEmpty)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                const Icon(Icons.menu_book_rounded, size: 48, color: AppColors.emeraldPrimary),
                const SizedBox(height: 12),
                Text(
                  'اس کیٹگری میں کوئی آئٹم موجود نہیں ہے',
                  style: AppFonts.urduTitle(fontSize: 16, weight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'آپ اپنی مرضی کا نیا آئٹم بنا سکتے ہیں یا بنیادی مینو لوڈ کر سکتے ہیں',
                  textAlign: TextAlign.center,
                  style: AppFonts.urduBody(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emeraldPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text('+ نیا آئٹم شامل کریں', style: AppFonts.urduBody(fontSize: 13, color: Colors.white, weight: FontWeight.bold)),
                      onPressed: () => _showAddItemDialog(context),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.emeraldPrimary,
                        side: const BorderSide(color: AppColors.emeraldPrimary),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      icon: const Icon(Icons.playlist_add_check, size: 18),
                      label: Text('بنیادی مینو لوڈ کریں', style: AppFonts.urduBody(fontSize: 13, weight: FontWeight.bold)),
                      onPressed: () => provider.loadStarterMenu(),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.45,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: items.length,
            itemBuilder: (ctx, index) {
              final item = items[index];
              final cartItem = provider.cart[item.id];
              final count = cartItem?.quantity ?? 0;

              return InkWell(
                onTap: () => provider.addToCart(item),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: count > 0 ? AppColors.emeraldContainer.withAlpha(60) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: count > 0 ? AppColors.emeraldPrimary : Colors.grey.shade200,
                      width: count > 0 ? 1.8 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(6),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.urduName,
                                  style: AppFonts.urduTitle(fontSize: 15, weight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  item.name,
                                  style: AppFonts.englishBody(fontSize: 11, color: Colors.grey[600]),
                                  maxLines: 1,
                                ),
                              ],
                            ),
                          ),
                          if (count > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.emeraldPrimary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                            ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Rs. ${item.salePrice.toStringAsFixed(0)}',
                            style: AppFonts.tabularFigures(
                              fontSize: 16,
                              weight: FontWeight.bold,
                              color: AppColors.emeraldPrimary,
                            ),
                          ),
                          Row(
                            children: [
                              if (count > 0) ...[
                                InkWell(
                                  onTap: () => provider.decrementFromCart(item),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.remove, size: 16),
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.emeraldPrimary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add, size: 16, color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String categoryKey;
  final bool selected;

  const _FilterChip({
    required this.label,
    required this.categoryKey,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ChaiHotelProvider>();
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label, style: AppFonts.urduBody(fontSize: 12, color: selected ? Colors.white : Colors.black87)),
        selected: selected,
        selectedColor: AppColors.emeraldPrimary,
        checkmarkColor: Colors.white,
        backgroundColor: Colors.grey.shade100,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onSelected: (_) => provider.setCategory(categoryKey),
      ),
    );
  }
}
