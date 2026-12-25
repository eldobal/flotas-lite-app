import 'dart:math';

import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';

import '../domain/geofence.dart';

/// Miniatura con la forma real de la geocerca, con el norte arriba.
class GeofenceShape extends StatelessWidget {
  const GeofenceShape({super.key, required this.geofence});

  final Geofence geofence;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 56,
      height: 56,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: CustomPaint(painter: _ShapePainter(geofence, colors.tertiary)),
    );
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.geofence, this.color);

  final Geofence geofence;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (geofence.boundary.isEmpty) return;
    // Un grado de longitud mide menos lejos del ecuador: sin corregirlo, la forma sale estirada.
    final shrink = cos(geofence.boundary.first.latitude * pi / 180);
    Offset project(LatLng p) => Offset(p.longitude * shrink, -p.latitude);

    final border = geofence.boundary.map(project).toList();
    var box = Rect.fromPoints(border.first, border.first);
    for (final p in border) {
      box = box.expandToInclude(Rect.fromPoints(p, p));
    }
    if (box.longestSide == 0) return;
    final scale = size.shortestSide / box.longestSide;
    Offset place(Offset p) => (p - box.center) * scale + size.center(Offset.zero);

    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addPolygon(border.map(place).toList(), true);
    for (final hole in geofence.holes) {
      path.addPolygon([for (final p in hole) place(project(p))], true);
    }
    canvas
      ..drawPath(path, Paint()..color = color.withValues(alpha: 0.25))
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_ShapePainter old) => old.geofence != geofence || old.color != color;
}
