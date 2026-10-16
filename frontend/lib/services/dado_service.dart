import 'package:dio/dio.dart';
import '../models/consumption_models.dart';
import 'api.dart';

class DadoService {
  final Dio _dio = ApiClient().dio;

  Future<SectorConsumptionResponse> getConsumoSetorModel({
    required int setorId,
    String? dataInicial,
    String? dataFinal,
  }) async {
    return ApiClient.safeCall(() async {
      final query = <String, dynamic>{'setor_id': setorId};
      if (dataInicial != null) query['dataInicial'] = dataInicial;
      if (dataFinal != null) query['dataFinal'] = dataFinal;

      final response = await _dio.get(
        '/dado/consumo-setor',
        queryParameters: query,
      );

      if (response.data is Map<String, dynamic>) {
        return SectorConsumptionResponse.fromJson(response.data as Map<String, dynamic>);
      }
      return SectorConsumptionResponse(setorId: setorId, aparelhos: []);
    });
  }

  Future<List<SectorConsumptionResponse>> getConsumoTodosSetores({
    required List<int> setorIds,
    String? dataInicial,
    String? dataFinal,
  }) async {
    if (setorIds.isEmpty) return [];

    final futures = setorIds.map(
      (id) => getConsumoSetorModel(
        setorId: id,
        dataInicial: dataInicial,
        dataFinal: dataFinal,
      ).catchError((_) => SectorConsumptionResponse(setorId: id, aparelhos: [])),
    );

    return await Future.wait(futures);
  }

  Future<Response> downloadDatasetCsv({
    String? dataInicial,
    String? dataFinal,
  }) async {
    final query = <String, dynamic>{};
    if (dataInicial != null) query['dataInicial'] = dataInicial;
    if (dataFinal != null) query['dataFinal'] = dataFinal;

    return await _dio.get(
      '/dado/dataset',
      queryParameters: query,
      options: Options(responseType: ResponseType.bytes),
    );
  }
}