using System.ComponentModel.DataAnnotations;

namespace MiPrimeraApi.DTOs;

public record CreatePersonaDto(
    [Required] string Nombre,
    [Required] DateOnly FechaNacimiento,
    [EmailAddress] string? Email,
    [Required] string DispositivoId,
    [Range(0, 100)] int BateriaDispositivo = 100
);

public record UpdatePersonaDto(
    [Required] string Nombre,
    [Required] DateOnly FechaNacimiento,
    [EmailAddress] string? Email,
    [Required] string DispositivoId,
    [Range(0, 100)] int BateriaDispositivo = 100
);

public record UltimaUbicacionSummaryDto(
    double Latitud,
    double Longitud,
    double? VelocidadKM,
    DateTime FechaRegistro
);

public record PersonaResponseDto(
    int Id,
    string Nombre,
    DateOnly FechaNacimiento,
    string? Email,
    string DispositivoId,
    int BateriaDispositivo,
    UltimaUbicacionSummaryDto? UltimaUbicacion
);
