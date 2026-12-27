import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/submit_cubit.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/form_widgets.dart';
import '../domain/auth_repository.dart';

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => SubmitCubit(), child: const _ChangePasswordForm());
}

class _ChangePasswordForm extends StatefulWidget {
  const _ChangePasswordForm();

  @override
  State<_ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<_ChangePasswordForm> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeated = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeated.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthRepository>();
    // Al terminar, esta pantalla ya no existe: el router llevó al inicio de sesión.
    final messenger = ScaffoldMessenger.of(context);
    final changed = await context.read<SubmitCubit>().run(
      () => auth.changePassword(current: _current.text, next: _next.text),
    );
    if (!changed) return;
    messenger.showSnackBar(const SnackBar(content: Text('Clave cambiada. Entra con la nueva.')));
  }

  @override
  Widget build(BuildContext context) {
    final submit = context.watch<SubmitCubit>();
    final errors = submit.state.error?.fieldErrors ?? const {};
    return Scaffold(
      appBar: AppBar(title: const Text('Cambiar clave')),
      body: Form(
        key: _form,
        onChanged: submit.clearError,
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Se cerrarán todas tus sesiones y entrarás con la clave nueva.'),
              const SizedBox(height: 16),
              PasswordField(
                controller: _current,
                label: 'Clave actual',
                autofillHint: AutofillHints.password,
                textInputAction: TextInputAction.next,
                errorText: errors['currentPassword'],
                validator: (v) => (v ?? '').isEmpty ? 'Escribe tu clave actual' : null,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _next,
                label: 'Clave nueva',
                autofillHint: AutofillHints.newPassword,
                textInputAction: TextInputAction.next,
                errorText: errors['newPassword'],
                validator: validateNewPassword,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _repeated,
                label: 'Repite la clave nueva',
                autofillHint: AutofillHints.newPassword,
                onFieldSubmitted: (_) => _submit(),
                validator: (v) => v == _next.text ? null : 'Las claves no coinciden',
              ),
              const SizedBox(height: 24),
              SubmitButton(label: 'Guardar', state: submit.state, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
