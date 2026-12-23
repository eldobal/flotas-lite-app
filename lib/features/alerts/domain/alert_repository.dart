import 'alert.dart';

abstract interface class AlertRepository {
  /// De la más reciente a la más antigua. Con [onlyOpen], solo las que nadie ha reconocido.
  Future<List<Alert>> list({required bool onlyOpen});
  Future<Alert> acknowledge(int id);

  Stream<Alert> get liveAlerts;

  /// Avisa al recuperar el tiempo real: pudo haber alertas que no llegaron.
  Stream<void> get onReconnected;
}
