import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/prediction_model.dart';

class PredictionService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 4),
      receiveTimeout: const Duration(seconds: 4),
    ),
  );

  static String get baseUrl {
    const envUrl = String.fromEnvironment('PREDICTOR_URL');
    if (envUrl.isNotEmpty) return envUrl;
    if (kIsWeb) {
      return 'http://localhost:8002/prediction/';
    } else {
      return 'http://10.0.2.2:8002/prediction/';
    }
  }

  Future<PredictionResponse?> getPrediction({
    required int terminalId,
    int? setorId,
    int horizon = 30,
    String frequency = 'daily',
  }) async {
    try {
      final response = await _dio.post(
        baseUrl,
        data: {
          'terminal_id': terminalId,
          'setor_id': ?setorId,
          'horizon': horizon,
          'frequency': frequency,
        },
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return PredictionResponse.fromJson(response.data as Map<String, dynamic>);
      }
    } catch (_) {
      // Falha silenciosa com fallback tratado no controller
    }
    return null;
  }
}
