import '../../../core/network/api_exception.dart';
import '../../../core/session/session_manager.dart';
import '../domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._session);

  final SessionManager _session;

  @override
  Future<void> login(String email, String password) =>
      apiCall(() => _session.login(email, password));

  @override
  Future<void> logout() => _session.logout();
}
