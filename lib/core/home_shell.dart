import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/alerts/domain/alert_repository.dart';
import '../features/alerts/presentation/alerts_cubit.dart';
import '../features/geofences/domain/geofence_repository.dart';
import '../features/geofences/presentation/geofences_cubit.dart';
import '../features/users/domain/user_repository.dart';
import '../features/users/presentation/users_cubit.dart';
import '../features/vehicles/domain/vehicle_repository.dart';
import '../features/vehicles/presentation/fleet_cubit.dart';
import 'live/live_client.dart';
import 'session/access.dart';
import 'session/session_manager.dart';

/// Lo que vive mientras hay una sesión: los datos en memoria y la conexión en vivo.
/// Al cerrar sesión se destruye, así que nada pasa de una cuenta a otra. Si cambia el rol o el
/// vehículo, los datos empiezan de cero y la conexión sigue.
class SessionScope extends StatefulWidget {
  const SessionScope({
    super.key,
    required this.session,
    required this.child,
    this.now = DateTime.now,
  });

  final SessionManager session;
  final Widget child;

  /// El reloj con el que se calcula quién está sin señal. Los tests lo controlan.
  final DateTime Function() now;

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  late final LiveClient _live = context.read<LiveClient>();
  late final AppLifecycleListener _lifecycle;
  late Access _access = widget.session.access!;

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_onSession);
    _live.start();
    // En segundo plano no hace falta. Al volver, reconectar también recarga los datos.
    _lifecycle = AppLifecycleListener(onResume: _live.start, onPause: _live.stop);
  }

  void _onSession() {
    final access = widget.session.access;
    if (access == null || access == _access) return;
    setState(() => _access = access);
    // Los diálogos están en el navegador raíz, que go no toca.
    Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
    // El redirect no alcanza a lo abierto con push: podría ser de otro vehículo o solo de administrador.
    context.go('/map');
  }

  @override
  void dispose() {
    widget.session.removeListener(_onSession);
    _lifecycle.dispose();
    _live.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    key: ValueKey(_access),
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
      // Sin cargar: solo sus pantallas lo usan, y piden la lista al abrirse.
      BlocProvider(create: (c) => UsersCubit(c.read<UserRepository>())),
    ],
    child: RepositoryProvider.value(value: _access, child: widget.child),
  );
}

/// La barra inferior con las secciones de cada rol.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<Access>().isAdmin;
    // Un conductor no puede reconocerlas: su contador nunca bajaría.
    final open = context.select<AlertsCubit, int>(
      // Con 100 ya se muestra "99+": no hace falta contar más ni rehacer la barra.
      (c) => isAdmin ? c.state.items.where((a) => a.isOpen).take(100).length : 0,
    );
    // La rama del router de cada destino visible.
    final branches = isAdmin ? const [0, 1, 2, 3] : const [0, 1, 3];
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
            // Al dejar de ser administrador en Geocercas, hasta que se abre el mapa.
            selectedIndex: math.max(0, branches.indexOf(shell.currentIndex)),
            onDestinationSelected: (i) =>
                shell.goBranch(branches[i], initialLocation: branches[i] == shell.currentIndex),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.map), label: 'Mapa'),
              const NavigationDestination(icon: Icon(Icons.local_shipping), label: 'Vehículos'),
              if (isAdmin) const NavigationDestination(icon: Icon(Icons.fence), label: 'Geocercas'),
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
