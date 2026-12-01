import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/screens/dashboard_screen.dart';
import 'package:keukie_app/screens/login_screen.dart';
import 'package:keukie_app/services/token_storage.dart';
import 'package:keukie_app/services/web_auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('logout menghapus token lokal dan kembali ke layar login',
      (tester) async {
    await TokenStorage.instance.writeToken('token-aktif');

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: WebAuthService.instance.navigatorKey,
        scaffoldMessengerKey: WebAuthService.instance.messengerKey,
        home: const DashboardScreen(),
      ),
    );
    await tester.pump();

    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(await TokenStorage.instance.readToken(), isNull,
        reason: 'logout harus menghapus token lokal');
    expect(find.byType(LoginScreen), findsOneWidget,
        reason: 'user harus kembali ke layar login');
  });
}
