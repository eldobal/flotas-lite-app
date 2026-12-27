import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/list_cubit.dart';
import '../../../core/session/access.dart';
import '../../../core/submit_cubit.dart';
import '../../../core/widgets/async_list.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../../core/widgets/icon_disc.dart';
import '../../../core/widgets/visible_builder.dart';
import '../../auth/presentation/account_menu.dart';
import '../domain/alert.dart';
import '../domain/alert_repository.dart';
import 'alerts_cubit.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  bool _onlyOpen = true;

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<Access>().isAdmin;
    // Fuera del botón, que desaparece al cambiar a "Todas": el error se avisa igual.
    return BlocProvider(
      create: (_) => SubmitCubit(),
      child: SubmitErrorListener(
        child: Scaffold(
          appBar: AppBar(title: const Text('Alertas'), actions: const [AccountMenu()]),
          body: VisibleBuilder<AlertsCubit, ListState<Alert>>(
            builder: (context, state) {
              final cubit = context.read<AlertsCubit>();
              final open = state.items.where((a) => a.isOpen).toList();
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: SegmentedButton<bool>(
                      expandedInsets: EdgeInsets.zero,
                      segments: const [
                        ButtonSegment(value: true, label: Text('Pendientes')),
                        ButtonSegment(value: false, label: Text('Todas')),
                      ],
                      selected: {_onlyOpen},
                      onSelectionChanged: (s) => setState(() => _onlyOpen = s.single),
                    ),
                  ),
                  if (_onlyOpen && cubit.mayHaveMore)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                      child: Text(
                        'Se muestran las $maxOpenAlerts pendientes más recientes. Puede haber más.',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ),
                  if (isAdmin && _onlyOpen && open.length > 1) const _AcknowledgeAllButton(),
                  Expanded(
                    child: AsyncList<Alert>(
                      state: _onlyOpen
                          ? ListState(items: open, loading: state.loading, error: state.error)
                          : state,
                      onRefresh: cubit.load,
                      emptyIcon: Icons.notifications_none,
                      emptyText: _onlyOpen ? 'No hay alertas pendientes.' : 'Aún no hay alertas.',
                      idOf: (alert) => alert.id,
                      itemBuilder: (_, alert) => _AlertTile(key: ValueKey(alert.id), alert: alert),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AcknowledgeAllButton extends StatelessWidget {
  const _AcknowledgeAllButton();

  Future<void> _acknowledgeAll(BuildContext context) async {
    final cubit = context.read<AlertsCubit>();
    final submit = context.read<SubmitCubit>();
    final messenger = ScaffoldMessenger.of(context);
    // Se toman antes de preguntar: una alerta que llegue mientras tanto sigue pendiente.
    final ids = cubit.openIds;
    final accepted = await confirm(
      context,
      title: 'Reconocer ${ids.length} alertas',
      message: 'Dejarán de estar pendientes. No se puede deshacer.',
      action: 'Reconocer',
    );
    if (!accepted) return;
    var count = 0;
    if (!await submit.run(() async => count = await cubit.acknowledgeAll(ids))) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(count == 1 ? '1 alerta reconocida' : '$count alertas reconocidas')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final submitting = context.select<SubmitCubit, bool>((c) => c.state.submitting);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          icon: const Icon(Icons.done_all),
          label: const Text('Reconocer todas'),
          onPressed: submitting ? null : () => _acknowledgeAll(context),
        ),
      ),
    );
  }
}

/// La hora del hecho y, si llegó tarde, cuándo llegó.
String _when(BuildContext context, Alert alert) {
  final Alert(:occurredAt, :createdAt) = alert;
  final happened = formatDateTime(context, occurredAt);
  if (!alert.arrivedLate) return happened;
  final arrived = DateUtils.isSameDay(occurredAt.toLocal(), createdAt.toLocal())
      ? 'a las ${formatTime(context, createdAt)}'
      : 'el ${formatDateTime(context, createdAt)}';
  return '$happened\nLlegó $arrived';
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({super.key, required this.alert});

  final Alert alert;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Rojo solo para el exceso de velocidad; morado, el color de las geocercas en el mapa; gris, sin señal.
    final (icon, background, foreground) = switch (alert.type) {
      AlertType.geofenceEnter => (Icons.login, colors.tertiaryContainer, colors.tertiary),
      AlertType.geofenceExit => (Icons.logout, colors.tertiaryContainer, colors.tertiary),
      AlertType.overspeed => (Icons.speed, colors.errorContainer, colors.error),
      AlertType.noSignal => (
        Icons.sensors_off,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
      AlertType.unknown => (
        Icons.notifications,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
    };
    return BlocProvider(
      create: (_) => SubmitCubit(),
      child: SubmitErrorListener(
        child: Card(
          child: ListTile(
            leading: IconDisc(icon, background: background, foreground: foreground),
            title: Padding(padding: const EdgeInsets.only(top: 6), child: Text(alert.message)),
            // La acción va debajo del mensaje, para que este use todo el ancho.
            subtitle: Row(
              children: [
                Expanded(child: Text(_when(context, alert))),
                if (alert.isOpen && !context.watch<Access>().isAdmin)
                  const Padding(padding: EdgeInsets.all(12), child: Text('Pendiente'))
                else if (alert.isOpen)
                  BlocBuilder<SubmitCubit, SubmitState>(
                    builder: (context, submit) => TextButton(
                      onPressed: submit.submitting
                          ? null
                          : () => context.read<SubmitCubit>().run(
                              () => context.read<AlertsCubit>().acknowledge(alert.id),
                            ),
                      child: const Text('Reconocer'),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Icon(Icons.check, color: colors.primary, semanticLabel: 'Reconocida'),
                  ),
              ],
            ),
            minVerticalPadding: 8,
            onTap: () => context.push('/vehicles/${alert.vehicleId}'),
          ),
        ),
      ),
    );
  }
}
