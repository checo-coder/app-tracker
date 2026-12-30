using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MiPrimeraApi.Data;
using MiPrimeraApi.DTOs;
using MiPrimeraApi.Models;

namespace MiPrimeraApi.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class GeocercasController : ControllerBase
{
    private readonly AppDbContext _context;

    public GeocercasController(AppDbContext context)
    {
        _context = context;
    }

    private int ObtenerUsuarioId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet]
    public async Task<ActionResult<IEnumerable<GeocercaResponseDto>>> ObtenerTodas([FromQuery] int? personaId = null)
    {
        var usuarioId = ObtenerUsuarioId();

        var query = _context.Geocercas
            .AsNoTracking()
            .Where(g => g.Persona.UsuarioId == usuarioId);

        if (personaId.HasValue)
            query = query.Where(g => g.PersonaId == personaId.Value);

        var geocercas = await query
            .Select(g => new GeocercaResponseDto(
                g.Id,
                g.Nombre,
                g.Latitud,
                g.Longitud,
                g.RadioMetros,
                g.Estado,
                g.Color,
                g.PersonaId,
                g.Persona.Nombre
            ))
            .ToListAsync();

        return Ok(geocercas);
    }

    [HttpGet("{id:int}")]
    public async Task<ActionResult<GeocercaResponseDto>> ObtenerPorId(int id)
    {
        var usuarioId = ObtenerUsuarioId();

        var geocerca = await _context.Geocercas
            .AsNoTracking()
            .Where(g => g.Id == id && g.Persona.UsuarioId == usuarioId)
            .Select(g => new GeocercaResponseDto(
                g.Id,
                g.Nombre,
                g.Latitud,
                g.Longitud,
                g.RadioMetros,
                g.Estado,
                g.Color,
                g.PersonaId,
                g.Persona.Nombre
            ))
            .FirstOrDefaultAsync();

        if (geocerca is null)
            return NotFound(new { mensaje = "Geocerca no encontrada." });

        return Ok(geocerca);
    }

    [HttpPost]
    public async Task<ActionResult<GeocercaResponseDto>> Crear(CreateGeocercaDto dto)
    {
        var usuarioId = ObtenerUsuarioId();

        var persona = await _context.Personas
            .AsNoTracking()
            .FirstOrDefaultAsync(p => p.Id == dto.PersonaId && p.UsuarioId == usuarioId);

        if (persona is null)
            return BadRequest(new { mensaje = "La persona especificada no existe o no pertenece a tu cuenta." });

        var geocerca = new Geocerca
        {
            Nombre = dto.Nombre.Trim(),
            Latitud = dto.Latitud,
            Longitud = dto.Longitud,
            RadioMetros = dto.RadioMetros,
            Estado = dto.Estado,
            Color = string.IsNullOrWhiteSpace(dto.Color) ? "#FF0000" : dto.Color.Trim(),
            PersonaId = dto.PersonaId
        };

        _context.Geocercas.Add(geocerca);
        await _context.SaveChangesAsync();

        var response = new GeocercaResponseDto(
            geocerca.Id,
            geocerca.Nombre,
            geocerca.Latitud,
            geocerca.Longitud,
            geocerca.RadioMetros,
            geocerca.Estado,
            geocerca.Color,
            geocerca.PersonaId,
            persona.Nombre
        );

        return CreatedAtAction(nameof(ObtenerPorId), new { id = geocerca.Id }, response);
    }

    [HttpPut("{id:int}")]
    public async Task<ActionResult<GeocercaResponseDto>> Actualizar(int id, UpdateGeocercaDto dto)
    {
        var usuarioId = ObtenerUsuarioId();

        var geocerca = await _context.Geocercas
            .Include(g => g.Persona)
            .FirstOrDefaultAsync(g => g.Id == id && g.Persona.UsuarioId == usuarioId);

        if (geocerca is null)
            return NotFound(new { mensaje = "Geocerca no encontrada." });

        geocerca.Nombre = dto.Nombre.Trim();
        geocerca.Latitud = dto.Latitud;
        geocerca.Longitud = dto.Longitud;
        geocerca.RadioMetros = dto.RadioMetros;
        geocerca.Estado = dto.Estado;
        geocerca.Color = string.IsNullOrWhiteSpace(dto.Color) ? "#FF0000" : dto.Color.Trim();

        await _context.SaveChangesAsync();

        return Ok(new GeocercaResponseDto(
            geocerca.Id,
            geocerca.Nombre,
            geocerca.Latitud,
            geocerca.Longitud,
            geocerca.RadioMetros,
            geocerca.Estado,
            geocerca.Color,
            geocerca.PersonaId,
            geocerca.Persona.Nombre
        ));
    }

    [HttpPatch("{id:int}/estado")]
    public async Task<ActionResult<GeocercaResponseDto>> CambiarEstado(int id, CambiarEstadoGeocercaDto dto)
    {
        var usuarioId = ObtenerUsuarioId();

        var geocerca = await _context.Geocercas
            .Include(g => g.Persona)
            .FirstOrDefaultAsync(g => g.Id == id && g.Persona.UsuarioId == usuarioId);

        if (geocerca is null)
            return NotFound(new { mensaje = "Geocerca no encontrada." });

        geocerca.Estado = dto.Estado;
        await _context.SaveChangesAsync();

        return Ok(new GeocercaResponseDto(
            geocerca.Id,
            geocerca.Nombre,
            geocerca.Latitud,
            geocerca.Longitud,
            geocerca.RadioMetros,
            geocerca.Estado,
            geocerca.Color,
            geocerca.PersonaId,
            geocerca.Persona.Nombre
        ));
    }

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Eliminar(int id)
    {
        var usuarioId = ObtenerUsuarioId();

        var geocerca = await _context.Geocercas
            .FirstOrDefaultAsync(g => g.Id == id && g.Persona.UsuarioId == usuarioId);

        if (geocerca is null)
            return NotFound(new { mensaje = "Geocerca no encontrada." });

        _context.Geocercas.Remove(geocerca);
        await _context.SaveChangesAsync();

        return NoContent();
    }
}
