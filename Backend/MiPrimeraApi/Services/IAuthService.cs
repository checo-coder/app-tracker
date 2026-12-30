using MiPrimeraApi.DTOs;

namespace MiPrimeraApi.Services;

public interface IAuthService
{
    Task<AuthResponseDto?> RegistrarAsync(RegisterDto dto);
    Task<AuthResponseDto?> LoginAsync(LoginDto dto);
}