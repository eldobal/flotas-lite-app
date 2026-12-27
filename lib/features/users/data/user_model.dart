import '../domain/app_user.dart';

abstract final class UserModel {
  static AppUser fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as int,
    email: json['email'] as String,
    name: json['name'] as String,
    isAdmin: json['role'] == 'ADMIN',
    vehicleId: json['vehicleId'] as int?,
    active: json['active'] as bool,
  );

  static String role({required bool isAdmin}) => isAdmin ? 'ADMIN' : 'DRIVER';
}
