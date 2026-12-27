import 'dart:math';

import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_map.dart';
import '../domain/vehicle.dart';
import 'plate.dart';

/// Marcador con el rumbo y la patente. Gris si está sin señal en [now]; si no, rojo si supera su
/// límite de velocidad.
Marker vehicleMarker(Vehicle vehicle, {required DateTime now, VoidCallback? onTap}) {
  final position = vehicle.lastPosition!;
  final silent = vehicle.silenceAt(now) != null;
  return Marker(
    key: ValueKey(vehicle.id),
    point: position.point,
    width: 88,
    height: 88,
    // Cada uno por separado: mover un vehículo o el mapa no vuelve a pintar los demás.
    child: RepaintBoundary(
      child: Semantics(
        button: onTap != null,
        label: silent
            ? '${vehicle.plate}, sin señal'
            : vehicle.isSpeeding
            ? '${vehicle.plate}, exceso de velocidad'
            : vehicle.plate,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              HeadingDisc(
                position.heading,
                color: silent
                    ? MapColors.noSignal
                    : vehicle.isSpeeding
                    ? MapColors.danger
                    : MapColors.route,
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: FittedBox(child: VehiclePlate(vehicle.plate, size: 12)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// El disco del vehículo: una flecha hacia su rumbo, o un círculo si no se conoce.
class HeadingDisc extends StatelessWidget {
  const HeadingDisc(this.heading, {super.key, required this.color});

  final double? heading;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 3))],
    ),
    child: Transform.rotate(
      angle: (heading ?? 0) * pi / 180,
      child: Icon(heading == null ? Icons.circle : Icons.navigation, size: 20, color: Colors.white),
    ),
  );
}
