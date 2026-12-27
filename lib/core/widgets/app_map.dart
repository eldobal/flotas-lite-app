import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// Colores de lo que se dibuja sobre el mapa. No salen del tema porque el mapa es claro también en modo oscuro.
abstract final class MapColors {
  static const route = Color(0xFF00704A);
  static const danger = Color(0xFFC62828);
  static const zone = Color(0xFF6A1B9A);
  static const noSignal = Color(0xFF616161);
}

/// Aclara y apaga los colores de OpenStreetMap para que resalte lo que se dibuja encima.
/// Calles y nombres quedan al 85 % del filtro original y 15 % hacia blanco: un poco menos de contraste.
const _soften = ColorFilter.matrix([
  0.4378, 0.2584, 0.0264, 0, 79, //
  0.0765, 0.6197, 0.0264, 0, 79, //
  0.0765, 0.2584, 0.3876, 0, 79, //
  0, 0, 0, 1, 0,
]);

/// Los movimientos que hace una mano. La inercia que queda después no cuenta: el arrastre ya avisó.
const _handMoves = {
  MapEventSource.onDrag,
  MapEventSource.onMultiFinger,
  MapEventSource.doubleTapHold,
  MapEventSource.doubleTapZoomAnimationController,
  MapEventSource.scrollWheel,
  MapEventSource.keyboard,
};

const _santiago = LatLng(-33.45, -70.65);

/// Mapa base de OpenStreetMap. Encuadra [fit] al abrirse; sin puntos, muestra Santiago.
class AppMap extends StatefulWidget {
  const AppMap({
    super.key,
    this.controller,
    this.fit = const [],
    this.onTap,
    this.onGesture,
    required this.children,
  });

  final MapController? controller;
  final List<LatLng> fit;
  final void Function(LatLng)? onTap;

  /// Avisa que el mapa se movió a mano (arrastre o zoom), no desde el código.
  final VoidCallback? onGesture;
  final List<Widget> children;

  @override
  State<AppMap> createState() => _AppMapState();
}

class _AppMapState extends State<AppMap> {
  /// Una sola vez por mapa: cada TileLayer abre su propio cliente HTTP y solo cierra el último.
  // shortcut: servidores públicos de OSM, solo para desarrollo; en producción, contratar un proveedor.
  late final Widget _tiles = ColorFiltered(
    colorFilter: _soften,
    child: TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'cl.baldovinos.flotas',
    ),
  );

  @override
  Widget build(BuildContext context) => FlutterMap(
    mapController: widget.controller,
    options: MapOptions(
      initialCenter: _santiago,
      initialZoom: 12,
      minZoom: 3,
      maxZoom: 19,
      initialCameraFit: widget.fit.isEmpty ? null : fitTo(widget.fit),
      // Sin rotación: el rumbo de los marcadores se lee siempre con el norte arriba.
      interactionOptions: const InteractionOptions(
        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
      ),
      onTap: widget.onTap == null ? null : (_, point) => widget.onTap!(point),
      onMapEvent: (event) {
        if (event is MapEventWithMove && _handMoves.contains(event.source)) {
          widget.onGesture?.call();
        }
      },
    ),
    children: [
      _tiles,
      ...widget.children,
      SimpleAttributionLayer.singleLink(
        text: '© OpenStreetMap contributors',
        alignment: Alignment.bottomLeft,
      ),
    ],
  );
}

/// La línea de un recorrido, con borde blanco para que se distinga de las calles.
class RouteLine extends StatelessWidget {
  const RouteLine(this.points, {super.key, this.faded = false});

  final List<LatLng> points;

  /// Atenuada, para el tramo que falta por recorrer.
  final bool faded;

  @override
  Widget build(BuildContext context) => PolylineLayer(
    polylines: [
      Polyline(
        points: points,
        strokeWidth: 5,
        color: MapColors.route.withValues(alpha: faded ? 0.3 : 0.75),
        borderStrokeWidth: 2,
        borderColor: Colors.white,
      ),
    ],
  );
}

/// Desliza el mapa hasta un punto en 500 ms.
class MapGlide {
  MapGlide(this.map, TickerProvider vsync)
    : _animation = AnimationController(vsync: vsync, duration: const Duration(milliseconds: 500)) {
    _animation.addListener(_move);
  }

  final MapController map;
  final AnimationController _animation;
  late LatLng _from, _to;
  late double _fromZoom, _toZoom;
  late Offset _offset;

  /// Deja [point] a [offset] del centro. Sin [zoom], conserva el actual.
  void to(LatLng point, {double? zoom, Offset offset = Offset.zero}) {
    // Si llega otro destino a mitad de un acercamiento, el zoom pedido no se pierde.
    _toZoom = zoom ?? (_animation.isAnimating ? _toZoom : map.camera.zoom);
    _from = map.camera.center;
    _fromZoom = map.camera.zoom;
    _to = point;
    _offset = offset;
    _animation.forward(from: 0);
  }

  void stop() => _animation.stop();

  void dispose() => _animation.dispose();

  void _move() {
    final t = Curves.easeOut.transform(_animation.value);
    map.move(
      LatLng(
        _from.latitude + (_to.latitude - _from.latitude) * t,
        _from.longitude + (_to.longitude - _from.longitude) * t,
      ),
      _fromZoom + (_toZoom - _fromZoom) * t,
      // El desplazamiento crece con el avance: al empezar el mapa no salta.
      offset: _offset * t,
    );
  }
}

/// Encuadra [points]. [top] es lo que tapan los controles que flotan arriba del mapa.
CameraFit fitTo(List<LatLng> points, {double top = 0}) => CameraFit.coordinates(
  coordinates: points,
  padding: EdgeInsets.fromLTRB(56, 56 + top, 56, 56),
  maxZoom: 16,
);
