import 'package:material_ui/material_ui.dart';

import '../features/vehicles/domain/fleet_summary.dart';

/// Fecha y hora local, según el idioma de la app.
String formatDateTime(BuildContext context, DateTime utc) {
  final local = utc.toLocal();
  final date = MaterialLocalizations.of(context).formatShortDate(local);
  return '$date, ${formatTime(context, utc)}';
}

/// "8:10 – 8:52", en hora local.
String formatTimeRange(BuildContext context, DateTime start, DateTime end) =>
    '${formatTime(context, start)} – ${formatTime(context, end)}';

String formatTime(BuildContext context, DateTime utc) =>
    TimeOfDay.fromDateTime(utc.toLocal()).format(context);

String formatKm(double km) => '${km.toStringAsFixed(1).replaceFirst('.', ',')} km';

/// "28 min", "1 h" o "1 h 50 min", al minuto más cercano.
String formatDuration(Duration d) {
  final total = (d.inSeconds / 60).round();
  final (hours, minutes) = (total ~/ 60, total % 60);
  return [if (hours > 0) '$hours h', if (minutes > 0 || hours == 0) '$minutes min'].join(' ');
}

String formatSpeed(double? kmh) => kmh == null ? 'Sin velocidad' : '${kmh.round()} km/h';

/// "Sin señal hace 12 min" en la lista y, con [since], "Sin señal desde hace 12 min" en el resumen.
/// El tiempo sigue a [_elapsed]: "3 h", "2 días".
/// Sin conexión la app no sabe si el GPS sigue enviando, así que dice "Sin datos".
String formatSilence(Duration silence, {required bool offline, bool since = false}) {
  final what = switch ((offline, since)) {
    (true, _) => 'Sin datos desde',
    (false, true) => 'Sin señal desde',
    (false, false) => 'Sin señal',
  };
  return '$what hace ${_elapsed(silence)}';
}

/// "3 vehículos · 1 sin señal". Sin conexión, "sin datos", como en [formatSilence].
String formatFleet(FleetSummary fleet, {required bool offline}) {
  final FleetSummary(:onMap, :silent) = fleet;
  if (onMap == 0) return 'Sin vehículos en el mapa';
  final total = onMap == 1 ? '1 vehículo' : '$onMap vehículos';
  if (silent > 0) return '$total · $silent ${offline ? 'sin datos' : 'sin señal'}';
  return '$total · ${onMap == 1 ? 'con señal' : 'todos con señal'}';
}

/// "59 min", "3 h", "1 día" o "3 días": la unidad más grande que ya cabe, sin redondear hacia arriba.
String _elapsed(Duration d) {
  if (d.inHours < 1) return '${d.inMinutes} min';
  if (d.inDays < 1) return '${d.inHours} h';
  return d.inDays == 1 ? '1 día' : '${d.inDays} días';
}
