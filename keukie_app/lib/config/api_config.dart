import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _publicUrl = String.fromEnvironment('PUBLIC_URL');

  static String get serverUrl {
    if (_publicUrl.isNotEmpty) return _publicUrl;

    if (kReleaseMode) {
      throw StateError(
        'PUBLIC_URL belum diisi saat build rilis. '
        'Build ulang dengan --dart-define=PUBLIC_URL=https://domain-anda',
      );
    }

    return Platform.isAndroid
        ? 'http://10.0.2.2:8000'
        : 'http://127.0.0.1:8000';
  }

  static String get baseUrl => '$serverUrl/api';
}
