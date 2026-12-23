// Las mismas reglas que el backend, para avisar antes de enviar.

final _plate = RegExp(r'^[A-Za-z0-9-]{4,10}$');

String? validatePlate(String? value) =>
    _plate.hasMatch((value ?? '').trim()) ? null : 'Entre 4 y 10 letras, números o guiones';

String? validateName(String? value) {
  final name = (value ?? '').trim();
  if (name.isEmpty) return 'Escribe un nombre';
  return name.length > 100 ? 'Máximo 100 caracteres' : null;
}

/// Acepta coma o punto decimal.
double? parseDecimal(String? value) {
  final number = double.tryParse((value ?? '').trim().replaceFirst(',', '.'));
  return number != null && number.isFinite ? number : null;
}
