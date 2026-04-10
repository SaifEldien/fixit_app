import 'dart:io';

class AppConfig {
  AppConfig._();

  static final String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: Platform.isAndroid? 'http://10.0.2.2:5000'
    : 'http://localhost:5000',
  );

  static const String graphqlUrl = String.fromEnvironment(
    'GRAPHQL_URL',
    defaultValue: '',
  );

  static const String socketUrl = String.fromEnvironment(
    'SOCKET_URL',
    defaultValue: '',
  );

  static String get restBase => apiBaseUrl.endsWith('/')
      ? '${apiBaseUrl}api'
      : '$apiBaseUrl/api';

  static String get effectiveSocketUrl {
    if (graphqlUrl.isNotEmpty && socketUrl.isEmpty) {
    }
    if (socketUrl.isNotEmpty) return socketUrl;
    return apiBaseUrl;
  }

  static const String versionCheckPath = String.fromEnvironment(
    'VERSION_CHECK_PATH',
    defaultValue: '/api/health',
  );
}

