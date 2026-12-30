using System.ComponentModel.DataAnnotations;

namespace MiPrimeraApi.DTOs;

public record RegistrarUbicacionDto(
    [Required] string DispositivoId,
    [Range(-90, 90)] double Latitud,
    [Range(-180, 180)] double Longitud,
    [Range(0, 500)] double? VelocidadKM = null,
    [Range(0, 100)] int? BateriaDispositivo = null
);

public record UbicacionResponseDto(
    int Id,
    double Latitud,
    double Longitud,
    double? VelocidadKM,
    DateTime FechaRegistro,
    int PersonaId,
    string PersonaNombre
);

public record AlertaDisparadaDto(
    int AlertaId,
    int GeocercaId,
    string GeocercaNombre,
    double DistanciaMetros,
    double RadioMetros,
    DateTime FechaAlerta
);

public record RegistroUbicacionResultDto(
    UbicacionResponseDto Ubicacion,
    bool EntroAGeocerca,
    List<AlertaDisparadaDto> AlertasGeneradas
);
