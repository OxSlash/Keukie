import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:keukie_app/services/token_storage.dart';
import 'package:keukie_app/services/web_auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  test('startGoogle menyimpan verifier di secure storage, bukan shared_preferences',
      () async {
    try {
      await WebAuthService.instance.startGoogle();
    } catch (_) {}

    final verifier = await TokenStorage.instance.readVerifier();

    expect(verifier, isNotNull);
    expect(verifier!.length, greaterThanOrEqualTo(43));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_verifier'), isNull,
        reason: 'verifier tidak boleh lagi ditulis ke shared_preferences');
  });
}
