import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/submit_cubit.dart';
import '../../../core/widgets/form_widgets.dart';
import '../domain/auth_repository.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => SubmitCubit(), child: const _LoginForm());
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Al entrar, el router lleva al mapa por su cuenta.
  void _submit() {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthRepository>();
    context.read<SubmitCubit>().run(() => auth.login(_email.text.trim(), _password.text));
  }

  @override
  Widget build(BuildContext context) {
    final submit = context.watch<SubmitCubit>();
    final error = submit.state.error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _form,
                onChanged: submit.clearError,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      Icon(
                        Icons.local_shipping,
                        size: 56,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      Text(
                        'Flotas Lite',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _email,
                        decoration: const InputDecoration(labelText: 'Correo'),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.username],
                        forceErrorText: error?.fieldErrors['email'],
                        validator: (v) => (v ?? '').contains('@') ? null : 'Escribe tu correo',
                      ),
                      TextFormField(
                        controller: _password,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          suffixIcon: IconButton(
                            tooltip: _hidden ? 'Mostrar contraseña' : 'Ocultar contraseña',
                            icon: Icon(_hidden ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setState(() => _hidden = !_hidden),
                          ),
                        ),
                        obscureText: _hidden,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => _submit(),
                        forceErrorText: error?.fieldErrors['password'],
                        validator: (v) => (v ?? '').isEmpty ? 'Escribe tu contraseña' : null,
                      ),
                      SubmitButton(
                        label: 'Iniciar sesión',
                        state: submit.state,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
