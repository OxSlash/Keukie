import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/services/auth_service.dart';
import 'package:keukie_app/services/session_service.dart';
import 'package:keukie_app/services/token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = null;

  late HttpServer server;
  var statusLogin = 403;
  var statusResend = 200;
  var bodyLogin = '{"message":"Email belum diverifikasi"}';
  final requestResend = <String>[];

  setUpAll(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8000);
    server.listen((request) async {
      if (request.uri.path == '/api/email/resend-publik') {
        requestResend.add(await utf8.decoder.bind(request).join());
        request.response
          ..statusCode = statusResend
          ..headers.contentType = ContentType.json
          ..write('{"message":"Jika email terdaftar dan belum diverifikasi, link verifikasi telah dikirim."}');
      } else {
        request.response
          ..statusCode = statusLogin
          ..headers.contentType = ContentType.json
          ..write(bodyLogin);
      }
      await request.response.close();
    });
  });

  tearDownAll(() async {
    await server.close(force: true);
  });

  setUp(() {
    statusLogin = 403;
    statusResend = 200;
    bodyLogin = '{"message":"Email belum diverifikasi"}';
    requestResend.clear();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    SessionService.instance.reset();
  });

  test('login 403 mengembalikan status 403 dan tidak menyimpan token', () async {
    final hasil = await AuthService().login('belum@example.com', 'password-123');

    expect(hasil['statusCode'], 403);
    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('login 403 tidak memicu sesi berakhir', () async {
    await TokenStorage.instance.writeToken('token-lama');

    await AuthService().login('belum@example.com', 'password-123');

    expect(await TokenStorage.instance.readToken(), 'token-lama');
  });

  test('kirimUlangVerifikasi mengirim email ke rute publik', () async {
    await AuthService().kirimUlangVerifikasi('belum@example.com');

    expect(requestResend, hasLength(1));
    expect(requestResend.single, contains('belum@example.com'));
  });

  test('kirimUlangVerifikasi mengembalikan status server', () async {
    statusResend = 429;

    final hasil = await AuthService().kirimUlangVerifikasi('belum@example.com');

    expect(hasil['statusCode'], 429);
  });
}
