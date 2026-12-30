/// Espejo de `UbicacionResponseDto` en .NET
class UbicacionModel {
  final int id;
  final double latitud;
  final double longitud;
  final double? velocidadKM;
  final DateTime fechaRegistro;
  final int personaId;
  final String personaNombre;

  const UbicacionModel({
    required this.id,
    required this.latitud,
    required this.longitud,
    this.velocidadKM,
    required this.fechaRegistro,
    required this.personaId,
    required this.personaNombre,
  });

  factory UbicacionModel.fromJson(Map<String, dynamic> json) {
    final rawFecha = json['fechaRegistro'] as String;
    final hasOffset = rawFecha.endsWith('Z') ||
        rawFecha.contains('+') ||
        rawFecha.lastIndexOf('-') > 10;

    return UbicacionModel(
      id: json['id'] as int,
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
      velocidadKM: (json['velocidadKM'] as num?)?.toDouble(),
      fechaRegistro:
          DateTime.parse(hasOffset ? rawFecha : '${rawFecha}Z').toLocal(),
      personaId: json['personaId'] as int,
      personaNombre: json['personaNombre'] as String? ?? '',
    );
  }
}
