import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/services/token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  test('token yang disimpan bisa dibaca kembali', () async {
    await TokenStorage.instance.writeToken('token-baru');

    expect(await TokenStorage.instance.readToken(), 'token-baru');
  });

  test('token lama di shared_preferences dimigrasikan ke secure storage', () async {
    SharedPreferences.setMockInitialValues({'token': 'token-lama'});

    final token = await TokenStorage.instance.readToken();

    expect(token, 'token-lama');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('token'), isNull,
        reason: 'token lama harus dihapus supaya tidak dimigrasikan dua kali');
  });

  test('clearToken menghapus token di secure storage dan shared_preferences', () async {
    SharedPreferences.setMockInitialValues({'token': 'token-lama'});
    await TokenStorage.instance.writeToken('token-baru');

    await TokenStorage.instance.clearToken();

    expect(await TokenStorage.instance.readToken(), isNull,
        reason: 'token lama tidak boleh hidup lagi lewat migrasi');
  });

  test('verifier disimpan, dibaca, dan dihapus', () async {
    await TokenStorage.instance.writeVerifier('verifier-123');

    expect(await TokenStorage.instance.readVerifier(), 'verifier-123');

    await TokenStorage.instance.clearVerifier();

    expect(await TokenStorage.instance.readVerifier(), isNull);
  });

  test('verifier lama di shared_preferences dimigrasikan', () async {
    SharedPreferences.setMockInitialValues({'auth_verifier': 'verifier-lama'});

    expect(await TokenStorage.instance.readVerifier(), 'verifier-lama');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_verifier'), isNull);
  });

  test('token kosong dianggap belum login', () async {
    await TokenStorage.instance.writeToken('');

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('token berisi spasi dianggap belum login', () async {
    await TokenStorage.instance.writeToken('   ');

    expect(await TokenStorage.instance.readToken(), isNull);
  });

  test('token kosong lama di shared_preferences tidak dimigrasikan', () async {
    SharedPreferences.setMockInitialValues({'token': ''});

    expect(await TokenStorage.instance.readToken(), isNull);
  });
}
