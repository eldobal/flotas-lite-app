import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/list_cubit.dart';
import '../../../core/session/access.dart';
import '../../../core/widgets/app_map.dart';
import '../../../core/widgets/async_list.dart';
import '../../auth/presentation/logout_button.dart';
import '../../geofences/domain/geofence.dart';
import '../../geofences/presentation/geofence_layer.dart';
import '../../geofences/presentation/geofences_cubit.dart';
import '../domain/fleet_summary.dart';
import '../domain/vehicle.dart';
import 'fleet_cubit.dart';
import 'vehicle_marker.dart';
import 'vehicle_summary.dart';
import 'vehicles_page.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with SingleTickerProviderStateMixin {
  final _map = MapController();

  late final MapGlide _glide;

  /// El vehículo con el resumen abierto, que el mapa sigue, y la clave de esa hoja para medirla.
  int? _selected;
  late GlobalKey _sheet;

  /// Lo que tapan arriba la barra de estado y el encabezado, que flotan sobre el mapa.
  double get _header => MediaQuery.paddingOf(context).top + 56;

  @override
  void initState() {
    super.initState();
    _glide = MapGlide(_map, this);
  }

  @override
  void dispose() {
    _glide.dispose();
    _map.dispose();
    super.dispose();
  }

  void _fitFleet(ListState<Vehicle> fleet) {
    final points = _visible(fleet);
    if (points.isEmpty) return;
    _map.fitCamera(fitTo([for (final v in points) v.lastPosition!.point], top: _header));
  }

  LatLng? _selectedPoint(ListState<Vehicle> fleet) =>
      _visible(fleet).where((v) => v.id == _selected).firstOrNull?.lastPosition!.point;

  /// Deja al vehículo seleccionado en el centro de lo que la hoja no tapa.
  void _follow() {
    // Tras dibujar: el alto de la hoja depende de lo que muestra.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final content = _sheet.currentContext?.size?.height;
      final point = _selectedPoint(context.read<FleetCubit>().state);
      if (content == null || point == null) return;
      // El asa de arrastre queda fuera de lo medido.
      final covered = content + kMinInteractiveDimension;
      _glide.to(point, offset: Offset(0, (_header - covered) / 2));
    });
  }

  Future<void> _showSummary(int id) async {
    // Una clave por apertura: la hoja anterior puede estar todavía cerrándose.
    final key = _sheet = GlobalKey();
    _selected = id;
    _follow();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      // Con letra grande no cabe en el alto normal de la hoja.
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        key: key,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              VehicleSummary(id: id, showPlate: true),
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
    _selected = null;
    if (mounted) _glide.stop();
  }

  @override
  Widget build(BuildContext context) {
    final fleet = context.watch<FleetCubit>().state;
    final access = context.watch<Access>();
    // Leer las geocercas las pide al servidor, que a un conductor le responde 403.
    final geofences = access.isAdmin
        ? context.watch<GeofencesCubit>().state.items
        : const <Geofence>[];
    final visible = _visible(fleet);
    return Scaffold(
      floatingActionButton: visible.isEmpty
          ? null
          : FloatingActionButton(
              // Sin Hero: cada pestaña tiene su botón y, al abrir otra pantalla, chocarían.
              heroTag: null,
              tooltip: 'Ver toda la flota',
              onPressed: () => _fitFleet(fleet),
              child: const Icon(Icons.zoom_out_map),
            ),
      body: MultiBlocListener(
        listeners: [
          // Encuadra la flota una vez, al llegar los primeros vehículos. Después manda quien usa el mapa.
          BlocListener<FleetCubit, ListState<Vehicle>>(
            listenWhen: (before, now) => _visible(before).isEmpty && _visible(now).isNotEmpty,
            listener: (_, state) => _fitFleet(state),
          ),
          BlocListener<FleetCubit, ListState<Vehicle>>(
            listenWhen: (before, now) => _selectedPoint(before) != _selectedPoint(now),
            listener: (_, _) => _follow(),
          ),
          // A un conductor le pueden cambiar el vehículo con el resumen abierto.
          BlocListener<FleetCubit, ListState<Vehicle>>(
            listenWhen: (_, now) =>
                _selected != null && !now.loading && now.items.every((v) => v.id != _selected),
            listener: (context, _) => Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ],
        // El mapa es claro también en modo oscuro: los íconos de la barra de estado van oscuros.
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Stack(
            children: [
              Positioned.fill(
                child: AppMap(
                  controller: _map,
                  children: [
                    GeofenceLayer(geofences: geofences.where((g) => g.active)),
                    ValueListenableBuilder(
                      valueListenable: context.read<FleetCubit>().clock,
                      builder: (_, clock, _) => MarkerLayer(
                        markers: [
                          for (final v in visible)
                            vehicleMarker(v, now: clock.now, onTap: () => _showSummary(v.id)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      _MapHeader(fleet),
                      if (fleet.error case final error?)
                        ErrorBar(message: error, onRetry: context.read<FleetCubit>().load),
                      if (fleet.loading && fleet.items.isEmpty)
                        LinearProgressIndicator(
                          semanticsLabel: 'Cargando la flota',
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      if (!fleet.loading && fleet.error == null && visible.isEmpty)
                        Card(
                          elevation: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              access.lacksVehicle
                                  ? noVehicleText
                                  : 'Ningún vehículo activo ha enviado su posición todavía.',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// El resumen de la flota y el botón de salir, que flotan para dejarle toda la pantalla al mapa.
class _MapHeader extends StatelessWidget {
  const _MapHeader(this.fleet);

  final ListState<Vehicle> fleet;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    spacing: 8,
    children: [
      Flexible(
        child: Card(
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Semantics(
              header: true,
              child: ValueListenableBuilder(
                valueListenable: context.read<FleetCubit>().clock,
                builder: (context, clock, _) => Text(
                  // Cargando o con error no se sabe cuántos hay.
                  fleet.items.isEmpty && (fleet.loading || fleet.error != null)
                      ? 'Mapa'
                      : formatFleet(
                          FleetSummary.of(fleet.items, clock.now),
                          offline: clock.offline,
                        ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ),
        ),
      ),
      const Card(elevation: 3, child: LogoutButton()),
    ],
  );
}

List<Vehicle> _visible(ListState<Vehicle> fleet) => [
  for (final v in fleet.items)
    if (v.isOnMap) v,
];
