using FamilyShield.Models;
using Microsoft.EntityFrameworkCore;

namespace FamilyShield.Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<User> Users => Set<User>();
    public DbSet<EmergencyContact> EmergencyContacts => Set<EmergencyContact>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<User>(entity =>
        {
            entity.Property(u => u.FullName).HasMaxLength(100);
            entity.Property(u => u.Phone).HasMaxLength(11);
            entity.Property(u => u.Email).HasMaxLength(254);
            entity.Property(u => u.Keyword).HasMaxLength(50);
        });

        modelBuilder.Entity<EmergencyContact>(entity =>
        {
            entity.Property(c => c.Name).HasMaxLength(100);
            entity.Property(c => c.Phone).HasMaxLength(11);
            entity.Property(c => c.Relationship).HasMaxLength(50);
            entity.HasIndex(c => c.UserId);
        });
    }
}
