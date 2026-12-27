import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/alerts/presentation/alerts_page.dart';
import '../features/auth/presentation/change_password_page.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/geofences/presentation/geofence_editor_page.dart';
import '../features/geofences/presentation/geofences_page.dart';
import '../features/users/presentation/user_form_page.dart';
import '../features/users/presentation/users_page.dart';
import '../features/vehicles/domain/trip.dart';
import '../features/vehicles/presentation/map_page.dart';
import '../features/vehicles/presentation/route_page.dart';
import '../features/vehicles/presentation/trips_page.dart';
import '../features/vehicles/presentation/vehicle_detail_page.dart';
import '../features/vehicles/presentation/vehicle_form_page.dart';
import '../features/vehicles/presentation/vehicles_page.dart';
import 'home_shell.dart';
import 'session/access.dart';
import 'session/session_manager.dart';

GoRouter createRouter(SessionManager session, {DateTime Function() now = DateTime.now}) => GoRouter(
  initialLocation: '/map',
  refreshListenable: session,
  redirect: (_, state) {
    final atLogin = state.matchedLocation == '/login';
    if (!session.isLoggedIn) return atLogin ? null : '/login';
    if (atLogin) return '/map';
    final adminOnly =
        state.matchedLocation.startsWith('/geofences') ||
        state.matchedLocation.startsWith('/users') ||
        state.matchedLocation == '/vehicles/new' ||
        state.matchedLocation.endsWith('/edit');
    return adminOnly && !session.access!.isAdmin ? '/map' : null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    // Todo lo que está aquí dentro comparte los datos de la sesión.
    ShellRoute(
      builder: (_, _, child) => SessionScope(session: session, now: now, child: child),
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => HomeShell(shell: shell),
          branches: [
            StatefulShellBranch(
              routes: [GoRoute(path: '/map', builder: (_, _) => const MapPage())],
            ),
            StatefulShellBranch(
              routes: [GoRoute(path: '/vehicles', builder: (_, _) => const VehiclesPage())],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/geofences',
                  // La sección sigue montada al pasar a conductor: vacía, no pide las geocercas.
                  builder: (_, _) => Builder(
                    builder: (context) =>
                        context.watch<Access>().isAdmin ? const GeofencesPage() : const SizedBox(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [GoRoute(path: '/alerts', builder: (_, _) => const AlertsPage())],
            ),
          ],
        ),
        // Pantallas completas, sin la barra inferior.
        GoRoute(path: '/vehicles/new', builder: (_, _) => const VehicleFormPage()),
        GoRoute(
          path: r'/vehicles/:id(\d+)',
          builder: (_, state) => VehicleDetailPage(id: _id(state)),
        ),
        GoRoute(
          path: r'/vehicles/:id(\d+)/edit',
          builder: (_, state) => VehicleFormPage(id: _id(state)),
        ),
        GoRoute(
          path: r'/vehicles/:id(\d+)/trips',
          builder: (_, state) => TripsPage(id: _id(state)),
        ),
        GoRoute(
          path: r'/vehicles/:id(\d+)/trips/route',
          // El viaje viene de la lista: sin él no hay qué mostrar.
          redirect: (_, state) =>
              state.extra is Trip ? null : '/vehicles/${state.pathParameters['id']}/trips',
          builder: (_, state) => RoutePage(id: _id(state), trip: state.extra! as Trip),
        ),
        GoRoute(path: '/geofences/new', builder: (_, _) => const GeofenceEditorPage()),
        GoRoute(
          path: r'/geofences/:id(\d+)/edit',
          builder: (_, state) => GeofenceEditorPage(id: _id(state)),
        ),
        GoRoute(path: '/users', builder: (_, _) => const UsersPage()),
        GoRoute(path: '/users/new', builder: (_, _) => const UserFormPage()),
        GoRoute(
          path: r'/users/:id(\d+)/edit',
          builder: (_, state) => UserFormPage(id: _id(state)),
        ),
        GoRoute(path: '/password', builder: (_, _) => const ChangePasswordPage()),
      ],
    ),
  ],
);

int _id(GoRouterState state) => int.parse(state.pathParameters['id']!);
