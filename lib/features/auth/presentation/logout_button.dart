import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/form_widgets.dart';
import '../domain/auth_repository.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Cerrar sesión',
    icon: const Icon(Icons.logout),
    onPressed: () async {
      final auth = context.read<AuthRepository>();
      final accepted = await confirm(
        context,
        title: 'Cerrar sesión',
        message: '¿Quieres salir de Flotas Lite en este teléfono?',
        action: 'Cerrar sesión',
      );
      if (accepted) await auth.logout();
    },
  );
}
