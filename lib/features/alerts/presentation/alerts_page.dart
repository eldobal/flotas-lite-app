import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/list_cubit.dart';
import '../../../core/submit_cubit.dart';
import '../../../core/widgets/async_list.dart';
import '../../../core/widgets/form_widgets.dart';
import '../../auth/presentation/logout_button.dart';
import '../domain/alert.dart';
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
    final cubit = context.watch<AlertsCubit>();
    final state = cubit.state;
    return Scaffold(
      appBar: AppBar(title: const Text('Alertas'), actions: const [LogoutButton()]),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Pendientes')),
                ButtonSegment(value: false, label: Text('Todas')),
              ],
              selected: {_onlyOpen},
              onSelectionChanged: (s) => setState(() => _onlyOpen = s.single),
            ),
          ),
          Expanded(
            child: AsyncList<Alert>(
              state: _onlyOpen
                  ? ListState(
                      items: state.items.where((a) => a.isOpen).toList(),
                      loading: state.loading,
                      error: state.error,
                    )
                  : state,
              onRefresh: cubit.load,
              emptyText: _onlyOpen ? 'No hay alertas pendientes.' : 'Aún no hay alertas.',
              itemBuilder: (_, alert) => _AlertTile(key: ValueKey(alert.id), alert: alert),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({super.key, required this.alert});

  final Alert alert;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SubmitCubit(),
    child: SubmitErrorListener(
      child: ListTile(
        leading: Icon(switch (alert.type) {
          AlertType.geofenceEnter => Icons.login,
          AlertType.geofenceExit => Icons.logout,
          AlertType.overspeed => Icons.speed,
          AlertType.unknown => Icons.notifications,
        }),
        title: Text(alert.message),
        subtitle: Text(formatDateTime(context, alert.createdAt)),
        onTap: () => context.push('/vehicles/${alert.vehicleId}'),
        trailing: alert.isOpen
            ? BlocBuilder<SubmitCubit, SubmitState>(
                builder: (context, submit) => TextButton(
                  onPressed: submit.submitting
                      ? null
                      : () => context.read<SubmitCubit>().run(
                          () => context.read<AlertsCubit>().acknowledge(alert.id),
                        ),
                  child: const Text('Reconocer'),
                ),
              )
            : const Icon(Icons.check, semanticLabel: 'Reconocida'),
      ),
    ),
  );
}
