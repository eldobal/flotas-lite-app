import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/widgets/async_list.dart';
import '../../../core/widgets/icon_disc.dart';
import '../domain/trip.dart';
import '../domain/vehicle_repository.dart';
import 'fleet_cubit.dart';
import 'trips_cubit.dart';

/// El servidor borra las posiciones de más de 30 días: hoy y los 29 anteriores.
const _daysBack = 29;

/// Los viajes y paradas de un vehículo, un día a la vez.
class TripsPage extends StatefulWidget {
  const TripsPage({super.key, required this.id});

  final int id;

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  late DateTime _day = _today;

  DateTime get _today {
    final now = context.read<FleetCubit>().clock.value.now.toLocal();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext context) {
    final plate = context.select<FleetCubit, String?>(
      (c) => c.state.items.where((v) => v.id == widget.id).firstOrNull?.plate,
    );
    return Scaffold(
      appBar: AppBar(title: Text(plate == null ? 'Viajes' : 'Viajes de $plate')),
      body: Column(
        children: [
          // Con la pantalla abierta puede empezar otro día.
          ValueListenableBuilder(
            valueListenable: context.read<FleetCubit>().clock,
            builder: (_, _, _) => _DaySelector(
              day: _day,
              today: _today,
              onChanged: (day) => setState(() => _day = day),
            ),
          ),
          Expanded(
            child: BlocProvider(
              // Un cubit por día: nunca se ven los viajes de un día bajo la fecha de otro.
              key: ValueKey(_day),
              create: (c) => TripsCubit(c.read<VehicleRepository>(), widget.id, _day)..load(),
              child: _DayTrips(id: widget.id),
            ),
          ),
        ],
      ),
    );
  }
}

class _DaySelector extends StatelessWidget {
  const _DaySelector({required this.day, required this.today, required this.onChanged});

  final DateTime day;
  final DateTime today;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    // Con el calendario y no con horas: hay días de 23 y de 25.
    DateTime plus(DateTime date, int days) => DateTime(date.year, date.month, date.day + days);
    final first = plus(today, -_daysBack);
    final label = switch (day) {
      _ when day == today => 'Hoy',
      _ when day == plus(today, -1) => 'Ayer',
      _ => MaterialLocalizations.of(context).formatMediumDate(day),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Día anterior',
            icon: const Icon(Icons.chevron_left),
            onPressed: day.isAfter(first) ? () => onChanged(plus(day, -1)) : null,
          ),
          Expanded(
            child: TextButton.icon(
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(label),
              onPressed: () async {
                final chosen = await showDatePicker(
                  context: context,
                  initialDate: day,
                  firstDate: first,
                  lastDate: today,
                  confirmText: 'Aceptar', // El texto en español de Material viene en mayúsculas.
                );
                if (chosen != null && context.mounted) onChanged(chosen);
              },
            ),
          ),
          IconButton(
            tooltip: 'Día siguiente',
            icon: const Icon(Icons.chevron_right),
            onPressed: day.isBefore(today) ? () => onChanged(plus(day, 1)) : null,
          ),
        ],
      ),
    );
  }
}

class _DayTrips extends StatelessWidget {
  const _DayTrips({required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TripsCubit>();
    final trips = cubit.state.items.whereType<Trip>();
    final km = trips.fold(0.0, (sum, t) => sum + t.distanceKm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cubit.state.items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text(
              '${formatKm(km)} · ${trips.length == 1 ? '1 viaje' : '${trips.length} viajes'}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        Expanded(
          child: AsyncList<TripEvent>(
            state: cubit.state,
            onRefresh: cubit.load,
            emptyIcon: Icons.route,
            emptyText: 'Sin viajes ni paradas este día.',
            itemBuilder: (_, event) => _EventTile(id: id, event: event),
          ),
        ),
      ],
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({required this.id, required this.event});

  final int id;
  final TripEvent event;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, background, foreground, detail) = switch (event) {
      final Trip trip => (
        Icons.route,
        colors.primaryContainer,
        colors.onPrimaryContainer,
        formatTrip(trip),
      ),
      Stop(:final start, :final end) => (
        Icons.local_parking,
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
        'Parada de ${formatDuration(end.difference(start))}',
      ),
    };
    return Card(
      child: ListTile(
        leading: IconDisc(icon, background: background, foreground: foreground),
        title: Text(formatTimeRange(context, event.start, event.end)),
        subtitle: Text(detail),
        // Una parada no tiene recorrido.
        trailing: event is Trip ? const Icon(Icons.chevron_right) : null,
        onTap: event is Trip ? () => context.push('/vehicles/$id/trips/route', extra: event) : null,
      ),
    );
  }
}

/// "14,1 km · máx. 58 km/h".
String formatTrip(Trip trip) =>
    '${formatKm(trip.distanceKm)} · máx. ${formatSpeed(trip.maxSpeedKmh)}';
