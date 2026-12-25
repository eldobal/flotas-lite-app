import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/submit_cubit.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/app_map.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/icon_disc.dart';
import '../../vehicles/presentation/fleet_cubit.dart';
import '../domain/geofence.dart';
import 'geofence_creation.dart';
import 'geofences_cubit.dart';
import 'polygon_cubit.dart';

/// Dibuja una geocerca nueva o, con [id], edita una existente.
class GeofenceEditorPage extends StatelessWidget {
  const GeofenceEditorPage({super.key, this.id});

  final int? id;

  @override
  Widget build(BuildContext context) {
    final geofence = context
        .read<GeofencesCubit>()
        .state
        .items
        .where((g) => g.id == id)
        .firstOrNull;
    return BlocProvider(
      create: (_) => PolygonCubit(geofence?.boundary ?? const []),
      child: _Editor(geofence: geofence),
    );
  }
}

class _Editor extends StatefulWidget {
  const _Editor({this.geofence});

  final Geofence? geofence;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  // Aquí y no en el formulario: se puede cerrar para corregir el dibujo y volver a guardar.
  late final _creation = GeofenceCreation(context.read<GeofencesCubit>());

  Future<void> _openForm(BuildContext context) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider(
        create: (_) => SubmitCubit(),
        child: _GeofenceForm(
          geofence: widget.geofence,
          creation: _creation,
          boundary: context.read<PolygonCubit>().state,
        ),
      ),
    );
    if ((saved ?? false) && context.mounted) context.pop();
  }

  Future<void> _confirmDiscard(BuildContext context) async {
    final accepted = await confirm(
      context,
      title: 'Descartar el dibujo',
      message: 'Se perderán los cambios que no guardaste.',
      action: 'Descartar',
    );
    // PopScope solo bloquea el botón atrás; pop() sí cierra.
    if (accepted && context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final polygon = context.watch<PolygonCubit>();
    final points = polygon.state;
    final geofence = widget.geofence;
    const color = MapColors.zone;
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !polygon.changed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(geofence?.name ?? 'Nueva geocerca'),
          actions: [
            IconButton(
              tooltip: 'Quitar el último punto',
              icon: const Icon(Icons.undo),
              onPressed: points.isEmpty ? null : polygon.undo,
            ),
            IconButton(
              tooltip: 'Borrar el dibujo',
              icon: const Icon(Icons.delete_outline),
              onPressed: points.isEmpty ? null : polygon.clear,
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Texto fijo: si cambiara de alto, el mapa se movería bajo el dedo al dibujar.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Row(
                spacing: 14,
                children: [
                  IconDisc(
                    Icons.touch_app,
                    background: colors.tertiaryContainer,
                    foreground: colors.tertiary,
                  ),
                  const Expanded(
                    child: Text(
                      'Toca el mapa para agregar esquinas en orden (mínimo 3). '
                      'Toca una esquina para quitarla.',
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AppMap(
                // Al editar, encuadra la geocerca; al crear, la flota.
                fit: geofence?.boundary ?? _fleetPoints(context),
                onTap: polygon.add,
                children: [
                  if (points.length > 2)
                    PolygonLayer(
                      polygons: [
                        Polygon(
                          points: points,
                          holePointsList: geofence?.holes,
                          color: color.withValues(alpha: 0.2),
                          borderColor: color,
                          borderStrokeWidth: 3,
                        ),
                      ],
                    )
                  else if (points.length == 2)
                    PolylineLayer(
                      polylines: [Polyline(points: points, color: color, strokeWidth: 3)],
                    ),
                  MarkerLayer(
                    markers: [
                      for (final (i, point) in points.indexed)
                        Marker(
                          point: point,
                          width: 48,
                          height: 48,
                          child: Semantics(
                            button: true,
                            label: 'Quitar esquina ${i + 1}',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => polygon.removeAt(i),
                              child: Center(
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: color, width: 4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: points.length < 3 ? null : () => _openForm(context),
                  child: const Text('Continuar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<LatLng> _fleetPoints(BuildContext context) => [
    for (final v in context.read<FleetCubit>().state.items)
      if (v.isOnMap) v.lastPosition!.point,
  ];
}

class _GeofenceForm extends StatefulWidget {
  const _GeofenceForm({required this.geofence, required this.creation, required this.boundary});

  final Geofence? geofence;
  final GeofenceCreation creation;
  final List<LatLng> boundary;

  @override
  State<_GeofenceForm> createState() => _GeofenceFormState();
}

class _GeofenceFormState extends State<_GeofenceForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.geofence?.name);
  late bool _onEnter = widget.geofence?.alertOnEnter ?? true;
  late bool _onExit = widget.geofence?.alertOnExit ?? true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<GeofencesCubit>();
    final name = _name.text.trim();
    final ok = await context.read<SubmitCubit>().run(
      () => switch (widget.geofence) {
        null => widget.creation.save(
          name: name,
          boundary: widget.boundary,
          alertOnEnter: _onEnter,
          alertOnExit: _onExit,
        ),
        final geofence => cubit.edit(
          geofence,
          name: name,
          boundary: widget.boundary,
          alertOnEnter: _onEnter,
          alertOnExit: _onExit,
        ),
      },
    );
    if (ok && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final submit = context.watch<SubmitCubit>();
    final errors = submit.state.error?.fieldErrors ?? const {};
    return PopScope(
      // Si se cierra mientras se guarda, volver a guardar crearía otra igual.
      canPop: !submit.state.submitting,
      child: Padding(
        // Deja el formulario por encima del teclado.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Form(
              key: _form,
              onChanged: submit.clearError,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Nombre',
                      prefixIcon: Icon(Icons.fence),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    forceErrorText: errors['name'],
                    validator: validateName,
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Avisar al entrar'),
                    value: _onEnter,
                    onChanged: (v) => setState(() => _onEnter = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Avisar al salir'),
                    value: _onExit,
                    onChanged: (v) => setState(() => _onExit = v),
                  ),
                  // El error del dibujo no pertenece a ningún campo de este formulario.
                  if (errors['area'] case final area?)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Corrige el dibujo: $area',
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SubmitButton(label: 'Guardar', state: submit.state, onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
