import 'dart:async';
import 'package:flutter/foundation.dart';
import '../database/app_database.dart';

/// Shared view model for 360° Customer & Supplier Khata across any Karobar module.
class CoreKhataAccountView {
  final ContactEntry contact;
  final BusinessContactLedgerEntry ledger;
  final double consolidatedBalance;
  final int daysSinceLastTx;
  final bool isOverdue20Days;
  final bool isDormantRisk;

  const CoreKhataAccountView({
    required this.contact,
    required this.ledger,
    required this.consolidatedBalance,
    required this.daysSinceLastTx,
    required this.isOverdue20Days,
    required this.isDormantRisk,
  });
}

/// Shared Khata controller backed strictly by `AppDatabase` universal tables
/// (`Contacts`, `BusinessContactLedgers`, `LedgerTransactions`).
class CoreKhataProvider extends ChangeNotifier {
  final AppDatabase _db;
  String? _businessId;

  StreamSubscription<List<ContactEntry>>? _contactsSub;
  StreamSubscription<List<BusinessContactLedgerEntry>>? _ledgersSub;

  List<ContactEntry> _contacts = [];
  List<BusinessContactLedgerEntry> _shopLedgers = [];
  Map<String, double> _consolidatedBalances = {};
  bool _isDisposed = false;

  CoreKhataProvider(this._db);

  String? get activeBusinessId => _businessId;

  void init(String businessId) {
    if (_businessId == businessId) return;
    _businessId = businessId;
    _contactsSub?.cancel();
    _ledgersSub?.cancel();

    _contactsSub = _db.watchContacts().listen((rows) {
      _contacts = rows;
      _refreshConsolidatedBalances();
    });

    _ledgersSub = _db.watchShopLedgers(businessId).listen((rows) {
      _shopLedgers = rows;
      _refreshConsolidatedBalances();
    });
  }

  Future<void> _refreshConsolidatedBalances() async {
    final map = await _db.getAllContactsConsolidatedBalances();
    if (_isDisposed) return;
    _consolidatedBalances = map;
    notifyListeners();
  }

  List<CoreKhataAccountView> get khataAccounts {
    final now = DateTime.now();
    final contactById = {for (final c in _contacts) c.id: c};
    final result = <CoreKhataAccountView>[];
    for (final ledger in _shopLedgers) {
      final contact = contactById[ledger.contactId];
      if (contact == null) continue;
      final days = ledger.lastTxDate != null
          ? now.difference(ledger.lastTxDate!).inDays
          : 0;
      result.add(
        CoreKhataAccountView(
          contact: contact,
          ledger: ledger,
          consolidatedBalance:
              _consolidatedBalances[contact.id] ?? ledger.currentBalance,
          daysSinceLastTx: days,
          isOverdue20Days: ledger.currentBalance > 0 && days >= 20,
          isDormantRisk: ledger.currentBalance > 0 && days > 45,
        ),
      );
    }
    return result;
  }

  List<CoreKhataAccountView> get customerKhataAccounts => khataAccounts
      .where((a) => a.contact.contactType != 'DISTRIBUTOR')
      .toList();

  List<CoreKhataAccountView> get supplierKhataAccounts => khataAccounts
      .where(
        (a) =>
            a.contact.contactType == 'DISTRIBUTOR' ||
            a.contact.contactType == 'BOTH',
      )
      .toList();

  double get totalShopReceivables => khataAccounts
      .where((a) => a.ledger.currentBalance > 0)
      .fold(0.0, (sum, a) => sum + a.ledger.currentBalance);

  double get totalShopPayables => khataAccounts
      .where((a) => a.ledger.currentBalance < 0)
      .fold(0.0, (sum, a) => sum + a.ledger.currentBalance.abs());

  ContactEntry? getContactById(String contactId) {
    for (final c in _contacts) {
      if (c.id == contactId) return c;
    }
    return null;
  }

  Stream<List<LedgerTransactionEntry>> watchContactTransactions(
    String contactId,
  ) {
    final bizId = _businessId ?? '';
    return _db.watchContactTransactions(bizId, contactId);
  }

  Future<String?> addContact({
    required String name,
    String? phone,
    required String contactType,
    double initialBalance = 0.0,
    String? openingNotes,
  }) async {
    if (_businessId == null) return null;
    final id = await _db.createContactAndLedger(
      businessId: _businessId!,
      name: name,
      phone: phone,
      contactType: contactType,
      initialBalance: initialBalance,
      openingNotes: openingNotes,
    );
    await _refreshConsolidatedBalances();
    return id;
  }

  Future<void> addTransaction({
    required String contactId,
    required String txType,
    required double amount,
    String? notes,
  }) async {
    if (_businessId == null || amount <= 0) return;
    await _db.recordLedgerTransaction(
      businessId: _businessId!,
      contactId: contactId,
      txType: txType,
      amount: amount,
      notes: notes,
    );
    await _refreshConsolidatedBalances();
  }

  Future<void> adjustUdhaarInPlace({
    required String txId,
    required double deltaAmount,
    required bool isIncrease,
    String? auditLabel,
  }) async {
    await _db.adjustUdhaarTransactionInPlace(
      txId: txId,
      deltaAmount: deltaAmount,
      isIncrease: isIncrease,
      auditLabel: auditLabel,
    );
    await _refreshConsolidatedBalances();
  }

  Future<void> markTxSettledInPlace(
    String txId, {
    String? settleNote,
  }) async {
    await _db.markTransactionSettledInPlace(
      txId: txId,
      settleNote: settleNote,
    );
    await _refreshConsolidatedBalances();
  }

  Future<void> settleAllPendingForContact(
    String contactId, {
    String? settleNote,
  }) async {
    if (_businessId == null) return;
    await _db.settleAllPendingForContact(
      businessId: _businessId!,
      contactId: contactId,
      settleNote: settleNote,
    );
    await _refreshConsolidatedBalances();
  }

  Future<int> pruneOldTransactionsKeepingLast2Months(String contactId) async {
    if (_businessId == null) return 0;
    return _db.pruneContactTransactionsKeepingLast2Months(
      businessId: _businessId!,
      contactId: contactId,
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _contactsSub?.cancel();
    _ledgersSub?.cancel();
    super.dispose();
  }
}
