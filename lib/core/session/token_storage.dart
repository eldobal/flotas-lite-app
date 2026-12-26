import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'access.dart';

class SessionTokens {
  const SessionTokens({
    required this.access,
    required this.refresh,
    required this.expiresAt,
    this.user = const Access.admin(),
  });

  /// La respuesta de /login y /refresh.
  factory SessionTokens.fromApi(Map<String, dynamic> json) => SessionTokens(
    access: json['accessToken'] as String,
    refresh: json['refreshToken'] as String,
    expiresAt: DateTime.now().add(Duration(seconds: (json['expiresInSeconds'] as num).toInt())),
    user: Access.fromJson(json),
  );

  final String access;
  final String refresh;
  final DateTime expiresAt;

  /// Quién es: su rol y su vehículo.
  final Access user;

  SessionTokens withUser(Access user) =>
      SessionTokens(access: access, refresh: refresh, expiresAt: expiresAt, user: user);
}

/// Guarda la sesión en Keychain (iOS) o Keystore (Android).
class TokenStorage {
  const TokenStorage([this._storage = const FlutterSecureStorage()]);

  static const _key = 'session';
  final FlutterSecureStorage _storage;

  Future<SessionTokens?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return SessionTokens(
      access: json['access'] as String,
      refresh: json['refresh'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      user: Access.fromJson(json),
    );
  }

  // Una sola clave: todo se guarda junto o no se guarda nada.
  Future<void> write(SessionTokens t) => _storage.write(
    key: _key,
    value: jsonEncode({
      'access': t.access,
      'refresh': t.refresh,
      'expiresAt': t.expiresAt.toIso8601String(),
      ...t.user.toJson(),
    }),
  );

  Future<void> clear() => _storage.delete(key: _key);
}
