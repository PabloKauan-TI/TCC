import 'package:dio/dio.dart';
import 'api.dart';

class DadoService {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getConsumoSetor({
    required int setorId,
    String? dataInicial,
    String? dataFinal,
  }) async {
    final response = await _dio.get(
      '/dado/consumo-setor',
      queryParameters: {
        'setor_id': setorId,
        if (dataInicial != null) 'dataInicial': dataInicial,
        if (dataFinal != null) 'dataFinal': dataFinal,
      },
    );
    return response.data;
  }

  Future<Response> downloadDatasetCsv({
    String? dataInicial,
    String? dataFinal,
    String? savePath,
  }) async {
    return await _dio.get(
      '/dado/dataset',
      queryParameters: {
        if (dataInicial != null) 'dataInicial': dataInicial,
        if (dataFinal != null) 'dataFinal': dataFinal,
      },
      options: Options(responseType: ResponseType.bytes),
    );
  }
}