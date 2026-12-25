import 'package:material_ui/material_ui.dart';

import '../domain/vehicle.dart';

/// Cuánto del límite de velocidad ocupa el vehículo: llena y roja si lo supera.
/// Es un apoyo visual; el lector de pantalla ya lee la velocidad en texto.
class SpeedBar extends StatelessWidget {
  const SpeedBar({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ratio = (vehicle.lastPosition?.speedKmh ?? 0) / vehicle.speedLimitKmh;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: ratio.clamp(0, 1).toDouble()),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        builder: (_, value, _) => LinearProgressIndicator(
          value: value,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
          color: vehicle.isSpeeding ? colors.error : colors.primary,
          backgroundColor: colors.surfaceContainerHighest,
        ),
      ),
    );
  }
}
