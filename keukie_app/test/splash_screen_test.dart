import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/screens/dashboard_screen.dart';
import 'package:keukie_app/screens/login_screen.dart';
import 'package:keukie_app/screens/splash_screen.dart';
import 'package:keukie_app/services/session_service.dart';
import 'package:keukie_app/services/token_storage.dart';
import 'package:keukie_app/services/web_auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    SessionService.instance.reset();
  });

  Widget appUji() {
    return MaterialApp(
      navigatorKey: WebAuthService.instance.navigatorKey,
      scaffoldMessengerKey: WebAuthService.instance.messengerKey,
      home: const SplashScreen(),
    );
  }

  testWidgets('tanpa token, layar pembuka membuka layar login', (tester) async {
    await tester.pumpWidget(appUji());
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('dengan token, layar pembuka membuka dashboard', (tester) async {
    await TokenStorage.instance.writeToken('token-aktif');

    await tester.pumpWidget(appUji());
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('layar pembuka menampilkan nama aplikasi', (tester) async {
    await tester.pumpWidget(appUji());
    await tester.pump();

    expect(find.text('Keukie'), findsOneWidget);
  });
}
