import 'package:dio/dio.dart';

/// Un error de la API listo para mostrar. El backend responde en formato Problem Details (RFC 9457).
class ApiException implements Exception {
  const ApiException(this.message, {this.status, this.fieldErrors = const {}});

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    if (response == null) {
      return const ApiException('No se pudo conectar con el servidor. Revisa tu conexión.');
    }
    final status = response.statusCode;
    final body = response.data;
    if (body is Map) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        return ApiException(
          'Revisa los datos marcados.',
          status: status,
          fieldErrors: errors.map((k, v) => MapEntry('$k', '$v')),
        );
      }
      // En un 5xx el detalle es técnico: no le sirve a quien usa la app.
      if (body['detail'] case final String detail when status != null && status < 500) {
        return ApiException(detail, status: status);
      }
    }
    return ApiException('El servidor respondió con un error ($status).', status: status);
  }

  final String message;
  final int? status;

  /// Qué campo falló y por qué, con los nombres de campo de la API.
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}

/// Ejecuta una llamada HTTP y traduce sus fallos a [ApiException].
Future<T> apiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  } on TypeError {
    // Un 200 que no trae el JSON esperado, como la página de inicio de una red wifi pública.
    throw const ApiException('El servidor envió una respuesta inesperada.');
  }
}
