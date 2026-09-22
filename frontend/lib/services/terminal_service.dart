import 'package:dio/dio.dart';
import 'api.dart';

class TerminalService {
  final Dio _dio = ApiClient().dio;

  Future<List<dynamic>> getAll() async {
    final response = await _dio.get('/terminals');
    return response.data['terminals'] ?? response.data;
  }

  Future<Map<String, dynamic>> getById(int id) async {
    final response = await _dio.get('/terminals/$id');
    return response.data;
  }

  Future<Map<String, dynamic>> create({
    required String name,
    required String mac,
    required String ssid,
    required String password,
    required int aparelhoId,
    required int setorId,
  }) async {
    final response = await _dio.post('/terminals', data: {
      'name': name,
      'mac': mac,
      'ssid': ssid,
      'password': password,
      'aparelho_id': aparelhoId,
      'setor_id': setorId,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/terminals/$id', data: data);
    return response.data;
  }

  Future<void> delete(int id) async {
    await _dio.delete('/terminals/$id');
  }
}