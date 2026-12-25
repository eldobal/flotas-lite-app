import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/widgets/app_map.dart';
import '../../../core/widgets/async_list.dart';
import '../domain/trip.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_repository.dart';
import 'route_cubit.dart';
import 'trips_page.dart';
import 'vehicle_marker.dart';

/// El recorrido de un viaje en el mapa, que se puede ver paso a paso.
class RoutePage extends StatelessWidget {
  const RoutePage({super.key, required this.id, required this.trip});

  final int id;
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return BlocProvider(
      create: (c) => RouteCubit(c.read<VehicleRepository>(), id, trip)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Recorrido')),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(formatTimeRange(context, trip.start, trip.end), style: text.titleLarge),
                  Text(formatTrip(trip), style: text.bodyLarge),
                ],
              ),
            ),
            const Expanded(child: _RouteMap()),
          ],
        ),
      ),
    );
  }
}

class _RouteMap extends StatelessWidget {
  const _RouteMap();

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<RouteCubit>();
    final state = cubit.state;
    if (state.items.isEmpty) {
      return AsyncEmpty(
        state: state,
        onRefresh: cubit.load,
        icon: Icons.route,
        text: 'Ya no hay posiciones de este viaje.',
      );
    }
    return _RouteSteps(state.items.reversed.toList(), partialSince: cubit.partialSince);
  }
}

/// El vehículo sobre su recorrido, con los controles para moverlo por él.
class _RouteSteps extends StatefulWidget {
  const _RouteSteps(this.positions, {required this.partialSince});

  /// De la más antigua a la más reciente.
  final List<VehiclePosition> positions;
  final DateTime? partialSince;

  @override
  State<_RouteSteps> createState() => _RouteStepsState();
}

class _RouteStepsState extends State<_RouteSteps> {
  final _map = MapController();

  /// Dónde está el vehículo. Al arrastrar solo se rehace lo que lo escucha, no el mapa.
  final _index = ValueNotifier(0);
  late final _points = [for (final p in widget.positions) p.point];

  @override
  void dispose() {
    _index.dispose();
    _map.dispose();
    super.dispose();
  }

  void _moveTo(int index) {
    _index.value = index;
    final camera = _map.camera;
    if (!camera.visibleBounds.contains(_points[index])) _map.move(_points[index], camera.zoom);
  }

  @override
  Widget build(BuildContext context) {
    final since = widget.partialSince;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (since != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              'Recorrido parcial: desde ${since.toLocal().hour == 1 ? 'la' : 'las'} '
              '${formatTime(context, since)}',
            ),
          ),
        Expanded(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: AppMap(
              controller: _map,
              fit: _points,
              children: [
                RouteLine(_points, faded: true),
                ValueListenableBuilder(
                  valueListenable: _index,
                  builder: (_, index, _) => RouteLine(_points.sublist(0, index + 1)),
                ),
                MarkerLayer(
                  markers: [
                    if (since == null) _end(_points.first, 'Salida', Icons.trip_origin),
                    _end(_points.last, 'Llegada', Icons.flag),
                  ],
                ),
                ValueListenableBuilder(
                  valueListenable: _index,
                  builder: (_, index, _) => MarkerLayer(
                    markers: [
                      Marker(
                        point: _points[index],
                        width: 40,
                        height: 40,
                        child: Semantics(
                          container: true,
                          label: 'Vehículo',
                          child: HeadingDisc(
                            widget.positions[index].heading,
                            color: MapColors.route,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: ValueListenableBuilder(
              valueListenable: _index,
              builder: (context, index, _) =>
                  _StepPanel(positions: widget.positions, index: index, onMove: _moveTo),
            ),
          ),
        ),
      ],
    );
  }
}

/// La hora y la velocidad donde está el vehículo y, si hay por dónde moverlo, los controles.
class _StepPanel extends StatelessWidget {
  const _StepPanel({required this.positions, required this.index, required this.onMove});

  final List<VehiclePosition> positions;
  final int index;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final last = positions.length - 1;
    final position = positions[index];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (last > 0)
              IconButton.filledTonal(
                tooltip: 'Retroceder 1 minuto',
                icon: const Icon(Icons.fast_rewind),
                onPressed: index == 0
                    ? null
                    : () => onMove(stepMinute(positions, index, forward: false)),
              ),
            Expanded(
              child: Column(
                children: [
                  Text(formatTime(context, position.recordedAt), style: text.titleLarge),
                  Text(formatSpeed(position.speedKmh), style: text.bodyLarge),
                ],
              ),
            ),
            if (last > 0)
              IconButton.filledTonal(
                tooltip: 'Adelantar 1 minuto',
                icon: const Icon(Icons.fast_forward),
                onPressed: index == last
                    ? null
                    : () => onMove(stepMinute(positions, index, forward: true)),
              ),
          ],
        ),
        if (last > 0)
          Slider(
            value: index.toDouble(),
            max: last.toDouble(),
            semanticFormatterCallback: (value) =>
                formatTime(context, positions[value.round()].recordedAt),
            onChanged: (value) => onMove(value.round()),
          ),
      ],
    );
  }
}

/// La punta del recorrido: un círculo sobre el punto exacto y su nombre debajo.
Marker _end(LatLng point, String label, IconData icon) => Marker(
  point: point,
  width: 88,
  height: 88,
  child: Semantics(
    // Sin esto, el lector de pantalla junta las dos puntas en una.
    container: true,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: MapColors.route,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: FittedBox(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: MapColors.route),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  color: MapColors.route,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  ),
);
