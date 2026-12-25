import 'package:material_ui/material_ui.dart';

/// Un plano de calles con una ruta que se dibuja una vez, al abrir. Es decorativo.
class RouteArt extends StatelessWidget {
  const RouteArt({super.key, required this.child});

  static const background = Color(0xFF00513A);

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 1400),
    curve: Curves.easeInOutCubic,
    builder: (_, progress, child) => CustomPaint(painter: _RoutePainter(progress), child: child),
    child: child,
  );
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.progress);

  final double progress;

  // En fracciones del ancho y el alto, para que se adapte a cualquier pantalla.
  static const _streets = [
    [Offset(-0.1, 0.30), Offset(1.1, 0.46)],
    [Offset(-0.1, 0.56), Offset(1.1, 0.70)],
    [Offset(-0.1, 0.84), Offset(1.1, 0.94)],
    [Offset(0.12, -0.1), Offset(0.26, 1.1)],
    [Offset(0.46, -0.1), Offset(0.54, 1.1)],
    [Offset(0.84, -0.1), Offset(0.76, 1.1)],
  ];
  static const _route = [
    Offset(0.25, 1.1),
    Offset(0.215, 0.597),
    Offset(0.51, 0.631),
    Offset(0.497, 0.38),
    Offset(0.81, 0.421),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    Offset at(Offset p) => Offset(p.dx * size.width, p.dy * size.height);

    final street = Paint()
      ..color = const Color(0xFF0A6349)
      ..strokeWidth = 14;
    for (final [from, to] in _streets) {
      canvas.drawLine(at(from), at(to), street);
    }

    final path = Path()..moveTo(at(_route.first).dx, at(_route.first).dy);
    for (final p in _route.skip(1)) {
      path.lineTo(at(p).dx, at(p).dy);
    }
    final metric = path.computeMetrics().first;
    final reached = metric.length * progress;
    canvas.drawPath(
      metric.extractPath(0, reached),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.round,
    );

    final head = metric.getTangentForOffset(reached)?.position;
    if (head == null) return;
    canvas
      ..drawCircle(head, 26, Paint()..color = const Color(0x33FFFFFF))
      ..drawCircle(head, 15, Paint()..color = Colors.white)
      ..drawCircle(head, 7, Paint()..color = const Color(0xFF00704A));
  }

  @override
  bool shouldRepaint(_RoutePainter old) => old.progress != progress;
}
