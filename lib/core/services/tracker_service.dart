import '../../features/dashboard/models/alerta_model.dart';
import '../../features/dashboard/models/geocerca_model.dart';
import '../../features/dashboard/models/persona_model.dart';
import '../../features/dashboard/models/ubicacion_model.dart';
import 'api_client.dart';

class TrackerService {
  final ApiClient _api = ApiClient();

  /// GET /api/personas
  Future<List<PersonaModel>> obtenerPersonas() async {
    final data = await _api.get('/personas') as List<dynamic>;
    return data
        .map((e) => PersonaModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /api/personas -> CreatePersonaDto(Nombre, FechaNacimiento, Email, DispositivoId, BateriaDispositivo)
  Future<PersonaModel> crearPersona({
    required String nombre,
    required DateTime fechaNacimiento,
    String? email,
    required String dispositivoId,
    int bateriaDispositivo = 100,
  }) async {
    final fechaDateOnly =
        '${fechaNacimiento.year.toString().padLeft(4, '0')}-'
        '${fechaNacimiento.month.toString().padLeft(2, '0')}-'
        '${fechaNacimiento.day.toString().padLeft(2, '0')}';

    final data = await _api.post('/personas', {
      'nombre': nombre.trim(),
      'fechaNacimiento': fechaDateOnly,
      'email': (email == null || email.trim().isEmpty) ? null : email.trim(),
      'dispositivoId': dispositivoId.trim(),
      'bateriaDispositivo': bateriaDispositivo,
    });

    return PersonaModel.fromJson(data as Map<String, dynamic>);
  }

  /// DELETE /api/personas/{id}
  Future<void> eliminarPersona(int personaId) async {
    await _api.delete('/personas/$personaId');
  }

  /// GET /api/ubicaciones/persona/{personaId}/ultima
  Future<UbicacionModel?> obtenerUltimaUbicacion(int personaId) async {
    try {
      final data = await _api.get('/ubicaciones/persona/$personaId/ultima');
      if (data == null) return null;
      return UbicacionModel.fromJson(data as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  /// GET /api/ubicaciones/persona/{personaId}?limite=1000&desde=...&hasta=...
  /// Filtra el historial de movimientos para un día, mes y año específicos.
  Future<List<UbicacionModel>> obtenerHistorialPorFecha({
    required int personaId,
    required int dia,
    required int mes,
    required int anio,
  }) async {
    final inicioDiaLocal = DateTime(anio, mes, dia, 0, 0, 0);
    final finDiaLocal = DateTime(anio, mes, dia, 23, 59, 59, 999);

    final desdeUtc = Uri.encodeQueryComponent(
      inicioDiaLocal.toUtc().toIso8601String(),
    );
    final hastaUtc = Uri.encodeQueryComponent(
      finDiaLocal.toUtc().toIso8601String(),
    );

    final data = await _api.get(
      '/ubicaciones/persona/$personaId?limite=1000&desde=$desdeUtc&hasta=$hastaUtc',
    ) as List<dynamic>;

    final lista = data
        .map((e) => UbicacionModel.fromJson(e as Map<String, dynamic>))
        .toList();

    // Orden cronológico ascendente para trazar la ruta en el orden real de movimiento
    lista.sort((a, b) => a.fechaRegistro.compareTo(b.fechaRegistro));
    return lista;
  }

  /// GET /api/alertas?personaId={id}
  Future<List<AlertaModel>> obtenerAlertasPorPersona(int personaId) async {
    final data =
        await _api.get('/alertas?personaId=$personaId') as List<dynamic>;
    return data
        .map((e) => AlertaModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// PATCH /api/alertas/{id}/leer
  Future<void> marcarAlertaLeida(int alertaId) async {
    await _api.patch('/alertas/$alertaId/leer');
  }

  /// GET /api/geocercas?personaId={id}
  Future<List<GeocercaModel>> obtenerGeocercasPorPersona(int personaId) async {
    final data =
        await _api.get('/geocercas?personaId=$personaId') as List<dynamic>;
    return data
        .map((e) => GeocercaModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /api/geocercas -> CreateGeocercaDto(Nombre, Latitud, Longitud, RadioMetros, PersonaId, Estado, Color)
  Future<GeocercaModel> crearGeocerca({
    required String nombre,
    required double latitud,
    required double longitud,
    required double radioMetros,
    required int personaId,
    String estado = 'Activo',
    String color = '#FF0055',
  }) async {
    final data = await _api.post('/geocercas', {
      'nombre': nombre.trim(),
      'latitud': latitud,
      'longitud': longitud,
      'radioMetros': radioMetros,
      'personaId': personaId,
      'estado': estado,
      'color': color,
    });

    return GeocercaModel.fromJson(data as Map<String, dynamic>);
  }

  /// PATCH /api/geocercas/{id}/estado -> CambiarEstadoGeocercaDto(Estado)
  Future<GeocercaModel> cambiarEstadoGeocerca({
    required int geocercaId,
    required bool activa,
  }) async {
    final data = await _api.patch('/geocercas/$geocercaId/estado', {
      'estado': activa ? 'Activo' : 'Inactivo',
    });

    return GeocercaModel.fromJson(data as Map<String, dynamic>);
  }

  /// DELETE /api/geocercas/{id}
  Future<void> eliminarGeocerca(int geocercaId) async {
    await _api.delete('/geocercas/$geocercaId');
  }
}
