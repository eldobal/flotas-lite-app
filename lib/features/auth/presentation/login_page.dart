import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/submit_cubit.dart';
import '../../../core/widgets/form_widgets.dart';
import '../domain/auth_repository.dart';
import 'route_art.dart';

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
    final theme = Theme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: RouteArt.background,
        body: CustomScrollView(
          // Sin rebote: dejaría ver el fondo verde debajo del formulario.
          physics: const ClampingScrollPhysics(),
          slivers: [
            // La ilustración ocupa lo que deja libre el formulario; con teclado o letra grande, se desplaza.
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 220),
                      child: RouteArt(
                        child: SafeArea(
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Flotas Lite',
                              style: theme.textTheme.headlineLarge?.copyWith(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Material(
                    color: theme.colorScheme.surface,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    child: SafeArea(
                      top: false,
                      child: Center(
                        heightFactor: 1,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 448),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                            child: Form(
                              key: _form,
                              onChanged: submit.clearError,
                              child: AutofillGroup(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  spacing: 16,
                                  children: [
                                    TextFormField(
                                      controller: _email,
                                      decoration: const InputDecoration(
                                        labelText: 'Correo',
                                        prefixIcon: Icon(Icons.mail_outline),
                                      ),
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      autocorrect: false,
                                      autofillHints: const [AutofillHints.username],
                                      forceErrorText: error?.fieldErrors['email'],
                                      validator: (v) =>
                                          (v ?? '').contains('@') ? null : 'Escribe tu correo',
                                    ),
                                    TextFormField(
                                      controller: _password,
                                      decoration: InputDecoration(
                                        labelText: 'Contraseña',
                                        prefixIcon: const Icon(Icons.lock_outline),
                                        suffixIcon: IconButton(
                                          tooltip: _hidden
                                              ? 'Mostrar contraseña'
                                              : 'Ocultar contraseña',
                                          icon: Icon(
                                            _hidden ? Icons.visibility : Icons.visibility_off,
                                          ),
                                          onPressed: () => setState(() => _hidden = !_hidden),
                                        ),
                                      ),
                                      obscureText: _hidden,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [AutofillHints.password],
                                      onFieldSubmitted: (_) => _submit(),
                                      forceErrorText: error?.fieldErrors['password'],
                                      validator: (v) =>
                                          (v ?? '').isEmpty ? 'Escribe tu contraseña' : null,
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
