import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic originalError;

  const ApiException({
    required this.message,
    this.statusCode,
    this.originalError,
  });

  factory ApiException.fromDio(DioException error) {
    String msg = 'Erro ao conectar ao servidor.';
    final statusCode = error.response?.statusCode;

    if (error.response != null && error.response?.data != null) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        if (data['message'] != null) {
          msg = data['message'].toString();
        } else if (data['error'] != null) {
          msg = data['error'].toString();
        } else if (data['errors'] != null && data['errors'] is Map) {
          final firstError = (data['errors'] as Map).values.first;
          if (firstError is List && firstError.isNotEmpty) {
            msg = firstError.first.toString();
          } else {
            msg = firstError.toString();
          }
        }
      }
    } else {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          msg = 'Tempo de conexão esgotado. Verifique sua rede.';
          break;
        case DioExceptionType.connectionError:
          msg = 'Não foi possível conectar ao servidor. Verifique se a API está online.';
          break;
        case DioExceptionType.cancel:
          msg = 'Requisição cancelada.';
          break;
        default:
          msg = error.message ?? 'Ocorreu um erro na requisição.';
      }
    }

    if (statusCode == 401) {
      msg = 'Sessão expirada ou credenciais inválidas.';
    } else if (statusCode == 403) {
      msg = 'Acesso negado.';
    } else if (statusCode == 404) {
      msg = 'Recurso não encontrado no servidor.';
    } else if (statusCode != null && statusCode >= 500) {
      msg = 'Erro interno do servidor ($statusCode). Tente novamente mais tarde.';
    }

    return ApiException(
      message: msg,
      statusCode: statusCode,
      originalError: error,
    );
  }

  @override
  String toString() => message;
}
