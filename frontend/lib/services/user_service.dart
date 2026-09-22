import 'package:dio/dio.dart';
import 'api.dart';

class UserService {
  final Dio _dio = ApiClient().dio;
  final _storage = ApiClient().storage;

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post('/login', data: {
      'email': email,
      'password': password,
    });
    
    // Se sua API retornar token ou cookies de sessão:
    if (response.data['token'] != null) {
      await _storage.write(key: 'auth_token', value: response.data['token']);
    }
    return response.data;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required double taxa,
  }) async {
    final response = await _dio.post('/users', data: {
      'name': name,
      'email': email,
      'password': password,
      'taxa': taxa,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    final response = await _dio.get('/users');
    return response.data;
  }

  Future<Map<String, dynamic>> updateUser({
    String? name,
    String? email,
    String? password,
    double? taxa,
  }) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    if (password != null) data['password'] = password;
    if (taxa != null) data['taxa'] = taxa;

    final response = await _dio.put('/users', data: data);
    return response.data;
  }

  Future<void> logout() async {
    try {
      await _dio.get('/users/logout');
    } finally {
      await _storage.delete(key: 'auth_token');
    }
  }
}