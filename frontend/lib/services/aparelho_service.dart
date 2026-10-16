import 'package:dio/dio.dart';
import '../models/appliance_model.dart';
import 'api.dart';

class AparelhoService {
  final Dio _dio = ApiClient().dio;

  Future<List<ApplianceModel>> getAll() async {
    return ApiClient.safeCall(() async {
      final response = await _dio.get('/aparelhos');
      final data = response.data;
      if (data is List) {
        return data.map((item) => ApplianceModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      return [];
    });
  }

  Future<ApplianceModel> create({
    required String name,
    required double power,
    required double voltage,
    required String marca,
    required int setorId,
  }) async {
    return ApiClient.safeCall(() async {
      final response = await _dio.post('/aparelhos', data: {
        'name': name,
        'power': power,
        'voltage': voltage,
        'marca': marca,
        'setor_id': setorId,
      });
      return ApplianceModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  Future<ApplianceModel> update(int id, Map<String, dynamic> data) async {
    return ApiClient.safeCall(() async {
      final response = await _dio.put('/aparelhos/$id', data: data);
      return ApplianceModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  Future<void> delete(int id) async {
    await ApiClient.safeCall(() async {
      await _dio.delete('/aparelhos/$id');
    });
  }
}