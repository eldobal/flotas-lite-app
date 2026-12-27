abstract interface class AuthRepository {
  Future<void> login(String email, String password);
  Future<void> logout();

  /// Cambia la clave de quien usa la app. Al lograrlo cierra la sesión: el servidor las cierra todas.
  Future<void> changePassword({required String current, required String next});
}
