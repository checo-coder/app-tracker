using System.ComponentModel.DataAnnotations;
using MiPrimeraApi.Models;

namespace MiPrimeraApi.DTOs;

public record CreateGeocercaDto(
    [Required] string Nombre,
    [Range(-90, 90)] double Latitud,
    [Range(-180, 180)] double Longitud,
    [Range(1, 100000)] double RadioMetros,
    [Required] int PersonaId,
    EstadoGeocerca Estado = EstadoGeocerca.Activo,
    string Color = "#FF0000"
);

public record UpdateGeocercaDto(
    [Required] string Nombre,
    [Range(-90, 90)] double Latitud,
    [Range(-180, 180)] double Longitud,
    [Range(1, 100000)] double RadioMetros,
    EstadoGeocerca Estado = EstadoGeocerca.Activo,
    string Color = "#FF0000"
);

public record CambiarEstadoGeocercaDto(
    [Required] EstadoGeocerca Estado
);

public record GeocercaResponseDto(
    int Id,
    string Nombre,
    double Latitud,
    double Longitud,
    double RadioMetros,
    EstadoGeocerca Estado,
    string Color,
    int PersonaId,
    string PersonaNombre
);
