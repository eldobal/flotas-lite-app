import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/session/access.dart';
import '../../../core/widgets/form_widgets.dart';
import '../domain/auth_repository.dart';

class AccountMenu extends StatelessWidget {
  const AccountMenu({super.key});

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthRepository>();
    final accepted = await confirm(
      context,
      title: 'Cerrar sesión',
      message: '¿Quieres salir de Flotas Lite en este teléfono?',
      action: 'Cerrar sesión',
    );
    if (accepted) await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<Access>().isAdmin;
    return PopupMenuButton<void>(
      tooltip: 'Cuenta',
      icon: const Icon(Icons.account_circle),
      // Junto a los diálogos, que se cierran si cambia el rol.
      useRootNavigator: true,
      itemBuilder: (_) => [
        if (isAdmin)
          PopupMenuItem(
            onTap: () => context.push('/users'),
            child: const _Option(Icons.group, 'Usuarios'),
          ),
        PopupMenuItem(
          onTap: () => context.push('/password'),
          child: const _Option(Icons.password, 'Cambiar clave'),
        ),
        PopupMenuItem(
          onTap: () => _logout(context),
          child: const _Option(Icons.logout, 'Cerrar sesión'),
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Icon(icon),
      Flexible(child: Text(label)),
    ],
  );
}
