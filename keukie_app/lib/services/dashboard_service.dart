import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'token_storage.dart';

class DashboardService {
  Future<Map<String, dynamic>> getDashboard() async {
    final token = await TokenStorage.instance.readToken();
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/dashboard'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    print("DASHBOARD STATUS: ${response.statusCode}");
    print("DASHBOARD BODY: ${response.body}");
    final data = jsonDecode(response.body);
    return {'statusCode': response.statusCode, ...data};
  }
}