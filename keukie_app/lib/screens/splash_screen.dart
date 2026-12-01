import 'package:flutter/material.dart';

import '../services/session_service.dart';
import '../services/token_storage.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color accentColor = Color(0xFF00FFCC);

  @override
  void initState() {
    super.initState();
    _tentukanHalaman();
  }

  Future<void> _tentukanHalaman() async {
    final token = await TokenStorage.instance.readToken();

    if (token != null) {
      SessionService.instance.reset();
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => token != null ? const DashboardScreen() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Keukie',
              style: TextStyle(
                color: accentColor,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            CircularProgressIndicator(color: accentColor),
          ],
        ),
      ),
    );
  }
}
