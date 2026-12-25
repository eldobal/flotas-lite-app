import '../../../core/list_cubit.dart';
import '../domain/trip.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_repository.dart';

/// El recorrido de un viaje, de lo más reciente a lo más antiguo. No sigue las posiciones en vivo.
class RouteCubit extends ListCubit<VehiclePosition> {
  RouteCubit(VehicleRepository repository, int vehicleId, this.trip)
    : super(() => repository.route(vehicleId, from: trip.start, to: trip.end));

  final Trip trip;

  /// Desde cuándo hay recorrido, si falta el comienzo. El viaje empieza justo en una posición, así
  /// que si la primera es posterior es porque hay más de las que se cargan o porque ya se borraron.
  DateTime? get partialSince {
    final first = state.items.lastOrNull?.recordedAt;
    return first != null && first.isAfter(trip.start) ? first : null;
  }
}

/// El índice al que se llega desde [index] al adelantar o retroceder 1 minuto, o el del extremo si no
/// queda tanto. [positions] va de la más antigua a la más reciente.
int stepMinute(List<VehiclePosition> positions, int index, {required bool forward}) {
  const minute = Duration(minutes: 1);
  final from = positions[index].recordedAt;
  if (forward) {
    final target = from.add(minute);
    final next = positions.indexWhere((p) => !p.recordedAt.isBefore(target), index);
    return next < 0 ? positions.length - 1 : next;
  }
  final target = from.subtract(minute);
  final previous = positions.lastIndexWhere((p) => !p.recordedAt.isAfter(target), index);
  return previous < 0 ? 0 : previous;
}
