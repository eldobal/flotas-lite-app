import 'package:dio/dio.dart';

import '../session/session_manager.dart';

/// Envía el token en cada petición. Ante un 401 renueva la sesión y reintenta una vez.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._session, this._plainDio);

  final SessionManager _session;

  /// Dio sin este interceptor: un segundo 401 en el reintento no vuelve a entrar aquí.
  final Dio _plainDio;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Authorization'] = 'Bearer ${_session.accessToken}';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401 || !_session.isLoggedIn) {
      return handler.next(err);
    }
    final options = err.requestOptions;
    try {
      // Si el token ya cambió, otra petición renovó mientras esta viajaba: basta con reintentar.
      if (options.headers['Authorization'] == 'Bearer ${_session.accessToken}') {
        await _session.refresh();
      }
      options.headers['Authorization'] = 'Bearer ${_session.accessToken}';
      handler.resolve(await _plainDio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    } catch (_) {
      handler.next(err);
    }
  }
}
