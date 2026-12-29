import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth/splash_screen.dart';
import 'providers/app_provider.dart';
import 'services/app_service.dart';

void main() {
  runApp(const PayOnApp());
}

class PayOnApp extends StatelessWidget {
  const PayOnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(
        AppService(),
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'PayOn Ledger',
        home: const SplashScreen(),
      ),
    );
  }
}