import 'dart:convert';

// Las mismas reglas que el backend, para avisar antes de enviar.

final _plate = RegExp(r'^[A-Za-z0-9-]{4,10}$');

String? validatePlate(String? value) =>
    _plate.hasMatch((value ?? '').trim()) ? null : 'Entre 4 y 10 letras, números o guiones';

String? validateName(String? value) {
  final name = (value ?? '').trim();
  if (name.isEmpty) return 'Escribe un nombre';
  return name.length > 100 ? 'Máximo 100 caracteres' : null;
}

/// 72 bytes es lo que admite BCrypt en el servidor: una letra con tilde ocupa dos.
String? validateNewPassword(String? value) {
  final password = value ?? '';
  if (password.trim().length < 12) return 'Usa al menos 12 caracteres';
  return utf8.encode(password).length > 72 ? 'Es demasiado larga: usa una más corta' : null;
}

String? validateSpeedLimit(String? value) {
  final limit = parseDecimal(value) ?? 0;
  if (limit <= 0) return 'Escribe un número mayor que 0';
  return limit > 400 ? 'Máximo 400 km/h' : null;
}

/// Acepta coma o punto decimal.
double? parseDecimal(String? value) {
  final number = double.tryParse((value ?? '').trim().replaceFirst(',', '.'));
  return number != null && number.isFinite ? number : null;
}
