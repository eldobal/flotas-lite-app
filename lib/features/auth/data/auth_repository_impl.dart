import 'dart:async';

import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/session/session_manager.dart';
import '../domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._session, this._dio);

  final SessionManager _session;
  final Dio _dio;

  @override
  Future<void> login(String email, String password) =>
      apiCall(() => _session.login(email, password));

  @override
  Future<void> logout() => _session.logout();

  @override
  Future<void> changePassword({required String current, required String next}) => apiCall(() async {
    await _dio.put<void>(
      '/api/auth/password',
      data: {'currentPassword': current, 'newPassword': next},
    );
    // Sin esperar al servidor, que ya la cerró: en el teléfono termina al instante.
    unawaited(_session.logout());
  });
}
