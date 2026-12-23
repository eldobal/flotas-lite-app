import 'package:dio/dio.dart';

import '../../../core/live/live_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_repository.dart';
import 'vehicle_model.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  const VehicleRepositoryImpl(this._dio, this._live);

  static const _path = '/api/vehicles';

  /// El máximo que acepta la API.
  static const _historyLimit = 500;

  final Dio _dio;
  final LiveClient _live;

  @override
  Future<List<Vehicle>> list() => apiCall(() async {
    final response = await _dio.get<List<dynamic>>(_path);
    return [for (final v in response.data!) VehicleModel.fromJson(v as Map<String, dynamic>)];
  });

  @override
  Future<CreatedVehicle> create({
    required String plate,
    required String name,
    required double speedLimitKmh,
  }) => apiCall(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      _path,
      data: {'plate': plate, 'name': name, 'speedLimitKmh': speedLimitKmh},
    );
    final json = response.data!;
    return (
      vehicle: VehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>),
      deviceKey: json['deviceKey'] as String,
    );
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
  Future<List<VehiclePosition>> history(int id) => apiCall(() async {
    final response = await _dio.get<List<dynamic>>(
      '$_path/$id/positions',
      queryParameters: {'limit': _historyLimit},
    );
    return [
      for (final p in response.data!) VehicleModel.positionFromJson(p as Map<String, dynamic>),
    ];
  });

  @override
  Stream<LivePosition> get livePositions => _live.positions.map(VehicleModel.liveFromJson);

  @override
  Stream<void> get onReconnected => _live.onConnected;
}
