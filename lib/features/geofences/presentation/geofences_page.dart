import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/submit_cubit.dart';
import '../../../core/widgets/async_list.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../auth/presentation/logout_button.dart';
import '../domain/geofence.dart';
import 'geofences_cubit.dart';

class GeofencesPage extends StatelessWidget {
  const GeofencesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<GeofencesCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Geocercas'), actions: const [LogoutButton()]),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nueva geocerca',
        onPressed: () => context.push('/geofences/new'),
        child: const Icon(Icons.add),
      ),
      body: AsyncList<Geofence>(
        state: cubit.state,
        onRefresh: cubit.load,
        emptyText: 'Aún no hay geocercas.',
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
        child: ListTile(
          textColor: color,
          iconColor: color,
          leading: const Icon(Icons.fence),
          title: Text(geofence.name),
          subtitle: Text(geofence.active ? alerts : 'Desactivada'),
          onTap: () => context.push('/geofences/${geofence.id}/edit'),
          trailing: BlocBuilder<SubmitCubit, SubmitState>(
            builder: (context, submit) => TextButton(
              onPressed: submit.submitting ? null : () => _toggleActive(context),
              child: Text(geofence.active ? 'Desactivar' : 'Reactivar'),
            ),
          ),
        ),
      ),
    );
  }
}
