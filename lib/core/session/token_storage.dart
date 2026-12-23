import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionTokens {
  const SessionTokens({required this.access, required this.refresh, required this.expiresAt});

  /// La respuesta de /login y /refresh.
  factory SessionTokens.fromApi(Map<String, dynamic> json) => SessionTokens(
    access: json['accessToken'] as String,
    refresh: json['refreshToken'] as String,
    expiresAt: DateTime.now().add(Duration(seconds: (json['expiresInSeconds'] as num).toInt())),
  );

  final String access;
  final String refresh;
  final DateTime expiresAt;
}

/// Guarda los tokens en Keychain (iOS) o Keystore (Android).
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
    );
  }

  // Una sola clave: los dos tokens se guardan juntos o no se guarda ninguno.
  Future<void> write(SessionTokens t) => _storage.write(
    key: _key,
    value: jsonEncode({
      'access': t.access,
      'refresh': t.refresh,
      'expiresAt': t.expiresAt.toIso8601String(),
    }),
  );

  Future<void> clear() => _storage.delete(key: _key);
}
