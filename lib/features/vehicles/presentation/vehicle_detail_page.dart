import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/submit_cubit.dart';
import '../../../core/widgets/app_map.dart';
import '../../../core/widgets/async_list.dart';
import '../../../core/widgets/form_widgets.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_repository.dart';
import 'fleet_cubit.dart';
import 'history_cubit.dart';
import 'map_page.dart';
import 'vehicle_marker.dart';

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
    final history = context.watch<HistoryCubit>();
    final submitting = context.select<SubmitCubit, bool>((c) => c.state.submitting);
    return Scaffold(
      appBar: AppBar(
        title: Text(vehicle.plate),
        actions: [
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
            padding: const EdgeInsets.all(16),
            child: VehicleSummary(id: id),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: OutlinedButton(
              onPressed: submitting ? null : () => _toggleActive(context, vehicle),
              child: Text(vehicle.active ? 'Desactivar' : 'Reactivar'),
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

class _HistoryMap extends StatelessWidget {
  const _HistoryMap({required this.vehicle, required this.history});

  final Vehicle vehicle;
  final HistoryCubit history;

  @override
  Widget build(BuildContext context) {
    final state = history.state;
    if (state.items.isEmpty && state.loading) {
      return const Center(child: CircularProgressIndicator(semanticsLabel: 'Cargando historial'));
    }
    final points = [for (final p in state.items) p.point];
    return Column(
      children: [
        if (state.error case final error?) ErrorBar(message: error, onRetry: history.load),
        if (points.isEmpty)
          const Expanded(child: Center(child: Text('Este vehículo aún no tiene historial.')))
        else ...[
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Row(
              children: [
                Expanded(child: Text('Historial: últimas ${state.items.length} posiciones')),
                IconButton(
                  tooltip: 'Actualizar historial',
                  icon: const Icon(Icons.refresh),
                  onPressed: state.loading ? null : history.load,
                ),
              ],
            ),
          ),
          Expanded(
            child: AppMap(
              fit: points,
              children: [
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: points,
                      strokeWidth: 4,
                      color: MapColors.route.withValues(alpha: 0.6),
                    ),
                  ],
                ),
                if (vehicle.lastPosition != null) MarkerLayer(markers: [vehicleMarker(vehicle)]),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
