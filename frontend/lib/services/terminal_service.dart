import 'package:dio/dio.dart';
import '../models/terminal_model.dart';
import '../models/terminal_reading_model.dart';
import 'api.dart';

class TerminalService {
  final Dio _dio = ApiClient().dio;

  Future<List<TerminalModel>> getAll() async {
    return ApiClient.safeCall(() async {
      final response = await _dio.get('/terminals');
      final dynamic raw = response.data is Map ? (response.data['terminals'] ?? response.data) : response.data;
      if (raw is List) {
        return raw.map((item) => TerminalModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      return [];
    });
  }

  Future<TerminalModel> getById(int id) async {
    return ApiClient.safeCall(() async {
      final response = await _dio.get('/terminals/$id');
      return TerminalModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  Future<TerminalModel> create({
    required String name,
    required String mac,
    required String ssid,
    required String password,
    required int aparelhoId,
    required int setorId,
  }) async {
    return ApiClient.safeCall(() async {
      final response = await _dio.post('/terminals', data: {
        'name': name,
        'mac': mac,
        'ssid': ssid,
        'password': password,
        'aparelho_id': aparelhoId,
        'setor_id': setorId,
      });
      return TerminalModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  Future<TerminalModel> update(int id, Map<String, dynamic> data) async {
    return ApiClient.safeCall(() async {
      final response = await _dio.put('/terminals/$id', data: data);
      return TerminalModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  Future<void> delete(int id) async {
    await ApiClient.safeCall(() async {
      await _dio.delete('/terminals/$id');
    });
  }

  Future<List<TerminalReadingModel>> getReadings(
    int terminalId, {
    String? dataInicial,
    String? dataFinal,
    int limit = 100,
  }) async {
    return ApiClient.safeCall(() async {
      final query = <String, dynamic>{'limit': limit};
      if (dataInicial != null) query['dataInicial'] = dataInicial;
      if (dataFinal != null) query['dataFinal'] = dataFinal;

      final response = await _dio.get(
        '/terminals/$terminalId/dados',
        queryParameters: query,
      );

      final dynamic data = response.data;
      final dynamic rawList = data is Map ? (data['dados'] ?? data['data']) : data;
      if (rawList is List) {
        return rawList
            .map((item) => TerminalReadingModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    });
  }
}