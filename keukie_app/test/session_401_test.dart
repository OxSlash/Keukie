import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/services/auth_service.dart';
import 'package:keukie_app/services/dashboard_service.dart';
import 'package:keukie_app/services/profil_service.dart';
import 'package:keukie_app/services/session_service.dart';
import 'package:keukie_app/services/token_storage.dart';
import 'package:keukie_app/services/transaksi_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = null;

  late HttpServer server;
  var balasanStatus = 401;
  var balasanBody = '{"message":"Unauthenticated."}';

  setUpAll(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8000);
    server.listen((request) async {
      request.response
        ..statusCode = balasanStatus
        ..headers.contentType = ContentType.json
        ..write(balasanBody);
      await request.response.close();
    });
  });

  tearDownAll(() async {
    await server.close(force: true);
  });

  setUp(() {
    balasanStatus = 401;
    balasanBody = '{"message":"Unauthenticated."}';
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    SessionService.instance.reset();
  });

  Future<void> siapkanToken() async {
    await TokenStorage.instance.writeToken('token-kedaluwarsa');
  }

  test('DashboardService 401 mengakhiri sesi', () async {
    await siapkanToken();

    await DashboardService().getDashboard();

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('ProfilService 401 mengakhiri sesi', () async {
    await siapkanToken();

    await ProfilService().getProfil();

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('ProfilService updateProfil 401 mengakhiri sesi', () async {
    await siapkanToken();

    await ProfilService().updateProfil(name: 'Nama', email: 'a@b.com');

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('ProfilService updatePassword 401 mengakhiri sesi', () async {
    await siapkanToken();

    await ProfilService().updatePassword(
      currentPassword: 'lama',
      password: 'baru-123456',
      passwordConfirmation: 'baru-123456',
    );

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('TransaksiService getTransaksi 401 mengakhiri sesi', () async {
    await siapkanToken();

    await TransaksiService().getTransaksi();

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('TransaksiService store 401 mengakhiri sesi', () async {
    await siapkanToken();

    await TransaksiService().store(
      jenis: 'pemasukan',
      nominal: 1000,
      metode: 'tunai',
      tanggal: '2026-12-01',
    );

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('TransaksiService update 401 mengakhiri sesi', () async {
    await siapkanToken();

    await TransaksiService().update(1, nominal: 2000);

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('TransaksiService destroy 401 mengakhiri sesi', () async {
    await siapkanToken();

    await TransaksiService().destroy(1);

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('TransaksiService 401 dengan body bukan JSON tidak membuat crash',
      () async {
    balasanBody = '<html>Unauthorized</html>';
    await siapkanToken();

    await TransaksiService().getTransaksi();

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('login 401 tidak mengakhiri sesi karena artinya password salah',
      () async {
    await siapkanToken();

    await AuthService().login('salah@example.com', 'password-salah');

    expect(await TokenStorage.instance.readToken(), 'token-kedaluwarsa');
  });

  test('401 pada rute non-token tidak mengakhiri sesi', () async {
    balasanStatus = 500;
    await siapkanToken();

    await DashboardService().getDashboard();

    expect(await TokenStorage.instance.readToken(), 'token-kedaluwarsa');
  });
}
