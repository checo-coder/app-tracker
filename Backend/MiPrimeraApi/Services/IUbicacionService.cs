using MiPrimeraApi.DTOs;

namespace MiPrimeraApi.Services;

public interface IUbicacionService
{
    Task<RegistroUbicacionResultDto?> RegistrarUbicacionAsync(RegistrarUbicacionDto dto);
}
