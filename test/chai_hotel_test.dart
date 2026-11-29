import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:bachat_app/core/database/app_database.dart';
import 'package:bachat_app/features/chai_hotel/presentation/chai_hotel_provider.dart';

void main() {
  late AppDatabase db;
  late ChaiHotelProvider provider;

  setUp(() {
    // In-memory SQLite database for deterministic tests
    db = AppDatabase(NativeDatabase.memory());
    provider = ChaiHotelProvider(db);
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
  });

  group('Chai Hotel Module - Complete Operational & Accounting Test Suite', () {
    const bizId = 'biz_chai_hotel_test';

    test('1. Zero-Friction Milk Engine: (In - Left = Consumed) calculation', () async {
      // Morning Milk: 40 Liters @ Rs. 9,600 (Rs. 240/L)
      await db.recordMorningMilk(
        businessId: bizId,
        liters: 40.0,
        totalCost: 9600.0,
      );

      final entries = await db.watchMilkLedger(bizId).first;
      expect(entries.length, 1);
      final morningEntry = entries.first;
      expect(morningEntry.morningMilkInLiters, 40.0);
      expect(morningEntry.morningMilkCost, 9600.0);

      // Evening Milk Left: 4 Liters
      await db.recordEveningMilk(
        entryId: morningEntry.id,
        leftoverLiters: 4.0,
      );

      final updatedEntries = await db.watchMilkLedger(bizId).first;
      final closedEntry = updatedEntries.first;

      // Consumed: 40 - 4 = 36 Liters
      expect(closedEntry.consumedLiters, 36.0);
      // Cost: 36 * (9600 / 40) = 36 * 240 = Rs. 8,640
      expect(closedEntry.actualMilkCost, 8640.0);
      // Cups Yield: 36 * 6.5 = 234 cups
      expect(closedEntry.estimatedCups, 234);
    });

    test('2. Outsourced Roti Vendor: Order pass-through and 1-tap payout settlement', () async {
      // Seed Outsourced Roti Liability: 160 rotis @ Rs. 20 = Rs. 3,200
      await db.into(db.outsourcedRotiLedger).insert(
        OutsourcedRotiLedgerCompanion.insert(
          id: 'roti_batch_1',
          businessId: bizId,
          vendorName: 'مدینہ تندور والا',
          date: DateTime.now(),
          tokensFetched: 160,
          unitRate: 20.0,
          totalPayable: 3200.0,
        ),
      );

      final rotis = await db.watchOutsourcedRotiLedger(bizId).first;
      expect(rotis.length, 1);
      expect(rotis.first.totalPayable, 3200.0);
      expect(rotis.first.isPaid, false);

      // 1-Tap Payout Settlement: "Roti Wale Ko Ada Kiya"
      await db.markOutsourcedRotiPaid('roti_batch_1');

      final settledRotis = await db.watchOutsourcedRotiLedger(bizId).first;
      expect(settledRotis.first.isPaid, true);
      expect(settledRotis.first.paidAt, isNotNull);
    });

    test('3. Customer Granular Billing & Recipe Cost Snapshot', () async {
      provider.init(bizId);

      // Create sample menu items
      final chaiItem = ChaiMenuItemEntry(
        id: 'item_karak',
        businessId: bizId,
        name: 'Karak Chai',
        urduName: 'کڑک چائے',
        category: 'beverage',
        itemType: 'manufactured',
        salePrice: 50.0,
        vendorCostPrice: 25.0,
        isActive: true,
        createdAt: DateTime.now(),
      );

      final rotiItem = ChaiMenuItemEntry(
        id: 'item_roti',
        businessId: bizId,
        name: 'Tandoori Roti',
        urduName: 'تندوری روٹی',
        category: 'outsourced_vendor',
        itemType: 'outsourced_vendor',
        salePrice: 25.0,
        vendorCostPrice: 20.0,
        vendorName: 'مدینہ تندور والا',
        isActive: true,
        createdAt: DateTime.now(),
      );

      // Add to cart: 2 Karak Chai (Rs. 100) + 4 Tandoori Roti (Rs. 100) = Rs. 200 total
      provider.addToCart(chaiItem);
      provider.addToCart(chaiItem);
      provider.addToCart(rotiItem);
      provider.addToCart(rotiItem);
      provider.addToCart(rotiItem);
      provider.addToCart(rotiItem);

      expect(provider.cartTotal, 200.0);
      expect(provider.cartItemCount, 6);

      // Checkout bill
      await provider.checkoutBill(paymentStatus: 'paid_cash');

      // Verify bill in database
      final bills = await db.watchCustomerBills(bizId).first;
      expect(bills.length, 1);
      final bill = bills.first;
      expect(bill.totalAmount, 200.0);
      // Cost: (2 * 25) + (4 * 20) = 50 + 80 = 130.0
      expect(bill.totalCost, 130.0);
      // Gross Profit: 200 - 130 = 70.0
      expect(bill.grossProfit, 70.0);

      // Outsourced Roti accumulator automatically logged 4 rotis
      final rotiEntries = await db.watchOutsourcedRotiLedger(bizId).first;
      expect(rotiEntries.length, 1);
      expect(rotiEntries.first.tokensFetched, 4);
      expect(rotiEntries.first.totalPayable, 80.0);
    });

    test('4. Physical Stock Audit & Owner Ground Truth Calibration', () async {
      provider.init(bizId);

      // Insert initial raw material (16.0 Liters expected @ Rs. 240/L)
      await db.into(db.rawMaterialInventory).insert(
        RawMaterialInventoryCompanion.insert(
          id: 'test_mat_milk',
          businessId: bizId,
          name: 'Fresh Milk',
          urduName: 'تازہ دودھ',
          unit: 'liters',
          currentStock: const Value(16.0),
          latestPurchasePrice: const Value(240.0),
        ),
      );

      // Owner physically counts 13.5 Liters (2.5L shortage)
      final auditLog = await provider.auditStock(
        materialId: 'test_mat_milk',
        actualPhysicalCount: 13.5,
        auditedBy: 'علی مینیجر',
      );

      expect(auditLog, isNotNull);
      expect(auditLog!.expectedStock, 16.0);
      expect(auditLog.actualPhysicalStock, 13.5);
      expect(auditLog.varianceQuantity, -2.5);
      // Loss: 2.5 * 240 = Rs. 600
      expect(auditLog.varianceLossAmount, 600.0);

      // Ground truth authority verification: inventory calibrated to 13.5L
      final updatedMat = await (db.select(db.rawMaterialInventory)..where((t) => t.id.equals('test_mat_milk'))).getSingle();
      expect(updatedMat.currentStock, 13.5);
    });

    test('5. Operating Expenses (OpEx) Tracking', () async {
      provider.init(bizId);

      await provider.recordExpense(
        category: 'electricity',
        urduTitle: 'بجلی کا کمرشل بل (یونٹس)',
        amount: 3500.0,
        paymentMode: 'cash',
        notes: 'WAPDA Commercial Bill',
      );

      await provider.recordExpense(
        category: 'ice_consumables',
        urduTitle: 'روزانہ برف کی سلی',
        amount: 400.0,
        paymentMode: 'cash',
        notes: '2 Ice Blocks',
      );

      final expenses = await db.watchOperatingExpenses(bizId).first;
      expect(expenses.length, 2);
      final total = expenses.fold<double>(0.0, (acc, e) => acc + e.amount);
      expect(total, 3900.0);
    });

    test('6. Fixed Assets & Wear-and-Tear (CapEx & Breakage)', () async {
      provider.init(bizId);

      // Seed Glasses Asset
      await db.into(db.hotelFixedAssets).insert(
        HotelFixedAssetsCompanion.insert(
          id: 'asset_glasses',
          businessId: bizId,
          name: 'Glass Tumblers',
          urduName: 'شیشے کے گلاس',
          category: 'crockery_utensils',
          quantity: 100,
          purchaseCost: 10000.0,
          currentValuation: 10000.0,
        ),
      );

      // Log breakage of 6 glasses
      await provider.recordAssetDamage(
        assetId: 'asset_glasses',
        lossType: 'breakage_toot_phoot',
        damagedCount: 6,
        expenseAmount: 600.0,
        notes: '6 شیشے کے گلاس گاہک کے ہاتھ سے گر کر ٹوٹ گئے',
      );

      final losses = await (db.select(db.assetLossLogs)..where((t) => t.businessId.equals(bizId))).get();
      expect(losses.length, 1);
      expect(losses.first.itemsDamagedCount, 6);
      expect(losses.first.expenseAmount, 600.0);
    });

    test('7. Staff Attendance & Peshgi (Advance) Salary Settlement Formula', () async {
      provider.init(bizId);

      const staffId = 'staff_karigar_test';
      await db.into(db.hotelStaffMembers).insert(
        HotelStaffMembersCompanion.insert(
          id: staffId,
          businessId: bizId,
          name: 'محمد اسلم کاریگر',
          role: 'karigar',
          wageType: 'daily',
          wageRate: 1500.0,
        ),
      );

      // Staff worked 6 days
      for (int i = 0; i < 6; i++) {
        await provider.recordStaffAttendance(staffId: staffId, status: 'present');
      }

      // Staff took Rs. 2,000 Advance (Peshgi)
      await provider.recordStaffAdvance(
        staffId: staffId,
        amount: 2000.0,
        reason: 'گھر کے راشن کے لیے پیشگی',
      );

      // Automated Settlement Formula: (6 days * 1500) - 2000 = Rs. 7,000
      final settlement = await provider.getStaffSettlement(staffId);
      expect(settlement['totalDays'], 6.0);
      expect(settlement['grossEarned'], 9000.0);
      expect(settlement['totalPeshgi'], 2000.0);
      expect(settlement['netPayout'], 7000.0);
    });

    test('8. Daily Cash Drawer Reconciliation (Galla Bandi)', () async {
      provider.init(bizId);

      // Opening Cash: Rs. 2,000
      // Billed cash sales: Rs. 1,000
      await db.into(db.hotelCustomerBills).insert(
        HotelCustomerBillsCompanion.insert(
          id: 'bill_test_galla',
          businessId: bizId,
          billNumber: 'BILL-001',
          tableOrToken: const Value('Counter'),
          totalAmount: 1000.0,
          netAmount: 1000.0,
          paymentStatus: 'paid_cash',
        ),
      );

      // Cash expense payout: Rs. 200
      await db.recordOperatingExpense(
        businessId: bizId,
        category: 'ice_consumables',
        urduTitle: 'برف',
        amount: 200.0,
        paymentMode: 'cash',
      );

      // Expected Cash in Drawer = 2,000 + 1,000 - 200 = Rs. 2,800
      // Physical Drawer Count = Rs. 2,800
      final galla = await provider.reconcileGalla(
        morningOpeningCash: 2000.0,
        physicalCashCounted: 2800.0,
        notes: 'شام کی بندش',
      );

      expect(galla, isNotNull);
      expect(galla!.expectedCash, 2800.0);
      expect(galla.varianceAmount, 0.0);
      expect(galla.varianceStatus, 'BALANCED');
    });

    test('9. Dual-Track Profit & Loss: Booked Accrual vs Realized Cash', () async {
      provider.init(bizId);

      // Cash Paid Bill: Rs. 500 (Cost Rs. 250)
      await db.into(db.hotelCustomerBills).insert(
        HotelCustomerBillsCompanion.insert(
          id: 'bill_paid',
          businessId: bizId,
          billNumber: 'BILL-PAID',
          tableOrToken: const Value('Table 1'),
          totalAmount: 500.0,
          netAmount: 500.0,
          totalCost: const Value(250.0),
          paymentStatus: 'paid_cash',
        ),
      );

      // Unpaid Udhaar Bill: Rs. 300 (Cost Rs. 150)
      await db.into(db.hotelCustomerBills).insert(
        HotelCustomerBillsCompanion.insert(
          id: 'bill_udhaar',
          businessId: bizId,
          billNumber: 'BILL-UDHAAR',
          tableOrToken: const Value('Table 2'),
          totalAmount: 300.0,
          netAmount: 300.0,
          totalCost: const Value(150.0),
          paymentStatus: 'unpaid_udhaar',
        ),
      );

      final pnl = await provider.getDualTrackPnl();

      // Booked Total Sales: 500 + 300 = Rs. 800
      expect(pnl['bookedRevenue'], 800.0);
      // Direct Costs: 250 + 150 = Rs. 400
      expect(pnl['directCosts'], 400.0);
      // Booked Gross Profit: 800 - 400 = Rs. 400
      expect(pnl['bookedGrossProfit'], 400.0);

      // Realized Cash Sales: Only Rs. 500
      expect(pnl['realizedRevenue'], 500.0);
      // Unrealized Profit locked in Udhaar: Rs. 150 (300 sale - 150 cost)
      expect(pnl['unrealizedProfit'], 150.0);
    });
  });
}
