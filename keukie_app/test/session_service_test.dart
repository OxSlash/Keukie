import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/screens/login_screen.dart';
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

  Widget appDenganHalamanAwal(Widget halaman) {
    return MaterialApp(
      navigatorKey: WebAuthService.instance.navigatorKey,
      scaffoldMessengerKey: WebAuthService.instance.messengerKey,
      home: halaman,
    );
  }

  testWidgets('expire menghapus token dan kembali ke layar login',
      (tester) async {
    await TokenStorage.instance.writeToken('token-aktif');

    await tester.pumpWidget(
      appDenganHalamanAwal(const Scaffold(body: Text('Halaman Rahasia'))),
    );
    await tester.pump();

    await SessionService.instance.expire();
    await tester.pumpAndSettle();

    expect(await TokenStorage.instance.readToken(), isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Halaman Rahasia'), findsNothing);
  });

  testWidgets('expire hanya berjalan sekali walau dipanggil berkali-kali',
      (tester) async {
    await TokenStorage.instance.writeToken('token-aktif');

    await tester.pumpWidget(
      appDenganHalamanAwal(const Scaffold(body: Text('Halaman Rahasia'))),
    );
    await tester.pump();

    await Future.wait([
      SessionService.instance.expire(),
      SessionService.instance.expire(),
      SessionService.instance.expire(),
    ]);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('setelah reset, expire bisa berjalan lagi', (tester) async {
    await TokenStorage.instance.writeToken('token-aktif');

    await tester.pumpWidget(
      appDenganHalamanAwal(const Scaffold(body: Text('Halaman Rahasia'))),
    );
    await tester.pump();

    await SessionService.instance.expire();
    await tester.pumpAndSettle();

    SessionService.instance.reset();

    await tester.pumpWidget(
      appDenganHalamanAwal(const Scaffold(body: Text('Halaman Lain'))),
    );
    await tester.pump();

    await SessionService.instance.expire();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
