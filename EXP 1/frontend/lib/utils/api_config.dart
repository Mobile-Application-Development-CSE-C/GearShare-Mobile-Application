import 'package:flutter/foundation.dart';

/// Central API configuration for connecting Flutter frontend to the Node.js + Express backend.
class ApiConfig {
  static const String _envBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');

  static String? _customBaseUrl;

  static void setCustomBaseUrl(String? url) {
    _customBaseUrl = url?.trim().isEmpty == true ? null : url?.trim();
  }

  static String get baseUrl {
    if (_customBaseUrl != null) return _customBaseUrl!;
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android emulator maps 10.0.2.2 to host machine localhost.
      return 'http://10.0.2.2:5000/api';
    }
    return 'http://localhost:5000/api';
  }

  static String get usersEndpoint => '$baseUrl/users';
  static String get toolsEndpoint => '$baseUrl/tools';
  static String get bookingsEndpoint => '$baseUrl/bookings';
  static String get notificationsEndpoint => '$baseUrl/notifications';
}
