import 'package:material_ui/material_ui.dart';

import '../list_cubit.dart';

/// Una lista con sus estados: cargando, vacía, con error (y reintento) o con datos.
class AsyncList<T> extends StatelessWidget {
  const AsyncList({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.emptyText,
    required this.itemBuilder,
  });

  final ListState<T> state;
  final Future<void> Function() onRefresh;
  final String emptyText;
  final Widget Function(BuildContext, T) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final items = state.items;
    if (items.isEmpty && state.loading) {
      return const Center(child: CircularProgressIndicator(semanticsLabel: 'Cargando'));
    }
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Text(state.error ?? emptyText, textAlign: TextAlign.center),
              OutlinedButton(
                onPressed: onRefresh,
                child: Text(state.error == null ? 'Actualizar' : 'Reintentar'),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        if (state.error case final error?) ErrorBar(message: error, onRetry: onRefresh),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              // Deja espacio para que el botón flotante no tape la última fila.
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) => itemBuilder(context, items[i]),
            ),
          ),
        ),
      ],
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
    return Material(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(message, style: TextStyle(color: colors.onErrorContainer)),
            ),
            TextButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}
