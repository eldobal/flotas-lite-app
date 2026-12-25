import 'alert.dart';

/// Cuántas pendientes entrega o reconoce el servidor de una vez, como máximo.
const maxOpenAlerts = 500;

abstract interface class AlertRepository {
  /// De la más reciente a la más antigua. Con [onlyOpen], solo las que nadie ha reconocido,
  /// hasta [maxOpenAlerts].
  Future<List<Alert>> list({required bool onlyOpen});
  Future<Alert> acknowledge(int id);

  /// Reconoce hasta [maxOpenAlerts] a la vez y devuelve las reconocidas, sin un orden garantizado.
  Future<List<Alert>> acknowledgeAll(List<int> ids);

  Stream<Alert> get liveAlerts;

  /// Avisa al recuperar el tiempo real: pudo haber alertas que no llegaron.
  Stream<void> get onReconnected;
}
