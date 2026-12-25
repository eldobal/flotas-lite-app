import 'vehicle.dart';

/// Cuántos vehículos se ven en el mapa y cuántos de ellos están sin señal.
class FleetSummary {
  const FleetSummary._(this.onMap, this.silent);

  factory FleetSummary.of(Iterable<Vehicle> fleet, DateTime now) {
    final shown = fleet.where((v) => v.isOnMap);
    return FleetSummary._(shown.length, shown.where((v) => v.silenceAt(now) != null).length);
  }

  final int onMap;
  final int silent;
}
