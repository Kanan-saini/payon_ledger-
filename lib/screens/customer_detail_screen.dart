import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/customer.dart';
import '../models/ledger_entry.dart';
import '../providers/app_provider.dart';
import 'give_credit_screen.dart';
import 'receive_payment_screen.dart';
import 'ledger_history_screen.dart';
import 'customer_statement_screen.dart';

class CustomerDetailScreen extends StatelessWidget {
  final Customer customer;

  const CustomerDetailScreen({
    super.key,
    required this.customer,
  });

  String _balanceText(Customer customer) {
    if (customer.hasDue) {
      return '₹${customer.due.toStringAsFixed(0)}';
    }

    if (customer.hasAdvance) {
      return '₹${customer.advance.toStringAsFixed(0)}';
    }

    return '₹0';
  }

  String _balanceTitle(Customer customer) {
    if (customer.hasDue) return 'Total Due';
    if (customer.hasAdvance) return 'Advance Available';
    return 'Settled';
  }

  Color _balanceColor(Customer customer) {
    if (customer.hasDue) {
      return const Color(0xFFFFB4B4);
    }

    if (customer.hasAdvance) {
      return const Color(0xFF86EFAC);
    }

    return Colors.white;
  }

  String _date(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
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
        app.ledgerForCustomer(customer.id);

    final recentEntries =
        entries.take(4).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CustomerStatementScreen(
                    customer: currentCustomer,
                  ),
                ),
              );
            },
            icon: const Icon(
              Icons.receipt_long_outlined,
            ),
          ),
        ],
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
                  height: 58,
                  width: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius:
                        BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: Text(
                      currentCustomer.name.isEmpty
                          ? '?'
                          : currentCustomer.name[0]
                              .toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentCustomer.name,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentCustomer.mobile,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      if (currentCustomer
                              .businessName !=
                          null) ...[
                        const SizedBox(height: 2),
                        Text(
                          currentCustomer.businessName!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Balance
            Container(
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
                borderRadius:
                    BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    _balanceTitle(
                      currentCustomer,
                    ),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    _balanceText(
                      currentCustomer,
                    ),
                    style: TextStyle(
                      color: _balanceColor(
                        currentCustomer,
                      ),
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    currentCustomer.hasDue
                        ? 'Amount this person owes you'
                        : currentCustomer.hasAdvance
                            ? 'Amount available as advance'
                            : 'No outstanding balance',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Primary actions
            Row(
              children: [
                Expanded(
                  child: _PrimaryAction(
                    icon: Icons.add_rounded,
                    title: 'Give Credit',
                    subtitle: 'Add due',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              GiveCreditScreen(
                            customer:
                                currentCustomer,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _PrimaryAction(
                    icon: Icons.payments_outlined,
                    title: 'Receive',
                    subtitle: 'Record payment',
                    green: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ReceivePaymentScreen(
                            customer:
                                currentCustomer,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 26),

            // Recent transactions
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent activity',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                if (entries.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              LedgerHistoryScreen(
                            customer:
                                currentCustomer,
                          ),
                        ),
                      );
                    },
                    child: const Text('View all'),
                  ),
              ],
            ),

            const SizedBox(height: 8),

            if (recentEntries.isEmpty)
              const _NoTransactions()
            else
              ...recentEntries.map(
                (entry) => _TransactionCard(
                  entry: entry,
                  date: _date(
                    entry.createdAt,
                  ),
                ),
              ),

            const SizedBox(height: 18),

            // Statement
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        CustomerStatementScreen(
                      customer: currentCustomer,
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons.description_outlined,
              ),
              label: const Text(
                'View Statement',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool green;

  const _PrimaryAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.green = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = green
        ? const Color(0xFF16A34A)
        : const Color(0xFF2563EB);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 94,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: green
                      ? const Color(0xFFF0FDF4)
                      : const Color(0xFFEFF6FF),
                  borderRadius:
                      BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 19,
                ),
              ),

              const Spacer(),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),

              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final LedgerEntry entry;
  final String date;

  const _TransactionCard({
    required this.entry,
    required this.date,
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

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              color: color,
              size: 19,
            ),
          ),

          const SizedBox(width: 12),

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
                  entry.description ??
                      date,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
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
    );
  }
}

class _NoTransactions extends StatelessWidget {
  const _NoTransactions();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 38,
            color: Color(0xFF94A3B8),
          ),
          SizedBox(height: 10),
          Text(
            'No transactions yet',
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Give credit or record a payment to start the ledger.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}