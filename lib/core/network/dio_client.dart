import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:fixit_app/core/config/app_config.dart';

typedef TokenReader = Future<String?> Function();
typedef TokenWriter = Future<void> Function(String? token);

class DioClient {
  DioClient({
    required TokenReader readToken,
    required TokenWriter writeToken,
  })  : _readToken = readToken,
        _writeToken = writeToken {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.restBase,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          debugPrint('🚀 Sending Request to: ${options.uri}');
          if (options.data is! FormData) {
            options.headers.putIfAbsent(Headers.contentTypeHeader, () => Headers.jsonContentType);
          }
          final t = await _readToken();

          if (t != null && t.isNotEmpty) {
            options.headers['x-auth-token'] = t;
          }
          return handler.next(options);
        },
        onError: (e, handler) async {
          if (e.response != null) {
            debugPrint("❌ Status Code: ${e.response?.statusCode}");
          } else {
            debugPrint("❌ Request Error: ${e.message}");
          }
          debugPrint('⚠️ Error URL: ${e.requestOptions.uri}');
          if (e.response?.statusCode == 401) {
            await _writeToken(null);
          }
          return handler.next(e);
        },
      ),
    );
  }

  final TokenReader _readToken;
  final TokenWriter _writeToken;
  late final Dio _dio;

  Dio get dio => _dio;
}

