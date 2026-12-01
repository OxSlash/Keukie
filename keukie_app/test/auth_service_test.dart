import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/services/auth_service.dart';
import 'package:keukie_app/services/token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = null;

  late HttpServer server;
  final requests = <({String path, String auth})>[];

  setUpAll(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8000);
    server.listen((request) async {
      requests.add((
        path: request.uri.path,
        auth: request.headers.value('authorization') ?? '',
      ));
      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'message': 'ok'}));
      await request.response.close();
    });
  });

  tearDownAll(() async {
    await server.close(force: true);
  });

  setUp(() {
    requests.clear();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  test('logout mencabut token di server dengan endpoint dan header yang benar',
      () async {
    await TokenStorage.instance.writeToken('token-aktif');

    await AuthService().logout();

    expect(requests, hasLength(1));
    expect(requests.single.path, '/api/logout');
    expect(requests.single.auth, 'Bearer token-aktif');
    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('getToken membaca token dari TokenStorage', () async {
    await TokenStorage.instance.writeToken('token-dari-secure-storage');

    expect(await AuthService().getToken(), 'token-dari-secure-storage');
  });

  test('logout tetap menghapus token lokal walau server tidak terjangkau',
      () async {
    await TokenStorage.instance.writeToken('token-aktif');

    await HttpOverrides.runZoned(
      () async => AuthService().logout(),
      createHttpClient: (_) => _ThrowingHttpClient(),
    );

    expect(await TokenStorage.instance.readToken(), isNull,
        reason: 'user harus tetap keluar walau server tidak terjangkau');
  });
}

class _ThrowingHttpClient implements HttpClient {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw const SocketException('server tidak terjangkau');
}
