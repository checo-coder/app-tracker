import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/services/api_client.dart';
import '../../../core/services/tracker_service.dart';
import '../../../core/theme/app_theme.dart';
import '../models/geocerca_model.dart';
import '../models/persona_model.dart';
import '../models/ubicacion_model.dart';
import '../widgets/tracker_map_markers.dart';

class FullMapScreen extends StatefulWidget {
  final PersonaModel persona;
  final LatLng initialLocation;
  final bool tieneUbicacionReal;
  final double? velocidadActual;
  final List<GeocercaModel> geocercas;
  final TrackerService trackerService;
  final bool abrirSelectorHistorialAlIniciar;
  final ValueChanged<List<GeocercaModel>>? onGeocercasChanged;

  const FullMapScreen({
    super.key,
    required this.persona,
    required this.initialLocation,
    required this.tieneUbicacionReal,
    this.velocidadActual,
    required this.geocercas,
    required this.trackerService,
    this.abrirSelectorHistorialAlIniciar = false,
    this.onGeocercasChanged,
  });

  @override
  State<FullMapScreen> createState() => _FullMapScreenState();
}

class _FullMapScreenState extends State<FullMapScreen> {
  final MapController _mapController = MapController();

  bool _usarMapaOscuro = true;
  bool _modoHistorial = false;
  bool _cargandoHistorial = false;

  // Estado local de geocercas sincronizado con DashboardScreen
  late List<GeocercaModel> _geocercas;
  bool _modoCrearGeocerca = false;
  bool _guardandoGeocerca = false;
  LatLng? _nuevaGeocercaCentro;
  double _nuevoRadioMetros = 100;
  String _nuevoColorHex = '#FF0055';
  final TextEditingController _nombreGeocercaController =
      TextEditingController();

  late int _diaSeleccionado;
  late int _mesSeleccionado;
  late int _anioSeleccionado;

  List<UbicacionModel> _historialPuntos = [];

  static const List<String> _nombresMeses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  static const List<String> _coloresGeocerca = [
    '#FF0055',
    '#E332FA',
    '#FF6D00',
    '#00E5FF',
    '#76FF03',
  ];

  @override
  void initState() {
    super.initState();
    _geocercas = List<GeocercaModel>.from(widget.geocercas);

    final ahora = DateTime.now();
    _diaSeleccionado = ahora.day;
    _mesSeleccionado = ahora.month;
    _anioSeleccionado = ahora.year;

    if (widget.abrirSelectorHistorialAlIniciar) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _abrirSelectorFechaHistorial();
      });
    }
  }

  @override
  void dispose() {
    _nombreGeocercaController.dispose();
    super.dispose();
  }

  void _notificarGeocercasActualizadas() {
    widget.onGeocercasChanged?.call(List<GeocercaModel>.from(_geocercas));
  }

  String _formatearHora(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _cargarHistorial(int dia, int mes, int anio) async {
    setState(() {
      _diaSeleccionado = dia;
      _mesSeleccionado = mes;
      _anioSeleccionado = anio;
      _modoHistorial = true;
      _modoCrearGeocerca = false;
      _cargandoHistorial = true;
    });

    try {
      final puntos = await widget.trackerService.obtenerHistorialPorFecha(
        personaId: widget.persona.id,
        dia: dia,
        mes: mes,
        anio: anio,
      );

      if (!mounted) return;

      setState(() {
        _historialPuntos = puntos;
        _cargandoHistorial = false;
      });

      _ajustarCamaraARuta(puntos);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _cargandoHistorial = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _cargandoHistorial = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo cargar el historial de movimientos.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _ajustarCamaraARuta(List<UbicacionModel> puntos) {
    if (puntos.isEmpty) return;

    final coords = puntos.map((p) => LatLng(p.latitud, p.longitud)).toList();
    if (coords.length == 1) {
      _mapController.move(coords.first, 16.0);
      return;
    }

    final bounds = LatLngBounds.fromPoints(coords);
    final puntosIdem = (bounds.north - bounds.south).abs() < 0.00005 &&
        (bounds.east - bounds.west).abs() < 0.00005;

    if (puntosIdem) {
      _mapController.move(coords.last, 16.5);
    } else {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: bounds,
          padding: const EdgeInsets.fromLTRB(48, 140, 48, 220),
        ),
      );
    }
  }

  void _volverAUbicacionEnVivo() {
    setState(() {
      _modoHistorial = false;
      _historialPuntos = [];
    });
    _mapController.move(widget.initialLocation, 16.0);
  }

  void _iniciarCrearGeocerca() {
    setState(() {
      _modoHistorial = false;
      _modoCrearGeocerca = true;
      _nuevaGeocercaCentro = _mapController.camera.center;
      _nuevoRadioMetros = 100;
      _nuevoColorHex = '#FF0055';
      _nombreGeocercaController.clear();
    });
  }

  void _cancelarCrearGeocerca() {
    setState(() {
      _modoCrearGeocerca = false;
      _nuevaGeocercaCentro = null;
      _guardandoGeocerca = false;
    });
  }

  Future<void> _guardarNuevaGeocerca() async {
    final nombre = _nombreGeocercaController.text.trim();
    final centro = _nuevaGeocercaCentro;

    if (nombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escribe un nombre para la geocerca.'),
          backgroundColor: Colors.amber,
        ),
      );
      return;
    }

    if (centro == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Toca el mapa para seleccionar el centro de la zona.'),
          backgroundColor: Colors.amber,
        ),
      );
      return;
    }

    setState(() => _guardandoGeocerca = true);

    try {
      final creada = await widget.trackerService.crearGeocerca(
        nombre: nombre,
        latitud: centro.latitude,
        longitud: centro.longitude,
        radioMetros: _nuevoRadioMetros,
        personaId: widget.persona.id,
        estado: 'Activo',
        color: _nuevoColorHex,
      );

      if (!mounted) return;

      setState(() {
        _geocercas = [..._geocercas, creada];
        _modoCrearGeocerca = false;
        _nuevaGeocercaCentro = null;
        _guardandoGeocerca = false;
      });
      _notificarGeocercasActualizadas();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Geocerca "${creada.nombre}" creada correctamente.'),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _guardandoGeocerca = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardandoGeocerca = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar la geocerca en el servidor.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _cambiarEstadoGeocerca(GeocercaModel geocerca, bool activa) async {
    try {
      final actualizada = await widget.trackerService.cambiarEstadoGeocerca(
        geocercaId: geocerca.id,
        activa: activa,
      );

      if (!mounted) return;

      setState(() {
        _geocercas = _geocercas
            .map((g) => g.id == actualizada.id ? actualizada : g)
            .toList();
      });
      _notificarGeocercasActualizadas();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo actualizar el estado de la geocerca.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _confirmarYEliminarGeocerca(GeocercaModel geocerca) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        title: const Text(
          'Eliminar geocerca',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '¿Seguro que deseas eliminar "${geocerca.nombre}"? También se eliminarán las alertas asociadas.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await widget.trackerService.eliminarGeocerca(geocerca.id);
      if (!mounted) return;

      setState(() {
        _geocercas = _geocercas.where((g) => g.id != geocerca.id).toList();
      });
      _notificarGeocercasActualizadas();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Geocerca "${geocerca.nombre}" eliminada.'),
          backgroundColor: Colors.green.shade700,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: Colors.redAccent),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo eliminar la geocerca.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _abrirPanelGeocercas() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.radar_rounded,
                        color: AppColors.accentLilac,
                        size: 26,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Geocercas (${_geocercas.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Administra las zonas prohibidas vinculadas a esta persona.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_geocercas.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'Aún no hay geocercas creadas. Toca "Nueva geocerca" para marcar una zona en el mapa.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _geocercas.length,
                        separatorBuilder: (_, _) =>
                            const Divider(color: Colors.white12),
                        itemBuilder: (_, index) {
                          final g = _geocercas[index];
                          final color = parseHexColor(g.color);

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            onTap: () {
                              Navigator.pop(ctx);
                              _mapController.move(
                                LatLng(g.latitud, g.longitud),
                                16.0,
                              );
                            },
                            leading: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color,
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.6),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                            title: Text(
                              g.nombre,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'Radio: ${g.radioMetros.toStringAsFixed(0)} m • ${g.estaActiva ? "Activa" : "Inactiva"}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Switch(
                                  value: g.estaActiva,
                                  activeThumbColor: AppColors.accentLilac,
                                  onChanged: (val) async {
                                    await _cambiarEstadoGeocerca(g, val);
                                    if (ctx.mounted) setSheetState(() {});
                                  },
                                ),
                                IconButton(
                                  tooltip: 'Eliminar geocerca',
                                  onPressed: () async {
                                    await _confirmarYEliminarGeocerca(g);
                                    if (ctx.mounted) setSheetState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _iniciarCrearGeocerca();
                      },
                      icon: const Icon(Icons.add_location_alt_rounded),
                      label: const Text(
                        'Nueva geocerca',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _abrirSelectorFechaHistorial() async {
    final resultado = await showModalBottomSheet<({int dia, int mes, int anio})>(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _SelectorFechaHistorialSheet(
        diaInicial: _diaSeleccionado,
        mesInicial: _mesSeleccionado,
        anioInicial: _anioSeleccionado,
        nombresMeses: _nombresMeses,
      ),
    );

    if (resultado != null) {
      await _cargarHistorial(resultado.dia, resultado.mes, resultado.anio);
    }
  }

  @override
  Widget build(BuildContext context) {
    final geocercasActivas = _geocercas.where((g) => g.estaActiva).toList();
    final puntosRuta =
        _historialPuntos.map((u) => LatLng(u.latitud, u.longitud)).toList();

    final tileUrl = _usarMapaOscuro
        ? 'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png'
        : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // 1. MAPA EXPANDIDO CON HERO ANIMATION
          Positioned.fill(
            child: Hero(
              tag: 'tracker-map-hero',
              child: Material(
                type: MaterialType.transparency,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: widget.initialLocation,
                    initialZoom: 16.0,
                    minZoom: 3.0,
                    maxZoom: 19.0,
                    onTap: (_, point) {
                      if (_modoCrearGeocerca) {
                        setState(() => _nuevaGeocercaCentro = point);
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: tileUrl,
                      userAgentPackageName: 'com.gpstracker.gps_tracker_app',
                    ),

                    // Geocercas activas (zonas prohibidas)
                    if (geocercasActivas.isNotEmpty)
                      CircleLayer(
                        circles: geocercasActivas.map((g) {
                          final baseColor = parseHexColor(g.color);
                          return CircleMarker(
                            point: LatLng(g.latitud, g.longitud),
                            radius: g.radioMetros,
                            useRadiusInMeter: true,
                            color: baseColor.withValues(alpha: 0.20),
                            borderColor: baseColor.withValues(alpha: 0.85),
                            borderStrokeWidth: 2.0,
                          );
                        }).toList(),
                      ),

                    // Vista previa de nueva geocerca mientras se coloca en el mapa
                    if (_modoCrearGeocerca && _nuevaGeocercaCentro != null)
                      CircleLayer(
                        circles: [
                          CircleMarker(
                            point: _nuevaGeocercaCentro!,
                            radius: _nuevoRadioMetros,
                            useRadiusInMeter: true,
                            color: parseHexColor(_nuevoColorHex)
                                .withValues(alpha: 0.28),
                            borderColor: parseHexColor(_nuevoColorHex),
                            borderStrokeWidth: 2.5,
                          ),
                        ],
                      ),

                    if (_modoCrearGeocerca && _nuevaGeocercaCentro != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _nuevaGeocercaCentro!,
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.add_location_alt_rounded,
                              color: parseHexColor(_nuevoColorHex),
                              size: 40,
                            ),
                          ),
                        ],
                      ),

                    // Línea del recorrido histórico (efecto doble capa neón)
                    if (_modoHistorial && puntosRuta.length >= 2)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: puntosRuta,
                            strokeWidth: 10.0,
                            color: AppColors.primaryNeon.withValues(alpha: 0.28),
                          ),
                          Polyline(
                            points: puntosRuta,
                            strokeWidth: 4.0,
                            color: AppColors.accentLilac,
                          ),
                        ],
                      ),

                    // Puntos intermedios del historial
                    if (_modoHistorial && puntosRuta.length > 2)
                      CircleLayer(
                        circles: puntosRuta
                            .sublist(1, puntosRuta.length - 1)
                            .map(
                              (pt) => CircleMarker(
                                point: pt,
                                radius: 4,
                                color: Colors.white,
                                borderColor: AppColors.primaryNeon,
                                borderStrokeWidth: 1.5,
                              ),
                            )
                            .toList(),
                      ),

                    // Marcadores en modo EN VIVO vs modo HISTORIAL
                    if (!_modoHistorial && widget.tieneUbicacionReal)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: widget.initialLocation,
                            width: 130,
                            height: 75,
                            child: NeonRadarMarker(
                              label: widget.persona.nombre,
                            ),
                          ),
                        ],
                      ),

                    if (_modoHistorial && _historialPuntos.isNotEmpty)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: puntosRuta.first,
                            width: 110,
                            height: 56,
                            child: RouteEndpointMarker(
                              isStart: true,
                              timeLabel: _formatearHora(
                                _historialPuntos.first.fechaRegistro,
                              ),
                            ),
                          ),
                          if (_historialPuntos.length > 1)
                            Marker(
                              point: puntosRuta.last,
                              width: 110,
                              height: 56,
                              child: RouteEndpointMarker(
                                isStart: false,
                                timeLabel: _formatearHora(
                                  _historialPuntos.last.fechaRegistro,
                                ),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),

          // 2. BARRA SUPERIOR FLOTANTE
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark.withValues(alpha: 0.90),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.accentLilac.withValues(alpha: 0.35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Contraer mapa',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close_fullscreen_rounded,
                        color: AppColors.accentLilac,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.persona.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _modoCrearGeocerca
                                      ? parseHexColor(_nuevoColorHex)
                                      : (_modoHistorial
                                            ? const Color(0xFF00E5FF)
                                            : Colors.greenAccent),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _modoCrearGeocerca
                                      ? 'Toca el mapa para mover el centro de la geocerca'
                                      : (_modoHistorial
                                            ? 'Historial: $_diaSeleccionado de ${_nombresMeses[_mesSeleccionado - 1]} $_anioSeleccionado'
                                            : (widget.tieneUbicacionReal
                                                  ? 'Ubicación en vivo${widget.velocidadActual != null ? " • ${widget.velocidadActual!.toStringAsFixed(1)} km/h" : ""}'
                                                  : 'Esperando coordenadas del ESP32')),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: _usarMapaOscuro
                          ? 'Cambiar a mapa claro'
                          : 'Cambiar a mapa oscuro',
                      onPressed: () =>
                          setState(() => _usarMapaOscuro = !_usarMapaOscuro),
                      icon: Icon(
                        _usarMapaOscuro
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. CONTROLES DE ZOOM Y CENTRADO A LA DERECHA
          Positioned(
            right: 16,
            bottom: _modoCrearGeocerca ? 310 : 195,
            child: Column(
              children: [
                _MapFloatingIconButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Acercar',
                  onTap: () {
                    final cam = _mapController.camera;
                    _mapController.move(cam.center, cam.zoom + 1);
                  },
                ),
                const SizedBox(height: 10),
                _MapFloatingIconButton(
                  icon: Icons.remove_rounded,
                  tooltip: 'Alejar',
                  onTap: () {
                    final cam = _mapController.camera;
                    _mapController.move(cam.center, cam.zoom - 1);
                  },
                ),
                const SizedBox(height: 10),
                _MapFloatingIconButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Centrar',
                  accent: true,
                  onTap: () {
                    if (_modoHistorial && _historialPuntos.isNotEmpty) {
                      _ajustarCamaraARuta(_historialPuntos);
                    } else {
                      _mapController.move(widget.initialLocation, 16.0);
                    }
                  },
                ),
              ],
            ),
          ),

          // 4. PANEL INFERIOR: MODO CREAR GEOCERCA vs PANEL PRINCIPAL (HISTORIAL + GEOCERCAS)
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _modoCrearGeocerca
                    ? _construirPanelCrearGeocerca()
                    : _construirPanelPrincipalInferior(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirPanelCrearGeocerca() {
    final centro = _nuevaGeocercaCentro;
    final previewColor = parseHexColor(_nuevoColorHex);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: previewColor.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: previewColor.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.add_location_alt_rounded, color: previewColor),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Nueva Geocerca',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              if (centro != null)
                Text(
                  '${centro.latitude.toStringAsFixed(4)}, ${centro.longitude.toStringAsFixed(4)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nombreGeocercaController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Nombre de la zona (ej. Parque Central)',
              isDense: true,
              prefixIcon: Icon(Icons.label_outline_rounded),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                'Radio:',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              Expanded(
                child: Slider(
                  value: _nuevoRadioMetros,
                  min: 20,
                  max: 1000,
                  divisions: 98,
                  activeColor: previewColor,
                  label: '${_nuevoRadioMetros.toStringAsFixed(0)} m',
                  onChanged: (val) => setState(() => _nuevoRadioMetros = val),
                ),
              ),
              SizedBox(
                width: 56,
                child: Text(
                  '${_nuevoRadioMetros.toStringAsFixed(0)} m',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Text(
                'Color:',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(width: 12),
              ..._coloresGeocerca.map((hex) {
                final c = parseHexColor(hex);
                final seleccionado = hex == _nuevoColorHex;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _nuevoColorHex = hex),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c,
                        border: Border.all(
                          color: seleccionado ? Colors.white : Colors.white24,
                          width: seleccionado ? 2.5 : 1,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton(
                    onPressed:
                        _guardandoGeocerca ? null : _cancelarCrearGeocerca,
                    child: const Text('Cancelar'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed:
                        _guardandoGeocerca ? null : _guardarNuevaGeocerca,
                    icon: _guardandoGeocerca
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_rounded),
                    label: const Text(
                      'Guardar zona',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirPanelPrincipalInferior() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withValues(alpha: 0.93),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accentLilac.withValues(alpha: 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryNeon.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_cargandoHistorial)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.accentLilac,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Consultando movimientos...',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            )
          else if (_modoHistorial)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(
                    _historialPuntos.isEmpty
                        ? Icons.info_outline_rounded
                        : Icons.timeline_rounded,
                    color: _historialPuntos.isEmpty
                        ? Colors.amberAccent
                        : const Color(0xFF00E5FF),
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _historialPuntos.isEmpty
                          ? 'Sin movimientos el $_diaSeleccionado/${_mesSeleccionado.toString().padLeft(2, '0')}/$_anioSeleccionado.'
                          : '${_historialPuntos.length} puntos (${_formatearHora(_historialPuntos.first.fechaRegistro)} - ${_formatearHora(_historialPuntos.last.fechaRegistro)})',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _volverAUbicacionEnVivo,
                    child: const Text(
                      'En vivo',
                      style: TextStyle(
                        color: AppColors.accentLilac,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _cargandoHistorial
                        ? null
                        : _abrirSelectorFechaHistorial,
                    icon: const Icon(Icons.route_rounded, size: 20),
                    label: Text(
                      _modoHistorial
                          ? '$_diaSeleccionado/${_mesSeleccionado.toString().padLeft(2, '0')}/$_anioSeleccionado'
                          : 'Historial',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: AppColors.accentLilac,
                        width: 1.5,
                      ),
                      backgroundColor:
                          AppColors.accentLilac.withValues(alpha: 0.12),
                    ),
                    onPressed: _abrirPanelGeocercas,
                    icon: const Icon(
                      Icons.shield_outlined,
                      size: 20,
                      color: AppColors.accentLilac,
                    ),
                    label: Text(
                      'Geocercas (${_geocercas.length})',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapFloatingIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool accent;

  const _MapFloatingIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: accent
          ? AppColors.primaryNeon
          : AppColors.surfaceDark.withValues(alpha: 0.90),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: AppColors.accentLilac.withValues(alpha: 0.45),
        ),
      ),
      elevation: 6,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 46,
          height: 46,
          child: Tooltip(
            message: tooltip,
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }
}

/// Hoja modal para elegir Día, Mes y Año del historial de movimientos
class _SelectorFechaHistorialSheet extends StatefulWidget {
  final int diaInicial;
  final int mesInicial;
  final int anioInicial;
  final List<String> nombresMeses;

  const _SelectorFechaHistorialSheet({
    required this.diaInicial,
    required this.mesInicial,
    required this.anioInicial,
    required this.nombresMeses,
  });

  @override
  State<_SelectorFechaHistorialSheet> createState() =>
      _SelectorFechaHistorialSheetState();
}

class _SelectorFechaHistorialSheetState
    extends State<_SelectorFechaHistorialSheet> {
  late int _dia;
  late int _mes;
  late int _anio;

  @override
  void initState() {
    super.initState();
    _dia = widget.diaInicial;
    _mes = widget.mesInicial;
    _anio = widget.anioInicial;
  }

  int _diasEnMes(int anio, int mes) => DateTime(anio, mes + 1, 0).day;

  void _aplicarFechaRapida(DateTime fecha) {
    setState(() {
      _anio = fecha.year;
      _mes = fecha.month;
      _dia = fecha.day;
    });
  }

  @override
  Widget build(BuildContext context) {
    final anioActual = DateTime.now().year;
    final aniosDisponibles = List<int>.generate(
      8,
      (index) => (anioActual - 6) + index,
    );
    if (!aniosDisponibles.contains(_anio)) {
      aniosDisponibles.add(_anio);
      aniosDisponibles.sort();
    }

    final maxDias = _diasEnMes(_anio, _mes);
    if (_dia > maxDias) _dia = maxDias;
    final diasDisponibles = List<int>.generate(maxDias, (i) => i + 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: AppColors.accentLilac,
                size: 26,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Elegir fecha de movimientos',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Selecciona el día, mes y año para dibujar la ruta recorrida en el mapa.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              ActionChip(
                label: const Text('Hoy'),
                avatar: const Icon(Icons.today_rounded, size: 16),
                onPressed: () => _aplicarFechaRapida(DateTime.now()),
              ),
              const SizedBox(width: 10),
              ActionChip(
                label: const Text('Ayer'),
                avatar: const Icon(Icons.history_rounded, size: 16),
                onPressed: () => _aplicarFechaRapida(
                  DateTime.now().subtract(const Duration(days: 1)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<int>(
                  initialValue: _dia,
                  decoration: const InputDecoration(labelText: 'Día'),
                  dropdownColor: AppColors.surfaceDark,
                  items: diasDisponibles
                      .map(
                        (d) => DropdownMenuItem<int>(
                          value: d,
                          child: Text(d.toString().padLeft(2, '0')),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _dia = val);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 4,
                child: DropdownButtonFormField<int>(
                  initialValue: _mes,
                  decoration: const InputDecoration(labelText: 'Mes'),
                  dropdownColor: AppColors.surfaceDark,
                  items: List.generate(
                    12,
                    (i) => DropdownMenuItem<int>(
                      value: i + 1,
                      child: Text(
                        widget.nombresMeses[i],
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _mes = val;
                        final max = _diasEnMes(_anio, _mes);
                        if (_dia > max) _dia = max;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<int>(
                  initialValue: _anio,
                  decoration: const InputDecoration(labelText: 'Año'),
                  dropdownColor: AppColors.surfaceDark,
                  items: aniosDisponibles
                      .map(
                        (a) => DropdownMenuItem<int>(
                          value: a,
                          child: Text(a.toString()),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _anio = val;
                        final max = _diasEnMes(_anio, _mes);
                        if (_dia > max) _dia = max;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(
                  context,
                  (dia: _dia, mes: _mes, anio: _anio),
                );
              },
              icon: const Icon(Icons.alt_route_rounded),
              label: const Text(
                'Dibujar historial en el mapa',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
