import 'package:flutter/foundation.dart' show kIsWeb;

class AppConfig {
  static const String lanBaseUrl = 'http://192.168.1.15:5000';
  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:5000';

  static String get baseUrl {
    if (kIsWeb) {
      return lanBaseUrl;
    }
    // Khi chạy trên iPhone / điện thoại thật qua Wi-Fi cùng LAN: dùng lanBaseUrl
    return lanBaseUrl;
  }

  static String get apiBaseUrl => '$baseUrl/api';
  static String get socketUrl => baseUrl;
}
