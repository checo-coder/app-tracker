/// Espejo de `UltimaUbicacionSummaryDto` en .NET
class UltimaUbicacionSummary {
  final double latitud;
  final double longitud;
  final double? velocidadKM;
  final DateTime fechaRegistro;

  const UltimaUbicacionSummary({
    required this.latitud,
    required this.longitud,
    this.velocidadKM,
    required this.fechaRegistro,
  });

  factory UltimaUbicacionSummary.fromJson(Map<String, dynamic> json) {
    return UltimaUbicacionSummary(
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
      velocidadKM: (json['velocidadKM'] as num?)?.toDouble(),
      fechaRegistro: _parseUtcToLocal(json['fechaRegistro'] as String),
    );
  }
}

/// Espejo de `PersonaResponseDto` en .NET
class PersonaModel {
  final int id;
  final String nombre;
  final DateTime fechaNacimiento;
  final String? email;
  final String dispositivoId;
  final int bateriaDispositivo;
  final UltimaUbicacionSummary? ultimaUbicacion;

  const PersonaModel({
    required this.id,
    required this.nombre,
    required this.fechaNacimiento,
    this.email,
    required this.dispositivoId,
    required this.bateriaDispositivo,
    this.ultimaUbicacion,
  });

  /// Calcula la edad exacta en años a partir de `fechaNacimiento`
  int get edad {
    final hoy = DateTime.now();
    int anios = hoy.year - fechaNacimiento.year;
    if (hoy.month < fechaNacimiento.month ||
        (hoy.month == fechaNacimiento.month && hoy.day < fechaNacimiento.day)) {
      anios--;
    }
    return anios < 0 ? 0 : anios;
  }

  factory PersonaModel.fromJson(Map<String, dynamic> json) {
    return PersonaModel(
      id: json['id'] as int,
      nombre: json['nombre'] as String? ?? '',
      fechaNacimiento: DateTime.parse(json['fechaNacimiento'] as String),
      email: json['email'] as String?,
      dispositivoId: json['dispositivoId'] as String? ?? '',
      bateriaDispositivo: json['bateriaDispositivo'] as int? ?? 100,
      ultimaUbicacion: json['ultimaUbicacion'] != null
          ? UltimaUbicacionSummary.fromJson(
              json['ultimaUbicacion'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}

DateTime _parseUtcToLocal(String raw) {
  // Si el string ISO de .NET no incluye 'Z', lo tratamos como UTC porque el backend guarda DateTime.UtcNow
  final hasOffset =
      raw.endsWith('Z') || raw.contains('+') || raw.lastIndexOf('-') > 10;
  final parsed = DateTime.parse(hasOffset ? raw : '${raw}Z');
  return parsed.toLocal();
}
