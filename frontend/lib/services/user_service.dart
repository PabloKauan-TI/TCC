import 'package:dio/dio.dart';
import '../models/user_model.dart';
import 'api.dart';

class UserService {
  final Dio _dio = ApiClient().dio;
  final _storage = ApiClient().storage;

  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<bool> hasValidToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<UserModel> login(String email, String password) async {
    return ApiClient.safeCall(() async {
      final response = await _dio.post('/login', data: {
        'email': email,
        'password': password,
      });

      final data = response.data;
      if (data is Map<String, dynamic> && data['token'] != null) {
        await _storage.write(key: 'auth_token', value: data['token'].toString());
      }

      if (data is Map<String, dynamic> && data['user'] is Map<String, dynamic>) {
        return UserModel.fromJson(data['user'] as Map<String, dynamic>);
      }
      return UserModel(name: email.split('@').first, email: email, taxa: 0.0);
    });
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    required double taxa,
  }) async {
    return ApiClient.safeCall(() async {
      final response = await _dio.post('/users', data: {
        'name': name,
        'email': email,
        'password': password,
        'taxa': taxa,
      });
      final data = response.data;
      if (data is Map<String, dynamic>) {
        if (data['user'] is Map<String, dynamic>) {
          return UserModel.fromJson(data['user'] as Map<String, dynamic>);
        }
        return UserModel.fromJson(data);
      }
      throw Exception('Formato de resposta inválido retornado pela API');
    });
  }

  Future<UserModel> getUserProfile() async {
    return ApiClient.safeCall(() async {
      final response = await _dio.get('/users');
      final data = response.data;
      if (data is List && data.isNotEmpty) {
        final first = data.first;
        if (first is Map<String, dynamic>) {
          if (first['user'] is Map<String, dynamic>) {
            return UserModel.fromJson(first['user'] as Map<String, dynamic>);
          }
          return UserModel.fromJson(first);
        }
      }
      if (data is Map<String, dynamic>) {
        if (data['user'] is Map<String, dynamic>) {
          return UserModel.fromJson(data['user'] as Map<String, dynamic>);
        }
        return UserModel.fromJson(data);
      }
      throw Exception('Formato de usuário inválido retornado pela API');
    });
  }

  Future<UserModel> updateUser({
    String? name,
    String? email,
    String? password,
    double? taxa,
  }) async {
    return ApiClient.safeCall(() async {
      final Map<String, dynamic> data = {};
      if (name != null) data['name'] = name;
      if (email != null) data['email'] = email;
      if (password != null && password.trim().isNotEmpty) {
        data['password'] = password;
      }
      if (taxa != null) data['taxa'] = taxa;

      final response = await _dio.put('/users', data: data);
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        if (resData['user'] is Map<String, dynamic>) {
          return UserModel.fromJson(resData['user'] as Map<String, dynamic>);
        }
        return UserModel.fromJson(resData);
      }
      throw Exception('Formato de resposta inválido retornado pela API');
    });
  }

  Future<void> logout() async {
    try {
      await _dio.get('/users/logout');
    } catch (_) {
      // Ignora erro de rede no logout
    } finally {
      await _storage.delete(key: 'auth_token');
    }
  }
}