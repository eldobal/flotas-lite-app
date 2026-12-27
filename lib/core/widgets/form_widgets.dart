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

/// Un campo de contraseña que se puede mostrar u ocultar.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.autofillHint,
    required this.validator,
    this.errorText,
    this.textInputAction = TextInputAction.done,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String autofillHint;
  final FormFieldValidator<String> validator;
  final String? errorText;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    decoration: InputDecoration(
      labelText: widget.label,
      prefixIcon: const Icon(Icons.lock_outline),
      errorMaxLines: 3,
      suffixIcon: IconButton(
        tooltip: _hidden ? 'Mostrar contraseña' : 'Ocultar contraseña',
        icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
    ),
    obscureText: _hidden,
    textInputAction: widget.textInputAction,
    autofillHints: [widget.autofillHint],
    onFieldSubmitted: widget.onFieldSubmitted,
    forceErrorText: widget.errorText,
    validator: widget.validator,
  );
}
