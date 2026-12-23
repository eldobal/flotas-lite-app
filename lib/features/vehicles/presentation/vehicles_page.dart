import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/widgets/async_list.dart';
import '../../auth/presentation/logout_button.dart';
import '../domain/vehicle.dart';
import 'fleet_cubit.dart';

class VehiclesPage extends StatelessWidget {
  const VehiclesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final fleet = context.watch<FleetCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Vehículos'), actions: const [LogoutButton()]),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nuevo vehículo',
        onPressed: () => context.push('/vehicles/new'),
        child: const Icon(Icons.add),
      ),
      body: AsyncList<Vehicle>(
        state: fleet.state,
        onRefresh: fleet.load,
        emptyText: 'Aún no hay vehículos.',
        itemBuilder: (context, v) => ListTile(
          textColor: v.active ? null : Theme.of(context).disabledColor,
          iconColor: v.active ? null : Theme.of(context).disabledColor,
          onTap: () => context.push('/vehicles/${v.id}'),
          leading: const Icon(Icons.local_shipping),
          title: Text(v.plate),
          subtitle: Text(v.active ? v.name : '${v.name} · Desactivado'),
          trailing: Text(
            v.lastPosition == null ? 'Sin posición' : formatSpeed(v.lastPosition!.speedKmh),
            style: v.isSpeeding && v.active
                ? TextStyle(color: Theme.of(context).colorScheme.error)
                : null,
          ),
        ),
      ),
    );
  }
}
