import '../domain/geofence.dart';
import 'geo_json.dart';

// El Swagger muestra otros campos para crear y editar geocercas: son los de vehículos, por un choque de
// nombres en el backend. Los correctos están en GeofenceRequests.java.
abstract final class GeofenceModel {
  static Geofence fromJson(Map<String, dynamic> json) {
    final rings = GeoJson.rings(json['area'] as Map<String, dynamic>);
    return Geofence(
      id: json['id'] as int,
      name: json['name'] as String,
      boundary: rings.first,
      holes: rings.sublist(1),
      alertOnEnter: json['alertOnEnter'] as bool,
      alertOnExit: json['alertOnExit'] as bool,
      active: json['active'] as bool,
    );
  }

  static Map<String, dynamic> toUpdateJson(Geofence g) => {
    'name': g.name,
    'area': GeoJson.polygon(g.boundary, g.holes),
    'alertOnEnter': g.alertOnEnter,
    'alertOnExit': g.alertOnExit,
    'active': g.active,
  };
}
