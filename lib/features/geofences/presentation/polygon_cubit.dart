import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

/// Los vértices del polígono que se está dibujando.
class PolygonCubit extends Cubit<List<LatLng>> {
  PolygonCubit(super.initial) : _initial = initial;

  final List<LatLng> _initial;

  /// Si hay algo que perder al salir.
  bool get changed => !listEquals(state, _initial);

  void add(LatLng point) => emit([...state, point]);
  void undo() => emit(state.sublist(0, state.length - 1));
  void removeAt(int index) => emit([...state]..removeAt(index));
  void clear() => emit(const []);
}
