import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';

/// Floating bottom bar when customer cart has items
class ActiveOrderBar extends StatelessWidget {
  const ActiveOrderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final count = provider.cartItemCount;
    final total = provider.cartTotal;

    if (count == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(30),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count آئٹمز منتخب ہیں',
                  style: AppFonts.urduBody(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  'Rs. ${total.toStringAsFixed(0)}',
                  style: AppFonts.tabularFigures(
                    fontSize: 22,
                    weight: FontWeight.bold,
                    color: AppColors.emeraldPrimary,
                  ),
                ),
              ],
            ),
            const Spacer(),
            TextButton(
              onPressed: () => provider.clearCart(),
              child: Text('خالی کریں', style: AppFonts.urduBody(fontSize: 12, color: Colors.red)),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emeraldPrimary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.flash_on, size: 20),
              label: Text(
                'بل بنائیں (Cash)',
                style: AppFonts.urduBody(fontSize: 14, color: Colors.white, weight: FontWeight.bold),
              ),
              onPressed: () {
                provider.checkoutBill(paymentStatus: 'paid_cash');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('بل کامیابی سے بن گیا! کل رقم: Rs. ${total.toStringAsFixed(0)}'),
                    backgroundColor: AppColors.jamaGreen,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
