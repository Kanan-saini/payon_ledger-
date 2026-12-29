import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import '../screens/home_screen.dart';

class OtpScreen extends StatefulWidget {
  final String mobile;

  const OtpScreen({
    super.key,
    required this.mobile,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController =
      TextEditingController();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    final otp = _otpController.text.trim();

    if (otp.length != 6) {
      _showMessage(
        'Please enter the 6-digit OTP.',
      );
      return;
    }

    final success = await context
        .read<AppProvider>()
        .verifyOtp(otp);

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    } else {
      _showMessage(
        'Invalid OTP. Please try again.',
      );
    }
  }

  Future<void> _resendOtp() async {
    final success = await context
        .read<AppProvider>()
        .sendOtp(widget.mobile);

    if (!mounted) return;

    if (success) {
      _showMessage(
        'A new OTP has been sent.',
      );
    } else {
      _showMessage(
        'Unable to resend OTP.',
      );
    }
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Back
              IconButton(
                onPressed: app.loading
                    ? null
                    : () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                ),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),

              const SizedBox(height: 32),

              Container(
                height: 56,
                width: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius:
                      BorderRadius.circular(17),
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: Color(0xFF2563EB),
                  size: 28,
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Verify your number',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: Color(0xFF0F172A),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'We sent a 6-digit verification code to',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF64748B),
                ),
              ),

              const SizedBox(height: 6),

              Text(
                '+91 ${widget.mobile}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0F172A),
                ),
              ),

              const SizedBox(height: 36),

              AppTextField(
                label: 'Verification Code',
                hint: 'Enter 6-digit OTP',
                controller: _otpController,
                keyboardType:
                    TextInputType.number,
                    maxLength: 6,
              ),

              const SizedBox(height: 22),

              PrimaryButton(
                text: 'Verify & Continue',
                loading: app.loading,
                onPressed: _verifyOtp,
              ),

              const SizedBox(height: 18),

              Center(
                child: TextButton(
                  onPressed:
                      app.loading ? null : _resendOtp,
                  child: const Text(
                    'Resend OTP',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius:
                      BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE2E8F0),
                  ),
                ),
                child: const Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: Color(0xFF64748B),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Never share your verification code '
                        'with anyone.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}