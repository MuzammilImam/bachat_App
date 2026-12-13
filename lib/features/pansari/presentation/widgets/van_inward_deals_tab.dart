import 'package:flutter/material.dart';
import '../../../../core/localization/app_language_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../pansari_viewmodel.dart';
import 'pansari_dialogs.dart';

/// Brand-First Delivery Van Inward, Carton Unpacking, Free Bonus Scheme,
/// Quantity/Customer Deals & Bachat Rashan Bundles (§2).
class VanInwardDealsTab extends StatefulWidget {
  final PansariViewModel vm;
  final AppLanguage lang;

  const VanInwardDealsTab({
    super.key,
    required this.vm,
    required this.lang,
  });

  @override
  State<VanInwardDealsTab> createState() => _VanInwardDealsTabState();
}

class _VanInwardDealsTabState extends State<VanInwardDealsTab> {
  String _selectedBrand = 'ALL';

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final lang = widget.lang;
    final isUrdu = lang == AppLanguage.urdu;
    final brands = ['ALL', ...vm.brands];
    final items = _selectedBrand == 'ALL'
        ? vm.catalogItems
        : vm.catalogItems
            .where((i) => i.product.brandName == _selectedBrand)
            .toList();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // Top Action Row
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                key: const Key('pansari_add_sku_btn'),
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => PansariAddProductDialog(vm: vm, lang: lang),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(AppStrings.pansariAddProductBtn(lang)),
              ),
            ),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                key: const Key('pansari_add_deal_btn'),
                onPressed: vm.catalogItems.isEmpty
                    ? null
                    : () => showDialog(
                          context: context,
                          builder: (_) =>
                              PansariAddDealDialog(vm: vm, lang: lang),
                        ),
                icon: const Icon(Icons.local_offer_outlined),
                label: Text(AppStrings.pansariAddDealBtn(lang)),
              ),
            ),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                key: const Key('pansari_add_bundle_btn'),
                onPressed: vm.catalogItems.isEmpty
                    ? null
                    : () => showDialog(
                          context: context,
                          builder: (_) =>
                              PansariAddBundleDialog(vm: vm, lang: lang),
                        ),
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(AppStrings.pansariAddBundleBtn(lang)),
              ),
            ),
            if (vm.catalogItems.isEmpty)
              SizedBox(
                height: 48,
                child: FilledButton.tonalIcon(
                  onPressed: vm.loadStarterCatalog,
                  icon: const Icon(Icons.bolt_rounded),
                  label: Text(AppStrings.pansariLoadStarterBtn(lang)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Brand-First Delivery Van Filter Strip (§2.2)
        Text(
          AppStrings.pansariVanInwardTitle(lang),
          style: AppFonts.title(context),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: brands.length,
            itemBuilder: (ctx, idx) {
              final b = brands[idx];
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  key: Key('van_brand_$b'),
                  label: Text(b == 'ALL'
                      ? (isUrdu ? 'تمام برینڈز' : 'All Brands')
                      : b),
                  selected: _selectedBrand == b,
                  onSelected: (_) => setState(() => _selectedBrand = b),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        // SKU List with 1-Tap Carton Unpack & Free Bonus Goods
        ...items.map((item) {
          final v = item.variant;
          final p = item.product;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${p.brandName} · ${item.displayName(isUrdu)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: item.isLowStock
                              ? AppColors.negativeLight
                              : AppColors.positiveLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${v.currentStock.toStringAsFixed(1)} ${v.unit}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: item.isLowStock
                                ? AppColors.negative
                                : AppColors.positive,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${p.category} · 1 Ctn = ${v.cartonPackQty.toStringAsFixed(0)} ${v.unit} · Cost Rs.${v.purchasePrice.toStringAsFixed(0)} · Sale Rs.${v.salePrice.toStringAsFixed(0)} (+Rs.${item.unitProfit.toStringAsFixed(0)})',
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          key: Key('unpack_ctn_${v.skuCode}'),
                          onPressed: () async {
                            final res = await vm.receiveVanInward(
                              variant: v,
                              cartonsReceived: 1,
                            );
                            if (res != null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '+${res.unitsAdded.toStringAsFixed(0)} ${v.unit} unpacked @ Rs.${res.incomingUnitCost.toStringAsFixed(0)}',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.local_shipping_outlined,
                              size: 18),
                          label: Text(AppStrings.pansariUnpackCtnBtn(lang)),
                        ),
                      ),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          key: Key('free_bonus_${v.skuCode}'),
                          onPressed: () async {
                            final res = await vm.receiveVanInward(
                              variant: v,
                              cartonsReceived: 1,
                              isFreeBonus: true,
                            );
                            if (res != null && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '+${res.unitsAdded.toStringAsFixed(0)} ${v.unit} Free Bonus (Rs. 0 Cost)',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.card_giftcard_rounded,
                              size: 18),
                          label: Text(AppStrings.pansariFreeBonusBtn(lang)),
                        ),
                      ),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          key: Key('van_invoice_${v.skuCode}'),
                          onPressed: () => showDialog(
                            context: context,
                            builder: (_) => PansariVanInvoiceDialog(
                              vm: vm,
                              lang: lang,
                              variant: v,
                            ),
                          ),
                          icon: const Icon(Icons.receipt_long_outlined,
                              size: 18),
                          label: Text(isUrdu
                              ? 'وین انوائس / ادھار'
                              : 'Van Invoice'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),

        // Active Wholesale & Khas Ghaak Deals
        if (vm.deals.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(AppStrings.pansariDealsTitle(lang),
              style: AppFonts.title(context)),
          const SizedBox(height: 6),
          ...vm.deals.map((d) => Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  leading: Icon(Icons.local_offer_rounded,
                      color: AppColors.primary),
                  title: Text(d.label),
                  subtitle: Text(
                    '${d.dealType == 'customer_custom' ? 'Khas Ghaak' : 'Qty >= ${d.minQuantity.toStringAsFixed(0)}'} · Rs.${d.dealUnitPrice.toStringAsFixed(0)}/unit',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => vm.deleteDeal(d.id),
                  ),
                ),
              )),
        ],

        // Bachat Rashan Bundles
        if (vm.bundlesWithItems.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(AppStrings.pansariBundlesTitle(lang),
              style: AppFonts.title(context)),
          const SizedBox(height: 6),
          ...vm.bundlesWithItems.map((b) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.inventory_2_rounded,
                      color: AppColors.positive),
                  title: Text(
                    isUrdu ? b.bundle.urduName : b.bundle.bundleName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Retail Rs.${b.bundle.retailTotal.toStringAsFixed(0)} -> Deal Rs.${b.bundle.bundlePrice.toStringAsFixed(0)} (Save Rs.${b.bundleSavings.toStringAsFixed(0)})',
                  ),
                ),
              )),
        ],
      ],
    );
  }
}
