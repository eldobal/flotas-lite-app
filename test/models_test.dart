import 'package:dio/dio.dart';
import 'package:flotas_lite_app/core/network/api_exception.dart';
import 'package:flotas_lite_app/core/validators.dart';
import 'package:flotas_lite_app/features/alerts/data/alert_model.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert.dart';
import 'package:flotas_lite_app/features/geofences/data/geo_json.dart';
import 'package:flotas_lite_app/features/geofences/data/geofence_model.dart';
import 'package:flotas_lite_app/features/vehicles/data/trip_model.dart';
import 'package:flotas_lite_app/features/vehicles/data/vehicle_model.dart';
import 'package:flotas_lite_app/features/vehicles/domain/trip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'fakes.dart';

void main() {
  group('GeoJson', () {
    const triangle = [LatLng(-33.4, -70.6), LatLng(-33.5, -70.6), LatLng(-33.5, -70.7)];

    test('escribe [longitud, latitud] y cierra el anillo', () {
      expect(GeoJson.polygon(triangle), {
        'type': 'Polygon',
        'coordinates': [
          [
            [-70.6, -33.4],
            [-70.6, -33.5],
            [-70.7, -33.5],
            [-70.6, -33.4],
          ],
        ],
      });
    });

    test('ida y vuelta conserva el borde y los huecos', () {
      const hole = [LatLng(-33.45, -70.61), LatLng(-33.46, -70.61), LatLng(-33.46, -70.62)];
      expect(GeoJson.rings(GeoJson.polygon(triangle, [hole])), [triangle, hole]);
    });

    test('editar una geocerca envía sus huecos', () {
      final area = GeoJson.polygon(triangle, [triangle]);
      final geofence = GeofenceModel.fromJson({
        'id': 1,
        'name': 'Bodega',
        'area': area,
        'alertOnEnter': true,
        'alertOnExit': false,
        'active': true,
      });
      expect(GeofenceModel.toUpdateJson(geofence.copyWith(name: 'Patio')), {
        'name': 'Patio',
        'area': area,
        'alertOnEnter': true,
        'alertOnExit': false,
        'active': true,
      });
    });
  });

  test('un vehículo puede no tener posición, velocidad ni rumbo', () {
    final json = <String, dynamic>{
      'id': 1,
      'plate': 'ABCD12',
      'name': 'Camión',
      'speedLimitKmh': 80, // Jackson puede enviar un entero.
      'active': true,
      'lastPosition': null,
    };
    expect(VehicleModel.fromJson(json).lastPosition, isNull);

    json['lastPosition'] = {
      'lat': -33.4,
      'lng': -70.6,
      'speedKmh': null,
      'heading': null,
      'recordedAt': '2026-12-23T12:00:00Z',
    };
    final vehicle = VehicleModel.fromJson(json);
    expect(vehicle.lastPosition!.point, const LatLng(-33.4, -70.6));
    expect(vehicle.isSpeeding, isFalse);
  });

  test('un vehículo queda sin señal pasados los 5 minutos, salvo que esté desactivado', () {
    final v = vehicle(1, 'AAAA11', position: positionAt(0));
    DateTime after(int seconds) => noon.add(Duration(seconds: seconds));

    expect(v.silenceAt(after(299)), isNull);
    expect(v.silenceAt(after(300)), isNull);
    expect(v.silenceAt(after(301)), const Duration(seconds: 301));
    expect(v.copyWith(active: false).silenceAt(after(3600)), isNull);
    expect(vehicle(2, 'BBBB22').silenceAt(after(3600)), isNull);
  });

  test('el límite de velocidad va de más de 0 a 400', () {
    for (final bad in [null, '', '0', '-5', 'abc']) {
      expect(validateSpeedLimit(bad), 'Escribe un número mayor que 0', reason: '$bad');
    }
    for (final good in ['0,1', '80,5', '400']) {
      expect(validateSpeedLimit(good), isNull, reason: good);
    }
    expect(validateSpeedLimit('400,5'), 'Máximo 400 km/h');
  });

  test('reconoce la alerta sin señal, y un tipo desconocido no rompe la lista', () {
    Alert parse(String type) => AlertModel.fromJson({
      'id': 1,
      'type': type,
      'vehicleId': 1,
      'message': 'Aviso',
      'createdAt': '2026-12-23T12:00:00Z',
      'acknowledgedAt': null,
    });
    expect(parse('NO_SIGNAL').type, AlertType.noSignal);
    final alert = parse('BATTERY_LOW');
    expect((alert.type, alert.isOpen), (AlertType.unknown, true));
  });

  test('una clave nueva lleva 12 caracteres y no pasa de 72 bytes', () {
    for (final short in [null, '', 'a' * 11, '  ${'a' * 11}  ']) {
      expect(validateNewPassword(short), 'Usa al menos 12 caracteres', reason: '$short');
    }
    for (final good in ['a' * 12, 'a' * 72, 'ñ' * 36]) {
      expect(validateNewPassword(good), isNull, reason: good);
    }
    for (final long in ['a' * 73, 'ñ' * 37]) {
      expect(validateNewPassword(long), contains('larga'), reason: long);
    }
  });

  test('una alerta trae la hora del hecho; de un servidor anterior, la de llegada', () {
    Alert parse(Map<String, Object?> time) => AlertModel.fromJson({
      'id': 1,
      'type': 'OVERSPEED',
      'vehicleId': 1,
      'message': 'Aviso',
      'createdAt': '2026-12-23T14:00:00Z',
      'acknowledgedAt': null,
      ...time,
    });
    expect(
      parse({'occurredAt': '2026-12-23T10:00:00Z'}).occurredAt,
      DateTime.utc(2026, 12, 23, 10),
    );
    expect(parse({}).occurredAt, DateTime.utc(2026, 12, 23, 14));
    expect(parse({'occurredAt': '2026-12-23T13:55:00Z'}).arrivedLate, isTrue);
    expect(parse({'occurredAt': '2026-12-23T13:55:01Z'}).arrivedLate, isFalse);
  });

  group('ApiException', () {
    ApiException from(int? status, Object? body) {
      final options = RequestOptions();
      return ApiException.fromDio(
        DioException(
          requestOptions: options,
          response: status == null
              ? null
              : Response(requestOptions: options, statusCode: status, data: body),
        ),
      );
    }

    test('usa el detalle del servidor y los errores por campo', () {
      expect(from(409, {'detail': 'Ya existe'}).message, 'Ya existe');
      expect(
        from(400, {
          'detail': 'Invalid request content.',
          'errors': {'plate': 'inválida'},
        }).fieldErrors,
        {'plate': 'inválida'},
      );
    });

    test('no muestra detalles técnicos de un 5xx ni falla sin respuesta', () {
      expect(from(500, {'detail': 'NullPointerException'}).message, isNot(contains('Null')));
      expect(from(null, null).message, contains('conectar'));
      expect(from(502, '<html>').status, 502);
    });
  });

  test('los decimales aceptan coma y rechazan lo que no es un número', () {
    expect(parseDecimal('80,5'), 80.5);
    expect(parseDecimal('80.5'), 80.5);
    expect(parseDecimal('Infinity'), isNull);
    expect(parseDecimal(''), isNull);
  });

  test('los viajes y las paradas se juntan en el orden en que ocurrieron', () {
    Map<String, dynamic> trip(String start, String end) => {
      'start': start,
      'end': end,
      'distanceKm': 14.1,
      'maxSpeedKmh': 58.0,
    };
    final events = TripModel.listFromJson({
      'distanceKm': 28.2,
      'trips': [
        trip('2026-12-23T11:10:00Z', '2026-12-23T11:52:00Z'),
        trip('2026-12-23T12:20:00Z', '2026-12-23T13:05:00Z'),
      ],
      'stops': [
        {
          'start': '2026-12-23T11:52:00Z',
          'end': '2026-12-23T12:20:00Z',
          'lat': -33.4,
          'lng': -70.6,
        },
      ],
    });
    expect(events.map((e) => e.runtimeType), [Trip, Stop, Trip]);
    expect(events[1].end, DateTime.utc(2026, 12, 23, 12, 20));
    expect((events[0] as Trip).distanceKm, 14.1);
    expect(
      TripModel.listFromJson({'distanceKm': 0, 'trips': <dynamic>[], 'stops': <dynamic>[]}),
      isEmpty,
    );
  });
}
