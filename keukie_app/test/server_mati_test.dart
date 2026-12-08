import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/screens/login_screen.dart';
import 'package:keukie_app/screens/register_screen.dart';
import 'package:keukie_app/services/dashboard_service.dart';
import 'package:keukie_app/services/profil_service.dart';
import 'package:keukie_app/services/session_service.dart';
import 'package:keukie_app/services/token_storage.dart';
import 'package:keukie_app/services/transaksi_service.dart';
import 'package:keukie_app/services/web_auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = null;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    SessionService.instance.reset();
  });

  Future<T> tanpaServer<T>(Future<T> Function() aksi) {
    return HttpOverrides.runZoned(aksi, createHttpClient: (_) => _ServerMati());
  }

  test('dashboard gagal tanpa server tidak menghapus token', () async {
    await TokenStorage.instance.writeToken('token-aktif');

    await expectLater(
      tanpaServer(() => DashboardService().getDashboard()),
      throwsA(isA<SocketException>()),
    );

    expect(
      await TokenStorage.instance.readToken(),
      'token-aktif',
      reason: 'server mati bukan alasan mengeluarkan pengguna',
    );
  });

  test('profil gagal tanpa server tidak menghapus token', () async {
    await TokenStorage.instance.writeToken('token-aktif');

    await expectLater(
      tanpaServer(() => ProfilService().getProfil()),
      throwsA(isA<SocketException>()),
    );

    expect(await TokenStorage.instance.readToken(), 'token-aktif');
  });

  test('simpan transaksi gagal tanpa server tidak menghapus token', () async {
    await TokenStorage.instance.writeToken('token-aktif');

    await expectLater(
      tanpaServer(
        () => TransaksiService().store(
          jenis: 'pemasukan',
          nominal: 1000,
          metode: 'tunai',
          tanggal: '2026-12-01',
        ),
      ),
      throwsA(isA<SocketException>()),
    );

    expect(await TokenStorage.instance.readToken(), 'token-aktif');
  });

  testWidgets('login saat server mati menampilkan pesan, bukan layar kosong',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: WebAuthService.instance.navigatorKey,
        scaffoldMessengerKey: WebAuthService.instance.messengerKey,
        home: const LoginScreen(),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField).at(0), 'a@b.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');

    await tester.tap(find.text('Masuk'));
    await tester.pump();

    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(seconds: 3));
    });
    await tester.pump();
    await tester.pump();

    expect(
      find.text('Terjadi kesalahan, coba lagi'),
      findsOneWidget,
      reason: 'pengguna harus tahu login gagal, bukan menunggu tanpa pesan',
    );
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('daftar saat server mati menampilkan pesan yang bisa dibaca',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RegisterScreen()),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField).at(0), 'Ryan');
    await tester.enterText(find.byType(TextField).at(1), 'a@b.com');
    await tester.enterText(find.byType(TextField).at(2), 'password123');
    await tester.enterText(find.byType(TextField).at(3), 'password123');

    await tester.tap(find.text('Daftar'));
    await tester.pump();

    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(seconds: 3));
    });
    await tester.pump();
    await tester.pump();

    expect(
      find.text('Tidak dapat terhubung ke server'),
      findsOneWidget,
    );
  });
}

class _ServerMati implements HttpClient {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw const SocketException('server tidak terjangkau');
}
