import 'dart:async';

import 'package:flutter/material.dart';

import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(
      const Duration(seconds: 2),
      () {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginScreen(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // -------------------------------
            // CENTER LOGO
            // -------------------------------

            Center(
              child: TweenAnimationBuilder<double>(
                duration: const Duration(
                  milliseconds: 900,
                ),
                curve: Curves.easeOutCubic,
                tween: Tween(
                  begin: 0.82,
                  end: 1.0,
                ),
                builder: (
                  context,
                  scale,
                  child,
                ) {
                  return Opacity(
                    opacity: scale,
                    child: Transform.scale(
                      scale: scale,
                      child: child,
                    ),
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/payon_logo.png',
                      width: 285,
                      fit: BoxFit.contain,
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'Your digital bahi.',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Simple. Clear. Yours.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // -------------------------------
            // BOTTOM
            // -------------------------------

            Positioned(
              left: 30,
              right: 30,
              bottom: 32,
              child: Column(
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Color(0xFF2563EB),
                      size: 25,
                    ),
                  ),

                  const SizedBox(height: 13),

                  const Text(
                    'Manage dues, payments and advances',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),

                  const SizedBox(height: 4),

                  const Text(
                    'without the physical register.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF94A3B8),
                    ),
                  ),

                  const SizedBox(height: 24),

                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(10),
                    child: const SizedBox(
                      height: 4,
                      child:
                          LinearProgressIndicator(
                        backgroundColor:
                            Color(0xFFE2E8F0),
                        valueColor:
                            AlwaysStoppedAnimation<
                                Color>(
                          Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'PAYON LEDGER',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                      color: Color(0xFFCBD5E1),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}