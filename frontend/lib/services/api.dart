import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio dio;
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  // Para emulador Android use: 'http://10.0.2.2:8000/api'
  // Para Web / Desktop / Dispositivo físico na mesma rede: 'http://192.168.x.x:8000/api' ou 'http://localhost:8000/api'
  static const String baseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8000/api');

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storage.read(key: 'auth_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          if (error.response?.statusCode == 401) {
            // Token expirado ou não autenticado (ex: redirecionar para tela de login)
          }
          return handler.next(error);
        },
      ),
    );
  }
}