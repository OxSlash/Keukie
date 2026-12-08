import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'baca_respons.dart';
import 'session_service.dart';
import 'token_storage.dart';

class DashboardService {
  Future<Map<String, dynamic>> getDashboard() async {
    final token = await TokenStorage.instance.readToken();
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/dashboard'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 401) {
      await SessionService.instance.expire();
      return {'statusCode': 401, 'message': 'Sesi berakhir'};
    }

    final data = bacaJson(response, pesanGagal: 'Gagal memuat dashboard');
    return {'statusCode': response.statusCode, ...data};
  }
}
