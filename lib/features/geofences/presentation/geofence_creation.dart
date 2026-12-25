import 'package:latlong2/latlong.dart';

import '../../../core/network/api_exception.dart';
import '../domain/geofence.dart';
import 'geofences_cubit.dart';

/// La geocerca nueva de un editor abierto. Si un envío queda sin respuesta, no se sabe si el servidor
/// la guardó: el siguiente la busca antes, para no crear otra igual.
class GeofenceCreation {
  GeofenceCreation(this._cubit);

  final GeofencesCubit _cubit;
  ({String name, List<LatLng> boundary})? _sent;
  Geofence? _created;

  Future<void> save({
    required String name,
    required List<LatLng> boundary,
    required bool alertOnEnter,
    required bool alertOnExit,
  }) async {
    if (_sent case final sent?) {
      // Si no se puede leer la lista, el error detiene el envío.
      final saved = await _cubit.fetch();
      _created ??= saved
          .where((g) => g.name == sent.name && _same(g.boundary, sent.boundary))
          .firstOrNull;
    }
    if (_created case final created?) {
      return _cubit.save(
        created.copyWith(
          name: name,
          boundary: boundary,
          alertOnEnter: alertOnEnter,
          alertOnExit: alertOnExit,
        ),
      );
    }
    _sent = (name: name, boundary: boundary);
    try {
      await _cubit.create(
        name: name,
        boundary: boundary,
        alertOnEnter: alertOnEnter,
        alertOnExit: alertOnExit,
      );
    } on ApiException catch (e) {
      // Un 4xx es un rechazo: no la guardó.
      if (e.status case final status? when status < 500) _sent = null;
      rethrow;
    }
  }

  // La base de datos puede redondear las coordenadas: una millonésima de grado son unos 10 cm.
  static bool _same(List<LatLng> a, List<LatLng> b) =>
      a.length == b.length &&
      [
        for (final (i, p) in a.indexed)
          (p.latitude - b[i].latitude).abs() < 1e-6 && (p.longitude - b[i].longitude).abs() < 1e-6,
      ].every((close) => close);
}
