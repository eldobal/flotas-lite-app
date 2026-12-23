import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/list_cubit.dart';
import '../../../core/widgets/app_map.dart';
import '../../../core/widgets/async_list.dart';
import '../../auth/presentation/logout_button.dart';
import '../../geofences/presentation/geofence_layer.dart';
import '../../geofences/presentation/geofences_cubit.dart';
import '../domain/vehicle.dart';
import 'fleet_cubit.dart';
import 'vehicle_marker.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _map = MapController();

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _fitFleet(ListState<Vehicle> fleet) {
    final points = _visible(fleet);
    if (points.isNotEmpty) _map.fitCamera(fitTo([for (final v in points) v.lastPosition!.point]));
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.watch<FleetCubit>().state;
    final geofences = context.watch<GeofencesCubit>().state.items;
    final visible = _visible(fleet);
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa'), actions: const [LogoutButton()]),
      floatingActionButton: visible.isEmpty
          ? null
          : FloatingActionButton(
              tooltip: 'Ver toda la flota',
              onPressed: () => _fitFleet(fleet),
              child: const Icon(Icons.zoom_out_map),
            ),
      body: BlocListener<FleetCubit, ListState<Vehicle>>(
        // Encuadra la flota una vez, al llegar los primeros vehículos. Después manda quien usa el mapa.
        listenWhen: (before, now) => _visible(before).isEmpty && _visible(now).isNotEmpty,
        listener: (_, state) => _fitFleet(state),
        child: Column(
          children: [
            if (fleet.error case final error?)
              ErrorBar(message: error, onRetry: context.read<FleetCubit>().load),
            if (fleet.loading && fleet.items.isEmpty)
              const LinearProgressIndicator(semanticsLabel: 'Cargando la flota'),
            if (!fleet.loading && fleet.error == null && visible.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Ningún vehículo activo ha enviado su posición todavía.'),
              ),
            Expanded(
              child: AppMap(
                controller: _map,
                children: [
                  GeofenceLayer(geofences: geofences.where((g) => g.active)),
                  MarkerLayer(
                    markers: [
                      for (final v in visible)
                        vehicleMarker(v, onTap: () => _showSummary(context, v.id)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<Vehicle> _visible(ListState<Vehicle> fleet) => [
  for (final v in fleet.items)
    if (v.active && v.lastPosition != null) v,
];

void _showSummary(BuildContext context, int id) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            VehicleSummary(id: id),
            FilledButton(
              onPressed: () {
                Navigator.pop(sheet);
                context.push('/vehicles/$id');
              },
              child: const Text('Ver detalle'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Los datos de un vehículo, que cambian en vivo.
class VehicleSummary extends StatelessWidget {
  const VehicleSummary({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    final vehicle = context.select<FleetCubit, Vehicle?>(
      (c) => c.state.items.where((v) => v.id == id).firstOrNull,
    );
    if (vehicle == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final position = vehicle.lastPosition;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text('${vehicle.plate} · ${vehicle.name}', style: theme.textTheme.titleLarge),
        Text(
          position == null
              ? 'Sin posiciones todavía'
              : '${formatSpeed(position.speedKmh)} (límite ${formatSpeed(vehicle.speedLimitKmh)})',
          style: vehicle.isSpeeding ? TextStyle(color: theme.colorScheme.error) : null,
        ),
        if (position != null)
          Text('Última posición: ${formatDateTime(context, position.recordedAt)}'),
        if (!vehicle.active) const Text('Desactivado'),
      ],
    );
  }
}
