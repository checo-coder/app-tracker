namespace MiPrimeraApi.Models;

public enum EstadoGeocerca
{
    Inactivo = 0,
    Activo = 1
}

public class Geocerca
{
    public int Id { get; set; }
    public string Nombre { get; set; } = string.Empty;
    public double Latitud { get; set; }
    public double Longitud { get; set; }
    public double RadioMetros { get; set; } = 50; // Radio de la zona prohibida
    public EstadoGeocerca Estado { get; set; } = EstadoGeocerca.Activo;

    public string Color { get; set; } = "#FF0000"; // Color de la geocerca en formato hexadecimal (por defecto rojo)

    // Llave foránea hacia Persona
    public int PersonaId { get; set; }
    public Persona Persona { get; set; } = null!;

    // Alertas disparadas por esta geocerca
    public List<Alerta> Alertas { get; set; } = new();
}