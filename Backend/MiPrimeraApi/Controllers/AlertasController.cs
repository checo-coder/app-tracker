using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MiPrimeraApi.Data;
using MiPrimeraApi.DTOs;

namespace MiPrimeraApi.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class AlertasController : ControllerBase
{
    private readonly AppDbContext _context;

    public AlertasController(AppDbContext context)
    {
        _context = context;
    }

    private int ObtenerUsuarioId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet]
    public async Task<ActionResult<IEnumerable<AlertaResponseDto>>> ObtenerTodas(
        [FromQuery] int? personaId = null,
        [FromQuery] bool? soloNoLeidas = null)
    {
        var usuarioId = ObtenerUsuarioId();

        var query = _context.Alertas
            .AsNoTracking()
            .Where(a => a.Geocerca.Persona.UsuarioId == usuarioId);

        if (personaId.HasValue)
            query = query.Where(a => a.Geocerca.PersonaId == personaId.Value);

        if (soloNoLeidas == true)
            query = query.Where(a => !a.Leida);

        var alertas = await query
            .OrderByDescending(a => a.FechaAlerta)
            .Select(a => new AlertaResponseDto(
                a.Id,
                a.FechaAlerta,
                a.Leida,
                a.Latitud,
                a.Longitud,
                a.GeocercaId,
                a.Geocerca.Nombre,
                a.Geocerca.PersonaId,
                a.Geocerca.Persona.Nombre
            ))
            .ToListAsync();

        return Ok(alertas);
    }

    [HttpGet("{id:int}")]
    public async Task<ActionResult<AlertaResponseDto>> ObtenerPorId(int id)
    {
        var usuarioId = ObtenerUsuarioId();

        var alerta = await _context.Alertas
            .AsNoTracking()
            .Where(a => a.Id == id && a.Geocerca.Persona.UsuarioId == usuarioId)
            .Select(a => new AlertaResponseDto(
                a.Id,
                a.FechaAlerta,
                a.Leida,
                a.Latitud,
                a.Longitud,
                a.GeocercaId,
                a.Geocerca.Nombre,
                a.Geocerca.PersonaId,
                a.Geocerca.Persona.Nombre
            ))
            .FirstOrDefaultAsync();

        if (alerta is null)
            return NotFound(new { mensaje = "Alerta no encontrada." });

        return Ok(alerta);
    }

    [HttpPatch("{id:int}/leer")]
    public async Task<ActionResult<AlertaResponseDto>> MarcarComoLeida(int id)
    {
        var usuarioId = ObtenerUsuarioId();

        var alerta = await _context.Alertas
            .Include(a => a.Geocerca)
                .ThenInclude(g => g.Persona)
            .FirstOrDefaultAsync(a => a.Id == id && a.Geocerca.Persona.UsuarioId == usuarioId);

        if (alerta is null)
            return NotFound(new { mensaje = "Alerta no encontrada." });

        if (!alerta.Leida)
        {
            alerta.Leida = true;
            await _context.SaveChangesAsync();
        }

        return Ok(new AlertaResponseDto(
            alerta.Id,
            alerta.FechaAlerta,
            alerta.Leida,
            alerta.Latitud,
            alerta.Longitud,
            alerta.GeocercaId,
            alerta.Geocerca.Nombre,
            alerta.Geocerca.PersonaId,
            alerta.Geocerca.Persona.Nombre
        ));
    }

    [HttpPatch("leer-todas")]
    public async Task<IActionResult> MarcarTodasComoLeidas([FromQuery] int? personaId = null)
    {
        var usuarioId = ObtenerUsuarioId();

        var query = _context.Alertas
            .Where(a => a.Geocerca.Persona.UsuarioId == usuarioId && !a.Leida);

        if (personaId.HasValue)
            query = query.Where(a => a.Geocerca.PersonaId == personaId.Value);

        var alertasNoLeidas = await query.ToListAsync();

        foreach (var alerta in alertasNoLeidas)
        {
            alerta.Leida = true;
        }

        if (alertasNoLeidas.Count > 0)
        {
            await _context.SaveChangesAsync();
        }

        return Ok(new { mensaje = "Alertas marcadas como leídas.", actualizadas = alertasNoLeidas.Count });
    }

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Eliminar(int id)
    {
        var usuarioId = ObtenerUsuarioId();

        var alerta = await _context.Alertas
            .FirstOrDefaultAsync(a => a.Id == id && a.Geocerca.Persona.UsuarioId == usuarioId);

        if (alerta is null)
            return NotFound(new { mensaje = "Alerta no encontrada." });

        _context.Alertas.Remove(alerta);
        await _context.SaveChangesAsync();

        return NoContent();
    }
}
