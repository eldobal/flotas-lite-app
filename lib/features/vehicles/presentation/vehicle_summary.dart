import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../domain/vehicle.dart';
import 'fleet_cubit.dart';
import 'plate.dart';
import 'speed_bar.dart';

/// Los datos de un vehículo, que cambian en vivo. [showPlate] sobra donde la patente ya es el título.
class VehicleSummary extends StatelessWidget {
  const VehicleSummary({super.key, required this.id, this.showPlate = false});

  final int id;
  final bool showPlate;

  @override
  Widget build(BuildContext context) {
    final vehicle = context.select<FleetCubit, Vehicle?>(
      (c) => c.state.items.where((v) => v.id == id).firstOrNull,
    );
    if (vehicle == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final position = vehicle.lastPosition;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (showPlate) VehiclePlate(vehicle.plate, size: 22),
            Text(vehicle.name, style: theme.textTheme.titleMedium),
            if (!vehicle.active)
              Text('Desactivado', style: theme.textTheme.labelLarge?.copyWith(color: muted)),
          ],
        ),
        if (position == null)
          Text('Sin posiciones todavía', style: TextStyle(color: muted))
        else ...[
          ValueListenableBuilder(
            valueListenable: context.read<FleetCubit>().clock,
            builder: (_, clock, _) => switch (vehicle.silenceAt(clock.now)) {
              final silence? => Text(
                formatSilence(silence, offline: clock.offline, since: true),
                style: theme.textTheme.titleMedium,
              ),
              null => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  _Speed(vehicle: vehicle, kmh: position.speedKmh),
                  SpeedBar(vehicle: vehicle),
                ],
              ),
            },
          ),
          Text(
            'Última posición: ${formatDateTime(context, position.recordedAt)}',
            style: TextStyle(color: muted),
          ),
        ],
      ],
    );
  }
}

/// "23 km/h (límite 50 km/h)", con el número en grande.
class _Speed extends StatelessWidget {
  const _Speed({required this.vehicle, required this.kmh});

  final Vehicle vehicle;
  final double? kmh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final limit = '(límite ${formatSpeed(vehicle.speedLimitKmh)})';
    final color = vehicle.isSpeeding ? theme.colorScheme.error : theme.colorScheme.onSurface;
    return Text.rich(
      TextSpan(
        style: theme.textTheme.titleMedium?.copyWith(color: color),
        children: [
          if (kmh case final kmh?) ...[
            TextSpan(
              text: '${kmh.round()}',
              style: theme.textTheme.displaySmall?.copyWith(
                color: color,
                fontSize: 48,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const TextSpan(text: ' km/h '),
          ] else
            TextSpan(text: '${formatSpeed(null)} '),
          TextSpan(
            text: limit,
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
