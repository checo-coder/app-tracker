import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_theme.dart';
import '../models/geocerca_model.dart';
import '../models/persona_model.dart';
import 'tracker_map_markers.dart';

class DashboardMiniMap extends StatelessWidget {
  final PersonaModel persona;
  final LatLng coordenada;
  final bool tieneUbicacionReal;
  final List<GeocercaModel> geocercasActivas;
  final VoidCallback onExpand;

  const DashboardMiniMap({
    super.key,
    required this.persona,
    required this.coordenada,
    required this.tieneUbicacionReal,
    required this.geocercasActivas,
    required this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onExpand,
      child: Container(
        height: 230,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppColors.accentLilac.withValues(alpha: 0.55),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryNeon.withValues(alpha: 0.20),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.5),
          child: Stack(
            children: [
              Positioned.fill(
                child: Hero(
                  tag: 'tracker-map-hero',
                  child: Material(
                    type: MaterialType.transparency,
                    child: IgnorePointer(
                      child: FlutterMap(
                        key: ValueKey(
                          '${persona.id}_${coordenada.latitude}_${coordenada.longitude}',
                        ),
                        options: MapOptions(
                          initialCenter: coordenada,
                          initialZoom: 15.2,
                          interactionOptions: const InteractionOptions(
                            flags: InteractiveFlag.none,
                          ),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
                            userAgentPackageName:
                                'com.gpstracker.gps_tracker_app',
                          ),
                          if (geocercasActivas.isNotEmpty)
                            CircleLayer(
                              circles: geocercasActivas.map((g) {
                                final c = parseHexColor(g.color);
                                return CircleMarker(
                                  point: LatLng(g.latitud, g.longitud),
                                  radius: g.radioMetros,
                                  useRadiusInMeter: true,
                                  color: c.withValues(alpha: 0.20),
                                  borderColor: c.withValues(alpha: 0.85),
                                  borderStrokeWidth: 1.8,
                                );
                              }).toList(),
                            ),
                          if (tieneUbicacionReal)
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: coordenada,
                                  width: 110,
                                  height: 70,
                                  child: NeonRadarMarker(label: persona.nombre),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDark.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tieneUbicacionReal
                              ? Colors.greenAccent
                              : Colors.amberAccent,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tieneUbicacionReal
                            ? '${coordenada.latitude.toStringAsFixed(4)}, ${coordenada.longitude.toStringAsFixed(4)}'
                            : 'Esperando señal GPS...',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryNeon.withValues(alpha: 0.90),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.fullscreen_rounded,
                        size: 17,
                        color: Colors.white,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Toca para ampliar',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
