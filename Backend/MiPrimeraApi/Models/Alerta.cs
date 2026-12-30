namespace MiPrimeraApi.Models;

public class Alerta
{
    public int Id { get; set; }
    public DateTime FechaAlerta { get; set; } = DateTime.UtcNow;

    public bool Leida { get; set; } = false; // Indica si la alerta ha sido leída por el usuario
    public double Latitud { get; set; }
    public double Longitud { get; set; }

    // Llave foránea hacia Geocerca (a través de ella ya sabes de qué Persona es)
    public int GeocercaId { get; set; }
    public Geocerca Geocerca { get; set; } = null!;
}