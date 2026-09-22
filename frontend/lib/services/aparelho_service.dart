import 'package:dio/dio.dart';
import 'api.dart';

class AparelhoService {
  final Dio _dio = ApiClient().dio;

  Future<List<dynamic>> getAll() async {
    final response = await _dio.get('/aparelhos');
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> create({
    required String name,
    required double power,
    required double voltage,
    required String marca,
    required int setorId,
  }) async {
    final response = await _dio.post('/aparelhos', data: {
      'name': name,
      'power': power,
      'voltage': voltage,
      'marca': marca,
      'setor_id': setorId,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> update(int id, Map<String, dynamic> data) async {
    final response = await _dio.put('/aparelhos/$id', data: data);
    return response.data;
  }

  Future<void> delete(int id) async {
    await _dio.delete('/aparelhos/$id');
  }
}