import 'dart:convert';

import 'package:http/http.dart' as http;

Map<String, dynamic> bacaJson(
  http.Response response, {
  String pesanGagal = 'Gagal menghubungi server',
}) {
  final isi = response.body.trim();
  if (isi.isEmpty) return {'message': pesanGagal};

  try {
    final data = jsonDecode(isi);
    if (data is Map<String, dynamic>) return data;
    return {'message': pesanGagal};
  } catch (_) {
    return {'message': pesanGagal};
  }
}

List<dynamic> bacaJsonList(
  http.Response response, {
  String pesanGagal = 'Gagal mengambil data',
}) {
  final isi = response.body.trim();
  if (isi.isEmpty) throw FormatException(pesanGagal);

  final data = jsonDecode(isi);
  if (data is! List) throw FormatException(pesanGagal);
  return data;
}
