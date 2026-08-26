import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:jovem_lagoa_app/core/data/constants.dart';
import 'package:jovem_lagoa_app/core/routes/route_names.dart';
import 'package:jovem_lagoa_app/core/utils/secure_storage.dart';
import 'package:jovem_lagoa_app/main.dart';

class ApiClient {
  ApiClient._privateConstructor()
      : _dio = Dio(
          BaseOptions(
            baseUrl: apiBaseUrl,
            headers: {
              'Content-Type': 'application/json',
            },
          ),
        ),
        _secureStorage = SecureStorage() {
    // fix for handshake fail
    (_dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
      final client = HttpClient();
      client.badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
      return client;
    };

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final String? token = await _secureStorage.get('token');
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _secureStorage.clear();
            navigatorKey.currentState
                ?.pushNamedAndRemoveUntil(RouteNames.login, (route) => false);
          }
          return handler.next(error);
        },
      ),
    );
  }

  static final ApiClient _instance = ApiClient._privateConstructor();

  factory ApiClient() {
    return _instance;
  }

  final Dio _dio;
  final SecureStorage _secureStorage;

  Future<Response> get({
    required String endpoint,
    Map<String, dynamic>? parameters,
  }) async {
    return _dio.get(endpoint, queryParameters: parameters);
  }

  Future<Response> post({
    required String endpoint,
    Object? data,
  }) async {
    return _dio.post(
      endpoint,
      data: data,
      options: data is FormData
          ? Options(
              headers: {
                'Content-Type': 'multipart/form-data',
              },
            )
          : null,
    );
  }
}
