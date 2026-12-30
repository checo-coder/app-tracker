using Microsoft.AspNetCore.Mvc;
using MiPrimeraApi.DTOs;
using MiPrimeraApi.Services;

namespace MiPrimeraApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IAuthService _authService;

    public AuthController(IAuthService authService)
    {
        _authService = authService;
    }

    [HttpPost("register")]
    public async Task<ActionResult<AuthResponseDto>> Register(RegisterDto dto)
    {
        var resultado = await _authService.RegistrarAsync(dto);

        if (resultado is null)
            return BadRequest(new { mensaje = "El correo ya está registrado." });

        return Created(string.Empty, resultado);
    }

    [HttpPost("login")]
    public async Task<ActionResult<AuthResponseDto>> Login(LoginDto dto)
    {
        var resultado = await _authService.LoginAsync(dto);

        if (resultado is null)
            return Unauthorized(new { mensaje = "Credenciales inválidas." });

        return Ok(resultado);
    }
}