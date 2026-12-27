import '../../../core/list_cubit.dart';
import '../domain/app_user.dart';
import '../domain/user_repository.dart';

class UsersCubit extends ListCubit<AppUser> {
  UsersCubit(this._repository) : super(_repository.list);

  final UserRepository _repository;

  Future<void> create({
    required String email,
    required String name,
    required String password,
    required bool isAdmin,
    required int? vehicleId,
  }) async => _put(
    await _repository.create(
      email: email,
      name: name,
      password: password,
      isAdmin: isAdmin,
      vehicleId: vehicleId,
    ),
  );

  Future<void> edit(
    AppUser user, {
    required String name,
    required bool isAdmin,
    required int? vehicleId,
  }) async => _put(
    await _repository.update(
      AppUser(
        id: user.id,
        email: user.email,
        name: name,
        isAdmin: isAdmin,
        vehicleId: vehicleId,
        active: (await _current(user)).active,
      ),
    ),
  );

  Future<void> setActive(AppUser user, {required bool active}) async =>
      _put(await _repository.update((await _current(user)).withActive(active)));

  Future<void> resetPassword(AppUser user, String password) =>
      _repository.resetPassword(user.id, password);

  /// Guardar envía todo, y otra persona pudo cambiar lo que esta acción no toca: se parte de lo que
  /// tiene el servidor.
  Future<AppUser> _current(AppUser user) async =>
      (await _repository.list()).where((u) => u.id == user.id).firstOrNull ?? user;

  void _put(AppUser user) => setSaved(
    [...state.items.where((u) => u.id != user.id), user]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
  );
}
