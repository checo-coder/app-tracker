/// Espejo de `AlertaResponseDto` en .NET
class AlertaModel {
  final int id;
  final DateTime fechaAlerta;
  final bool leida;
  final double latitud;
  final double longitud;
  final int geocercaId;
  final String geocercaNombre;
  final int personaId;
  final String personaNombre;

  const AlertaModel({
    required this.id,
    required this.fechaAlerta,
    required this.leida,
    required this.latitud,
    required this.longitud,
    required this.geocercaId,
    required this.geocercaNombre,
    required this.personaId,
    required this.personaNombre,
  });

  bool get esDeHoy {
    final ahora = DateTime.now();
    return fechaAlerta.year == ahora.year &&
        fechaAlerta.month == ahora.month &&
        fechaAlerta.day == ahora.day;
  }

  factory AlertaModel.fromJson(Map<String, dynamic> json) {
    final rawFecha = json['fechaAlerta'] as String;
    final hasOffset = rawFecha.endsWith('Z') ||
        rawFecha.contains('+') ||
        rawFecha.lastIndexOf('-') > 10;

    return AlertaModel(
      id: json['id'] as int,
      fechaAlerta:
          DateTime.parse(hasOffset ? rawFecha : '${rawFecha}Z').toLocal(),
      leida: json['leida'] as bool? ?? false,
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
      geocercaId: json['geocercaId'] as int,
      geocercaNombre: json['geocercaNombre'] as String? ?? '',
      personaId: json['personaId'] as int,
      personaNombre: json['personaNombre'] as String? ?? '',
    );
  }
}
