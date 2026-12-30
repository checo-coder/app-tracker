using Microsoft.EntityFrameworkCore;
using MiPrimeraApi.Models;

namespace MiPrimeraApi.Data;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    public DbSet<Usuario> Usuarios { get; set; }
    public DbSet<Persona> Personas { get; set; }
    public DbSet<Ubicacion> Ubicaciones { get; set; }
    public DbSet<Geocerca> Geocercas { get; set; }
    public DbSet<Alerta> Alertas { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        // Guarda el enum como texto ("Activo" / "Inactivo") en Oracle en lugar de 0 y 1
        modelBuilder.Entity<Geocerca>()
            .Property(g => g.Estado)
            .HasConversion<string>();

        modelBuilder.Entity<Usuario>()
        .HasIndex(u => u.Email)
        .IsUnique();
    }
}