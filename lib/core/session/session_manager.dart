import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'token_storage.dart';

/// Dueño de la sesión: guarda los tokens, los renueva y avisa cuando la sesión empieza o termina.
class SessionManager extends ChangeNotifier {
  /// [_dio] no debe llevar AuthInterceptor: estas llamadas no usan el access token.
  SessionManager(this._dio, this._storage);

  final Dio _dio;
  final TokenStorage _storage;

  SessionTokens? _tokens;
  Future<void>? _refreshing;

  bool get isLoggedIn => _tokens != null;
  String? get accessToken => _tokens?.access;

  /// Recupera la sesión guardada al abrir la app.
  Future<void> restore() async {
    try {
      _tokens = await _storage.read();
    } catch (e) {
      // Si el almacenamiento no se puede leer, hay que iniciar sesión otra vez.
      debugPrint('No se pudo leer la sesión guardada: ${e.runtimeType}');
    }
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/login',
      data: {'email': email, 'password': password},
    );
    await _set(SessionTokens.fromApi(response.data!));
  }

  /// Cierra la sesión en el teléfono siempre, y en el servidor si hay conexión.
  Future<void> logout() async {
    final refreshToken = _tokens?.refresh;
    await _set(null);
    if (refreshToken == null) return;
    try {
      await _dio.post<void>('/api/auth/logout', data: {'refreshToken': refreshToken});
    } on DioException catch (e) {
      debugPrint('El servidor no cerró la sesión: ${e.type}');
    }
  }

  /// Renueva los tokens. Quien llame mientras hay una renovación en curso espera esa misma:
  /// si el mismo token se usa otra vez pasados 30 segundos, el servidor cierra la sesión.
  Future<void> refresh() => _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  /// Un token que sigue vigente al menos un minuto más.
  Future<String> freshToken() async {
    final limit = DateTime.now().add(const Duration(minutes: 1));
    if (_tokens?.expiresAt.isBefore(limit) ?? false) await refresh();
    return _tokens?.access ?? (throw StateError('No hay sesión'));
  }

  Future<void> _refresh() async {
    final before = _tokens;
    if (before == null) throw StateError('No hay sesión');
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/refresh',
        data: {'refreshToken': before.refresh},
      );
      // Si se cerró la sesión mientras tanto, no hay que revivirla.
      if (identical(_tokens, before)) await _set(SessionTokens.fromApi(response.data!));
    } on DioException catch (e) {
      // Solo un 401 significa que la sesión terminó. Sin conexión se conserva.
      if (e.response?.statusCode == 401 && identical(_tokens, before)) await _set(null);
      rethrow;
    }
  }

  Future<void> _set(SessionTokens? tokens) async {
    final wasLoggedIn = isLoggedIn;
    _tokens = tokens;
    if (wasLoggedIn != isLoggedIn) notifyListeners();
    try {
      await (tokens == null ? _storage.clear() : _storage.write(tokens));
    } catch (e) {
      // La sesión sigue en memoria: un fallo del teléfono no debe impedir usarla ni cerrarla en el servidor.
      debugPrint('No se pudo guardar la sesión: ${e.runtimeType}');
    }
  }
}
