import 'package:dio/dio.dart';
import '../models/sector_model.dart';
import 'api.dart';

class SetorService {
  final Dio _dio = ApiClient().dio;

  Future<List<SectorModel>> getAll() async {
    return ApiClient.safeCall(() async {
      final response = await _dio.get('/setores');
      final data = response.data;
      if (data is List) {
        return data.map((item) => SectorModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      return [];
    });
  }

  Future<SectorModel> create(String name) async {
    return ApiClient.safeCall(() async {
      final response = await _dio.post('/setores', data: {'name': name});
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return SectorModel.fromJson(data);
      }
      return SectorModel(id: 0, name: name);
    });
  }

  Future<SectorModel> update(int id, String name) async {
    return ApiClient.safeCall(() async {
      final response = await _dio.put('/setores/$id', data: {'name': name});
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return SectorModel.fromJson(data);
      }
      return SectorModel(id: id, name: name);
    });
  }

  Future<void> delete(int id) async {
    await ApiClient.safeCall(() async {
      await _dio.delete('/setores/$id');
    });
  }
}