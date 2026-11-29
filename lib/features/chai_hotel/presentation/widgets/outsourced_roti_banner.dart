import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';
import '../screens/outsourced_roti_screen.dart';

/// Banner for External Outsourced Roti Vendor (Madina Tandoor)
class OutsourcedRotiBanner extends StatelessWidget {
  const OutsourcedRotiBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final unpaidPayable = provider.totalUnpaidRotiPayable;
    final totalRotis = provider.todayRotisFetched;
    final unpaidEntries = provider.rotiEntries.where((e) => !e.isPaid).toList();

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const OutsourcedRotiScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: unpaidPayable > 0 ? AppColors.udhaarRed.withAlpha(15) : AppColors.jamaGreen.withAlpha(15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: unpaidPayable > 0 ? AppColors.udhaarRed.withAlpha(60) : AppColors.jamaGreen.withAlpha(60),
            width: 1.2,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: unpaidPayable > 0 ? AppColors.udhaarRed : AppColors.jamaGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.breakfast_dining, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'بیرونی روٹی واجب الادا (Outsourced Vendor)',
                              style: AppFonts.urduTitle(fontSize: 14, weight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: unpaidPayable > 0 ? AppColors.udhaarRed : AppColors.jamaGreen,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              unpaidPayable > 0 ? 'غیر ادا شدہ' : 'ادا شدہ',
                              style: AppFonts.urduBody(fontSize: 11, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'وینڈر: مدینہ تندور والا | $totalRotis روٹیاں آرڈر پر لائی گئیں (@ Rs. 20)',
                        style: AppFonts.urduBody(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('روٹی والے کو دینا ہے:', style: AppFonts.urduBody(fontSize: 11, color: Colors.grey[600])),
                    Text(
                      'Rs. ${unpaidPayable.toStringAsFixed(0)}',
                      style: AppFonts.tabularFigures(
                        fontSize: 20,
                        weight: FontWeight.w800,
                        color: unpaidPayable > 0 ? AppColors.udhaarRed : AppColors.jamaGreen,
                      ),
                    ),
                  ],
                ),
                if (unpaidPayable > 0 && unpaidEntries.isNotEmpty)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.jamaGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: Text(
                      'روٹی والے کو ادا کیا',
                      style: AppFonts.urduBody(fontSize: 12, color: Colors.white, weight: FontWeight.bold),
                    ),
                    onPressed: () {
                      for (final entry in unpaidEntries) {
                        provider.markRotiPaid(entry.id);
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('روٹی والے کا کھاتہ ادا کر کے کلیئر کر دیا گیا (Rs. ${unpaidPayable.toStringAsFixed(0)})'),
                          backgroundColor: AppColors.jamaGreen,
                        ),
                      );
                    },
                  )
                else
                  Text(
                    'تفصیلات دیکھیں ➔',
                    style: AppFonts.urduBody(fontSize: 13, color: AppColors.emeraldPrimary, weight: FontWeight.bold),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
