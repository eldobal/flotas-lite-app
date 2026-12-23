import 'package:dio/dio.dart';
import 'package:flotas_lite_app/core/network/api_exception.dart';
import 'package:flotas_lite_app/core/validators.dart';
import 'package:flotas_lite_app/features/alerts/data/alert_model.dart';
import 'package:flotas_lite_app/features/alerts/domain/alert.dart';
import 'package:flotas_lite_app/features/geofences/data/geo_json.dart';
import 'package:flotas_lite_app/features/geofences/data/geofence_model.dart';
import 'package:flotas_lite_app/features/vehicles/data/vehicle_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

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

  test('un tipo de alerta desconocido no rompe la lista', () {
    final alert = AlertModel.fromJson({
      'id': 1,
      'type': 'BATTERY_LOW',
      'vehicleId': 1,
      'message': 'Batería baja',
      'createdAt': '2026-12-23T12:00:00Z',
      'acknowledgedAt': null,
    });
    expect((alert.type, alert.isOpen), (AlertType.unknown, true));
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
}
