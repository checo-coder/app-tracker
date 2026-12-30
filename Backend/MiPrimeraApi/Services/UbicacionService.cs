using Microsoft.EntityFrameworkCore;
using MiPrimeraApi.Data;
using MiPrimeraApi.DTOs;
using MiPrimeraApi.Models;

namespace MiPrimeraApi.Services;

public class UbicacionService : IUbicacionService
{
    private const double RadioTierraMetros = 6_371_000.0;
    private readonly AppDbContext _context;

    public UbicacionService(AppDbContext context)
    {
        _context = context;
    }

    public async Task<RegistroUbicacionResultDto?> RegistrarUbicacionAsync(RegistrarUbicacionDto dto)
    {
        var dispositivoId = dto.DispositivoId.Trim();

        var persona = await _context.Personas
            .Include(p => p.Geocercas)
            .FirstOrDefaultAsync(p => p.DispositivoId == dispositivoId);

        if (persona is null)
            return null;

        var ahora = DateTime.UtcNow;

        if (dto.BateriaDispositivo.HasValue)
        {
            persona.BateriaDispositivo = dto.BateriaDispositivo.Value;
        }

        var ubicacion = new Ubicacion
        {
            Latitud = dto.Latitud,
            Longitud = dto.Longitud,
            velocidadKM = dto.VelocidadKM,
            FechaRegistro = ahora,
            PersonaId = persona.Id
        };

        _context.Ubicaciones.Add(ubicacion);

        // Evaluar geocercas activas usando la fórmula de Haversine
        var geocercasActivas = persona.Geocercas
            .Where(g => g.Estado == EstadoGeocerca.Activo)
            .ToList();

        var alertasCreadas = new List<(Alerta Alerta, Geocerca Geocerca, double Distancia)>();

        foreach (var geocerca in geocercasActivas)
        {
            var distanciaMetros = CalcularDistanciaHaversineMetros(
                dto.Latitud,
                dto.Longitud,
                geocerca.Latitud,
                geocerca.Longitud);

            if (distanciaMetros <= geocerca.RadioMetros)
            {
                var alerta = new Alerta
                {
                    FechaAlerta = ahora,
                    Leida = false,
                    Latitud = dto.Latitud,
                    Longitud = dto.Longitud,
                    GeocercaId = geocerca.Id
                };

                _context.Alertas.Add(alerta);
                alertasCreadas.Add((alerta, geocerca, Math.Round(distanciaMetros, 2)));
            }
        }

        await _context.SaveChangesAsync();

        var ubicacionResponse = new UbicacionResponseDto(
            ubicacion.Id,
            ubicacion.Latitud,
            ubicacion.Longitud,
            ubicacion.velocidadKM,
            ubicacion.FechaRegistro,
            persona.Id,
            persona.Nombre
        );

        var alertasDto = alertasCreadas
            .Select(x => new AlertaDisparadaDto(
                x.Alerta.Id,
                x.Geocerca.Id,
                x.Geocerca.Nombre,
                x.Distancia,
                x.Geocerca.RadioMetros,
                x.Alerta.FechaAlerta
            ))
            .ToList();

        return new RegistroUbicacionResultDto(
            ubicacionResponse,
            alertasDto.Count > 0,
            alertasDto
        );
    }

    public static double CalcularDistanciaHaversineMetros(
        double lat1,
        double lon1,
        double lat2,
        double lon2)
    {
        var dLat = GradosARadianes(lat2 - lat1);
        var dLon = GradosARadianes(lon2 - lon1);

        var radLat1 = GradosARadianes(lat1);
        var radLat2 = GradosARadianes(lat2);

        var a = Math.Sin(dLat / 2) * Math.Sin(dLat / 2) +
                Math.Cos(radLat1) * Math.Cos(radLat2) *
                Math.Sin(dLon / 2) * Math.Sin(dLon / 2);

        var c = 2 * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1 - a));

        return RadioTierraMetros * c;
    }

    private static double GradosARadianes(double grados) =>
        grados * (Math.PI / 180.0);
}
