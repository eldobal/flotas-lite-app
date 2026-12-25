import 'package:dio/dio.dart';

import '../../../core/live/live_client.dart';
import '../../../core/network/api_exception.dart';
import '../domain/alert.dart';
import '../domain/alert_repository.dart';
import 'alert_model.dart';

class AlertRepositoryImpl implements AlertRepository {
  const AlertRepositoryImpl(this._dio, this._live);

  static const _path = '/api/alerts';

  final Dio _dio;
  final LiveClient _live;

  @override
  Future<List<Alert>> list({required bool onlyOpen}) => apiCall(() async {
    final response = await _dio.get<List<dynamic>>(
      _path,
      // shortcut: la API no pagina y tiene un máximo. Con más alertas pendientes, agregar paginación al backend.
      queryParameters: {'open': onlyOpen, 'limit': onlyOpen ? maxOpenAlerts : 100},
    );
    return [for (final a in response.data!) AlertModel.fromJson(a as Map<String, dynamic>)];
  });

  @override
  Future<Alert> acknowledge(int id) => apiCall(() async {
    final response = await _dio.post<Map<String, dynamic>>('$_path/$id/acknowledge');
    return AlertModel.fromJson(response.data!);
  });

  @override
  Future<List<Alert>> acknowledgeAll(List<int> ids) => apiCall(() async {
    final response = await _dio.post<List<dynamic>>('$_path/acknowledge', data: {'ids': ids});
    return [for (final a in response.data!) AlertModel.fromJson(a as Map<String, dynamic>)];
  });

  @override
  Stream<Alert> get liveAlerts => _live.alerts.map(AlertModel.fromJson);

  @override
  Stream<void> get onReconnected => _live.onConnected;
}
