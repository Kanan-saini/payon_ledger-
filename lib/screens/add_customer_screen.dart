import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import 'customer_detail_screen.dart';

class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({super.key});

  @override
  State<AddCustomerScreen> createState() =>
      _AddCustomerScreenState();
}

class _AddCustomerScreenState
    extends State<AddCustomerScreen> {
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _businessController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _businessController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final mobile = _mobileController.text.trim();

    if (name.isEmpty) {
      _showMessage('Please enter a name.');
      return;
    }

    if (mobile.length != 10) {
      _showMessage(
        'Please enter a valid 10-digit mobile number.',
      );
      return;
    }

    final customer =
        await context.read<AppProvider>().addCustomer(
              name: name,
              mobile: mobile,
              businessName: _optionalValue(
                _businessController,
              ),
              address: _optionalValue(
                _addressController,
              ),
              notes: _optionalValue(
                _notesController,
              ),
            );

    if (!mounted) return;

    if (customer != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => CustomerDetailScreen(
            customer: customer,
          ),
        ),
      );
    } else {
      _showMessage(
        'Unable to add customer. Please try again.',
      );
    }
  }

  String? _optionalValue(
    TextEditingController controller,
  ) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Customer'),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            20,
            8,
            20,
            16,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const Text(
                'Basic details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),

              const SizedBox(height: 10),

              AppTextField(
                label: 'Name',
                hint: 'e.g. Rahul Sharma',
                controller: _nameController,
              ),

              const SizedBox(height: 12),

              AppTextField(
                label: 'Mobile Number',
                hint: '10-digit mobile number',
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
              ),

              const SizedBox(height: 20),

              const Text(
                'Additional details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Optional — you can add these later too.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                ),
              ),

              const SizedBox(height: 10),

              AppTextField(
                label: 'Business / Shop Name',
                hint: 'Optional',
                controller: _businessController,
              ),

              const SizedBox(height: 12),

              AppTextField(
                label: 'Address',
                hint: 'Optional',
                controller: _addressController,
                maxLines: 2,
              ),

              const SizedBox(height: 12),

              AppTextField(
                label: 'Notes',
                hint: 'Optional',
                controller: _notesController,
                maxLines: 2,
              ),

              const Spacer(),

              PrimaryButton(
                text: 'Add Customer',
                loading: app.loading,
                onPressed: _save,
              ),

              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}