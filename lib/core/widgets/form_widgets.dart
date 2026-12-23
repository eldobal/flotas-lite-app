import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../submit_cubit.dart';

/// Botón de enviar, con el error del servidor encima y un indicador mientras espera.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.state,
    required this.onPressed,
  });

  final String label;
  final SubmitState state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      if (state.error case final error?)
        Semantics(
          liveRegion: true,
          child: Text(error.message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      FilledButton(
        onPressed: state.submitting ? null : onPressed,
        child: state.submitting
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2, semanticsLabel: 'Enviando'),
              )
            : Text(label),
      ),
    ],
  );
}

/// Muestra en un SnackBar los errores de las acciones sin formulario, como reconocer una alerta.
class SubmitErrorListener extends StatelessWidget {
  const SubmitErrorListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<SubmitCubit, SubmitState>(
    listenWhen: (_, now) => now.error != null,
    listener: (context, state) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(state.error!.message))),
    child: child,
  );
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    ) ??
    false;
