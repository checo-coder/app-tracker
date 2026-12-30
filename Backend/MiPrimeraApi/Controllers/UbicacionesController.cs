using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MiPrimeraApi.Data;
using MiPrimeraApi.DTOs;
using MiPrimeraApi.Services;

namespace MiPrimeraApi.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class UbicacionesController : ControllerBase
{
    private readonly AppDbContext _context;
    private readonly IUbicacionService _ubicacionService;

    public UbicacionesController(AppDbContext context, IUbicacionService ubicacionService)
    {
        _context = context;
        _ubicacionService = ubicacionService;
    }

    private int ObtenerUsuarioId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    // Endpoint para el módulo ESP32: recibe coordenadas GPS, guarda historial y evalúa geocercas
    [HttpPost]
    [AllowAnonymous]
    public async Task<ActionResult<RegistroUbicacionResultDto>> RegistrarDesdeDispositivo(RegistrarUbicacionDto dto)
    {
        var resultado = await _ubicacionService.RegistrarUbicacionAsync(dto);

        if (resultado is null)
            return NotFound(new { mensaje = $"No se encontró ninguna persona vinculada al dispositivo '{dto.DispositivoId}'." });

        return Created(string.Empty, resultado);
    }

    // Historial de ubicaciones de una persona (protegido con JWT)
    [HttpGet("persona/{personaId:int}")]
    public async Task<ActionResult<IEnumerable<UbicacionResponseDto>>> ObtenerHistorialPorPersona(
        int personaId,
        [FromQuery] int limite = 100,
        [FromQuery] DateTime? desde = null,
        [FromQuery] DateTime? hasta = null)
    {
        var usuarioId = ObtenerUsuarioId();

        var persona = await _context.Personas
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.Id == personaId && p.UsuarioId == usuarioId);

        if (persona is null)
            return NotFound(new { mensaje = "Persona no encontrada." });

        limite = Math.Clamp(limite, 1, 1000);

        var query = _context.Ubicaciones
            .AsNoTracking()
            .Where(u => u.PersonaId == personaId);

        if (desde.HasValue)
            query = query.Where(u => u.FechaRegistro >= desde.Value);

        if (hasta.HasValue)
            query = query.Where(u => u.FechaRegistro <= hasta.Value);

        var historial = await query
            .OrderByDescending(u => u.FechaRegistro)
            .Take(limite)
            .Select(u => new UbicacionResponseDto(
                u.Id,
                u.Latitud,
                u.Longitud,
                u.velocidadKM,
                u.FechaRegistro,
                persona.Id,
                persona.Nombre
            ))
            .ToListAsync();

        return Ok(historial);
    }

    // Última ubicación conocida en tiempo real de una persona (protegido con JWT)
    [HttpGet("persona/{personaId:int}/ultima")]
    public async Task<ActionResult<UbicacionResponseDto>> ObtenerUltimaPorPersona(int personaId)
    {
        var usuarioId = ObtenerUsuarioId();

        var persona = await _context.Personas
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.Id == personaId && p.UsuarioId == usuarioId);

        if (persona is null)
            return NotFound(new { mensaje = "Persona no encontrada." });

        var ultima = await _context.Ubicaciones
            .AsNoTracking()
            .Where(u => u.PersonaId == personaId)
            .OrderByDescending(u => u.FechaRegistro)
            .Select(u => new UbicacionResponseDto(
                u.Id,
                u.Latitud,
                u.Longitud,
                u.velocidadKM,
                u.FechaRegistro,
                persona.Id,
                persona.Nombre
            ))
            .FirstOrDefaultAsync();

        if (ultima is null)
            return NotFound(new { mensaje = "Esta persona aún no tiene ubicaciones registradas." });

        return Ok(ultima);
    }

    // Limpiar historial de ubicaciones de una persona (protegido con JWT)
    [HttpDelete("persona/{personaId:int}/historial")]
    public async Task<IActionResult> EliminarHistorialPorPersona(int personaId)
    {
        var usuarioId = ObtenerUsuarioId();

        var existePersona = await _context.Personas
            .AnyAsync(p => p.Id == personaId && p.UsuarioId == usuarioId);

        if (!existePersona)
            return NotFound(new { mensaje = "Persona no encontrada." });

        var eliminadas = await _context.Ubicaciones
            .Where(u => u.PersonaId == personaId)
            .ExecuteDeleteAsync();

        return Ok(new { mensaje = "Historial eliminado correctamente.", eliminadas });
    }
}
