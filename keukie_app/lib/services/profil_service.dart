import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'baca_respons.dart';
import 'session_service.dart';
import 'token_storage.dart';

class ProfilService {
  Future<String?> _getToken() async {
    return TokenStorage.instance.readToken();
  }

  Future<Map<String, dynamic>> _tangani(Map<String, dynamic> hasil, int status) async {
    if (status == 401) {
      await SessionService.instance.expire();
      return {'statusCode': 401, 'message': 'Sesi berakhir'};
    }
    return hasil;
  }

  Future<Map<String, dynamic>> getProfil() async {
    final token = await _getToken();
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/user'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 401) {
      return _tangani({}, response.statusCode);
    }

    final data = bacaJson(response, pesanGagal: 'Gagal memuat profil');

    return {
      'statusCode': response.statusCode,
      ...data,
      'emailBelumVerifikasi': data['email_verified_at'] == null,
    };
  }

  Future<Map<String, dynamic>> updateProfil({
    required String name,
    required String email,
  }) async {
    final token = await _getToken();
    final response = await http
        .put(
          Uri.parse('${ApiConfig.baseUrl}/profil'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'name': name, 'email': email}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 401) {
      return _tangani({}, response.statusCode);
    }

    final data = bacaJson(response, pesanGagal: 'Gagal memperbarui profil');
    return {'statusCode': response.statusCode, ...data};
  }

  Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    final token = await _getToken();
    final response = await http
        .put(
          Uri.parse('${ApiConfig.baseUrl}/profil/password'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'current_password': currentPassword,
            'password': password,
            'password_confirmation': passwordConfirmation,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 401) {
      return _tangani({}, response.statusCode);
    }

    final data = bacaJson(response, pesanGagal: 'Gagal mengubah password');
    return {'statusCode': response.statusCode, ...data};
  }
}
