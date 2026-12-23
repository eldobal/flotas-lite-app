import 'dart:async';

import '../../../core/list_cubit.dart';
import '../domain/alert.dart';
import '../domain/alert_repository.dart';

/// Todas las pendientes más las últimas reconocidas, en una sola lista de la más reciente a la más antigua.
class AlertsCubit extends ListCubit<Alert> {
  AlertsCubit(this._repository) : super(() => _loadAll(_repository)) {
    _subscriptions = [
      _repository.liveAlerts.listen(_onAlert),
      _repository.onReconnected.listen((_) => load()),
    ];
  }

  final AlertRepository _repository;
  late final List<StreamSubscription<void>> _subscriptions;

  /// Las que llegaron en vivo durante una carga: la respuesta puede no traerlas.
  List<Alert> _arrivedWhileLoading = [];

  static Future<List<Alert>> _loadAll(AlertRepository repository) async {
    final lists = await Future.wait([
      repository.list(onlyOpen: true),
      repository.list(onlyOpen: false),
    ]);
    return _byDate(lists.expand((l) => l).toList());
  }

  // Sin repetidas. Ante la misma alerta gana la última de [alerts].
  static List<Alert> _byDate(List<Alert> alerts) =>
      {for (final a in alerts) a.id: a}.values.toList()..sort((a, b) => b.id.compareTo(a.id));

  @override
  Future<void> load() {
    _arrivedWhileLoading = [];
    return super.load();
  }

  @override
  List<Alert> merge(List<Alert> loaded) => _byDate([..._arrivedWhileLoading, ...loaded]);

  Future<void> acknowledge(int id) async {
    final updated = await _repository.acknowledge(id);
    if (!isClosed) setItems([for (final a in state.items) a.id == id ? updated : a]);
  }

  void _onAlert(Alert alert) {
    if (state.loading) _arrivedWhileLoading.add(alert);
    setItems(_byDate([alert, ...state.items]));
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
