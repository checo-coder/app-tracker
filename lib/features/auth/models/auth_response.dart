/// Modelo espejo de `AuthResponseDto(string Token, string Nombre, string Email, DateTime FechaCreacion)` en .NET
class AuthResponse {
  final String token;
  final String nombre;
  final String email;
  final DateTime? fechaCreacion;

  const AuthResponse({
    required this.token,
    required this.nombre,
    required this.email,
    this.fechaCreacion,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final rawFecha = json['fechaCreacion'] as String?;
    DateTime? fecha;
    if (rawFecha != null && rawFecha.isNotEmpty) {
      final hasOffset = rawFecha.endsWith('Z') ||
          rawFecha.contains('+') ||
          rawFecha.lastIndexOf('-') > 10;
      fecha = DateTime.parse(hasOffset ? rawFecha : '${rawFecha}Z').toLocal();
    }

    return AuthResponse(
      token: json['token'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fechaCreacion: fecha,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'nombre': nombre,
      'email': email,
      if (fechaCreacion != null) 'fechaCreacion': fechaCreacion!.toUtc().toIso8601String(),
    };
  }
}
