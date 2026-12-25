import 'package:dio/dio.dart';

import '../../../core/live/live_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/trip.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_repository.dart';
import 'trip_model.dart';
import 'vehicle_model.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  const VehicleRepositoryImpl(this._dio, this._live);

  static const _path = '/api/vehicles';

  // shortcut: 5.000 posiciones por recorrido; para dibujar viajes más largos, que la API los simplifique.
  static const _routePages = 10;

  final Dio _dio;
  final LiveClient _live;

  @override
  Future<List<Vehicle>> list() => apiCall(() async {
    final response = await _dio.get<List<dynamic>>(_path);
    return [for (final v in response.data!) VehicleModel.fromJson(v as Map<String, dynamic>)];
  });

  @override
  Future<VehicleWithKey> create({
    required String plate,
    required String name,
    required double speedLimitKmh,
  }) => apiCall(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      _path,
      data: {'plate': plate, 'name': name, 'speedLimitKmh': speedLimitKmh},
    );
    return VehicleModel.withKeyFromJson(response.data!);
  });

  @override
  Future<Vehicle> update(Vehicle vehicle) => apiCall(() async {
    final response = await _dio.put<Map<String, dynamic>>(
      '$_path/${vehicle.id}',
      data: VehicleModel.toUpdateJson(vehicle),
    );
    return VehicleModel.fromJson(response.data!);
  });

  @override
  Future<void> deactivate(int id) => apiCall(() => _dio.delete<void>('$_path/$id'));

  @override
  Future<VehicleWithKey> regenerateKey(int id) => apiCall(() async {
    final response = await _dio.post<Map<String, dynamic>>('$_path/$id/device-key');
    return VehicleModel.withKeyFromJson(response.data!);
  });

  @override
  Future<List<VehiclePosition>> history(int id) => apiCall(() async {
    final response = await _dio.get<List<dynamic>>(
      '$_path/$id/positions',
      queryParameters: {'limit': historyLimit},
    );
    return [
      for (final p in response.data!) VehicleModel.positionFromJson(p as Map<String, dynamic>),
    ];
  });

  @override
  Future<List<TripEvent>> trips(int id, {required DateTime from, required DateTime to}) =>
      apiCall(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '$_path/$id/trips',
          queryParameters: {'from': _instant(from), 'to': _instant(to)},
        );
        return TripModel.listFromJson(response.data!);
      });

  @override
  Future<List<VehiclePosition>> route(int id, {required DateTime from, required DateTime to}) =>
      apiCall(() async {
        final points = <VehiclePosition>[];
        var cursor = <String, dynamic>{};
        for (var page = 0; page < _routePages; page++) {
          final response = await _dio.get<List<dynamic>>(
            '$_path/$id/positions',
            queryParameters: {
              'from': _instant(from),
              'to': _instant(to),
              'limit': historyLimit,
              ...cursor,
            },
          );
          final items = response.data!.cast<Map<String, dynamic>>();
          points.addAll(items.map(VehicleModel.positionFromJson));
          if (items.length < historyLimit) break;
          // Se reenvían tal como llegaron: la hora puede traer más precisión que DateTime.
          cursor = {'before': items.last['recordedAt'], 'beforeId': items.last['id']};
        }
        return points;
      });

  /// En UTC, con la Z: sin zona, la API no lo acepta.
  static String _instant(DateTime time) => time.toUtc().toIso8601String();

  @override
  Stream<LivePosition> get livePositions => _live.positions.map(VehicleModel.liveFromJson);

  @override
  Stream<void> get onReconnected => _live.onConnected;
}
