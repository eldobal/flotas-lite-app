import 'package:latlong2/latlong.dart';

/// Convierte entre polígonos GeoJSON y listas de [LatLng]. Es el único lugar que conoce sus dos reglas:
/// cada punto va como [longitud, latitud] y el último de cada anillo repite el primero.
abstract final class GeoJson {
  static Map<String, dynamic> polygon(
    List<LatLng> boundary, [
    List<List<LatLng>> holes = const [],
  ]) => {
    'type': 'Polygon',
    'coordinates': [
      for (final ring in [boundary, ...holes])
        [
          for (final p in [...ring, ring.first]) [p.longitude, p.latitude],
        ],
    ],
  };

  /// El primer anillo es el borde; los demás son huecos.
  static List<List<LatLng>> rings(Map<String, dynamic> polygon) => [
    for (final ring in polygon['coordinates'] as List<dynamic>) _open(ring as List<dynamic>),
  ];

  static List<LatLng> _open(List<dynamic> ring) {
    final points = [
      for (final p in ring.cast<List<dynamic>>())
        LatLng((p[1] as num).toDouble(), (p[0] as num).toDouble()),
    ];
    if (points.length > 1 && points.first == points.last) points.removeLast();
    return points;
  }
}
