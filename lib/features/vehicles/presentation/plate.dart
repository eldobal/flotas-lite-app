import 'package:material_ui/material_ui.dart';

/// La patente como una placa: blanca con borde negro, también en modo oscuro.
class VehiclePlate extends StatelessWidget {
  const VehiclePlate(this.plate, {super.key, this.size = 18});

  final String plate;

  /// Tamaño de la letra; el resto de la placa crece con ella.
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: size * 0.5, vertical: size * 0.16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(size * 0.32),
      border: Border.all(color: const Color(0xFF111111), width: size * 0.09),
    ),
    child: Text(
      plate,
      maxLines: 1,
      style: TextStyle(
        color: const Color(0xFF111111),
        fontSize: size,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: size * 0.03,
      ),
    ),
  );
}
