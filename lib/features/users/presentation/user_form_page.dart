import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/submit_cubit.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/async_list.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../vehicles/domain/vehicle.dart';
import '../../vehicles/presentation/fleet_cubit.dart';
import '../domain/app_user.dart';
import 'users_cubit.dart';

/// Crea un usuario o, con [id], edita uno existente.
class UserFormPage extends StatefulWidget {
  const UserFormPage({super.key, this.id});

  final int? id;

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  AppUser? _find(UsersCubit cubit) => cubit.state.items.where((u) => u.id == widget.id).firstOrNull;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<UsersCubit>();
    // Si se llega sin pasar por la lista, aún no está cargada.
    if (widget.id != null && _find(cubit) == null) cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<UsersCubit>();
    final user = _find(cubit);
    if (widget.id != null && user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Editar usuario')),
        body: AsyncEmpty(
          state: cubit.state,
          onRefresh: cubit.load,
          icon: Icons.person_off,
          text: 'No existe ese usuario.',
        ),
      );
    }
    return BlocProvider(
      create: (_) => SubmitCubit(),
      child: _UserForm(user: user),
    );
  }
}

class _UserForm extends StatefulWidget {
  const _UserForm({this.user});

  final AppUser? user;

  @override
  State<_UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<_UserForm> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.user?.email);
  late final _name = TextEditingController(text: widget.user?.name);
  final _password = TextEditingController();
  late bool _isAdmin = widget.user?.isAdmin ?? false;
  late int? _vehicleId = widget.user?.vehicleId;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final users = context.read<UsersCubit>();
    final name = _name.text.trim();
    // El servidor no acepta un administrador con vehículo.
    final vehicleId = _isAdmin ? null : _vehicleId;
    final saved = await context.read<SubmitCubit>().run(
      () => switch (widget.user) {
        final user? => users.edit(user, name: name, isAdmin: _isAdmin, vehicleId: vehicleId),
        null => users.create(
          email: _email.text.trim(),
          name: name,
          password: _password.text,
          isAdmin: _isAdmin,
          vehicleId: vehicleId,
        ),
      },
    );
    if (saved && mounted) context.pop();
  }

  Future<void> _resetPassword(AppUser user) async {
    final users = context.read<UsersCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => BlocProvider(
        create: (_) => SubmitCubit(),
        child: _ResetPasswordDialog(
          name: user.name,
          onSubmit: (password) => users.resetPassword(user, password),
        ),
      ),
    );
    if (changed ?? false) {
      messenger.showSnackBar(
        SnackBar(content: Text('Clave cambiada. Entrégasela a ${user.name}.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final submit = context.watch<SubmitCubit>();
    final errors = submit.state.error?.fieldErrors ?? const {};
    final user = widget.user;
    return Scaffold(
      appBar: AppBar(title: Text(user == null ? 'Nuevo usuario' : 'Editar usuario')),
      body: Form(
        key: _form,
        onChanged: submit.clearError,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _email,
              enabled: user == null,
              decoration: const InputDecoration(
                labelText: 'Correo',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              forceErrorText: errors['email'],
              validator: (v) => (v ?? '').contains('@') ? null : 'Escribe un correo',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              forceErrorText: errors['name'],
              validator: validateName,
            ),
            if (user == null) ...[
              const SizedBox(height: 16),
              PasswordField(
                controller: _password,
                label: 'Clave',
                autofillHint: AutofillHints.newPassword,
                errorText: errors['password'],
                validator: validateNewPassword,
              ),
            ],
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              expandedInsets: EdgeInsets.zero,
              segments: const [
                ButtonSegment(value: false, label: Text('Conductor')),
                ButtonSegment(value: true, label: Text('Administrador')),
              ],
              selected: {_isAdmin},
              onSelectionChanged: (s) {
                submit.clearError();
                setState(() => _isAdmin = s.single);
              },
            ),
            if (!_isAdmin) ...[
              const SizedBox(height: 16),
              _VehicleField(
                selected: _vehicleId,
                errorText: errors['vehicleId'],
                onChanged: (id) => setState(() => _vehicleId = id),
              ),
            ],
            const SizedBox(height: 24),
            SubmitButton(label: 'Guardar', state: submit.state, onPressed: _submit),
            if (user != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.password),
                label: const Text('Restablecer clave'),
                onPressed: submit.state.submitting ? null : () => _resetPassword(user),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _VehicleField extends StatelessWidget {
  const _VehicleField({required this.selected, required this.errorText, required this.onChanged});

  final int? selected;
  final String? errorText;
  final ValueChanged<int?> onChanged;

  static String _label(Vehicle v) => [v.plate, v.name, if (!v.active) 'Desactivado'].join(' · ');

  @override
  Widget build(BuildContext context) {
    final fleet = context.watch<FleetCubit>().state;
    // El elegido sigue como opción aunque esté desactivado o la flota no haya cargado: guardar no lo quita.
    final options = fleet.items.where((v) => v.active || v.id == selected);
    return DropdownButtonFormField<int?>(
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Vehículo',
        prefixIcon: const Icon(Icons.local_shipping),
        helperText: fleet.error == null ? null : 'No se pudo actualizar la lista de vehículos.',
        helperMaxLines: 2,
      ),
      forceErrorText: errorText,
      items: [
        const DropdownMenuItem(child: Text('Sin vehículo')),
        if (selected != null && options.every((v) => v.id != selected))
          DropdownMenuItem(value: selected, child: const Text('El que ya tiene')),
        for (final v in options)
          DropdownMenuItem(
            value: v.id,
            child: Text(_label(v), overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

/// Se cierra con true si la clave cambió.
class _ResetPasswordDialog extends StatefulWidget {
  const _ResetPasswordDialog({required this.name, required this.onSubmit});

  final String name;
  final Future<void> Function(String password) onSubmit;

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final changed = await context.read<SubmitCubit>().run(() => widget.onSubmit(_password.text));
    if (changed && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final submit = context.watch<SubmitCubit>();
    return PopScope(
      // Si se cierra mientras se envía, no se sabría si la clave cambió.
      canPop: !submit.state.submitting,
      child: AlertDialog(
        title: const Text('Restablecer clave'),
        content: SingleChildScrollView(
          child: Form(
            key: _form,
            onChanged: submit.clearError,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Text('Se cerrarán las sesiones de ${widget.name} y entrará con la clave nueva.'),
                PasswordField(
                  controller: _password,
                  label: 'Clave nueva',
                  autofillHint: AutofillHints.newPassword,
                  onFieldSubmitted: (_) => _submit(),
                  errorText: submit.state.error?.fieldErrors['password'],
                  validator: validateNewPassword,
                ),
                SubmitButton(label: 'Restablecer', state: submit.state, onPressed: _submit),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: submit.state.submitting ? null : () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }
}
