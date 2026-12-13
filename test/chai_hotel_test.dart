import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:bachat_app/core/database/app_database.dart';
import 'package:bachat_app/core/localization/app_language_provider.dart';
import 'package:bachat_app/core/localization/app_strings.dart';
import 'package:bachat_app/core/localization/bilingual_translator.dart';
import 'package:bachat_app/core/services/share_service.dart';
import 'package:bachat_app/core/services/voice_input_service.dart';
import 'package:bachat_app/features/chai_hotel/presentation/chai_hotel_provider.dart';
import 'package:bachat_app/features/chai_hotel/presentation/widgets/ingredient_unit_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late ChaiHotelProvider provider;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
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

    test('10. Multi-Round Running Table/Charpai Tab + Settle & Breakdown', () async {
      provider.init(bizId);

      final chai = ChaiMenuItemEntry(
        id: 'item_chai_tab',
        businessId: bizId,
        name: 'Doodh Patti',
        urduName: 'دودھ پتی',
        category: 'beverage',
        itemType: 'manufactured',
        salePrice: 80.0,
        vendorCostPrice: 40.0,
        isActive: true,
        createdAt: DateTime.now(),
      );

      // Round 1 on Table 4: 2 Doodh Patti = Rs. 160
      provider.addToCart(chai);
      provider.addToCart(chai);
      await provider.addToRunningTab(tableOrToken: 'Table 4');
      await Future.delayed(const Duration(milliseconds: 20));

      expect(provider.openTableTabs.length, 1);
      final openTab = provider.openTableTabs.first;
      expect(openTab.netAmount, 160.0);

      // Round 2 on same Table 4: +1 Doodh Patti = Rs. 240 total
      provider.addToCart(chai);
      await provider.addToRunningTab(existingBillId: openTab.id, tableOrToken: 'Table 4');
      await Future.delayed(const Duration(milliseconds: 20));

      final updatedTab = (await db.watchCustomerBills(bizId).first).firstWhere((b) => b.id == openTab.id);
      expect(updatedTab.netAmount, 240.0);
      expect(updatedTab.grossProfit, 120.0);

      final lineItems = await provider.getBillItems(openTab.id);
      expect(lineItems.length, 2);

      // Settle via digital payment
      await provider.settleCustomerBill(openTab.id, paymentStatus: 'paid_digital');
      await Future.delayed(const Duration(milliseconds: 20));
      expect(provider.openTableTabs.length, 0);
    });

    test('11. Milk Spoilage (Doodh Phatna) deducts milk & logs wastage without fake sales', () async {
      provider.init(bizId);
      await provider.recordMorningMilk(20.0, 4000.0); // Rs. 200/L
      await Future.delayed(const Duration(milliseconds: 20));

      await provider.recordMilkSpoilage(spoiledLiters: 2.0, expenseTitle: 'Milk Spoiled');
      await Future.delayed(const Duration(milliseconds: 20));

      final milk = provider.latestMilkEntry!;
      expect(milk.morningMilkInLiters, 18.0);
      expect(provider.todayExpensesTotal, 400.0);
      expect(provider.todaySales, 0.0);
    });

    test('12. Material Purchase Inflation % + Low-Stock Smart Buy List', () async {
      provider.init(bizId);

      await provider.addRawMaterial(
        name: 'Tea Leaves',
        urduName: 'پتی',
        unit: 'kg',
        currentStock: 1.5,
        pricePerUnit: 1200.0,
        minThreshold: 3.0,
      );
      await Future.delayed(const Duration(milliseconds: 20));

      // Low stock detected & Smart Buy List suggests buying (6 - 1.5 = 4.5kg)
      expect(provider.lowStockMaterials.length, 1);
      expect(provider.smartBuyList.first.suggestedQty, 4.5);

      final matId = provider.rawMaterials.first.id;
      // Restock 5kg at higher Rs. 1,500/kg -> +25% inflation
      final inflationPct = await provider.recordMaterialPurchase(
        materialId: matId,
        quantityBought: 5.0,
        pricePerUnit: 1500.0,
      );
      expect(inflationPct, 25.0);
      await Future.delayed(const Duration(milliseconds: 20));
      expect(provider.rawMaterials.first.currentStock, 6.5);
      expect(provider.lowStockMaterials.length, 0);
    });

    test('13. Staff Half-Day (0.5) Attendance + Confirm Salary Settlement clears advances', () async {
      provider.init(bizId);
      await provider.addStaffMember(name: 'Bilal', role: 'helper', wageRate: 1000.0);
      await Future.delayed(const Duration(milliseconds: 20));
      final staffId = provider.staff.first.id;

      await provider.recordStaffAttendance(staffId: staffId, status: 'present');   // +1.0
      await provider.recordStaffAttendance(staffId: staffId, status: 'half_day');  // +0.5 -> 1.5 days = Rs. 1500
      await provider.recordStaffAdvance(staffId: staffId, amount: 400.0);          // -Rs. 400

      final paid = await provider.settleAndClearStaffSalary(staffId: staffId, staffName: 'Bilal');
      expect(paid, 1100.0);

      // Advances marked deducted -> next check shows 0 advances remaining
      final after = await provider.getStaffSettlement(staffId);
      expect(after['totalPeshgi'], 0.0);
    });

    test('14. Period Dual-Track P&L (daily/weekly/monthly) & Menu Availability Toggle', () async {
      provider.init(bizId);

      await provider.addMenuItem(
        name: 'Mango Shake',
        urduName: 'مینگو شیک',
        category: 'cold_drink',
        salePrice: 150.0,
        vendorCostPrice: 70.0,
      );
      await Future.delayed(const Duration(milliseconds: 20));
      expect(provider.menuItems.length, 1);

      await provider.toggleMenuItemActive(provider.menuItems.first.id, false);
      await Future.delayed(const Duration(milliseconds: 20));
      expect(provider.menuItems.length, 0);

      final monthlyPnl = await provider.getPeriodDualTrackPnl(period: 'monthly');
      expect(monthlyPnl.containsKey('bookedNetProfit'), true);
      expect(monthlyPnl.containsKey('realizedCashProfit'), true);
    });

    test('15. 3-Way Production Reconciliation (§10.5: Milk Yield vs Counter vs Billed Cups)', () async {
      provider.init(bizId);

      // Morning 10L @ 2200 -> Evening 2L left => Consumed 8L => ~52 estimated cups
      await provider.recordMorningMilk(10.0, 2200.0);
      await Future.delayed(const Duration(milliseconds: 20));
      await provider.recordEveningMilk(provider.milkEntries.first.id, 2.0);
      await Future.delayed(const Duration(milliseconds: 20));

      await provider.addMenuItem(
        name: 'Special Chai',
        urduName: 'سپیشل چائے',
        category: 'tea',
        salePrice: 60.0,
        vendorCostPrice: 25.0,
      );
      await Future.delayed(const Duration(milliseconds: 20));

      final teaItem = provider.menuItems.first;
      for (int i = 0; i < 40; i++) {
        provider.addToCart(teaItem);
      }
      await provider.checkoutBill(paymentStatus: 'paid_cash');
      await provider.setCounterCupsPoured(50);
      await Future.delayed(const Duration(milliseconds: 30));

      final recon = provider.threeWayReconciliation;
      expect(recon['milkYieldCups'], 52);
      expect(recon['counterCupsPoured'], 50);
      expect(recon['billedTeaCups'], 40);
      expect(recon['unbilledGap'], 10); // Counter 50 - Billed 40 = 10 unbilled cups
    });

    test('16. 360° Double-Sided Customer & Supplier Khata + Live Cross-Shop Portfolio Rollup', () async {
      final shop1 = await db.createNewBusiness(name: 'Test Chai 1', businessType: 'CHAI_HOTEL');
      provider.init(shop1.id);
      final milkmanId = await db.createContactAndLedger(
        businessId: shop1.id,
        name: 'Javed Dairy Milkman',
        phone: '03001112223',
        contactType: 'DISTRIBUTOR',
      );
      final regularCustomerId = await db.createContactAndLedger(
        businessId: shop1.id,
        name: 'Tariq Mechanic',
        contactType: 'CUSTOMER',
      );

      // Supplier credit bill Rs. 3000 -> -3000 payable, then partial Rs. 1000 payment -> -2000 payable
      await provider.addKhataTransaction(
        contactId: milkmanId,
        txType: 'SUPPLIER_BILL',
        amount: 3000.0,
        notes: 'Morning Milk Supply',
      );
      await provider.addKhataTransaction(
        contactId: milkmanId,
        txType: 'SUPPLIER_PAY',
        amount: 1000.0,
      );

      // Customer Udhaar Rs. 600 -> +600 receivable, payment Rs. 200 -> +400 receivable
      await provider.addKhataTransaction(contactId: regularCustomerId, txType: 'DEBIT', amount: 600.0);
      await provider.addKhataTransaction(contactId: regularCustomerId, txType: 'CREDIT', amount: 200.0);
      await Future.delayed(const Duration(milliseconds: 40));

      expect(provider.totalShopReceivables, 400.0);
      expect(provider.totalShopPayables, 2000.0);

      // Cross-Shop balance works across 2nd business too
      final shop2 = await db.createNewBusiness(name: 'Tariq Bookshop', businessType: 'BOOKSHOP_UNIFORM');
      await db.recordLedgerTransaction(
        businessId: shop2.id,
        contactId: regularCustomerId,
        txType: 'DEBIT',
        amount: 1500.0,
      );
      final consolidated = await db.getContactConsolidatedBalance(regularCustomerId);
      expect(consolidated, 1900.0);

      // Verify live portfolio metrics aggregate across active shops
      await provider.addMenuItem(
        name: 'Chai',
        urduName: 'چائے',
        category: 'tea',
        salePrice: 60.0,
        vendorCostPrice: 20.0,
      );
      await Future.delayed(const Duration(milliseconds: 20));
      provider.addToCart(provider.menuItems.first);
      await provider.checkoutBill(paymentStatus: 'paid_cash');

      final livePortfolio = await db.getLivePortfolioMetrics();
      expect(livePortfolio['totalSales'], 60.0);
      expect(livePortfolio['totalNetProfit'], 40.0);
      expect((livePortfolio['branches'] as List).length, 2);
    });

    test('17. Total Tables bound, Numeric-only Table ID limit (max 3 digits), Active Table Reservation lock & Order Item Update', () async {
      final realShop = await db.createNewBusiness(name: 'Test Chai 17', businessType: 'CHAI_HOTEL');
      provider.init(realShop.id);
      await provider.setTotalTables(30);
      await provider.addMenuItem(
        name: 'Karak Chai',
        urduName: 'کڑک چائے',
        category: 'beverage',
        salePrice: 50.0,
        vendorCostPrice: 20.0,
      );
      await provider.addMenuItem(
        name: 'Bun Maska',
        urduName: 'بن مسکہ',
        category: 'bakery_resale',
        salePrice: 70.0,
        vendorCostPrice: 35.0,
      );
      await Future.delayed(const Duration(milliseconds: 30));

      // Numeric-only Table ID check: 1, 2, 30 valid when totalTables=30; letters (1d, 2d) and >30 (31, 100) rejected
      expect(ChaiHotelProvider.isValidTableCode('1', maxTables: 30), true);
      expect(ChaiHotelProvider.isValidTableCode('30', maxTables: 30), true);
      expect(ChaiHotelProvider.isValidTableCode('1d', maxTables: 30), false);
      expect(ChaiHotelProvider.isValidTableCode('100', maxTables: 30), false);
      expect(ChaiHotelProvider.isValidTableCode('100', maxTables: 150), true);
      expect(ChaiHotelProvider.isValidTableCode('1000', maxTables: 999), false);

      // Direct checkout for Table 100 when totalTables=30 throws StateError
      final chai = provider.menuItems.firstWhere((m) => m.name == 'Karak Chai');
      final bun = provider.menuItems.firstWhere((m) => m.name == 'Bun Maska');
      provider.addToCart(chai);
      await expectLater(
        () => provider.checkoutBill(paymentStatus: 'open_tab', tableOrToken: 'Table 100'),
        throwsStateError,
      );

      // Place an open Dine-In order on Table 2 (2x Karak Chai = Rs. 100) -> Table 2 becomes Reserved
      provider.addToCart(chai);
      await provider.checkoutBill(
        paymentStatus: 'open_tab',
        tableOrToken: 'Table 2',
      );
      await Future.delayed(const Duration(milliseconds: 20));

      expect(provider.isTableReserved('Table 2'), true);
      expect(provider.isTableReserved('Table 3'), false);

      // Creating a second order on reserved Table 2 throws TABLE_RESERVED
      provider.addToCart(bun);
      await expectLater(
        () => provider.checkoutBill(paymentStatus: 'open_tab', tableOrToken: 'Table 2'),
        throwsStateError,
      );
      provider.clearCart();

      // Update Table 2 order items atomically: remove Karak Chai, keep 1 Bun Maska (Rs. 70, profit 35)
      final order = provider.todayBills.first;
      await provider.saveUpdatedOrderLines(
        billId: order.id,
        lines: [
          EditableOrderLine(
            menuItemId: bun.id,
            itemName: bun.name,
            unitPrice: bun.salePrice,
            unitCost: bun.vendorCostPrice,
            quantity: 1,
          ),
        ],
      );
      await Future.delayed(const Duration(milliseconds: 20));

      final updatedOrder = provider.todayBills.first;
      expect(updatedOrder.netAmount, 70.0);
      expect(updatedOrder.grossProfit, 35.0);
      final updatedLines = await provider.getBillItems(order.id);
      expect(updatedLines.length, 1);
      expect(updatedLines.first.itemNameSnapshot, 'Bun Maska');

      // Multi-select category filter check
      provider.toggleCategory('beverage');
      expect(provider.menuItems.every((m) => m.category == 'beverage'), true);
      provider.toggleCategory('bakery_resale');
      expect(provider.menuItems.any((m) => m.name == 'Karak Chai'), true);
      expect(provider.menuItems.any((m) => m.name == 'Bun Maska'), true);
      provider.toggleCategory('all');
      expect(provider.selectedCategories.isEmpty, true);

      // Assign Table 2 to Udhaar with Customer Name + Phone + Optional Address -> updates Khata Receivable & allows settling via Digital later
      await provider.assignOrderToUdhaar(
        billId: order.id,
        customerName: 'Bilal Khan',
        phone: '03001234567',
        address: 'Shop 4 Main Bazar',
      );
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.todayBills.first.paymentStatus, 'unpaid_udhaar');
      expect(provider.totalShopReceivables, 70.0);
      expect(provider.isTableReserved('Table 2'), false);

      // Paying Udhaar later via Digital QR clears Khata Receivable to 0 & locks status!
      await provider.settleCustomerBill(order.id, paymentStatus: 'paid_digital');
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.totalShopReceivables, 0.0);
      expect(provider.todayBills.first.paymentStatus, 'paid_digital');
      await expectLater(
        () => provider.settleCustomerBill(order.id, paymentStatus: 'unpaid_udhaar'),
        throwsStateError,
      );
      await expectLater(
        () => provider.settleCustomerBill(order.id, paymentStatus: 'open_tab'),
        throwsStateError,
      );
    });

    test('18. Udhaar Tracker: 20+ day overdue detection, Partial Pay & Add More Udhaar', () async {
      final shop = await db.createNewBusiness(name: 'Test Udhaar Shop', businessType: 'CHAI_HOTEL');
      provider.init(shop.id);
      await provider.addMenuItem(
        name: 'Special Chai',
        urduName: 'سپیشل چائے',
        category: 'beverage',
        salePrice: 100.0,
        vendorCostPrice: 40.0,
      );
      await Future.delayed(const Duration(milliseconds: 20));

      provider.addToCart(provider.menuItems.first);
      provider.addToCart(provider.menuItems.first);
      provider.addToCart(provider.menuItems.first);
      provider.addToCart(provider.menuItems.first);
      provider.addToCart(provider.menuItems.first); // Rs. 500
      await provider.checkoutBill(paymentStatus: 'open_tab', tableOrToken: 'Takeaway: Tariq');
      await Future.delayed(const Duration(milliseconds: 20));

      final order = provider.todayBills.first;
      final contactId = (await provider.assignOrderToUdhaar(
        billId: order.id,
        customerName: 'Tariq',
        phone: '03112223334',
      ))!;
      await Future.delayed(const Duration(milliseconds: 20));

      expect(provider.totalShopReceivables, 500.0);
      expect(provider.overdue20UdhaarCount, 0);

      // Simulate 22 days elapsed on ledger & bill -> 20+ days overdue flag triggers!
      final backdated = DateTime.now().subtract(const Duration(days: 22));
      await (db.update(db.businessContactLedgers)
            ..where((t) => t.contactId.equals(contactId)))
          .write(BusinessContactLedgersCompanion(lastTxDate: Value(backdated)));
      await (db.update(db.hotelCustomerBills)
            ..where((t) => t.id.equals(order.id)))
          .write(HotelCustomerBillsCompanion(createdAt: Value(backdated)));
      await Future.delayed(const Duration(milliseconds: 30));

      expect(provider.overdue20UdhaarCount, 1);
      expect(provider.customerKhataAccounts.first.isOverdue20Days, true);

      // Pay partial amount Rs. 200 in due -> remaining becomes Rs. 300, bill remains unpaid_udhaar
      await provider.payPartialUdhaar(
        contactId: contactId,
        amount: 200.0,
        paymentStatus: 'paid_cash',
      );
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.totalShopReceivables, 300.0);
      expect(provider.todayBills.first.paymentStatus, 'unpaid_udhaar');

      // Add more Udhaar Rs. 150 -> due becomes Rs. 450
      await provider.addMoreUdhaar(
        contactId: contactId,
        amount: 150.0,
        notes: 'Extra Chai & Samosa',
      );
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.totalShopReceivables, 450.0);

      // Pay remaining Rs. 450 via Digital QR -> due becomes 0 & bill auto-settles to paid_digital!
      await provider.payPartialUdhaar(
        contactId: contactId,
        amount: 450.0,
        paymentStatus: 'paid_digital',
      );
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.totalShopReceivables, 0.0);
      expect(provider.todayBills.first.paymentStatus, 'paid_digital');
      expect(provider.overdue20UdhaarCount, 0);
    });

    test('19. Generic External Supplier Menu Item (any category) & 8-Month Khata Archive keeping last 2 months', () async {
      final shop = await db.createNewBusiness(name: 'External & Khata Hub', businessType: 'CHAI_HOTEL');
      provider.init(shop.id);

      // Add a Bakery item marked External Supplier (no Roti hardcoding!)
      await provider.addMenuItem(
        name: 'Cream Roll',
        urduName: 'کریم رول',
        category: 'bakery_resale',
        salePrice: 60.0,
        vendorCostPrice: 40.0,
        vendorName: 'Bilal Bakery',
        isOutsourced: true,
      );
      await Future.delayed(const Duration(milliseconds: 20));
      final item = provider.allMenuItems.firstWhere((m) => m.name == 'Cream Roll');
      expect(item.category, 'bakery_resale');
      expect(item.itemType, 'outsourced_vendor');
      expect(item.vendorName, 'Bilal Bakery');

      // Checkout tracks supplier ledger automatically for any external item
      provider.addToCart(item);
      await provider.checkoutBill(paymentStatus: 'paid_cash', tableOrToken: 'Takeaway');
      await Future.delayed(const Duration(milliseconds: 20));
      expect(provider.totalUnpaidRotiPayable, 40.0);

      // Khata 8-month archive test: insert 9-month old, 3-month old, and 15-day recent records
      final supplierId = await db.createContactAndLedger(
        businessId: shop.id,
        name: 'Bilal Bakery',
        phone: '03005556667',
        contactType: 'DISTRIBUTOR',
      );
      await provider.addKhataTransaction(
        contactId: supplierId,
        txType: 'SUPPLIER_BILL',
        amount: 1000.0,
        notes: 'Old Batch 9m',
      );
      await provider.addKhataTransaction(
        contactId: supplierId,
        txType: 'SUPPLIER_BILL',
        amount: 500.0,
        notes: 'Batch 3m',
      );
      await provider.addKhataTransaction(
        contactId: supplierId,
        txType: 'SUPPLIER_BILL',
        amount: 300.0,
        notes: 'Recent 15d Samosa',
      );

      final allTxs = await provider.watchContactHistory(supplierId).first;
      expect(allTxs.length, 3);
      final oldestId = allTxs.firstWhere((t) => t.notes == 'Old Batch 9m').id;
      final midId = allTxs.firstWhere((t) => t.notes == 'Batch 3m').id;
      final recentId = allTxs.firstWhere((t) => t.notes == 'Recent 15d Samosa').id;

      final now = DateTime.now();
      await (db.update(db.ledgerTransactions)..where((t) => t.id.equals(oldestId)))
          .write(LedgerTransactionsCompanion(createdAt: Value(now.subtract(const Duration(days: 270)))));
      await (db.update(db.ledgerTransactions)..where((t) => t.id.equals(midId)))
          .write(LedgerTransactionsCompanion(createdAt: Value(now.subtract(const Duration(days: 95)))));
      await (db.update(db.ledgerTransactions)..where((t) => t.id.equals(recentId)))
          .write(LedgerTransactionsCompanion(createdAt: Value(now.subtract(const Duration(days: 15)))));

      expect(ChaiHotelProvider.isOlderThan8Months(now.subtract(const Duration(days: 270))), true);
      expect(ChaiHotelProvider.isOlderThan8Months(now.subtract(const Duration(days: 15))), false);

      // Clear records older than last 2 months -> deletes 2 older rows, preserves 15d row & Rs. 1800 balance!
      final removed = await provider.clearOldKhataRecordsKeepLast2Months(supplierId);
      expect(removed, 2);
      final remainingTxs = await provider.watchContactHistory(supplierId).first;
      expect(remainingTxs.length, 1);
      expect(remainingTxs.first.notes, 'Recent 15d Samosa');
      expect(provider.totalShopPayables, 1800.0);

      // Pakistan 11-digit phone regex check
      expect(AppStrings.isValidPakistanPhone('03001234567'), true);
      expect(AppStrings.isValidPakistanPhone('0300123456789'), false);
      expect(AppStrings.isValidPakistanPhone('0300123'), false);
      expect(AppStrings.isValidPakistanPhone('04212345678'), false);

      // Update remaining supplier bill entry (300 -> 450 & updated note) -> totalShopPayables becomes Rs. 1950!
      await provider.updateKhataTransaction(
        txId: recentId,
        newAmount: 450.0,
        newNotes: 'Updated 25 Samosas + Chutney',
      );
      await Future.delayed(const Duration(milliseconds: 30));
      final editedTxs = await provider.watchContactHistory(supplierId).first;
      expect(editedTxs.first.amount, 450.0);
      expect(editedTxs.first.notes, 'Updated 25 Samosas + Chutney');
      expect(provider.totalShopPayables, 1950.0);

      // Delete that entry -> reverses 450 back to Rs. 1500
      await provider.deleteKhataTransaction(recentId);
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.totalShopPayables, 1500.0);
    });

    test('20. Bhatta/Tax & Security OpEx, Galla Date Scope, Advanced Recipe & Monthly Statement', () async {
      final shop = await db.createNewBusiness(name: 'Galla & Recipe Hotel', businessType: 'CHAI_HOTEL');
      provider.init(shop.id);

      // 1. Verify Committee / Bhatta / Challan / Tax & Watchman / Security localization + payment modes
      expect(AppStrings.expMunicipal(AppLanguage.english), contains('Bhatta'));
      expect(AppStrings.localizedExpenseCategory('municipal', AppLanguage.urdu), contains('بھتہ'));
      expect(AppStrings.localizedExpenseCategory('security', AppLanguage.english), contains('Watchman'));

      await provider.recordExpense(
        category: 'municipal',
        urduTitle: 'Baldia / Bhatta Challan',
        amount: 500.0,
        paymentMode: 'cash',
      );
      await provider.recordExpense(
        category: 'security',
        urduTitle: 'Night Chowkidar Pool',
        amount: 1000.0,
        paymentMode: 'digital',
      );

      // Insert a historical (yesterday) cash bill & cash expense -> must NOT leak into today's Galla Bandi
      final yesterday = DateTime.now().subtract(const Duration(days: 2));
      await db.into(db.hotelCustomerBills).insert(
        HotelCustomerBillsCompanion.insert(
          id: 'old_cash_bill',
          businessId: shop.id,
          billNumber: 'OLD-001',
          totalAmount: 9000.0,
          netAmount: 9000.0,
          paymentStatus: 'paid_cash',
          createdAt: Value(yesterday),
        ),
      );
      await db.into(db.hotelOperatingExpenses).insert(
        HotelOperatingExpensesCompanion.insert(
          id: 'old_cash_exp',
          businessId: shop.id,
          date: yesterday,
          category: 'gas',
          urduTitle: 'Old Gas',
          amount: 2000.0,
          paymentMode: const Value('cash'),
        ),
      );

      final gallaToday = await provider.reconcileGalla(
        morningOpeningCash: 1500.0,
        physicalCashCounted: 1000.0,
      );
      // Opening 1500 + Today cash sales (0) - Today cash OpEx (500) = 1000.0 (digital security & old items excluded)
      expect(gallaToday, isNotNull);
      expect(gallaToday!.expectedCash, 1000.0);
      expect(gallaToday.varianceAmount, 0.0);

      // 2. Custom Advanced Recipe Tools (200ml milk/cup => 5 cups/L)
      await provider.setAdvancedRecipeSettings(
        milkMlPerCup: 200.0,
        pattiGramsPerCup: 5.0,
        sugarGramsPerCup: 10.0,
        pateelaCupsBatch: 25,
      );
      expect(provider.hasCustomRecipe, true);
      expect(provider.effectiveCupsPerLiter, 5.0);

      await provider.recordMorningMilk(20.0, 4800.0);
      final milkEntries = await db.watchMilkLedger(shop.id).first;
      await provider.recordEveningMilk(milkEntries.first.id, 10.0); // 10L consumed * 5 cups/L = 50 cups
      final closedMilk = (await db.watchMilkLedger(shop.id).first).first;
      expect(closedMilk.estimatedCups, 50);

      await provider.resetAdvancedRecipeSettings();
      expect(provider.hasCustomRecipe, false);
      expect(provider.milkMlPerCup, ChaiHotelProvider.defaultMilkMlPerCup);

      // 3. Monthly Statement & WhatsApp Reminder formatting
      final custId = await db.createContactAndLedger(
        businessId: shop.id,
        name: 'Office Bank Al-Habib',
        phone: '03001234567',
        contactType: 'CUSTOMER',
        initialBalance: 1200.0,
        openingNotes: 'March Chai Tab',
      );
      await Future.delayed(const Duration(milliseconds: 40));
      final contact = provider.getContactById(custId)!;
      final txs = await provider.watchContactHistory(custId).first;
      final now = DateTime.now();
      final report = provider.buildMonthlyStatement(
        contact: contact,
        allContactTxs: txs,
        year: now.year,
        month: now.month,
        lang: AppLanguage.english,
        shopName: 'Al-Madina Chai Hotel',
      );
      expect(report.openingBalance, 0.0);
      expect(report.monthBilled, 1200.0);
      expect(report.closingBalance, 1200.0);
      expect(report.formattedText, contains('Al-Madina Chai Hotel'));
      expect(report.formattedText, contains('Office Bank Al-Habib'));
      expect(report.formattedText, contains('1200'));

      expect(ShareService.normalizePakistanWhatsAppPhone('03001234567'), '923001234567');
      final acct = provider.khataAccounts.firstWhere((k) => k.contact.id == custId);
      final reminder = provider.buildWhatsappReminderText(
        account: acct,
        lang: AppLanguage.english,
        shopName: 'Al-Madina Chai Hotel',
      );
      expect(reminder, contains('Rs. 1200'));
    });

    test('21. Bilingual Translator, Urdu Voice Auto-Script, Phone Normalize, Multi-Spoilage Rate & Daily Ingredients',
        () async {
      final shop = await db.createNewBusiness(name: 'Paratha & Chai Hub', businessType: 'CHAI_HOTEL');
      provider.init(shop.id);

      // 1. Offline Bilingual Translator (Urdu <-> English)
      expect(BilingualTranslator.toEnglish('کڑک چائے'), 'Karak Chai');
      expect(BilingualTranslator.toUrdu('Karak Chai'), 'کڑک چائے');
      expect(BilingualTranslator.toUrdu('Bilal Bakery'), 'بلال بیکری');
      expect(BilingualTranslator.display(en: 'کڑک چائے', ur: 'کڑک چائے', isUrdu: false), 'Karak Chai');
      expect(BilingualTranslator.display(en: 'Karak Chai', ur: 'Karak Chai', isUrdu: true), 'کڑک چائے');

      // 2. Urdu Voice Input converts Latin speech recognition fallback into Urdu script
      VoiceInputService.testHandler = (locale, _) async {
        expect(locale, 'ur-PK');
        return 'Ali';
      };
      final spokenUrdu = await VoiceInputService.listenOnce(lang: AppLanguage.urdu, prompt: 'Speak');
      expect(spokenUrdu, 'علی');
      VoiceInputService.testHandler = null;

      // 3. Pakistan Phone normalization (+92 / hyphens -> 03XXXXXXXXX)
      expect(AppStrings.normalizePakistanPhone('+92 300-1234567'), '03001234567');
      expect(AppStrings.isValidPakistanPhone('0300-1234567'), true);

      // 4. Multi-spoilage Milk preserves per-liter rate (Rs. 200/L)
      await provider.recordMorningMilk(20.0, 4000.0); // Rs. 200/L
      await provider.recordMilkSpoilage(spoiledLiters: 2.0, expenseTitle: 'Spoil 1'); // Rs. 400
      await provider.recordMilkSpoilage(spoiledLiters: 3.0, expenseTitle: 'Spoil 2'); // Rs. 600 (not skewed!)
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.todayExpensesTotal, 1000.0);
      expect(provider.latestMilkEntry!.morningMilkInLiters, 15.0);

      // 5. Daily Kitchen Ingredients (Paratha Atta 20kg @ Rs. 2800 -> Leftover 5kg = 15kg * 140 = Rs. 2100)
      await provider.addRawMaterial(
        name: 'Atta (Flour)',
        urduName: 'آٹا',
        unit: 'kg',
        currentStock: 20.0,
        pricePerUnit: 140.0,
        minThreshold: 4.0,
      );
      await Future.delayed(const Duration(milliseconds: 30));
      final attaId = provider.rawMaterials.first.id;
      await provider.recordIngredientClosing(materialId: attaId, eveningLeftoverQty: 5.0);
      await Future.delayed(const Duration(milliseconds: 30));
      final usage = provider.todayIngredientUsageByMaterial[attaId]!;
      expect(usage['consumed'], 15.0);
      expect(usage['cost'], 2100.0);

      // 6. Contact Info Update
      final cntId = await db.createContactAndLedger(
        businessId: shop.id,
        name: 'Ahmad',
        phone: '03001112223',
        contactType: 'CUSTOMER',
      );
      await provider.updateKhataContact(contactId: cntId, name: 'Ahmad Khan', phone: '03009998887');
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.getContactById(cntId)!.name, 'Ahmad Khan');
      expect(provider.getContactById(cntId)!.phone, '03009998887');
    });

    test('22. Dynamic Owner Ingredient Categories + Category Expense Calculation & Cross-Language Conversion', () async {
      final shop = await db.createNewBusiness(name: 'Royal Chai Point', businessType: 'CHAI_HOTEL');
      provider.init(shop.id);

      // 1. Owner adds custom Ingredient Category "Omelette Items"
      final customCat = await provider.addCustomIngredientCategory('Omelette Items');
      expect(customCat.name, 'Omelette Items');
      expect(BilingualTranslator.hasUrduScript(customCat.urduName), true);
      expect(provider.ingredientCategories.any((c) => c.id == customCat.id), true);

      // 2. Owner adds Eggs (30 pcs @ Rs. 30/pc = Rs. 900), maps to customCat, closes 10 pcs left -> 20 used = Rs. 600
      await provider.addRawMaterial(
        name: 'Eggs',
        urduName: 'انڈے',
        unit: 'pcs',
        currentStock: 30.0,
        pricePerUnit: 30.0,
        minThreshold: 6.0,
      );
      await Future.delayed(const Duration(milliseconds: 30));
      final eggsId = provider.rawMaterials.first.id;
      await provider.setMaterialCategory(eggsId, customCat.id);
      expect(provider.categoryIdForMaterial(eggsId), customCat.id);

      await provider.recordIngredientClosing(
        materialId: eggsId,
        eveningLeftoverQty: 10.0,
        logAsExpense: true,
        materialLabel: 'Eggs',
      );
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.todayIngredientExpenseByCategory[customCat.id], 600.0);
      expect(provider.todayExpensesTotal, 600.0);

      // 3. Auto-convert user-entered text in BOTH directions
      expect(BilingualTranslator.localize('Royal Chai Point', isUrdu: true), 'روئل چائے پوائنٹ');
      expect(BilingualTranslator.localize('روئل چائے پوائنٹ', isUrdu: false), 'Royal Chai Point');
      expect(BilingualTranslator.localize('Baldia Bhatta', isUrdu: true), 'بلدیہ بھتہ');
      expect(BilingualTranslator.localize('بلدیہ بھتہ', isUrdu: false), 'Baldia Bhatta');
      expect(BilingualTranslator.localize('Table 4', isUrdu: true), 'ٹیبل 4');
      expect(BilingualTranslator.localize('ٹیبل 4', isUrdu: false), 'Table 4');
    });

    test('23. Udhaar In-Place Lifecycle (Settled/Increase/Decrease/Settle) & Milk-Style Ingredient Tracking', () async {
      final shop = await db.createNewBusiness(name: 'Test Chai Point', businessType: 'CHAI_HOTEL');
      provider.init(shop.id);
      await Future.delayed(const Duration(milliseconds: 30));

      final contactId = await db.createContactAndLedger(
        businessId: shop.id,
        name: 'Zain Bhatta',
        phone: '03001234567',
        contactType: 'CUSTOMER',
      );

      // 1. Insert Paid / Settled record directly -> receivables remain 0
      await provider.addKhataTransaction(
        contactId: contactId,
        txType: 'SETTLED_DEBIT',
        amount: 300.0,
        notes: 'Cash Paid Chai',
      );
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.totalShopReceivables, 0.0);
      var txs = await db.watchContactTransactions(shop.id, contactId).first;
      expect(txs.length, 1);
      expect(txs.first.txType, 'SETTLED_DEBIT');

      // 2. Insert + New Udhaar record (Rs. 500) -> receivables == 500
      await provider.addKhataTransaction(
        contactId: contactId,
        txType: 'DEBIT',
        amount: 500.0,
        notes: 'Tea & Paratha Udhaar',
      );
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.totalShopReceivables, 500.0);
      txs = await db.watchContactTransactions(shop.id, contactId).first;
      expect(txs.length, 2);
      final udhaarTx = txs.firstWhere((t) => t.txType == 'DEBIT');

      // 3. In-place Increase (+200 -> 700) keeps exact row count = 2
      await provider.adjustKhataUdhaarInPlace(
        txId: udhaarTx.id,
        deltaAmount: 200.0,
        isIncrease: true,
        auditLabel: 'Extra cups',
      );
      await Future.delayed(const Duration(milliseconds: 30));
      txs = await db.watchContactTransactions(shop.id, contactId).first;
      expect(txs.length, 2);
      expect(txs.firstWhere((t) => t.id == udhaarTx.id).amount, 700.0);
      expect(provider.totalShopReceivables, 700.0);

      // 4. In-place Decrease (-300 -> 400) keeps exact row count = 2
      await provider.adjustKhataUdhaarInPlace(
        txId: udhaarTx.id,
        deltaAmount: 300.0,
        isIncrease: false,
        auditLabel: 'Partial cash',
      );
      await Future.delayed(const Duration(milliseconds: 30));
      txs = await db.watchContactTransactions(shop.id, contactId).first;
      expect(txs.length, 2);
      expect(txs.firstWhere((t) => t.id == udhaarTx.id).amount, 400.0);
      expect(provider.totalShopReceivables, 400.0);

      // 5. Completely Settled in place -> NO duplicate settle row, txType flips to SETTLED_DEBIT, balance = 0
      await provider.markKhataTxSettledInPlace(udhaarTx.id, settleNote: 'Full cash settled');
      await Future.delayed(const Duration(milliseconds: 30));
      txs = await db.watchContactTransactions(shop.id, contactId).first;
      expect(txs.length, 2);
      final settledRow = txs.firstWhere((t) => t.id == udhaarTx.id);
      expect(settledRow.txType, 'SETTLED_DEBIT');
      expect(settledRow.amount, 400.0);
      expect(provider.totalShopReceivables, 0.0);

      // 6. Milk-style calculation for Paratha Cooking Oil (Morning In + Spoilage + Evening Leftover + Summary)
      await provider.addRawMaterial(
        name: 'Cooking Oil',
        urduName: 'کوکنگ آئل',
        unit: 'kg',
        currentStock: 0.0,
        pricePerUnit: 0.0,
        minThreshold: 2.0,
      );
      await Future.delayed(const Duration(milliseconds: 30));
      final oilId = provider.rawMaterials.first.id;
      await provider.setMaterialCategory(oilId, 'paratha');

      await provider.recordIngredientMorningIn(
        materialId: oilId,
        qty: 10.0,
        totalCost: 5000.0,
      );
      await provider.recordIngredientSpoilage(
        materialId: oilId,
        spoiledQty: 1.0,
        titlePrefix: 'Spoiled',
      );
      await provider.recordIngredientClosing(
        materialId: oilId,
        eveningLeftoverQty: 3.0,
        logAsExpense: true,
        materialLabel: 'Cooking Oil',
      );
      await Future.delayed(const Duration(milliseconds: 30));

      final rec = provider.dailyRecordForMaterial(provider.rawMaterials.first);
      expect(rec.spoiledQty, 1.0);
      expect(rec.spoilageLossAmount, 500.0);
      expect(rec.eveningLeftQty, 3.0);

      final summary = provider.getCategoryDailySummary('paratha');
      expect(summary['spoiledLoss'], 500.0);
      expect(summary['leftValue'], 1500.0);
      expect(summary['consumedCost']! > 0, true);
    });

    test('24. Multi-Vendor Outsourced Item Batching & 15/30/90-Day Inflation Margin Erosion Suggestion', () async {
      final shop = await db.createNewBusiness(name: 'Chai Multi Vendor', businessType: 'CHAI_HOTEL');
      provider.init(shop.id);
      await Future.delayed(const Duration(milliseconds: 30));

      // 1. Add Beverage + Two Different Outsourced Vendor Items
      await provider.addMenuItem(
        name: 'Karak Chai',
        urduName: 'کڑک چائے',
        category: 'beverage',
        salePrice: 80.0,
        vendorCostPrice: 45.0,
      );
      await provider.addMenuItem(
        name: 'Tandoori Roti',
        urduName: 'تندوری روٹی',
        category: 'outsourced_vendor',
        salePrice: 25.0,
        vendorCostPrice: 20.0,
        vendorName: 'Madina Tandoor',
        isOutsourced: true,
      );
      await provider.addMenuItem(
        name: 'Halwai Samosa',
        urduName: 'حلوائی سموسہ',
        category: 'outsourced_vendor',
        salePrice: 40.0,
        vendorCostPrice: 30.0,
        vendorName: 'Lahore Halwai',
        isOutsourced: true,
      );
      await Future.delayed(const Duration(milliseconds: 40));

      final roti = provider.allMenuItems.firstWhere((m) => m.name == 'Tandoori Roti');
      final samosa = provider.allMenuItems.firstWhere((m) => m.name == 'Halwai Samosa');
      provider.addToCart(roti);
      provider.addToCart(roti);
      provider.addToCart(samosa);
      provider.addToCart(samosa);
      provider.addToCart(samosa);
      await provider.checkoutBill(paymentStatus: 'paid_cash');
      await Future.delayed(const Duration(milliseconds: 40));

      final vendorRows = await db.watchOutsourcedRotiLedger(shop.id).first;
      expect(vendorRows.length, 2);
      expect(vendorRows.firstWhere((r) => r.vendorName == 'Madina Tandoor').totalPayable, 40.0);
      expect(vendorRows.firstWhere((r) => r.vendorName == 'Lahore Halwai').totalPayable, 90.0);

      // 2. Price Inflation History + Beverage Margin Erosion Suggestion
      await provider.addRawMaterial(
        name: 'Fresh Milk',
        urduName: 'تازہ دودھ',
        unit: 'liters',
        currentStock: 20.0,
        pricePerUnit: 200.0,
        minThreshold: 5.0,
      );
      await Future.delayed(const Duration(milliseconds: 30));
      final milkMat = provider.rawMaterials.first;
      await provider.recordMaterialPurchase(
        materialId: milkMat.id,
        quantityBought: 20.0,
        pricePerUnit: 200.0,
      );
      await provider.recordMaterialPurchase(
        materialId: milkMat.id,
        quantityBought: 20.0,
        pricePerUnit: 240.0,
      );
      await Future.delayed(const Duration(milliseconds: 40));

      final report = provider.analyzeInflation(isUrdu: false);
      expect(report.hasErosionAlert, true);
      expect(report.suggestedSellingPrice > 80.0, true);
      final updatedMilk = provider.rawMaterials.firstWhere((m) => m.id == milkMat.id);
      final win = provider.inflationWindowFor(updatedMilk);
      expect(win.delta30DaysPct, 20.0);
    });

    test('25. Staff Delete, Same-Day Upsert, Auto-Present Absent-Only Mode & Salary Breakdown', () async {
      final shop = await db.createNewBusiness(
        name: 'Staff Test Chai',
        businessType: 'CHAI_HOTEL',
      );
      provider.init(shop.id);
      await Future.delayed(const Duration(milliseconds: 30));

      await provider.addStaffMember(name: 'Ali', role: 'karigar', wageRate: 1500.0);
      await provider.addStaffMember(name: 'Bilal', role: 'helper', wageRate: 1000.0);
      await provider.addStaffMember(name: 'Usman', role: 'cook', wageRate: 1200.0);
      await Future.delayed(const Duration(milliseconds: 40));
      expect(provider.staff.length, 3);

      final today = DateTime.now();
      expect(provider.markedStaffCountForDate(today), 0);
      final ali = provider.staff.firstWhere((s) => s.name == 'Ali');
      final bilal = provider.staff.firstWhere((s) => s.name == 'Bilal');
      final usman = provider.staff.firstWhere((s) => s.name == 'Usman');

      expect(provider.isAttendanceMarkedForDate(ali.id, today), false);
      expect(provider.autoPresentAttendanceEnabled, true);

      // Marking Ali Absent automatically marks remaining active staff (Bilal & Usman) Present
      await provider.markDailyStaffAttendance(staffId: ali.id, status: 'absent', date: today);
      await Future.delayed(const Duration(milliseconds: 40));

      expect(provider.markedStaffCountForDate(today), 3);
      expect(provider.todayAttendanceFor(ali.id)?.status, 'absent');
      expect(provider.todayAttendanceFor(ali.id)?.units, 0.0);
      expect(provider.todayAttendanceFor(bilal.id)?.status, 'present');
      expect(provider.todayAttendanceFor(bilal.id)?.notes, 'auto_present');
      expect(provider.todayAttendanceFor(usman.id)?.status, 'present');

      // Upsert same-day update for Bilal: changing Present -> Half-Day keeps single row for Today
      await provider.markDailyStaffAttendance(staffId: bilal.id, status: 'half_day', date: today);
      await Future.delayed(const Duration(milliseconds: 40));
      final bilalLogs = provider.attendanceHistoryForStaff(bilal.id);
      expect(bilalLogs.length, 1);
      expect(bilalLogs.first.status, 'half_day');
      expect(bilalLogs.first.units, 0.5);

      // Give Usman Peshgi Rs. 300 & check synchronous salaryBreakdownFor
      await provider.recordStaffAdvance(staffId: usman.id, amount: 300.0, reason: 'Chai & travel');
      await Future.delayed(const Duration(milliseconds: 40));
      final usmanSalary = provider.salaryBreakdownFor(usman);
      expect(usmanSalary.totalDaysWorked, 1.0);
      expect(usmanSalary.presentDays, 1);
      expect(usmanSalary.grossEarned, 1200.0);
      expect(usmanSalary.pendingPeshgi, 300.0);
      expect(usmanSalary.netPayable, 900.0);

      // Update staff details
      await provider.updateStaffMember(
        staffId: usman.id,
        name: 'Usman Khan',
        role: 'cook',
        wageRate: 1400.0,
        phone: '03001234567',
      );
      await Future.delayed(const Duration(milliseconds: 40));
      final updatedUsman = provider.staff.firstWhere((s) => s.id == usman.id);
      expect(updatedUsman.name, 'Usman Khan');
      expect(updatedUsman.wageRate, 1400.0);

      // Delete Ali (cascade deletes Ali's attendance & advance records)
      await provider.recordStaffAdvance(staffId: ali.id, amount: 250.0);
      await Future.delayed(const Duration(milliseconds: 30));
      await provider.deleteStaffMember(ali.id);
      await Future.delayed(const Duration(milliseconds: 40));

      expect(provider.staff.any((s) => s.id == ali.id), false);
      expect(provider.staff.length, 2);
      expect(provider.attendanceHistoryForStaff(ali.id), isEmpty);
      expect(provider.advancesForStaff(ali.id), isEmpty);
    });

    test('26. Ingredient & Category Soft-Delete Record Preservation + Unit Verification & Egg Carton', () async {
      final shop = await db.createNewBusiness(
        name: 'Ingredient Unit Test Chai',
        businessType: 'CHAI_HOTEL',
      );
      provider.init(shop.id);
      await Future.delayed(const Duration(milliseconds: 30));

      // 1. Unit verification & strict non-numeric string rejection
      expect(IngredientUnitHelper.tryNormalizeUnit('invalid_text'), isNull);
      expect(IngredientUnitHelper.isValidUnit('abc'), false);
      expect(IngredientUnitHelper.tryNormalizeUnit('litre'), 'liters');
      expect(IngredientUnitHelper.tryNormalizeUnit('peti'), 'carton');
      expect(IngredientUnitHelper.parseStrictPositiveDouble('abc'), isNull);
      expect(IngredientUnitHelper.parseStrictPositiveDouble('12kg'), isNull);
      expect(IngredientUnitHelper.parseStrictPositiveDouble('5.5'), 5.5);

      expect(
        IngredientUnitHelper.verificationSummary(
          AppLanguage.english,
          unit: 'kg',
          qty: 2,
          totalCost: 500,
        ),
        contains('2 kg = 2000 g'),
      );
      expect(
        IngredientUnitHelper.verificationSummary(
          AppLanguage.english,
          unit: 'dozen',
          qty: 3,
          totalCost: 1080,
        ),
        contains('3 dozen = 36 pcs'),
      );
      expect(
        IngredientUnitHelper.verificationSummary(
          AppLanguage.english,
          unit: 'carton',
          qty: 1,
          totalCost: 5400,
          customPackSize: 180,
        ),
        contains('1 carton = 180 pcs'),
      );

      // 2. Add Custom Category + Eggs Carton + Record Purchase & Consumption Expense
      final customCat = await provider.addCustomIngredientCategory('Omelette Corner');
      await provider.addRawMaterial(
        name: 'Eggs',
        urduName: 'انڈے',
        unit: 'carton',
        currentStock: 2.0,
        pricePerUnit: 5400.0,
        minThreshold: 1.0,
      );
      await Future.delayed(const Duration(milliseconds: 40));

      final eggs = provider.rawMaterials.firstWhere((m) => m.name == 'Eggs');
      await provider.setMaterialCategory(eggs.id, customCat.id);
      await provider.setMaterialPackSize(eggs.id, 180);
      await provider.recordMaterialPurchase(
        materialId: eggs.id,
        quantityBought: 1.0,
        pricePerUnit: 5500.0,
      );
      await Future.delayed(const Duration(milliseconds: 40));
      await provider.recordIngredientClosing(
        materialId: eggs.id,
        eveningLeftoverQty: 2.0,
        logAsExpense: true,
        materialLabel: 'Eggs',
      );
      await Future.delayed(const Duration(milliseconds: 50));

      expect(provider.packSizeForMaterial(eggs.id, eggs.unit), 180);
      expect(provider.priceHistory.length, 1);
      expect(provider.auditLogs.length, 1);
      expect(provider.operatingExpenses.length, 1);

      // 3. Soft-delete Ingredient: hidden from active lists, ALL historical records preserved!
      await provider.archiveRawMaterial(eggs.id);
      await Future.delayed(const Duration(milliseconds: 30));

      expect(provider.rawMaterials, isEmpty);
      expect(provider.archivedRawMaterials.length, 1);
      expect(provider.materialByIdAny(eggs.id)?.name, 'Eggs');
      expect(provider.priceHistory.length, 1);
      expect(provider.auditLogs.length, 1);
      expect(provider.operatingExpenses.length, 1);
      expect((provider.todayIngredientExpenseByCategory[customCat.id] ?? 0.0) > 0, true);

      // 4. Delete Category: category chip removed, historical records & expenses still preserved!
      await provider.deleteIngredientCategory(customCat.id);
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.ingredientCategories.any((c) => c.id == customCat.id), false);
      expect(provider.priceHistory.length, 1);
      expect(provider.operatingExpenses.length, 1);
      expect((provider.todayIngredientExpenseByCategory[customCat.id] ?? 0.0) > 0, true);

      // 5. Restore archived ingredient cleanly
      await provider.restoreRawMaterial(eggs.id);
      await Future.delayed(const Duration(milliseconds: 30));
      expect(provider.rawMaterials.length, 1);
      expect(provider.archivedRawMaterials, isEmpty);
    });
  });
}
