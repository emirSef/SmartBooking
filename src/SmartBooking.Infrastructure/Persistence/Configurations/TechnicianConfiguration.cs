using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class TechnicianConfiguration : IEntityTypeConfiguration<Technician>
{
    public void Configure(EntityTypeBuilder<Technician> builder)
    {
        builder.HasKey(t => t.Id);

        builder.Property(t => t.Bio)
            .HasMaxLength(2000);

        builder.HasIndex(t => t.UserId)
            .IsUnique();

        builder.HasOne(t => t.User)
            .WithOne(u => u.Technician)
            .HasForeignKey<Technician>(t => t.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasData(
            new Technician
            {
                Id = SeedConstants.Technician1Id,
                UserId = SeedConstants.Tech1UserId,
                Bio = "Specialist in PC diagnostics and hardware repair.",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new Technician
            {
                Id = SeedConstants.Technician2Id,
                UserId = SeedConstants.Tech2UserId,
                Bio = "Expert in software installation and network setup.",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new Technician
            {
                Id = SeedConstants.Technician3Id,
                UserId = SeedConstants.Tech3UserId,
                Bio = "Focused on maintenance services and hardware upgrades.",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            });
    }
}
