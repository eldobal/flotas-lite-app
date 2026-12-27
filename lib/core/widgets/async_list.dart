import 'package:material_ui/material_ui.dart';

import '../list_cubit.dart';
import 'icon_disc.dart';

/// Una lista de tarjetas con sus estados: cargando, vacía, con error (y reintento) o con datos.
class AsyncList<T extends Object> extends StatefulWidget {
  const AsyncList({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.emptyIcon,
    required this.emptyText,
    this.idOf,
    required this.itemBuilder,
  });

  final ListState<T> state;
  final Future<void> Function() onRefresh;
  final IconData emptyIcon;
  final String emptyText;

  /// El valor de la ValueKey de cada fila, si pueden cambiar de lugar con la lista a la vista.
  final Object Function(T)? idOf;

  /// La fila solo puede depender del elemento: se reutiliza mientras el elemento sea el mismo.
  final Widget Function(BuildContext, T) itemBuilder;

  @override
  State<AsyncList<T>> createState() => _AsyncListState();
}

class _AsyncListState<T extends Object> extends State<AsyncList<T>> {
  /// Las filas ya hechas: cuando cambia un elemento de la lista, las demás no se rehacen.
  final _rows = Expando<Widget>();

  @override
  Widget build(BuildContext context) {
    final AsyncList(:state, :onRefresh, :emptyIcon, :emptyText, :idOf, :itemBuilder) = widget;
    final items = state.items;
    if (items.isEmpty) {
      return AsyncEmpty(state: state, onRefresh: onRefresh, icon: emptyIcon, text: emptyText);
    }
    return Column(
      children: [
        if (state.error case final error?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: ErrorBar(message: error, onRetry: onRefresh),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              // Deja espacio para que el botón flotante no tape la última fila.
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
              itemCount: items.length,
              // Sin esto, al llegar un elemento arriba se rehacen todas y pierden su envío en curso.
              findItemIndexCallback: idOf == null
                  ? null
                  : (key) {
                      final id = (key as ValueKey).value;
                      final index = items.indexWhere((item) => idOf(item) == id);
                      return index < 0 ? null : index;
                    },
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _rows[items[i]] ??= itemBuilder(context, items[i]),
            ),
          ),
        ),
      ],
    );
  }
}

/// Lo que se muestra mientras no hay datos: cargando, el error con su reintento o que no hay nada.
class AsyncEmpty extends StatelessWidget {
  const AsyncEmpty({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.icon,
    required this.text,
  });

  final ListState<Object?> state;
  final Future<void> Function() onRefresh;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (state.loading) {
      return const Center(child: CircularProgressIndicator(semanticsLabel: 'Cargando'));
    }
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final failed = state.error != null;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 20,
          children: [
            IconDisc(
              failed ? Icons.cloud_off : icon,
              size: 88,
              background: failed ? colors.errorContainer : colors.primaryContainer,
              foreground: failed ? colors.onErrorContainer : colors.onPrimaryContainer,
            ),
            Text(
              state.error ?? text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            OutlinedButton(onPressed: onRefresh, child: Text(failed ? 'Reintentar' : 'Actualizar')),
          ],
        ),
      ),
    );
  }
}

class ErrorBar extends StatelessWidget {
  const ErrorBar({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(message, style: TextStyle(color: colors.onErrorContainer)),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: colors.onErrorContainer),
              onPressed: onRetry,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
