import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/live/live_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/geofence.dart';
import '../domain/geofence_repository.dart';
import 'geo_json.dart';
import 'geofence_model.dart';

class GeofenceRepositoryImpl implements GeofenceRepository {
  const GeofenceRepositoryImpl(this._dio, this._live);

  static const _path = '/api/geofences';

  final Dio _dio;
  final LiveClient _live;

  @override
  Future<List<Geofence>> list() => apiCall(() async {
    final response = await _dio.get<List<dynamic>>(_path);
    return [for (final g in response.data!) GeofenceModel.fromJson(g as Map<String, dynamic>)];
  });

  @override
  Future<Geofence> create({
    required String name,
    required List<LatLng> boundary,
    required bool alertOnEnter,
    required bool alertOnExit,
  }) => apiCall(() async {
    final response = await _dio.post<Map<String, dynamic>>(
      _path,
      data: {
        'name': name,
        'area': GeoJson.polygon(boundary),
        'alertOnEnter': alertOnEnter,
        'alertOnExit': alertOnExit,
      },
    );
    return GeofenceModel.fromJson(response.data!);
  });

  @override
  Future<Geofence> update(Geofence geofence) => apiCall(() async {
    final response = await _dio.put<Map<String, dynamic>>(
      '$_path/${geofence.id}',
      data: GeofenceModel.toUpdateJson(geofence),
    );
    return GeofenceModel.fromJson(response.data!);
  });

  @override
  Future<void> deactivate(int id) => apiCall(() => _dio.delete<void>('$_path/$id'));

  @override
  Stream<void> get onReconnected => _live.onConnected;
}
