import 'package:flotas_lite_app/core/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la distancia lleva un decimal y la duración no pierde los minutos', () {
    expect([0.0, 14.1, 30.96].map(formatKm), ['0,0 km', '14,1 km', '31,0 km']);
    expect(formatDuration(const Duration(minutes: 28, seconds: 20)), '28 min');
    expect(formatDuration(const Duration(minutes: 59, seconds: 40)), '1 h');
    expect(formatDuration(const Duration(minutes: 110)), '1 h 50 min');
    expect(formatDuration(Duration.zero), '0 min');
  });

  group('formatSilence', () {
    String listado(Duration d) => formatSilence(d, offline: false);

    test('usa minutos hasta cerca de la hora, sin redondear hacia arriba', () {
      expect(listado(const Duration(minutes: 5)), 'Sin señal hace 5 min');
      expect(listado(const Duration(minutes: 59, seconds: 59)), 'Sin señal hace 59 min');
    });

    test('pasa a horas desde 1 h y hasta 23 h 59 min', () {
      expect(listado(const Duration(hours: 1)), 'Sin señal hace 1 h');
      expect(listado(const Duration(hours: 3, minutes: 10)), 'Sin señal hace 3 h');
      expect(listado(const Duration(hours: 23, minutes: 59)), 'Sin señal hace 23 h');
    });

    test('pasa a días desde 24 h, en singular y plural', () {
      expect(listado(const Duration(hours: 24)), 'Sin señal hace 1 día');
      expect(listado(const Duration(hours: 25)), 'Sin señal hace 1 día');
      expect(listado(const Duration(hours: 49)), 'Sin señal hace 2 días');
      expect(listado(const Duration(days: 3, hours: 23)), 'Sin señal hace 3 días');
    });

    test('el resumen y el texto sin conexión usan las mismas unidades', () {
      expect(
        formatSilence(const Duration(hours: 2), offline: false, since: true),
        'Sin señal desde hace 2 h',
      );
      expect(
        formatSilence(const Duration(days: 2), offline: true, since: true),
        'Sin datos desde hace 2 días',
      );
      expect(formatSilence(const Duration(hours: 5), offline: true), 'Sin datos desde hace 5 h');
    });
  });
}
