import 'package:flutter/material.dart';

import '../screens/login_screen.dart';
import 'token_storage.dart';
import 'web_auth_service.dart';

class SessionService {
  SessionService._();

  static final SessionService instance = SessionService._();

  bool _sedangDiproses = false;

  Future<void> expire() async {
    if (_sedangDiproses) return;
    _sedangDiproses = true;

    await TokenStorage.instance.clearToken();

    WebAuthService.instance.messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Sesi berakhir, silakan masuk lagi')),
    );

    WebAuthService.instance.navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void reset() {
    _sedangDiproses = false;
  }
}
