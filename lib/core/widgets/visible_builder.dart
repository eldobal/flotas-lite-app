import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Como BlocBuilder, pero no trabaja mientras su pantalla está en otra pestaña o tapada por otra
/// página: siguen montadas y se rehacían con cada posición en vivo. Al volver a verse, se pone al día.
class VisibleBuilder<C extends StateStreamable<S>, S> extends StatefulWidget {
  const VisibleBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, S state) builder;

  @override
  State<VisibleBuilder<C, S>> createState() => _VisibleBuilderState<C, S>();
}

class _VisibleBuilderState<C extends StateStreamable<S>, S> extends State<VisibleBuilder<C, S>> {
  /// Lo último que se mostró: al volver sin cambios no se rehace.
  ({S state, Widget child})? _shown;

  @override
  void didUpdateWidget(VisibleBuilder<C, S> old) {
    super.didUpdateWidget(old);
    _shown = null;
  }

  @override
  Widget build(BuildContext context) {
    final visible = TickerMode.valuesOf(context).enabled;
    return BlocBuilder<C, S>(
      buildWhen: (_, _) => visible,
      builder: (context, _) {
        // El estado de ahora: el que guarda BlocBuilder es el de cuando se dejó de ver.
        final state = context.read<C>().state;
        final shown = _shown;
        if (shown != null && identical(shown.state, state)) return shown.child;
        // En un Builder: así un cambio de tema o de acceso lo rehace aunque el estado sea el mismo.
        final child = Builder(builder: (context) => widget.builder(context, state));
        _shown = (state: state, child: child);
        return child;
      },
    );
  }
}
