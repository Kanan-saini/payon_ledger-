import 'package:flutter/material.dart';

import '../models/customer.dart';
import '../models/ledger_entry.dart';
import '../services/app_service.dart';

class AppProvider extends ChangeNotifier {
  final AppService service;

  AppProvider(this.service);

  bool _loading = false;

  final Map<String, List<LedgerEntry>> _ledgerEntries = {};

  bool get loading => _loading;

  List<Customer> get customers => service.customers;

  List<LedgerEntry> ledgerForCustomer(
    String customerId,
  ) {
    return List.unmodifiable(
      _ledgerEntries[customerId] ?? [],
    );
  }

  // -------------------------
  // DASHBOARD BALANCES
  // -------------------------

  double get totalDue {
    double total = 0;

    for (final customer in customers) {
      total += customer.due;
    }

    return total;
  }

  double get totalAdvance {
    double total = 0;

    for (final customer in customers) {
      total += customer.advance;
    }

    return total;
  }

  double get dueToday {
    double total = 0;

    final today = DateTime.now();

    for (final customer in customers) {
      final entries = ledgerForCustomer(customer.id);

      for (final entry in entries) {
        if (entry.type != LedgerEntryType.credit) {
          continue;
        }

        final dueDate = entry.dueDate;

        if (dueDate == null) {
          continue;
        }

        final isToday =
            dueDate.year == today.year &&
            dueDate.month == today.month &&
            dueDate.day == today.day;

        if (isToday) {
          total += _remainingDueForEntry(
            customer,
            entry,
            entries,
          );
        }
      }
    }

    return total;
  }

  double get overdue {
    double total = 0;

    final today = DateTime.now();

    for (final customer in customers) {
      final entries = ledgerForCustomer(customer.id);

      for (final entry in entries) {
        if (entry.type != LedgerEntryType.credit) {
          continue;
        }

        final dueDate = entry.dueDate;

        if (dueDate == null) {
          continue;
        }

        final dueDateOnly = DateTime(
          dueDate.year,
          dueDate.month,
          dueDate.day,
        );

        final todayOnly = DateTime(
          today.year,
          today.month,
          today.day,
        );

        if (dueDateOnly.isBefore(todayOnly)) {
          total += _remainingDueForEntry(
            customer,
            entry,
            entries,
          );
        }
      }
    }

    return total;
  }

  double _remainingDueForEntry(
    Customer customer,
    LedgerEntry target,
    List<LedgerEntry> entries,
  ) {
    double remaining = target.amount;

    /*
      Payments are allocated to older
      credit entries first.
    */

    final olderCredits = entries
        .where(
          (entry) =>
              entry.type ==
                  LedgerEntryType.credit &&
              entry.createdAt
                  .isBefore(target.createdAt),
        )
        .toList();

    double paymentsBefore = 0;

    for (final entry in entries) {
      if (entry.type ==
              LedgerEntryType.payment &&
          entry.createdAt
              .isAfter(target.createdAt)) {
        continue;
      }

      if (entry.type ==
          LedgerEntryType.payment) {
        paymentsBefore += entry.amount;
      }
    }

    for (final credit in olderCredits) {
      paymentsBefore -= credit.amount;

      if (paymentsBefore < 0) {
        paymentsBefore = 0;
      }
    }

    remaining -= paymentsBefore;

    if (remaining < 0) {
      return 0;
    }

    return remaining;
  }

  // -------------------------
  // AUTH
  // -------------------------

  Future<bool> sendOtp(String mobile) async {
    _loading = true;
    notifyListeners();

    try {
      return await service.sendOtp(mobile);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp(String otp) async {
    _loading = true;
    notifyListeners();

    try {
      return await service.verifyOtp(otp);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // -------------------------
  // CUSTOMER
  // -------------------------

  Future<Customer?> addCustomer({
    required String name,
    required String mobile,
    String? businessName,
    String? address,
    String? notes,
  }) async {
    _loading = true;
    notifyListeners();

    try {
      final customer = await service.addCustomer(
        name: name,
        mobile: mobile,
        businessName: businessName,
        address: address,
        notes: notes,
      );

      notifyListeners();

      return customer;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // -------------------------
  // CREDIT
  // -------------------------

  Future<void> giveCredit(
    Customer customer,
    double amount, {
    String? description,
    String? referenceNumber,
    DateTime? dueDate,
  }) async {
    _loading = true;
    notifyListeners();

    try {
      await service.giveCredit(
        customer,
        amount,
      );

      final entry = LedgerEntry(
        id: DateTime.now()
            .microsecondsSinceEpoch
            .toString(),
        customerId: customer.id,
        type: LedgerEntryType.credit,
        amount: amount,
        description: description,
        referenceNumber: referenceNumber,
        dueDate: dueDate,
        createdAt: DateTime.now(),
      );

      _ledgerEntries.putIfAbsent(
        customer.id,
        () => [],
      );

      _ledgerEntries[customer.id]!.insert(
        0,
        entry,
      );

      notifyListeners();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // -------------------------
  // PAYMENT
  // -------------------------

  Future<void> receivePayment(
    Customer customer,
    double amount, {
    String? description,
    String? referenceNumber,
  }) async {
    _loading = true;
    notifyListeners();

    try {
      await service.receivePayment(
        customer,
        amount,
      );

      final entry = LedgerEntry(
        id: DateTime.now()
            .microsecondsSinceEpoch
            .toString(),
        customerId: customer.id,
        type: LedgerEntryType.payment,
        amount: amount,
        description: description,
        referenceNumber: referenceNumber,
        createdAt: DateTime.now(),
      );

      _ledgerEntries.putIfAbsent(
        customer.id,
        () => [],
      );

      _ledgerEntries[customer.id]!.insert(
        0,
        entry,
      );

      notifyListeners();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}