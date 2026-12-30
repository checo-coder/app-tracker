namespace MiPrimeraApi.Models;

public class Ubicacion
{
    public int Id { get; set; }
    public double Latitud { get; set; }
    public double Longitud { get; set; }
    public DateTime FechaRegistro { get; set; } = DateTime.UtcNow;
    public double? velocidadKM { get; set; } // Velocidad en km/h, opcional
    

    // Llave foránea hacia Persona
    public int PersonaId { get; set; }
    public Persona Persona { get; set; } = null!;
}