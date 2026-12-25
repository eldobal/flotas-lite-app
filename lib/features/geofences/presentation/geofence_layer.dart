import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_map.dart';
import '../domain/geofence.dart';

class GeofenceLayer extends StatelessWidget {
  const GeofenceLayer({super.key, required this.geofences});

  final Iterable<Geofence> geofences;

  @override
  Widget build(BuildContext context) {
    const color = MapColors.zone;
    return PolygonLayer(
      polygons: [
        for (final g in geofences)
          Polygon(
            points: g.boundary,
            holePointsList: g.holes,
            color: color.withValues(alpha: 0.14),
            borderColor: color,
            borderStrokeWidth: 2,
            label: g.name,
            labelStyle: const TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700),
          ),
      ],
    );
  }
}
