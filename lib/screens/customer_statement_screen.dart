import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/customer.dart';
import '../models/ledger_entry.dart';
import '../providers/app_provider.dart';

class CustomerStatementScreen extends StatelessWidget {
  final Customer customer;

  const CustomerStatementScreen({
    super.key,
    required this.customer,
  });

  String _date(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _balanceText(double balance) {
    if (balance > 0) {
      return '₹${balance.toStringAsFixed(0)} Due';
    }

    if (balance < 0) {
      return '₹${balance.abs().toStringAsFixed(0)} Advance';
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

    entries.sort(
      (a, b) => a.createdAt.compareTo(b.createdAt),
    );

    double runningBalance = 0;

    final statementEntries =
        <_StatementEntry>[];

    double totalCredit = 0;
    double totalPayment = 0;

    for (final entry in entries) {
      if (entry.type == LedgerEntryType.credit) {
        runningBalance += entry.amount;
        totalCredit += entry.amount;
      } else {
        runningBalance -= entry.amount;
        totalPayment += entry.amount;
      }

      statementEntries.add(
        _StatementEntry(
          entry: entry,
          balance: runningBalance,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statement'),
        actions: [
          IconButton(
            onPressed: () => _showComingSoon(
              context,
              'Share statement',
            ),
            icon: const Icon(
              Icons.share_outlined,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          20,
          8,
          20,
          30,
        ),
        children: [
          _StatementHeader(
            customer: currentCustomer,
          ),

          const SizedBox(height: 18),

          _CurrentBalanceCard(
            customer: currentCustomer,
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: 'Credit',
                  amount:
                      '₹${totalCredit.toStringAsFixed(0)}',
                  color:
                      const Color(0xFFDC2626),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  title: 'Received',
                  amount:
                      '₹${totalPayment.toStringAsFixed(0)}',
                  color:
                      const Color(0xFF16A34A),
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Transactions',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${entries.length}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          if (statementEntries.isEmpty)
            const _EmptyStatement()
          else
            ...statementEntries.map(
              (item) => Padding(
                padding:
                    const EdgeInsets.only(
                  bottom: 10,
                ),
                child: _StatementTransaction(
                  item: item,
                  date: _date(
                    item.entry.createdAt,
                  ),
                ),
              ),
            ),

          const SizedBox(height: 12),

          _ClosingBalance(
            customer: currentCustomer,
          ),

          const SizedBox(height: 18),

          SizedBox(
            height: 54,
            child: OutlinedButton.icon(
              onPressed: () => _showComingSoon(
                context,
                'Statement sharing',
              ),
              icon: const Icon(
                Icons.share_outlined,
              ),
              label: const Text(
                'Share Statement',
              ),
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () => _showComingSoon(
                context,
                'PDF download',
              ),
              icon: const Icon(
                Icons.picture_as_pdf_outlined,
              ),
              label: const Text(
                'Download PDF',
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(
    BuildContext context,
    String feature,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        content: Text(
          '$feature will be connected next.',
        ),
      ),
    );
  }
}

class _StatementEntry {
  final LedgerEntry entry;
  final double balance;

  const _StatementEntry({
    required this.entry,
    required this.balance,
  });
}

class _StatementHeader extends StatelessWidget {
  final Customer customer;

  const _StatementHeader({
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius:
                    BorderRadius.circular(17),
              ),
              child: Center(
                child: Text(
                  customer.name.isEmpty
                      ? '?'
                      : customer.name[0]
                          .toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF2563EB),
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    customer.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    customer.mobile,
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

        const Text(
          'Account Statement',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF64748B),
          ),
        ),

        const SizedBox(height: 3),

        const Text(
          'Complete transaction history',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CurrentBalanceCard extends StatelessWidget {
  final Customer customer;

  const _CurrentBalanceCard({
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    final bool due = customer.hasDue;
    final bool advance = customer.hasAdvance;

    final title = due
        ? 'Amount Due'
        : advance
            ? 'Advance Available'
            : 'Account Settled';

    final amount = due
        ? customer.due
        : advance
            ? customer.advance
            : 0;

    final color = due
        ? const Color(0xFFFFB4B4)
        : advance
            ? const Color(0xFF86EFAC)
            : Colors.white;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A),
            Color(0xFF1E293B),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '₹${amount.toStringAsFixed(0)}',
            style: TextStyle(
              color: color,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            due
                ? 'This amount is currently outstanding.'
                : advance
                    ? 'This amount is available as advance.'
                    : 'There is no outstanding balance.',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String amount;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatementTransaction
    extends StatelessWidget {
  final _StatementEntry item;
  final String date;

  const _StatementTransaction({
    required this.item,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final entry = item.entry;
    final isCredit =
        entry.type == LedgerEntryType.credit;

    final color = isCredit
        ? const Color(0xFFDC2626)
        : const Color(0xFF16A34A);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: isCredit
                      ? const Color(0xFFFFF1F2)
                      : const Color(0xFFF0FDF4),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCredit
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  color: color,
                  size: 18,
                ),
              ),

              const SizedBox(width: 11),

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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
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
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          if (entry.description != null &&
              entry.description!
                  .trim()
                  .isNotEmpty) ...[
            const SizedBox(height: 11),
            _InfoRow(
              label: 'Description',
              value: entry.description!,
            ),
          ],

          if (entry.referenceNumber != null &&
              entry.referenceNumber!
                  .trim()
                  .isNotEmpty) ...[
            const SizedBox(height: 6),
            _InfoRow(
              label: 'Reference',
              value: entry.referenceNumber!,
            ),
          ],

          if (entry.dueDate != null) ...[
            const SizedBox(height: 6),
            _InfoRow(
              label: 'Due date',
              value:
                  '${entry.dueDate!.day.toString().padLeft(2, '0')}/'
                  '${entry.dueDate!.month.toString().padLeft(2, '0')}/'
                  '${entry.dueDate!.year}',
            ),
          ],

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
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
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                Text(
                  _balanceText(item.balance),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _balanceText(double balance) {
    if (balance > 0) {
      return '₹${balance.toStringAsFixed(0)} Due';
    }

    if (balance < 0) {
      return '₹${balance.abs().toStringAsFixed(0)} Advance';
    }

    return '₹0 Settled';
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 82,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF94A3B8),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF475569),
            ),
          ),
        ),
      ],
    );
  }
}

class _ClosingBalance extends StatelessWidget {
  final Customer customer;

  const _ClosingBalance({
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    final text = customer.hasDue
        ? '₹${customer.due.toStringAsFixed(0)} Due'
        : customer.hasAdvance
            ? '₹${customer.advance.toStringAsFixed(0)} Advance'
            : '₹0 Settled';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Closing Balance',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStatement extends StatelessWidget {
  const _EmptyStatement();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 38,
        horizontal: 20,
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
            Icons.description_outlined,
            size: 40,
            color: Color(0xFF94A3B8),
          ),
          SizedBox(height: 12),
          Text(
            'No transactions yet',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Your statement will appear here once you record a transaction.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}