/// Espejo de `GeocercaResponseDto` en .NET
class GeocercaModel {
  final int id;
  final String nombre;
  final double latitud;
  final double longitud;
  final double radioMetros;
  final String estado;
  final String color;
  final int personaId;
  final String personaNombre;

  const GeocercaModel({
    required this.id,
    required this.nombre,
    required this.latitud,
    required this.longitud,
    required this.radioMetros,
    required this.estado,
    required this.color,
    required this.personaId,
    required this.personaNombre,
  });

  bool get estaActiva =>
      estado.toLowerCase() == 'activo' || estado == '1';

  factory GeocercaModel.fromJson(Map<String, dynamic> json) {
    return GeocercaModel(
      id: json['id'] as int,
      nombre: json['nombre'] as String? ?? '',
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
      radioMetros: (json['radioMetros'] as num).toDouble(),
      estado: json['estado']?.toString() ?? 'Activo',
      color: json['color'] as String? ?? '#FF0000',
      personaId: json['personaId'] as int,
      personaNombre: json['personaNombre'] as String? ?? '',
    );
  }
}
