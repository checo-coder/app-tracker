import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/router/app_router.dart';
import '../../../core/services/api_client.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/tracker_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/screens/welcome_screen.dart';
import '../models/alerta_model.dart';
import '../models/geocerca_model.dart';
import '../models/persona_model.dart';
import '../models/ubicacion_model.dart';
import '../widgets/alertas_del_dia_sheet.dart';
import '../widgets/create_persona_sheet.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_mini_map.dart';
import '../widgets/dashboard_persona_card.dart';
import '../widgets/dashboard_stats_row.dart';
import 'full_map_screen.dart';
import 'perfil_screen.dart';
import 'personas_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Coordenada de respaldo cuando el ESP32 aún no envía su primer punto
  static const LatLng _ubicacionRespaldo = LatLng(19.432608, -99.133209);

  final TrackerService _trackerService = TrackerService();
  final AuthService _authService = AuthService();

  int _tabActual = 0;
  bool _cargandoInicial = true;
  bool _cargandoDetalle = false;
  String? _errorMensaje;

  List<PersonaModel> _personas = [];
  PersonaModel? _personaSeleccionada;
  UbicacionModel? _ultimaUbicacion;
  List<AlertaModel> _alertas = [];
  List<GeocercaModel> _geocercas = [];

  @override
  void initState() {
    super.initState();
    _cargarDashboard();
  }

  List<AlertaModel> get _alertasDelDia =>
      _alertas.where((a) => a.esDeHoy).toList();

  LatLng get _coordenadaActual {
    if (_ultimaUbicacion != null) {
      return LatLng(_ultimaUbicacion!.latitud, _ultimaUbicacion!.longitud);
    }
    final resumen = _personaSeleccionada?.ultimaUbicacion;
    if (resumen != null) {
      return LatLng(resumen.latitud, resumen.longitud);
    }
    return _ubicacionRespaldo;
  }

  bool get _tieneUbicacionReal =>
      _ultimaUbicacion != null ||
      _personaSeleccionada?.ultimaUbicacion != null;

  double? get _velocidadActual =>
      _ultimaUbicacion?.velocidadKM ??
      _personaSeleccionada?.ultimaUbicacion?.velocidadKM;

  DateTime? get _fechaUltimaUbicacion =>
      _ultimaUbicacion?.fechaRegistro ??
      _personaSeleccionada?.ultimaUbicacion?.fechaRegistro;

  String get _tituloHeader => switch (_tabActual) {
        1 => 'Personas',
        2 => 'Mi Perfil',
        _ => 'Panel de Monitoreo',
      };

  Future<void> _cargarDashboard({int? mantenerPersonaId}) async {
    setState(() {
      _cargandoInicial = true;
      _errorMensaje = null;
    });

    try {
      final personas = await _trackerService.obtenerPersonas();
      if (!mounted) return;

      PersonaModel? seleccionada;
      if (personas.isNotEmpty) {
        final idBuscado = mantenerPersonaId ?? _personaSeleccionada?.id;
        seleccionada = personas.firstWhere(
          (p) => p.id == idBuscado,
          orElse: () => personas.first,
        );
      }

      setState(() {
        _personas = personas;
        _personaSeleccionada = seleccionada;
        _cargandoInicial = false;
      });

      if (seleccionada != null) {
        await _cargarDetallesDePersona(seleccionada);
      } else {
        setState(() {
          _ultimaUbicacion = null;
          _alertas = [];
          _geocercas = [];
        });
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMensaje = e.message;
        _cargandoInicial = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMensaje = 'No se pudo cargar la información del monitoreo.';
        _cargandoInicial = false;
      });
    }
  }

  Future<void> _cargarDetallesDePersona(PersonaModel persona) async {
    setState(() => _cargandoDetalle = true);

    try {
      final resultados = await Future.wait([
        _trackerService.obtenerUltimaUbicacion(persona.id),
        _trackerService.obtenerAlertasPorPersona(persona.id),
        _trackerService.obtenerGeocercasPorPersona(persona.id),
      ]);

      if (!mounted) return;

      setState(() {
        _personaSeleccionada = persona;
        _ultimaUbicacion = resultados[0] as UbicacionModel?;
        _alertas = resultados[1] as List<AlertaModel>;
        _geocercas = resultados[2] as List<GeocercaModel>;
        _cargandoDetalle = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _cargandoDetalle = false);
      _mostrarMensaje(e.message, esError: true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _cargandoDetalle = false);
    }
  }

  Future<void> _abrirCrearPersona() async {
    final creada = await showModalBottomSheet<PersonaModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => CreatePersonaSheet(trackerService: _trackerService),
    );

    if (creada != null) {
      await _cargarDashboard(mantenerPersonaId: creada.id);
    }
  }

  Future<void> _confirmarYEliminarPersona(PersonaModel persona) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        title: const Text(
          'Eliminar persona',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '¿Seguro que deseas eliminar a "${persona.nombre}" (${persona.dispositivoId})? También se borrarán su historial, geocercas y alertas.',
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
      await _trackerService.eliminarPersona(persona.id);
      if (!mounted) return;

      final mantenerId =
          _personaSeleccionada?.id == persona.id ? null : _personaSeleccionada?.id;
      await _cargarDashboard(mantenerPersonaId: mantenerId);

      if (!mounted) return;
      _mostrarMensaje('"${persona.nombre}" fue eliminada.');
    } on ApiException catch (e) {
      if (!mounted) return;
      _mostrarMensaje(e.message, esError: true);
    } catch (_) {
      if (!mounted) return;
      _mostrarMensaje('No se pudo eliminar la persona.', esError: true);
    }
  }

  void _expandirMapa({bool abrirHistorial = false}) {
    final persona = _personaSeleccionada;
    if (persona == null) return;

    Navigator.push(
      context,
      AppRouter.expandMap(
        FullMapScreen(
          persona: persona,
          initialLocation: _coordenadaActual,
          tieneUbicacionReal: _tieneUbicacionReal,
          velocidadActual: _velocidadActual,
          geocercas: _geocercas,
          trackerService: _trackerService,
          abrirSelectorHistorialAlIniciar: abrirHistorial,
          onGeocercasChanged: (actualizadas) {
            if (!mounted) return;
            setState(() => _geocercas = actualizadas);
          },
        ),
      ),
    );
  }

  void _mostrarAlertasDelDia() {
    mostrarAlertasDelDiaSheet(
      context: context,
      alertasHoy: _alertasDelDia,
      onMarcarLeida: (alertaId) async {
        await _trackerService.marcarAlertaLeida(alertaId);
        if (_personaSeleccionada != null) {
          await _cargarDetallesDePersona(_personaSeleccionada!);
        }
      },
    );
  }

  void _cerrarSesion() {
    _authService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      AppRouter.fade(const WelcomeScreen()),
      (route) => false,
    );
  }

  void _mostrarMensaje(String texto, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: esError ? Colors.redAccent : Colors.green.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = AuthService.currentUser;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(
          child: Column(
            children: [
              DashboardHeader(
                titulo: _tituloHeader,
                subtitulo: 'Hola, ${usuario?.nombre ?? "Usuario"}',
                mostrarAgregar: _tabActual == 0,
                cargando: _cargandoInicial,
                onAgregarPersona: _abrirCrearPersona,
                onRefresh: () => _cargarDashboard(),
                onLogout: _cerrarSesion,
              ),
              Expanded(
                child: IndexedStack(
                  index: _tabActual,
                  children: [
                    _construirTabMonitoreo(),
                    PersonasScreen(
                      personas: _personas,
                      personaSeleccionadaId: _personaSeleccionada?.id,
                      cargando: _cargandoInicial,
                      onRefresh: () => _cargarDashboard(),
                      onAgregarPersona: _abrirCrearPersona,
                      onSeleccionarPersona: (persona) {
                        setState(() => _tabActual = 0);
                        if (_personaSeleccionada?.id != persona.id) {
                          _cargarDetallesDePersona(persona);
                        }
                      },
                      onEliminarPersona: _confirmarYEliminarPersona,
                    ),
                    PerfilScreen(
                      usuario: usuario,
                      totalPersonas: _personas.length,
                      onCerrarSesion: _cerrarSesion,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _construirNavigationBar(),
    );
  }

  Widget _construirNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        border: Border(
          top: BorderSide(
            color: AppColors.accentLilac.withValues(alpha: 0.25),
          ),
        ),
      ),
      child: NavigationBar(
        backgroundColor: AppColors.surfaceDark,
        indicatorColor: AppColors.primaryNeon.withValues(alpha: 0.28),
        selectedIndex: _tabActual,
        onDestinationSelected: (index) => setState(() => _tabActual = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.radar_outlined, color: Colors.white70),
            selectedIcon: Icon(
              Icons.radar_rounded,
              color: AppColors.accentLilac,
            ),
            label: 'Monitoreo',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _personas.isNotEmpty,
              backgroundColor: AppColors.primaryNeon,
              label: Text('${_personas.length}'),
              child: const Icon(
                Icons.groups_2_outlined,
                color: Colors.white70,
              ),
            ),
            selectedIcon: Badge(
              isLabelVisible: _personas.isNotEmpty,
              backgroundColor: AppColors.primaryNeon,
              label: Text('${_personas.length}'),
              child: const Icon(
                Icons.groups_2_rounded,
                color: AppColors.accentLilac,
              ),
            ),
            label: 'Personas',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded, color: Colors.white70),
            selectedIcon: Icon(
              Icons.person_rounded,
              color: AppColors.accentLilac,
            ),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  Widget _construirTabMonitoreo() {
    if (_cargandoInicial) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentLilac),
      );
    }

    if (_errorMensaje != null) {
      return _construirEstadoError();
    }

    if (_personas.isEmpty || _personaSeleccionada == null) {
      return _construirEstadoVacio();
    }

    final persona = _personaSeleccionada!;
    final geocercasActivas = _geocercas.where((g) => g.estaActiva).toList();

    return RefreshIndicator(
      color: AppColors.primaryNeon,
      onRefresh: () => _cargarDashboard(mantenerPersonaId: persona.id),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_personas.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _personas.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, idx) {
                      final p = _personas[idx];
                      final activa = p.id == persona.id;
                      return ChoiceChip(
                        label: Text(p.nombre),
                        selected: activa,
                        selectedColor: AppColors.primaryNeon,
                        backgroundColor: AppColors.surfaceDark,
                        labelStyle: TextStyle(
                          color: Colors.white,
                          fontWeight:
                              activa ? FontWeight.bold : FontWeight.normal,
                        ),
                        onSelected: (sel) {
                          if (sel && !activa) _cargarDetallesDePersona(p);
                        },
                      );
                    },
                  ),
                ),
              ),
            DashboardPersonaCard(
              persona: persona,
              fechaUltimaUbicacion: _fechaUltimaUbicacion,
              cargandoDetalle: _cargandoDetalle,
            ),
            const SizedBox(height: 14),
            DashboardStatsRow(
              edad: persona.edad,
              bateria: persona.bateriaDispositivo,
              alertasHoy: _alertasDelDia.length,
              onTapAlertas: _mostrarAlertasDelDia,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Ubicación en tiempo real',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _expandirMapa(),
                  icon: const Icon(
                    Icons.open_in_full_rounded,
                    size: 16,
                    color: AppColors.accentLilac,
                  ),
                  label: const Text(
                    'Expandir',
                    style: TextStyle(color: AppColors.accentLilac),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            DashboardMiniMap(
              persona: persona,
              coordenada: _coordenadaActual,
              tieneUbicacionReal: _tieneUbicacionReal,
              geocercasActivas: geocercasActivas,
              onExpand: () => _expandirMapa(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: AppColors.accentLilac.withValues(alpha: 0.7),
                    width: 1.4,
                  ),
                  backgroundColor: AppColors.surfaceDark.withValues(alpha: 0.55),
                ),
                onPressed: () => _expandirMapa(abrirHistorial: true),
                icon: const Icon(
                  Icons.route_rounded,
                  color: AppColors.accentLilac,
                ),
                label: const Text(
                  'Historial de movimientos (Elegir día y año)',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirEstadoError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMensaje!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => _cargarDashboard(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirEstadoVacio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppColors.accentLilac.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.memory_rounded,
                size: 60,
                color: AppColors.accentLilac,
              ),
              const SizedBox(height: 14),
              const Text(
                'Aún no hay dispositivos vinculados',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Registra una persona con el ID de su módulo ESP32 para visualizar su nombre, edad, batería, alertas del día y ubicación en el mapa.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _abrirCrearPersona,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Vincular Persona y ESP32',
                    style: TextStyle(fontWeight: FontWeight.bold),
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
