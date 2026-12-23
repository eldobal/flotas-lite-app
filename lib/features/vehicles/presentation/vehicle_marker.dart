import 'dart:math';

import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_map.dart';
import '../domain/vehicle.dart';

/// Marcador con el rumbo y la patente. Rojo si supera su límite de velocidad.
Marker vehicleMarker(Vehicle vehicle, {VoidCallback? onTap}) {
  final position = vehicle.lastPosition!;
  return Marker(
    key: ValueKey(vehicle.id),
    point: position.point,
    width: 88,
    height: 88,
    child: Semantics(
      button: onTap != null,
      label: vehicle.isSpeeding ? '${vehicle.plate}, exceso de velocidad' : vehicle.plate,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Builder(
          builder: (context) {
            final colors = Theme.of(context).colorScheme;
            final color = vehicle.isSpeeding ? MapColors.danger : MapColors.route;
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Transform.rotate(
                    angle: (position.heading ?? 0) * pi / 180,
                    child: Icon(
                      position.heading == null ? Icons.circle : Icons.navigation,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: FittedBox(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(vehicle.plate, style: Theme.of(context).textTheme.labelSmall),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
