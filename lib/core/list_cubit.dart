import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'network/api_exception.dart';

class ListState<T> with Equatable {
  const ListState({this.items = const [], this.loading = false, this.error});

  final List<T> items;
  final bool loading;

  /// Por qué falló la última carga. Los [items] anteriores se conservan.
  final String? error;

  @override
  // La lista al final: comparar lo demás es más barato y suele bastar.
  List<Object?> get props => [loading, error, items];
}

/// Carga una lista desde la API. Cada feature lo extiende si además la modifica.
class ListCubit<T> extends Cubit<ListState<T>> {
  ListCubit(this._fetch) : super(ListState<T>(loading: true));

  final Future<List<T>> Function() _fetch;
  int _lastLoad = 0;

  Future<void> load() async {
    final id = ++_lastLoad;
    emit(ListState(items: state.items, loading: true));
    try {
      final items = await _fetch();
      if (isClosed || id != _lastLoad) return;
      emit(ListState(items: merge(items)));
    } on ApiException catch (e) {
      if (isClosed || id != _lastLoad) return;
      emit(ListState(items: state.items, error: e.message));
    }
  }

  /// Combina lo recién cargado con lo que ya había en memoria.
  List<T> merge(List<T> loaded) => loaded;

  void setItems(List<T> items) =>
      emit(ListState(items: items, loading: state.loading, error: state.error));

  /// Muestra un cambio que el servidor ya guardó. La respuesta de una carga pedida antes puede no
  /// traerlo y lo desharía en pantalla: se pide otra, que descarta la anterior.
  void setSaved(List<T> items) {
    if (isClosed) return;
    setItems(items);
    if (state.loading) unawaited(load());
  }
}
