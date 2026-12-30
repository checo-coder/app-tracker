namespace MiPrimeraApi.Models;

public class Usuario
{
    public int Id { get; set; }
    public string Nombre { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
    public DateTime FechaCreacion { get; set; } = DateTime.UtcNow;

    public string? fcmToken { get; set; }

    // Propiedad de navegación: personas a cargo de este usuario
    public List<Persona> Personas { get; set; } = new();
}