import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/session/access.dart';
import '../../../core/submit_cubit.dart';
import '../../../core/widgets/app_map.dart';
import '../../../core/widgets/async_list.dart';
import '../../../core/widgets/form_widgets.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_repository.dart';
import 'fleet_cubit.dart';
import 'history_cubit.dart';
import 'plate.dart';
import 'vehicle_marker.dart';
import 'vehicle_summary.dart';

class VehicleDetailPage extends StatelessWidget {
  const VehicleDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => SubmitCubit()),
      BlocProvider(create: (c) => HistoryCubit(c.read<VehicleRepository>(), id)..load()),
    ],
    child: SubmitErrorListener(child: _Detail(id: id)),
  );
}

class _Detail extends StatelessWidget {
  const _Detail({required this.id});

  final int id;

  Future<void> _toggleActive(BuildContext context, Vehicle vehicle) async {
    final submit = context.read<SubmitCubit>();
    final fleet = context.read<FleetCubit>();
    if (vehicle.active) {
      final accepted = await confirm(
        context,
        title: 'Desactivar ${vehicle.plate}',
        message:
            'El servidor dejará de aceptar las posiciones de su GPS. Puedes reactivarlo después.',
        action: 'Desactivar',
      );
      if (!accepted) return;
    }
    await submit.run(() => fleet.setActive(vehicle, active: !vehicle.active));
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = context.select<FleetCubit, Vehicle?>(
      (c) => c.state.items.where((v) => v.id == id).firstOrNull,
    );
    if (vehicle == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Vehículo no encontrado.')),
      );
    }
    final isAdmin = context.watch<Access>().isAdmin;
    final history = context.watch<HistoryCubit>();
    final submitting = context.select<SubmitCubit, bool>((c) => c.state.submitting);
    return Scaffold(
      appBar: AppBar(
        title: VehiclePlate(vehicle.plate, size: 20),
        actions: [
          if (isAdmin)
            IconButton(
              tooltip: 'Editar',
              icon: const Icon(Icons.edit),
              onPressed: () => context.push('/vehicles/$id/edit'),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    VehicleSummary(id: id),
                    // Con letra grande no caben los dos en una línea.
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonalIcon(
                          style: const ButtonStyle(
                            minimumSize: WidgetStatePropertyAll(Size(64, 48)),
                          ),
                          icon: const Icon(Icons.route),
                          label: const Text('Viajes'),
                          onPressed: () => context.push('/vehicles/$id/trips'),
                        ),
                        if (isAdmin)
                          OutlinedButton(
                            onPressed: submitting ? null : () => _toggleActive(context, vehicle),
                            child: Text(vehicle.active ? 'Desactivar' : 'Reactivar'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _HistoryMap(vehicle: vehicle, history: history),
          ),
        ],
      ),
    );
  }
}

class _HistoryMap extends StatefulWidget {
  const _HistoryMap({required this.vehicle, required this.history});

  final Vehicle vehicle;
  final HistoryCubit history;

  @override
  State<_HistoryMap> createState() => _HistoryMapState();
}

class _HistoryMapState extends State<_HistoryMap> with SingleTickerProviderStateMixin {
  final _map = MapController();
  late final MapGlide _glide;

  /// Desde que se toca el marcador hasta que se mueve el mapa a mano.
  bool _following = false;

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

  @override
  void didUpdateWidget(_HistoryMap old) {
    super.didUpdateWidget(old);
    final point = widget.vehicle.lastPosition?.point;
    if (!_following || point == null || point == old.vehicle.lastPosition?.point) return;
    // No se puede mover el mapa mientras se dibuja.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _following) _glide.to(point);
    });
  }

  void _follow() {
    if (_following) return;
    _following = true;
    final zoom = _map.camera.zoom;
    // Un nivel más, sin pasar de 17 ni alejar a quien ya está más cerca.
    _glide.to(widget.vehicle.lastPosition!.point, zoom: max(zoom, min(zoom + 1, 17)));
  }

  void _release() {
    _following = false;
    _glide.stop();
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.vehicle;
    final history = widget.history;
    final state = history.state;
    if (state.items.isEmpty && state.loading) {
      return const Center(child: CircularProgressIndicator(semanticsLabel: 'Cargando historial'));
    }
    final points = [for (final p in state.items) p.point];
    return Column(
      children: [
        if (state.error case final error?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ErrorBar(message: error, onRetry: history.load),
          ),
        if (points.isEmpty)
          const Expanded(child: Center(child: Text('Este vehículo aún no tiene historial.')))
        else ...[
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    state.items.length == 1
                        ? 'Historial: última posición'
                        : 'Historial: últimas ${state.items.length} posiciones',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Actualizar historial',
                  icon: const Icon(Icons.refresh),
                  onPressed: state.loading ? null : history.load,
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: AppMap(
                controller: _map,
                fit: points,
                onGesture: _release,
                children: [
                  RouteLine(points),
                  if (vehicle.lastPosition != null)
                    ValueListenableBuilder(
                      valueListenable: context.read<FleetCubit>().clock,
                      builder: (_, clock, _) => MarkerLayer(
                        markers: [vehicleMarker(vehicle, now: clock.now, onTap: _follow)],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
