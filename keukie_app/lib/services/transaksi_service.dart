import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'baca_respons.dart';
import 'session_service.dart';
import 'token_storage.dart';

class TransaksiService {
  static const _timeout = Duration(seconds: 15);

  Future<String?> _getToken() async {
    return TokenStorage.instance.readToken();
  }

  Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>?> _cekSesi(int statusCode) async {
    if (statusCode != 401) return null;
    await SessionService.instance.expire();
    return {'statusCode': 401, 'message': 'Sesi berakhir'};
  }

  Future<Map<String, dynamic>> getTransaksi({
    String? jenis,
    String? metode,
    String? dari,
    String? sampai,
    String? cari,
  }) async {
    final queryParams = <String, String>{};
    if (jenis != null && jenis.isNotEmpty) queryParams['jenis'] = jenis;
    if (metode != null && metode.isNotEmpty) queryParams['metode'] = metode;
    if (dari != null && dari.isNotEmpty) queryParams['dari'] = dari;
    if (sampai != null && sampai.isNotEmpty) queryParams['sampai'] = sampai;
    if (cari != null && cari.isNotEmpty) queryParams['cari'] = cari;

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/transaksi',
    ).replace(queryParameters: queryParams.isEmpty ? null : queryParams);

    final response = await http
        .get(uri, headers: await _headers())
        .timeout(_timeout);

    final sesiBerakhir = await _cekSesi(response.statusCode);
    if (sesiBerakhir != null) return sesiBerakhir;

    if (response.statusCode == 200) {
      final List data = bacaJsonList(response);
      return {'statusCode': 200, 'data': data};
    }

    return {
      'statusCode': response.statusCode,
      'message': bacaJson(
        response,
        pesanGagal: 'Gagal mengambil data',
      )['message'],
    };
  }

  Future<Map<String, dynamic>> store({
    required String jenis,
    required double nominal,
    required String metode,
    required String tanggal,
    String? catatan,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/transaksi'),
          headers: await _headers(),
          body: jsonEncode({
            'jenis': jenis,
            'nominal': nominal,
            'metode': metode,
            'tanggal': tanggal,
            'catatan': catatan,
          }),
        )
        .timeout(_timeout);

    final sesiBerakhir = await _cekSesi(response.statusCode);
    if (sesiBerakhir != null) return sesiBerakhir;

    return {
      'statusCode': response.statusCode,
      ...bacaJson(response, pesanGagal: 'Gagal menyimpan transaksi'),
    };
  }

  Future<Map<String, dynamic>> update(
    int id, {
    String? jenis,
    double? nominal,
    String? metode,
    String? tanggal,
    String? catatan,
  }) async {
    final body = <String, dynamic>{};
    if (jenis != null) body['jenis'] = jenis;
    if (nominal != null) body['nominal'] = nominal;
    if (metode != null) body['metode'] = metode;
    if (tanggal != null) body['tanggal'] = tanggal;
    if (catatan != null) body['catatan'] = catatan;

    final response = await http
        .put(
          Uri.parse('${ApiConfig.baseUrl}/transaksi/$id'),
          headers: await _headers(),
          body: jsonEncode(body),
        )
        .timeout(_timeout);

    final sesiBerakhir = await _cekSesi(response.statusCode);
    if (sesiBerakhir != null) return sesiBerakhir;

    return {
      'statusCode': response.statusCode,
      ...bacaJson(response, pesanGagal: 'Gagal memperbarui transaksi'),
    };
  }

  Future<Map<String, dynamic>> destroy(int id) async {
    final response = await http
        .delete(
          Uri.parse('${ApiConfig.baseUrl}/transaksi/$id'),
          headers: await _headers(),
        )
        .timeout(_timeout);

    final sesiBerakhir = await _cekSesi(response.statusCode);
    if (sesiBerakhir != null) return sesiBerakhir;

    return {
      'statusCode': response.statusCode,
      ...bacaJson(response, pesanGagal: 'Gagal menghapus transaksi'),
    };
  }
}
