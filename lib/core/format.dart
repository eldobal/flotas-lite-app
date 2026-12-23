import 'package:material_ui/material_ui.dart';

/// Fecha y hora local, según el idioma de la app.
String formatDateTime(BuildContext context, DateTime utc) {
  final local = utc.toLocal();
  final date = MaterialLocalizations.of(context).formatShortDate(local);
  return '$date, ${TimeOfDay.fromDateTime(local).format(context)}';
}

String formatSpeed(double? kmh) => kmh == null ? 'Sin velocidad' : '${kmh.round()} km/h';
