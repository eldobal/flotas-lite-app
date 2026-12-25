import 'package:latlong2/latlong.dart';

import 'geofence.dart';

abstract interface class GeofenceRepository {
  Future<List<Geofence>> list();
  Future<Geofence> create({
    required String name,
    required List<LatLng> boundary,
    required bool alertOnEnter,
    required bool alertOnExit,
  });
  Future<Geofence> update(Geofence geofence);
  Future<void> deactivate(int id);

  /// Avisa al recuperar el tiempo real: pudo haber cambios que no llegaron.
  Stream<void> get onReconnected;
}
