import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/typography/app_fonts.dart';
import '../chai_hotel_provider.dart';

/// Dedicated Separate Screen for Outsourced Roti Vendor Payables
class OutsourcedRotiScreen extends StatefulWidget {
  const OutsourcedRotiScreen({super.key});

  @override
  State<OutsourcedRotiScreen> createState() => _OutsourcedRotiScreenState();
}

class _OutsourcedRotiScreenState extends State<OutsourcedRotiScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChaiHotelProvider>();
    final entries = provider.rotiEntries;
    final unpaidTotal = provider.totalUnpaidRotiPayable;
    final totalRotis = provider.todayRotisFetched;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'بیرونی روٹی کا حساب (Outsourced Vendor)',
          style: AppFonts.urduTitle(fontSize: 18, color: Colors.white),
        ),
        backgroundColor: AppColors.emeraldPrimary,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'آج (Today)'),
            Tab(text: 'اس ہفتے (Week)'),
            Tab(text: 'اس مہینے (Month)'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Vendor Summary Header Card
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surfaceBase,
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'وینڈر: مدینہ تندور والا',
                              style: AppFonts.urduTitle(fontSize: 16, weight: FontWeight.bold),
                            ),
                            Text(
                              'آئٹم: تندوری روٹی (فکسڈ ریٹ Rs. 20)',
                              style: AppFonts.urduBody(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: unpaidTotal > 0 ? AppColors.udhaarRed : AppColors.jamaGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            unpaidTotal > 0 ? 'غیر ادا شدہ' : 'کلیئر',
                            style: AppFonts.urduBody(fontSize: 12, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatColumn(
                          label: 'کل روٹیاں لائی گئیں',
                          value: '$totalRotis ٹوکن',
                          color: AppColors.emeraldPrimary,
                        ),
                        const _StatColumn(
                          label: 'فی روٹی ریٹ',
                          value: 'Rs. 20.0',
                          color: Colors.blueGrey,
                        ),
                        _StatColumn(
                          label: 'کل رقم واجب الادا',
                          value: 'Rs. ${unpaidTotal.toStringAsFixed(0)}',
                          color: unpaidTotal > 0 ? AppColors.udhaarRed : AppColors.jamaGreen,
                        ),
                      ],
                    ),
                    if (unpaidTotal > 0) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.jamaGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.check_circle, size: 20),
                          label: Text(
                            'روٹی والے کو Rs. ${unpaidTotal.toStringAsFixed(0)} ادا کیا (Mark Paid)',
                            style: AppFonts.urduBody(fontSize: 14, color: Colors.white, weight: FontWeight.bold),
                          ),
                          onPressed: () {
                            for (final e in entries.where((x) => !x.isPaid)) {
                              provider.markRotiPaid(e.id);
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('روٹی والے کا کھاتہ ادا کر کے گلے سے کٹوتی کر لی گئی!'),
                                backgroundColor: AppColors.jamaGreen,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Ledger Transactions List
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Text('کوئی ٹوکن ریکارڈ موجود نہیں', style: AppFonts.urduBody(fontSize: 14)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: entries.length,
                    itemBuilder: (ctx, index) {
                      final item = entries[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: item.isPaid ? AppColors.jamaGreen.withAlpha(20) : AppColors.udhaarRed.withAlpha(20),
                            child: Icon(
                              item.isPaid ? Icons.check : Icons.access_time,
                              color: item.isPaid ? AppColors.jamaGreen : AppColors.udhaarRed,
                            ),
                          ),
                          title: Text(
                            '${item.tokensFetched} روٹیاں (@ Rs. ${item.unitRate.toStringAsFixed(0)})',
                            style: AppFonts.urduTitle(fontSize: 14, weight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'تاریخ: ${item.date.day}-${item.date.month}-${item.date.year} | وینڈر: ${item.vendorName}',
                            style: AppFonts.urduBody(fontSize: 11, color: Colors.grey[600]),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Rs. ${item.totalPayable.toStringAsFixed(0)}',
                                style: AppFonts.tabularFigures(
                                  fontSize: 15,
                                  weight: FontWeight.bold,
                                  color: item.isPaid ? AppColors.jamaGreen : AppColors.udhaarRed,
                                ),
                              ),
                              Text(
                                item.isPaid ? 'ادا شدہ' : 'غیر ادا شدہ',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: item.isPaid ? AppColors.jamaGreen : AppColors.udhaarRed,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppFonts.urduBody(fontSize: 11, color: Colors.grey[600])),
        const SizedBox(height: 4),
        Text(value, style: AppFonts.tabularFigures(fontSize: 16, weight: FontWeight.bold, color: color)),
      ],
    );
  }
}
