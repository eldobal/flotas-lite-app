import 'package:material_ui/material_ui.dart';

/// Un ícono dentro de un círculo de color, para distinguir de un vistazo de qué trata una fila o un aviso.
class IconDisc extends StatelessWidget {
  const IconDisc(
    this.icon, {
    super.key,
    required this.background,
    required this.foreground,
    this.size = 44,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: background, shape: BoxShape.circle),
    child: Icon(icon, color: foreground, size: size / 2),
  );
}
