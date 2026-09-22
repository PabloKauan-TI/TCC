import 'package:dio/dio.dart';
import 'api.dart';

class SetorService {
  final Dio _dio = ApiClient().dio;

  Future<List<dynamic>> getAll() async {
    final response = await _dio.get('/setores');
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> create(String name) async {
    final response = await _dio.post('/setores', data: {'name': name});
    return response.data;
  }

  Future<Map<String, dynamic>> update(int id, String name) async {
    final response = await _dio.put('/setores/$id', data: {'name': name});
    return response.data;
  }

  Future<void> delete(int id) async {
    await _dio.delete('/setores/$id');
  }
}