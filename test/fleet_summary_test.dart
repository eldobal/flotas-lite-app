import 'package:flotas_lite_app/core/format.dart';
import 'package:flotas_lite_app/features/vehicles/domain/fleet_summary.dart';
import 'package:flotas_lite_app/features/vehicles/domain/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  final now = noon.add(const Duration(minutes: 10));
  final recent = vehicle(1, 'AAAA11', position: positionAt(9));
  final silent = vehicle(2, 'BBBB22', position: positionAt(0));
  String header(List<Vehicle> fleet, {bool offline = false}) =>
      formatFleet(FleetSummary.of(fleet, now), offline: offline);

  test('cuenta los que se ven en el mapa y los que están sin señal', () {
    expect(header([]), 'Sin vehículos en el mapa');
    expect(header([recent]), '1 vehículo · con señal');
    expect(header([silent]), '1 vehículo · 1 sin señal');
    expect(header([recent, silent]), '2 vehículos · 1 sin señal');
    expect(header([recent, recent]), '2 vehículos · todos con señal');
  });

  test('no cuenta desactivados ni vehículos sin posición', () {
    final off = silent.copyWith(active: false);
    final never = vehicle(3, 'CCCC33');
    expect(header([recent, off, never]), '1 vehículo · con señal');
    expect(header([off, never]), 'Sin vehículos en el mapa');
  });

  test('sin conexión dice sin datos', () {
    expect(header([recent, silent], offline: true), '2 vehículos · 1 sin datos');
    expect(header([recent], offline: true), '1 vehículo · con señal');
  });
}
