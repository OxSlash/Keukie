import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'baca_respons.dart';
import 'token_storage.dart';

class AuthService {
  static const _timeout = Duration(seconds: 20);

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/register'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({
            'name': name,
            'email': email,
            'password': password,
            'password_confirmation': passwordConfirmation,
          }),
        )
        .timeout(_timeout);

    final data = bacaJson(response, pesanGagal: 'Register gagal');

    return {'statusCode': response.statusCode, ...data};
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/login'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(_timeout);

    final data = bacaJson(response, pesanGagal: 'Login gagal');

    if (response.statusCode == 200) {
      await TokenStorage.instance.writeToken(data['token']);
    }

    return {'statusCode': response.statusCode, ...data};
  }

  Future<void> logout() async {
    final token = await TokenStorage.instance.readToken();

    try {
      if (token != null) {
        await http
            .post(
              Uri.parse('${ApiConfig.baseUrl}/logout'),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                'Authorization': 'Bearer $token',
              },
            )
            .timeout(const Duration(seconds: 10));
      }
    } catch (_) {
    } finally {
      await TokenStorage.instance.clearToken();
    }
  }

  Future<String?> getToken() async {
    return TokenStorage.instance.readToken();
  }

  Future<Map<String, dynamic>> kirimUlangVerifikasi(String email) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/email/resend-publik'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'email': email}),
        )
        .timeout(_timeout);

    final data = bacaJson(response, pesanGagal: 'Gagal mengirim ulang email');
    return {'statusCode': response.statusCode, ...data};
  }
}