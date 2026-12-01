import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/services/token_storage.dart';

class _BrokenSecureStorage extends FlutterSecureStoragePlatform {
  @override
  Future<bool> containsKey({
    required String key,
    required Map<String, String> options,
  }) async => throw PlatformException(code: 'keystore_error');

  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) async => throw PlatformException(code: 'keystore_error');

  @override
  Future<void> deleteAll({required Map<String, String> options}) async =>
      throw PlatformException(code: 'keystore_error');

  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async => throw PlatformException(code: 'keystore_error');

  @override
  Future<Map<String, String>> readAll({
    required Map<String, String> options,
  }) async => throw PlatformException(code: 'keystore_error');

  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) async => throw PlatformException(code: 'keystore_error');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStoragePlatform.instance = _BrokenSecureStorage();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('readToken tidak melempar saat secure storage rusak, dianggap belum login',
      () async {
    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('readVerifier tidak melempar saat secure storage rusak', () async {
    expect(await TokenStorage.instance.readVerifier(), isNull);
  });

  test('clearToken tidak melempar saat secure storage rusak', () async {
    await expectLater(TokenStorage.instance.clearToken(), completes);
  });

  test('clearToken tetap menghapus token lama di shared_preferences saat secure storage rusak',
      () async {
    SharedPreferences.setMockInitialValues({'token': 'token-lama'});

    await TokenStorage.instance.clearToken();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('token'), isNull,
        reason: 'token lama tidak boleh hidup lagi lewat migrasi');
  });
}
