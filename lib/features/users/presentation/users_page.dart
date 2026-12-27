import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/submit_cubit.dart';
import '../../../core/widgets/async_list.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/icon_disc.dart';
import '../../vehicles/presentation/fleet_cubit.dart';
import '../domain/app_user.dart';
import 'users_cubit.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  @override
  void initState() {
    super.initState();
    // Cada vez que se abre: los cambios de otra persona no llegan en vivo.
    context.read<UsersCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<UsersCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios')),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Nuevo usuario',
        onPressed: () => context.push('/users/new'),
        child: const Icon(Icons.person_add),
      ),
      body: AsyncList<AppUser>(
        state: cubit.state,
        onRefresh: cubit.load,
        emptyIcon: Icons.group,
        emptyText: 'Aún no hay usuarios.',
        idOf: (u) => u.id,
        itemBuilder: (_, u) => _UserTile(key: ValueKey(u.id), user: u),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({super.key, required this.user});

  final AppUser user;

  Future<void> _toggleActive(BuildContext context) async {
    final submit = context.read<SubmitCubit>();
    final cubit = context.read<UsersCubit>();
    if (user.active) {
      final accepted = await confirm(
        context,
        title: 'Desactivar a ${user.name}',
        message: 'Se cerrarán sus sesiones y no podrá entrar. Puedes reactivar la cuenta después.',
        action: 'Desactivar',
      );
      if (!accepted) return;
    }
    await submit.run(() => cubit.setActive(user, active: !user.active));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final plate = context.select<FleetCubit, String?>(
      (c) => c.state.items.where((v) => v.id == user.vehicleId).firstOrNull?.plate,
    );
    final details = [
      user.isAdmin ? 'Administrador' : 'Conductor',
      // Con vehículo pero sin la flota cargada no se conoce la patente: no se dice nada.
      if (!user.isAdmin && user.vehicleId == null) 'Sin vehículo' else ?plate,
      if (!user.active) 'Desactivado',
    ].join(' · ');
    return BlocProvider(
      create: (_) => SubmitCubit(),
      child: SubmitErrorListener(
        child: Card(
          child: ListTile(
            textColor: user.active ? null : Theme.of(context).disabledColor,
            leading: Opacity(
              opacity: user.active ? 1 : 0.4,
              child: IconDisc(
                user.isAdmin ? Icons.manage_accounts : Icons.person,
                background: colors.primaryContainer,
                foreground: colors.onPrimaryContainer,
              ),
            ),
            title: Padding(padding: const EdgeInsets.only(top: 6), child: Text(user.name)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.email),
                Row(
                  children: [
                    Expanded(child: Text(details)),
                    BlocBuilder<SubmitCubit, SubmitState>(
                      builder: (context, submit) => TextButton(
                        onPressed: submit.submitting ? null : () => _toggleActive(context),
                        child: Text(user.active ? 'Desactivar' : 'Reactivar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            minVerticalPadding: 8,
            onTap: () => context.push('/users/${user.id}/edit'),
          ),
        ),
      ),
    );
  }
}
