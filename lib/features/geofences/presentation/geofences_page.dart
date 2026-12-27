import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/submit_cubit.dart';
import '../../../core/widgets/async_list.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../auth/presentation/logout_button.dart';
import '../domain/geofence.dart';
import 'geofence_shape.dart';
import 'geofences_cubit.dart';

class GeofencesPage extends StatelessWidget {
  const GeofencesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<GeofencesCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Geocercas'), actions: const [LogoutButton()]),
      floatingActionButton: FloatingActionButton(
        // Sin Hero: cada pestaña tiene su botón y, al abrir otra pantalla, chocarían.
        heroTag: null,
        tooltip: 'Nueva geocerca',
        onPressed: () => context.push('/geofences/new'),
        child: const Icon(Icons.add),
      ),
      body: AsyncList<Geofence>(
        state: cubit.state,
        onRefresh: cubit.load,
        emptyIcon: Icons.fence,
        emptyText: 'Aún no hay geocercas.',
        idOf: (g) => g.id,
        itemBuilder: (_, g) => _GeofenceTile(key: ValueKey(g.id), geofence: g),
      ),
    );
  }
}

class _GeofenceTile extends StatelessWidget {
  const _GeofenceTile({super.key, required this.geofence});

  final Geofence geofence;

  Future<void> _toggleActive(BuildContext context) async {
    final submit = context.read<SubmitCubit>();
    final cubit = context.read<GeofencesCubit>();
    if (geofence.active) {
      final accepted = await confirm(
        context,
        title: 'Desactivar ${geofence.name}',
        message: 'Dejará de generar alertas. Puedes reactivarla después.',
        action: 'Desactivar',
      );
      if (!accepted) return;
    }
    await submit.run(() => cubit.setActive(geofence, active: !geofence.active));
  }

  @override
  Widget build(BuildContext context) {
    final alerts = switch ((geofence.alertOnEnter, geofence.alertOnExit)) {
      (true, true) => 'Avisa al entrar y al salir',
      (true, false) => 'Avisa al entrar',
      (false, true) => 'Avisa al salir',
      (false, false) => 'Sin avisos',
    };
    final color = geofence.active ? null : Theme.of(context).disabledColor;
    return BlocProvider(
      create: (_) => SubmitCubit(),
      child: SubmitErrorListener(
        child: Card(
          child: ListTile(
            textColor: color,
            leading: Opacity(
              opacity: geofence.active ? 1 : 0.4,
              child: GeofenceShape(geofence: geofence),
            ),
            title: Padding(padding: const EdgeInsets.only(top: 6), child: Text(geofence.name)),
            // La acción va debajo del nombre, para que este use todo el ancho.
            subtitle: Row(
              children: [
                Expanded(child: Text(geofence.active ? alerts : 'Desactivada')),
                BlocBuilder<SubmitCubit, SubmitState>(
                  builder: (context, submit) => TextButton(
                    onPressed: submit.submitting ? null : () => _toggleActive(context),
                    child: Text(geofence.active ? 'Desactivar' : 'Reactivar'),
                  ),
                ),
              ],
            ),
            minVerticalPadding: 8,
            onTap: () => context.push('/geofences/${geofence.id}/edit'),
          ),
        ),
      ),
    );
  }
}
