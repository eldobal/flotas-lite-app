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

  /// Lo que llegó en vivo durante una carga: la respuesta puede no traerlo.
  List<Alert> _arrivedWhileLoading = [];

  bool _mayHaveMore = false;

  /// Si la última carga trajo el máximo de pendientes: el servidor puede tener más.
  /// No se deduce de la lista, que cambia al reconocer y con las que llegan en vivo.
  bool get mayHaveMore => _mayHaveMore;

  static Future<List<Alert>> _loadAll(AlertRepository repository) async {
    final lists = await Future.wait([
      repository.list(onlyOpen: true),
      repository.list(onlyOpen: false),
    ]);
    return _byDate(lists.expand((l) => l).toList());
  }

  // Sin repetidas. Ante la misma alerta gana la reconocida, que no vuelve a estar pendiente.
  static List<Alert> _byDate(List<Alert> alerts) {
    final byId = <int, Alert>{};
    for (final a in alerts) {
      if (byId[a.id]?.isOpen ?? true) byId[a.id] = a;
    }
    return byId.values.toList()..sort((a, b) => b.id.compareTo(a.id));
  }

  @override
  Future<void> load() {
    _arrivedWhileLoading = [];
    return super.load();
  }

  @override
  List<Alert> merge(List<Alert> loaded) {
    _mayHaveMore = loaded.where((a) => a.isOpen).length >= maxOpenAlerts;
    if (_arrivedWhileLoading.isEmpty) return loaded; // Ya viene en orden de _loadAll.
    return _byDate([..._arrivedWhileLoading, ...loaded]);
  }

  Future<void> acknowledge(int id) async {
    final updated = await _repository.acknowledge(id);
    setSaved([for (final a in state.items) a.id == id ? updated : a]);
  }

  /// Las pendientes que se pueden reconocer de una vez: las [maxOpenAlerts] más recientes.
  List<int> get openIds =>
      state.items.where((a) => a.isOpen).take(maxOpenAlerts).map((a) => a.id).toList();

  /// Devuelve cuántas reconoció el servidor y vuelve a cargar, porque puede tener más pendientes.
  Future<int> acknowledgeAll(List<int> ids) async {
    final updated = {for (final a in await _repository.acknowledgeAll(ids)) a.id: a};
    if (!isClosed) {
      setItems([for (final a in state.items) updated[a.id] ?? a]);
      unawaited(load()); // Si falla, el error queda en el estado: lo reconocido no se deshace.
    }
    return updated.length;
  }

  /// Una alerta nueva, o una que alguien acaba de reconocer.
  void _onAlert(Alert alert) {
    if (state.loading) _arrivedWhileLoading.add(alert);
    final newest = state.items.firstOrNull;
    final items = [alert, ...state.items];
    // Casi siempre es la más nueva y ya queda en su lugar.
    setItems(newest == null || alert.id > newest.id ? items : _byDate(items));
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
