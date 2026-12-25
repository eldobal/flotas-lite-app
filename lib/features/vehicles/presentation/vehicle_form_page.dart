import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/submit_cubit.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/form_widgets.dart';
import '../domain/vehicle.dart';
import 'fleet_cubit.dart';

/// Crea un vehículo o, con [id], edita uno existente.
class VehicleFormPage extends StatelessWidget {
  const VehicleFormPage({super.key, this.id});

  final int? id;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SubmitCubit(),
    child: _VehicleForm(
      vehicle: context.read<FleetCubit>().state.items.where((v) => v.id == id).firstOrNull,
    ),
  );
}

class _VehicleForm extends StatefulWidget {
  const _VehicleForm({this.vehicle});

  final Vehicle? vehicle;

  @override
  State<_VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<_VehicleForm> {
  final _form = GlobalKey<FormState>();
  late final _plate = TextEditingController(text: widget.vehicle?.plate);
  late final _name = TextEditingController(text: widget.vehicle?.name);
  late final _limit = TextEditingController(text: _format(widget.vehicle?.speedLimitKmh));

  @override
  void dispose() {
    _plate.dispose();
    _name.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final fleet = context.read<FleetCubit>();
    final plate = _plate.text.trim();
    final name = _name.text.trim();
    final limit = parseDecimal(_limit.text)!;
    final editing = widget.vehicle;
    String? deviceKey;

    final ok = await context.read<SubmitCubit>().run(() async {
      if (editing == null) {
        deviceKey = await fleet.create(plate: plate, name: name, speedLimitKmh: limit);
      } else {
        await fleet.edit(editing, plate: plate, name: name, speedLimitKmh: limit);
      }
    });
    if (!ok || !mounted) return;
    if (deviceKey case final key?) await _showDeviceKey(context, key);
    if (mounted) context.pop();
  }

  Future<void> _regenerateKey(Vehicle vehicle) async {
    final fleet = context.read<FleetCubit>();
    final submit = context.read<SubmitCubit>();
    final accepted = await confirm(
      context,
      title: 'Generar clave nueva',
      message:
          'La clave anterior deja de funcionar al instante. El GPS de ${vehicle.plate} no podrá '
          'enviar posiciones hasta que le configures la nueva.',
      action: 'Generar',
    );
    if (!accepted) return;
    String? deviceKey;
    await submit.run(() async {
      try {
        deviceKey = await fleet.regenerateKey(vehicle.id);
      } on ApiException catch (e) {
        if (e.status != null) rethrow;
        // Sin respuesta no se sabe si el servidor alcanzó a cambiarla.
        throw const ApiException(
          'No se recibió la clave nueva. La anterior puede haber dejado de funcionar: genera otra.',
        );
      }
    });
    if (deviceKey case final key? when mounted) await _showDeviceKey(context, key);
  }

  @override
  Widget build(BuildContext context) {
    final submit = context.watch<SubmitCubit>();
    final errors = submit.state.error?.fieldErrors ?? const {};
    return PopScope(
      // Si se sale mientras se espera una clave GPS, se pierde: el servidor no la repite.
      canPop: !submit.state.submitting,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.vehicle == null ? 'Nuevo vehículo' : 'Editar vehículo')),
        body: Form(
          key: _form,
          onChanged: submit.clearError,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _plate,
                decoration: const InputDecoration(
                  labelText: 'Patente',
                  prefixIcon: Icon(Icons.pin),
                ),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                forceErrorText: errors['plate'],
                validator: validatePlate,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: Icon(Icons.local_shipping),
                ),
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                forceErrorText: errors['name'],
                validator: validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _limit,
                decoration: const InputDecoration(
                  labelText: 'Límite de velocidad',
                  prefixIcon: Icon(Icons.speed),
                  suffixText: 'km/h',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                forceErrorText: errors['speedLimitKmh'],
                validator: validateSpeedLimit,
              ),
              const SizedBox(height: 24),
              SubmitButton(label: 'Guardar', state: submit.state, onPressed: _submit),
              if (widget.vehicle case final vehicle?) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  icon: const Icon(Icons.key),
                  label: const Text('Generar clave nueva'),
                  onPressed: submit.state.submitting ? null : () => _regenerateKey(vehicle),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 80.0 se muestra como 80, y 80.5 como 80,5.
String? _format(double? value) =>
    value?.toString().replaceFirst(RegExp(r'\.0$'), '').replaceFirst('.', ',');

Future<void> _showDeviceKey(BuildContext context, String deviceKey) => showDialog<void>(
  context: context,
  // La clave no se puede volver a pedir: que no se cierre con un toque fuera del diálogo.
  barrierDismissible: false,
  builder: (_) => _DeviceKeyDialog(deviceKey: deviceKey),
);

class _DeviceKeyDialog extends StatefulWidget {
  const _DeviceKeyDialog({required this.deviceKey});

  final String deviceKey;

  @override
  State<_DeviceKeyDialog> createState() => _DeviceKeyDialogState();
}

class _DeviceKeyDialogState extends State<_DeviceKeyDialog> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.deviceKey));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: AlertDialog(
      title: const Text('Clave del GPS'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            const Text(
              'Cópiala y configúrala en el dispositivo. '
              'El servidor la muestra solo esta vez.',
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                widget.deviceKey,
                // Monoespaciada, para distinguir I, l y 1. Menlo es la de iOS; monospace, la de Android.
                style: const TextStyle(fontFamily: 'Menlo', fontFamilyFallback: ['monospace']),
              ),
            ),
            OutlinedButton.icon(
              icon: Icon(_copied ? Icons.check : Icons.copy),
              label: Text(_copied ? 'Copiada' : 'Copiar'),
              onPressed: _copy,
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          // PopScope solo bloquea el botón atrás; pop() sí cierra.
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Ya la guardé'),
        ),
      ],
    ),
  );
}
