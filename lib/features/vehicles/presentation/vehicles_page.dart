import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/list_cubit.dart';
import '../../../core/session/access.dart';
import '../../../core/widgets/async_list.dart';
import '../../../core/widgets/visible_builder.dart';
import '../../auth/presentation/logout_button.dart';
import '../domain/vehicle.dart';
import 'fleet_cubit.dart';
import 'plate.dart';
import 'speed_bar.dart';

const noVehicleText = 'Aún no tienes un vehículo asignado. Pídeselo a tu administrador.';

class VehiclesPage extends StatelessWidget {
  const VehiclesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final access = context.watch<Access>();
    return Scaffold(
      appBar: AppBar(title: const Text('Vehículos'), actions: const [LogoutButton()]),
      floatingActionButton: !access.isAdmin
          ? null
          : FloatingActionButton(
              // Sin Hero: cada pestaña tiene su botón y, al abrir otra pantalla, chocarían.
              heroTag: null,
              tooltip: 'Nuevo vehículo',
              onPressed: () => context.push('/vehicles/new'),
              child: const Icon(Icons.add),
            ),
      body: VisibleBuilder<FleetCubit, ListState<Vehicle>>(
        builder: (context, fleet) => AsyncList<Vehicle>(
          state: fleet,
          onRefresh: context.read<FleetCubit>().load,
          emptyIcon: Icons.local_shipping,
          emptyText: access.lacksVehicle ? noVehicleText : 'Aún no hay vehículos.',
          idOf: (v) => v.id,
          itemBuilder: (_, v) => _VehicleCard(key: ValueKey(v.id), vehicle: v),
        ),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = vehicle;
    return ValueListenableBuilder(
      valueListenable: context.read<FleetCubit>().clock,
      builder: (context, clock, _) {
        final silence = v.silenceAt(clock.now);
        return MergeSemantics(
          child: Card(
            child: InkWell(
              onTap: () => context.push('/vehicles/${v.id}'),
              child: Opacity(
                opacity: v.active ? 1 : 0.55,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: 12,
                        children: [
                          VehiclePlate(v.plate),
                          Expanded(
                            child: v.lastPosition == null || silence != null
                                ? Text(
                                    silence == null
                                        ? 'Sin posición'
                                        : formatSilence(silence, offline: clock.offline),
                                    textAlign: TextAlign.end,
                                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                                  )
                                : Text(
                                    formatSpeed(v.lastPosition!.speedKmh),
                                    textAlign: TextAlign.end,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      color: v.isSpeeding && v.active
                                          ? theme.colorScheme.error
                                          : null,
                                      // Ancho fijo: el número cambia en vivo.
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        v.active ? v.name : '${v.name} · Desactivado',
                        style: theme.textTheme.bodyLarge,
                      ),
                      if (v.active && v.lastPosition != null && silence == null) ...[
                        const SizedBox(height: 12),
                        SpeedBar(vehicle: v),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
