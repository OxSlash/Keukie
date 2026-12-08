import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/services/auth_service.dart';
import 'package:keukie_app/services/dashboard_service.dart';
import 'package:keukie_app/services/session_service.dart';
import 'package:keukie_app/services/token_storage.dart';
import 'package:keukie_app/services/transaksi_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = null;

  late HttpServer server;
  var tunda = Duration.zero;
  var status = 200;
  var body = '{"message":"ok"}';

  setUpAll(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8000);
    server.listen((request) async {
      if (tunda > Duration.zero) await Future<void>.delayed(tunda);
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(body);
      await request.response.close();
    });
  });

  tearDownAll(() async {
    await server.close(force: true);
  });

  setUp(() {
    tunda = Duration.zero;
    status = 200;
    body = '{"message":"ok"}';
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    SessionService.instance.reset();
  });

  test('login yang melewati batas waktu dijawab TimeoutException', () async {
    tunda = const Duration(seconds: 25);

    await expectLater(
      AuthService().login('a@b.com', 'password123'),
      throwsA(isA<TimeoutException>()),
    );
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('login yang kehabisan waktu tidak menyimpan token', () async {
    tunda = const Duration(seconds: 25);

    try {
      await AuthService().login('a@b.com', 'password123');
    } catch (_) {}

    expect(
      await TokenStorage.instance.readToken(),
      isNull,
      reason: 'token tidak boleh tersimpan dari permintaan yang gagal',
    );
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('dashboard yang melewati batas waktu tidak mengeluarkan pengguna',
      () async {
    await TokenStorage.instance.writeToken('token-aktif');
    tunda = const Duration(seconds: 20);

    await expectLater(
      DashboardService().getDashboard(),
      throwsA(isA<TimeoutException>()),
    );

    expect(
      await TokenStorage.instance.readToken(),
      'token-aktif',
      reason: 'jaringan lambat bukan alasan mengeluarkan pengguna',
    );
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('simpan transaksi yang melewati batas waktu tidak menghapus token',
      () async {
    await TokenStorage.instance.writeToken('token-aktif');
    tunda = const Duration(seconds: 20);

    await expectLater(
      TransaksiService().store(
        jenis: 'pemasukan',
        nominal: 5000,
        metode: 'tunai',
        tanggal: '2026-12-01',
      ),
      throwsA(isA<TimeoutException>()),
    );

    expect(await TokenStorage.instance.readToken(), 'token-aktif');
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('token kedaluwarsa saat aplikasi dibuka mengakhiri sesi', () async {
    await TokenStorage.instance.writeToken('token-kedaluwarsa');
    status = 401;
    body = '{"message":"Unauthenticated."}';

    await DashboardService().getDashboard();

    expect(
      await TokenStorage.instance.readToken(),
      isNull,
      reason: 'token yang ditolak server harus dibuang',
    );
  });

  test('body bukan JSON saat sukses tidak membuat aplikasi crash', () async {
    await TokenStorage.instance.writeToken('token-aktif');
    body = '<html>halaman galat</html>';

    final hasil = await DashboardService().getDashboard();

    expect(hasil['statusCode'], 200);
    expect(
      hasil['message'],
      'Gagal memuat dashboard',
      reason: 'body rusak harus jadi pesan, bukan crash',
    );
  });

  test('respons 500 dengan body kosong tetap mengembalikan status', () async {
    await TokenStorage.instance.writeToken('token-aktif');
    status = 500;
    body = '';

    final hasil = await TransaksiService().getTransaksi();

    expect(hasil['statusCode'], 500);
    expect(hasil['message'], isNotNull);
    expect(await TokenStorage.instance.readToken(), 'token-aktif');
  });

  test('daftar transaksi dengan body bukan list tidak membuat crash', () async {
    await TokenStorage.instance.writeToken('token-aktif');
    body = '{"message":"bukan list"}';

    await expectLater(
      TransaksiService().getTransaksi(),
      throwsA(isA<FormatException>()),
    );
  });
}
