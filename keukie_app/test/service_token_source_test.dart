import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/services/dashboard_service.dart';
import 'package:keukie_app/services/profil_service.dart';
import 'package:keukie_app/services/token_storage.dart';
import 'package:keukie_app/services/transaksi_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = null;

  late HttpServer server;
  final receivedAuthHeaders = <String>[];

  setUpAll(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8000);
    server.listen((request) async {
      receivedAuthHeaders.add(request.headers.value('authorization') ?? '');
      final body = request.uri.path.endsWith('/transaksi') ? <Object>[] : <String, Object>{'message': 'ok'};
      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(body));
      await request.response.close();
    });
  });

  tearDownAll(() async {
    await server.close(force: true);
  });

  setUp(() {
    receivedAuthHeaders.clear();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> expectTokenFromSecureStorageIsSent(
    Future<void> Function() call,
  ) async {
    await TokenStorage.instance.writeToken('token-dari-secure-storage');

    await call();

    expect(receivedAuthHeaders.single, 'Bearer token-dari-secure-storage');
  }

  test('DashboardService mengirim token dari secure storage', () async {
    await expectTokenFromSecureStorageIsSent(
      () => DashboardService().getDashboard(),
    );
  });

  test('TransaksiService mengirim token dari secure storage', () async {
    await expectTokenFromSecureStorageIsSent(
      () => TransaksiService().getTransaksi(),
    );
  });

  test('ProfilService mengirim token dari secure storage', () async {
    await expectTokenFromSecureStorageIsSent(
      () => ProfilService().getProfil(),
    );
  });
}
