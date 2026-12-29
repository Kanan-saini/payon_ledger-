import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/customer.dart';
import '../models/ledger_entry.dart';
import '../providers/app_provider.dart';

class LedgerHistoryScreen extends StatelessWidget {
  final Customer customer;

  const LedgerHistoryScreen({
    super.key,
    required this.customer,
  });

  String _date(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _time(DateTime date) {
    final hour = date.hour == 0
        ? 12
        : date.hour > 12
            ? date.hour - 12
            : date.hour;

    final minute =
        date.minute.toString().padLeft(2, '0');

    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  String _balance(double value) {
    if (value > 0) {
      return '₹${value.toStringAsFixed(0)} Due';
    }

    if (value < 0) {
      return '₹${value.abs().toStringAsFixed(0)} Advance';
    }

    return '₹0 Settled';
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    final currentCustomer =
        app.customers.firstWhere(
      (item) => item.id == customer.id,
      orElse: () => customer,
    );

    final entries =
        app.ledgerForCustomer(customer.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ledger'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            20,
            8,
            20,
            30,
          ),
          children: [
            // Customer header
            Row(
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius:
                        BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Text(
                      currentCustomer.name.isEmpty
                          ? '?'
                          : currentCustomer.name[0]
                              .toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentCustomer.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        currentCustomer.mobile,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Current balance
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius:
                    BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current balance',
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(height: 5),
                      ],
                    ),
                  ),
                  Text(
                    _balance(
                      currentCustomer.balance,
                    ),
                    style: TextStyle(
                      color: currentCustomer.hasDue
                          ? const Color(0xFFFFB4B4)
                          : currentCustomer.hasAdvance
                              ? const Color(0xFF86EFAC)
                              : Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Transactions',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${entries.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            if (entries.isEmpty)
              const _EmptyLedger()
            else
              _LedgerTimeline(
                entries: entries,
                currentBalance:
                    currentCustomer.balance,
                dateFormatter: _date,
                timeFormatter: _time,
                balanceFormatter: _balance,
              ),
          ],
        ),
      ),
    );
  }
}

class _LedgerTimeline extends StatelessWidget {
  final List<LedgerEntry> entries;
  final double currentBalance;
  final String Function(DateTime) dateFormatter;
  final String Function(DateTime) timeFormatter;
  final String Function(double) balanceFormatter;

  const _LedgerTimeline({
    required this.entries,
    required this.currentBalance,
    required this.dateFormatter,
    required this.timeFormatter,
    required this.balanceFormatter,
  });

  @override
  Widget build(BuildContext context) {
    /*
      Entries are newest first.

      Current balance is the balance after
      the newest transaction.

      Walk backwards to calculate the
      balance after each older transaction.
    */

    final balances = <double>[];

    double balance = currentBalance;

    for (int i = 0; i < entries.length; i++) {
      balances.add(balance);

      final entry = entries[i];

      if (entry.type == LedgerEntryType.credit) {
        balance -= entry.amount;
      } else {
        balance += entry.amount;
      }
    }

    return Column(
      children: List.generate(
        entries.length,
        (index) {
          final entry = entries[index];

          return _TimelineItem(
            entry: entry,
            runningBalance: balances[index],
            date:
                dateFormatter(entry.createdAt),
            time:
                timeFormatter(entry.createdAt),
            balance:
                balanceFormatter(balances[index]),
            isLast:
                index == entries.length - 1,
          );
        },
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final LedgerEntry entry;
  final double runningBalance;
  final String date;
  final String time;
  final String balance;
  final bool isLast;

  const _TimelineItem({
    required this.entry,
    required this.runningBalance,
    required this.date,
    required this.time,
    required this.balance,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit =
        entry.type == LedgerEntryType.credit;

    final color = isCredit
        ? const Color(0xFFDC2626)
        : const Color(0xFF16A34A);

    final background = isCredit
        ? const Color(0xFFFFF1F2)
        : const Color(0xFFF0FDF4);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // Timeline
          SizedBox(
            width: 34,
            child: Column(
              children: [
                Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isCredit
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    color: color,
                    size: 17,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      color: const Color(
                        0xFFE2E8F0,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Container(
              margin: const EdgeInsets.only(
                bottom: 14,
              ),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(17),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              isCredit
                                  ? 'Credit Given'
                                  : 'Payment Received',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$date • $time',
                              style: const TextStyle(
                                fontSize: 11,
                                color:
                                    Color(0xFF94A3B8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${isCredit ? '+' : '-'}'
                        '₹${entry.amount.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: color,
                          fontSize: 15,
                          fontWeight:
                              FontWeight.w800,
                        ),
                      ),
                    ],
                  ),

                  if (entry.description != null &&
                      entry.description!
                          .trim()
                          .isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _Detail(
                      icon: Icons.notes_rounded,
                      text: entry.description!,
                    ),
                  ],

                  if (entry.referenceNumber != null &&
                      entry.referenceNumber!
                          .trim()
                          .isNotEmpty) ...[
                    const SizedBox(height: 7),
                    _Detail(
                      icon:
                          Icons.receipt_long_outlined,
                      text:
                          entry.referenceNumber!,
                    ),
                  ],

                  if (entry.dueDate != null) ...[
                    const SizedBox(height: 7),
                    _Detail(
                      icon:
                          Icons.calendar_today_outlined,
                      text:
                          'Due ${entry.dueDate!.day.toString().padLeft(2, '0')}/'
                          '${entry.dueDate!.month.toString().padLeft(2, '0')}/'
                          '${entry.dueDate!.year}',
                    ),
                  ],

                  const SizedBox(height: 14),

                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color:
                          const Color(0xFFF8FAFC),
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Running balance',
                            style: TextStyle(
                              fontSize: 11,
                              color:
                                  Color(0xFF64748B),
                            ),
                          ),
                        ),
                        Text(
                          balance,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight:
                                FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Detail({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 15,
          color: const Color(0xFF94A3B8),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyLedger extends StatelessWidget {
  const _EmptyLedger();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 40,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 42,
            color: Color(0xFF94A3B8),
          ),
          SizedBox(height: 14),
          Text(
            'No transactions yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Your credit and payment history will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}