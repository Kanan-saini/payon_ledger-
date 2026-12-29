import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

class ProfileSetupScreen extends StatefulWidget {
  final String mobile;

  const ProfileSetupScreen({
    super.key,
    required this.mobile,
  });

  @override
  State<ProfileSetupScreen> createState() =>
      _ProfileSetupScreenState();
}

class _ProfileSetupScreenState
    extends State<ProfileSetupScreen> {
  final _nameController =
      TextEditingController();

  final _businessController =
      TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _businessController.dispose();
    super.dispose();
  }

  void _startLedger() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter your name.'),
        ),
      );
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const HomeScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),

            const Text(
              'Set up your profile',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Tell us a little about yourself.',
              style: TextStyle(
                color: Color(0xFF64748B),
              ),
            ),

            const SizedBox(height: 32),

            AppTextField(
              label: 'Name',
              hint: 'Enter your name',
              controller: _nameController,
            ),

            const SizedBox(height: 20),

            AppTextField(
              label: 'Business Name',
              hint: 'Optional',
              controller:
                  _businessController,
            ),

            const Spacer(),

            PrimaryButton(
              text: 'Start Using Ledger',
              onPressed: _startLedger,
            ),
          ],
        ),
      ),
    );
  }
}