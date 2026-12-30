namespace MiPrimeraApi.DTOs;

public record AlertaResponseDto(
    int Id,
    DateTime FechaAlerta,
    bool Leida,
    double Latitud,
    double Longitud,
    int GeocercaId,
    string GeocercaNombre,
    int PersonaId,
    string PersonaNombre
);
