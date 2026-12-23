import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// Colores de lo que se dibuja sobre el mapa. No salen del tema porque el mapa es claro también en modo oscuro.
abstract final class MapColors {
  static const route = Color(0xFF0B57D0);
  static const danger = Color(0xFFB3261E);
  static const zone = Color(0xFF6A1B9A);
}

const _santiago = LatLng(-33.45, -70.65);

/// Mapa base de OpenStreetMap. Encuadra [fit] al abrirse; sin puntos, muestra Santiago.
class AppMap extends StatelessWidget {
  const AppMap({
    super.key,
    this.controller,
    this.fit = const [],
    this.onTap,
    required this.children,
  });

  final MapController? controller;
  final List<LatLng> fit;
  final void Function(LatLng)? onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => FlutterMap(
    mapController: controller,
    options: MapOptions(
      initialCenter: _santiago,
      initialZoom: 12,
      minZoom: 3,
      maxZoom: 19,
      initialCameraFit: fit.isEmpty ? null : fitTo(fit),
      // Sin rotación: el rumbo de los marcadores se lee siempre con el norte arriba.
      interactionOptions: const InteractionOptions(
        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
      ),
      onTap: onTap == null ? null : (_, point) => onTap!(point),
    ),
    children: [
      // shortcut: servidores públicos de OSM, solo para desarrollo; en producción, contratar un proveedor.
      TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'cl.baldovinos.flotas',
      ),
      ...children,
      SimpleAttributionLayer.singleLink(
        text: '© OpenStreetMap contributors',
        alignment: Alignment.bottomLeft,
      ),
    ],
  );
}

CameraFit fitTo(List<LatLng> points) =>
    CameraFit.coordinates(coordinates: points, padding: const EdgeInsets.all(56), maxZoom: 16);
