import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/live/live_client.dart';
import 'core/network/auth_interceptor.dart';
import 'core/network/dio_factory.dart';
import 'core/router.dart';
import 'core/session/session_manager.dart';
import 'core/session/token_storage.dart';
import 'features/alerts/data/alert_repository_impl.dart';
import 'features/alerts/domain/alert_repository.dart';
import 'features/auth/data/auth_repository_impl.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/geofences/data/geofence_repository_impl.dart';
import 'features/geofences/domain/geofence_repository.dart';
import 'features/users/data/user_repository_impl.dart';
import 'features/users/domain/user_repository.dart';
import 'features/vehicles/data/vehicle_repository_impl.dart';
import 'features/vehicles/domain/vehicle_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final plainDio = createDio();
  final session = SessionManager(plainDio, const TokenStorage());
  await session.restore();
  final api = createDio(adapter: plainDio.httpClientAdapter)
    ..interceptors.add(AuthInterceptor(session, plainDio));
  final live = LiveClient(session);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: live),
        RepositoryProvider<AuthRepository>(create: (_) => AuthRepositoryImpl(session, api)),
        RepositoryProvider<VehicleRepository>(create: (_) => VehicleRepositoryImpl(api, live)),
        RepositoryProvider<AlertRepository>(create: (_) => AlertRepositoryImpl(api, live)),
        RepositoryProvider<GeofenceRepository>(create: (_) => GeofenceRepositoryImpl(api, live)),
        RepositoryProvider<UserRepository>(create: (_) => UserRepositoryImpl(api)),
      ],
      child: FlotasApp(router: createRouter(session)),
    ),
  );
}
