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
public class PersonasController : ControllerBase
{
    private readonly AppDbContext _context;

    public PersonasController(AppDbContext context)
    {
        _context = context;
    }

    private int ObtenerUsuarioId() =>
        int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet]
    public async Task<ActionResult<IEnumerable<PersonaResponseDto>>> ObtenerTodas()
    {
        var usuarioId = ObtenerUsuarioId();

        var personas = await _context.Personas
            .AsNoTracking()
            .Where(p => p.UsuarioId == usuarioId)
            .Select(p => new PersonaResponseDto(
                p.Id,
                p.Nombre,
                p.FechaNacimiento,
                p.Email,
                p.DispositivoId,
                p.BateriaDispositivo,
                p.Ubicaciones
                    .OrderByDescending(u => u.FechaRegistro)
                    .Select(u => new UltimaUbicacionSummaryDto(
                        u.Latitud,
                        u.Longitud,
                        u.velocidadKM,
                        u.FechaRegistro))
                    .FirstOrDefault()
            ))
            .ToListAsync();

        return Ok(personas);
    }

    [HttpGet("{id:int}")]
    public async Task<ActionResult<PersonaResponseDto>> ObtenerPorId(int id)
    {
        var usuarioId = ObtenerUsuarioId();

        var persona = await _context.Personas
            .AsNoTracking()
            .Where(p => p.Id == id && p.UsuarioId == usuarioId)
            .Select(p => new PersonaResponseDto(
                p.Id,
                p.Nombre,
                p.FechaNacimiento,
                p.Email,
                p.DispositivoId,
                p.BateriaDispositivo,
                p.Ubicaciones
                    .OrderByDescending(u => u.FechaRegistro)
                    .Select(u => new UltimaUbicacionSummaryDto(
                        u.Latitud,
                        u.Longitud,
                        u.velocidadKM,
                        u.FechaRegistro))
                    .FirstOrDefault()
            ))
            .FirstOrDefaultAsync();

        if (persona is null)
            return NotFound(new { mensaje = "Persona no encontrada." });

        return Ok(persona);
    }

    [HttpPost]
    public async Task<ActionResult<PersonaResponseDto>> Crear(CreatePersonaDto dto)
    {
        var usuarioId = ObtenerUsuarioId();
        var dispositivoId = dto.DispositivoId.Trim();

        if (await _context.Personas.AnyAsync(p => p.DispositivoId == dispositivoId))
            return BadRequest(new { mensaje = $"El dispositivo '{dispositivoId}' ya está vinculado a otra persona." });

        var persona = new Persona
        {
            Nombre = dto.Nombre.Trim(),
            FechaNacimiento = dto.FechaNacimiento,
            Email = string.IsNullOrWhiteSpace(dto.Email) ? null : dto.Email.Trim(),
            DispositivoId = dispositivoId,
            BateriaDispositivo = dto.BateriaDispositivo,
            UsuarioId = usuarioId
        };

        _context.Personas.Add(persona);
        await _context.SaveChangesAsync();

        var response = new PersonaResponseDto(
            persona.Id,
            persona.Nombre,
            persona.FechaNacimiento,
            persona.Email,
            persona.DispositivoId,
            persona.BateriaDispositivo,
            null
        );

        return CreatedAtAction(nameof(ObtenerPorId), new { id = persona.Id }, response);
    }

    [HttpPut("{id:int}")]
    public async Task<ActionResult<PersonaResponseDto>> Actualizar(int id, UpdatePersonaDto dto)
    {
        var usuarioId = ObtenerUsuarioId();

        var persona = await _context.Personas
            .FirstOrDefaultAsync(p => p.Id == id && p.UsuarioId == usuarioId);

        if (persona is null)
            return NotFound(new { mensaje = "Persona no encontrada." });

        var dispositivoId = dto.DispositivoId.Trim();

        if (await _context.Personas.AnyAsync(p => p.DispositivoId == dispositivoId && p.Id != id))
            return BadRequest(new { mensaje = $"El dispositivo '{dispositivoId}' ya está vinculado a otra persona." });

        persona.Nombre = dto.Nombre.Trim();
        persona.FechaNacimiento = dto.FechaNacimiento;
        persona.Email = string.IsNullOrWhiteSpace(dto.Email) ? null : dto.Email.Trim();
        persona.DispositivoId = dispositivoId;
        persona.BateriaDispositivo = dto.BateriaDispositivo;

        await _context.SaveChangesAsync();

        var ultimaUbicacion = await _context.Ubicaciones
            .AsNoTracking()
            .Where(u => u.PersonaId == persona.Id)
            .OrderByDescending(u => u.FechaRegistro)
            .Select(u => new UltimaUbicacionSummaryDto(
                u.Latitud,
                u.Longitud,
                u.velocidadKM,
                u.FechaRegistro))
            .FirstOrDefaultAsync();

        return Ok(new PersonaResponseDto(
            persona.Id,
            persona.Nombre,
            persona.FechaNacimiento,
            persona.Email,
            persona.DispositivoId,
            persona.BateriaDispositivo,
            ultimaUbicacion
        ));
    }

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Eliminar(int id)
    {
        var usuarioId = ObtenerUsuarioId();

        var persona = await _context.Personas
            .FirstOrDefaultAsync(p => p.Id == id && p.UsuarioId == usuarioId);

        if (persona is null)
            return NotFound(new { mensaje = "Persona no encontrada." });

        _context.Personas.Remove(persona);
        await _context.SaveChangesAsync();

        return NoContent();
    }
}
