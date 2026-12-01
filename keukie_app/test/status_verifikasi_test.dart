import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/services/profil_service.dart';
import 'package:keukie_app/services/session_service.dart';
import 'package:keukie_app/services/token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = null;

  late HttpServer server;
  var bodyUser = '{}';

  setUpAll(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8000);
    server.listen((request) async {
      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType.json
        ..write(bodyUser);
      await request.response.close();
    });
  });

  tearDownAll(() async {
    await server.close(force: true);
  });

  setUp(() {
    bodyUser = '{}';
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    SessionService.instance.reset();
  });

  Future<Map<String, dynamic>> ambilProfil(String json) async {
    bodyUser = json;
    await TokenStorage.instance.writeToken('token-aktif');
    return ProfilService().getProfil();
  }

  test('email belum diverifikasi dikenali dari email_verified_at null',
      () async {
    final hasil = await ambilProfil(
      '{"name":"Uji","email":"uji@example.com","email_verified_at":null}',
    );

    expect(hasil['emailBelumVerifikasi'], isTrue);
  });

  test('email sudah diverifikasi dikenali dari email_verified_at terisi',
      () async {
    final hasil = await ambilProfil(
      '{"name":"Uji","email":"uji@example.com","email_verified_at":"2026-12-01T00:00:00.000000Z"}',
    );

    expect(hasil['emailBelumVerifikasi'], isFalse);
  });

  test('respons tanpa email_verified_at dianggap belum verifikasi', () async {
    final hasil = await ambilProfil('{"name":"Uji"}');

    expect(hasil['emailBelumVerifikasi'], isTrue);
  });

  test('email user dikembalikan untuk ditampilkan', () async {
    final hasil = await ambilProfil(
      '{"email":"uji@example.com","email_verified_at":null}',
    );

    expect(hasil['email'], 'uji@example.com');
  });
}
