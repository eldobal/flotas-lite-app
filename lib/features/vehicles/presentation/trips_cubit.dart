import '../../../core/list_cubit.dart';
import '../domain/trip.dart';
import '../domain/vehicle_repository.dart';

/// Los viajes y paradas de un vehículo en un día. Hay uno por día: al cambiar de día, lo anterior se descarta.
class TripsCubit extends ListCubit<TripEvent> {
  TripsCubit(VehicleRepository repository, int vehicleId, DateTime day)
    : super(() {
        final (:from, :to) = dayRange(day);
        return repository.trips(vehicleId, from: from, to: to);
      });
}

/// De la medianoche local de [day] hasta justo antes de la siguiente. No suma 24 horas: el día del
/// cambio de hora dura 23 o 25.
({DateTime from, DateTime to}) dayRange(DateTime day) => (
  from: DateTime(day.year, day.month, day.day),
  to: DateTime(day.year, day.month, day.day + 1).subtract(const Duration(microseconds: 1)),
);
