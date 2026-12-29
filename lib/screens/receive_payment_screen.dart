import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/customer.dart';
import '../providers/app_provider.dart';

class ReceivePaymentScreen extends StatefulWidget {
  final Customer customer;

  const ReceivePaymentScreen({
    super.key,
    required this.customer,
  });

  @override
  State<ReceivePaymentScreen> createState() =>
      _ReceivePaymentScreenState();
}

class _ReceivePaymentScreenState
    extends State<ReceivePaymentScreen> {
  final _amountController =
      TextEditingController();

  final _descriptionController =
      TextEditingController();

  final _referenceController =
      TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(
      _amountController.text.trim(),
    );

    if (amount == null || amount <= 0) {
      _showMessage('Enter a valid amount.');
      return;
    }

    await context
        .read<AppProvider>()
        .receivePayment(
          widget.customer,
          amount,
          description:
              _descriptionController.text.trim().isEmpty
                  ? null
                  : _descriptionController.text.trim(),
          referenceNumber:
              _referenceController.text.trim().isEmpty
                  ? null
                  : _referenceController.text.trim(),
        );

    if (!mounted) return;

    Navigator.pop(context);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading =
        context.watch<AppProvider>().loading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receive Payment'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                widget.customer.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Record payment received from this customer.',
                style: TextStyle(
                  color: Color(0xFF64748B),
                ),
              ),

              const SizedBox(height: 28),

              TextField(
                controller: _amountController,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration:
                    const InputDecoration(
                  labelText: 'Amount',
                  hintText: 'Enter amount',
                  prefixText: '₹ ',
                ),
              ),

              const SizedBox(height: 18),

              TextField(
                controller:
                    _descriptionController,
                decoration:
                    const InputDecoration(
                  labelText: 'Description',
                  hintText:
                      'e.g. Cash payment',
                ),
              ),

              const SizedBox(height: 18),

              TextField(
                controller:
                    _referenceController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Reference / Receipt Number',
                  hintText:
                      'Optional',
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed:
                      loading ? null : _submit,
                  child: loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Receive Payment',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}