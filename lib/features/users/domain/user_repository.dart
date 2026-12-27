import 'app_user.dart';

abstract interface class UserRepository {
  /// Todos, incluidos los desactivados.
  Future<List<AppUser>> list();
  Future<AppUser> create({
    required String email,
    required String name,
    required String password,
    required bool isAdmin,
    required int? vehicleId,
  });

  /// Reemplaza todo menos el correo, que no se puede cambiar.
  Future<AppUser> update(AppUser user);

  /// La clave de otra persona: cierra sus sesiones. La propia se cambia en AuthRepository.
  Future<void> resetPassword(int id, String password);
}
