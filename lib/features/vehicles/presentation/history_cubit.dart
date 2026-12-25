import 'dart:async';

import '../../../core/list_cubit.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_repository.dart';

/// El recorrido de un vehículo, de lo más reciente a lo más antiguo. Avanza con las posiciones en vivo
/// y conserva las últimas [historyLimit].
class HistoryCubit extends ListCubit<VehiclePosition> {
  HistoryCubit(VehicleRepository repository, int vehicleId)
    : super(() => repository.history(vehicleId)) {
    _subscriptions = [
      repository.livePositions.where((l) => l.vehicleId == vehicleId).listen(_onPosition),
      repository.onReconnected.listen((_) => load()),
    ];
  }

  late final List<StreamSubscription<void>> _subscriptions;

  /// Las que llegan antes de terminar la primera carga, o durante otra, esperan aquí.
  final List<VehiclePosition> _pending = [];
  bool _loaded = false;

  @override
  List<VehiclePosition> merge(List<VehiclePosition> loaded) {
    final newest = loaded.firstOrNull?.recordedAt;
    final newer = _pending.where((p) => newest == null || p.recordedAt.isAfter(newest)).toList();
    _pending.clear();
    _loaded = true;
    return _latest([...newer.reversed, ...loaded]);
  }

  static List<VehiclePosition> _latest(List<VehiclePosition> positions) =>
      positions.take(historyLimit).toList();

  void _onPosition(LivePosition live) {
    if (state.loading || !_loaded) _pending.add(live.position);
    final newest = state.items.firstOrNull?.recordedAt;
    if (_loaded && (newest == null || live.position.recordedAt.isAfter(newest))) {
      setItems(_latest([live.position, ...state.items]));
    }
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
