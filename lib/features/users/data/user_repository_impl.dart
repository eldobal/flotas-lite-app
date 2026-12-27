import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../domain/app_user.dart';
import '../domain/user_repository.dart';
import 'user_model.dart';

class UserRepositoryImpl implements UserRepository {
  const UserRepositoryImpl(this._dio);

  static const _path = '/api/users';

  final Dio _dio;

  @override
  Future<List<AppUser>> list() => apiCall(() async {
    final response = await _dio.get<List<dynamic>>(_path);
    return [for (final u in response.data!) UserModel.fromJson(u as Map<String, dynamic>)];
  });

  @override
  Future<AppUser> create({
    required String email,
    required String name,
    required String password,
    required bool isAdmin,
    required int? vehicleId,
  }) => apiCall(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      _path,
      data: {
        'email': email,
        'name': name,
        'password': password,
        'role': UserModel.role(isAdmin: isAdmin),
        'vehicleId': vehicleId,
      },
    );
    return UserModel.fromJson(response.data!);
  });

  @override
  Future<AppUser> update(AppUser user) => apiCall(() async {
    final response = await _dio.put<Map<String, dynamic>>(
      '$_path/${user.id}',
      data: {
        'name': user.name,
        'role': UserModel.role(isAdmin: user.isAdmin),
        'vehicleId': user.vehicleId,
        'active': user.active,
      },
    );
    return UserModel.fromJson(response.data!);
  });

  @override
  Future<void> resetPassword(int id, String password) async {
    try {
      await apiCall(() => _dio.put<void>('$_path/$id/password', data: {'password': password}));
    } on ApiException catch (e) {
      if (e.status != 409) rethrow;
      // Es la cuenta propia, y el mensaje del servidor nombra un endpoint.
      throw const ApiException(
        'Para cambiar tu propia clave, usa «Cambiar clave» en el menú Cuenta.',
        status: 409,
      );
    }
  }
}
