namespace MiPrimeraApi.Models;

public class Persona
{
    public int Id { get; set; }
    public string Nombre { get; set; } = string.Empty;
    public DateOnly FechaNacimiento { get; set; } // Ideal para calcular la edad
    public string? Email { get; set; } // Opcional por si es un niño o adulto mayor sin correo
    public string DispositivoId { get; set; } = string.Empty; // Identificador único del dispositivo móvil de la persona
    public int BateriaDispositivo { get; set; } = 100; // Nivel de batería del dispositivo móvil de la persona



    // Llave foránea hacia Usuario
    public int UsuarioId { get; set; }
    public Usuario Usuario { get; set; } = null!;

    // Relaciones
    public List<Ubicacion> Ubicaciones { get; set; } = new();
    public List<Geocerca> Geocercas { get; set; } = new();
}