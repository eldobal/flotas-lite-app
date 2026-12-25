import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/alerts/domain/alert_repository.dart';
import '../features/alerts/presentation/alerts_cubit.dart';
import '../features/geofences/domain/geofence_repository.dart';
import '../features/geofences/presentation/geofences_cubit.dart';
import '../features/vehicles/domain/vehicle_repository.dart';
import '../features/vehicles/presentation/fleet_cubit.dart';
import 'live/live_client.dart';

/// Lo que vive mientras hay una sesión: los datos en memoria y la conexión en vivo.
/// Al cerrar sesión se destruye, así que nada pasa de una cuenta a otra.
class SessionScope extends StatefulWidget {
  const SessionScope({super.key, required this.child, this.now = DateTime.now});

  final Widget child;

  /// El reloj con el que se calcula quién está sin señal. Los tests lo controlan.
  final DateTime Function() now;

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  late final LiveClient _live = context.read<LiveClient>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _live.start();
    // En segundo plano no hace falta. Al volver, reconectar también recarga los datos.
    _lifecycle = AppLifecycleListener(onResume: _live.start, onPause: _live.stop);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _live.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (c) => FleetCubit(
          c.read<VehicleRepository>(),
          offline: c.read<LiveClient>().offline,
          now: widget.now,
        )..load(),
      ),
      BlocProvider(create: (c) => GeofencesCubit(c.read<GeofenceRepository>())..load()),
      BlocProvider(lazy: false, create: (c) => AlertsCubit(c.read<AlertRepository>())..load()),
    ],
    child: widget.child,
  );
}

/// La barra inferior con las cuatro secciones.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final open = context.select<AlertsCubit, int>(
      (c) => c.state.items.where((a) => a.isOpen).length,
    );
    return Scaffold(
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder(
            valueListenable: context.read<LiveClient>().offline,
            builder: (context, offline, _) => offline ? const _OfflineBar() : const SizedBox(),
          ),
          NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.map), label: 'Mapa'),
              const NavigationDestination(icon: Icon(Icons.local_shipping), label: 'Vehículos'),
              const NavigationDestination(icon: Icon(Icons.fence), label: 'Geocercas'),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: open > 0,
                  label: Text(open > 99 ? '99+' : '$open'),
                  child: const Icon(Icons.notifications),
                ),
                label: 'Alertas',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OfflineBar extends StatelessWidget {
  const _OfflineBar();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: colors.errorContainer,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Icon(Icons.cloud_off, size: 18, color: colors.onErrorContainer),
            Flexible(
              child: Text(
                'Sin conexión en vivo. Reintentando…',
                style: TextStyle(color: colors.onErrorContainer, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
