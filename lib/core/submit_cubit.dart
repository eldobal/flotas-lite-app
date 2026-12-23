import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'network/api_exception.dart';

class SubmitState with Equatable {
  const SubmitState({this.submitting = false, this.error});

  final bool submitting;
  final ApiException? error;

  @override
  List<Object?> get props => [submitting, error];
}

/// El envío de un formulario o una acción: en curso, con error o en reposo.
class SubmitCubit extends Cubit<SubmitState> {
  SubmitCubit() : super(const SubmitState());

  /// Devuelve si [action] terminó bien. Mientras hay un envío en curso, ignora los demás.
  Future<bool> run(Future<void> Function() action) async {
    if (state.submitting) return false;
    emit(const SubmitState(submitting: true));
    try {
      await action();
      if (!isClosed) emit(const SubmitState());
      return true;
    } on ApiException catch (e) {
      if (!isClosed) emit(SubmitState(error: e));
      return false;
    }
  }

  void clearError() {
    if (state.error != null) emit(const SubmitState());
  }
}
