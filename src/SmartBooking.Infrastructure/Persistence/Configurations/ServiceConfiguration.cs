using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class ServiceConfiguration : IEntityTypeConfiguration<Service>
{
    public void Configure(EntityTypeBuilder<Service> builder)
    {
        builder.HasKey(s => s.Id);

        builder.Property(s => s.Name)
            .IsRequired()
            .HasMaxLength(200);

        builder.Property(s => s.Description)
            .IsRequired()
            .HasMaxLength(1000);

        builder.Property(s => s.ImageUrl)
            .HasMaxLength(500);

        builder.Property(s => s.Price)
            .HasPrecision(18, 2);

        builder.HasOne(s => s.ServiceCategory)
            .WithMany(sc => sc.Services)
            .HasForeignKey(s => s.ServiceCategoryId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasData(
            new Service
            {
                Id = SeedConstants.ServicePcDiagnosticId,
                ServiceCategoryId = SeedConstants.CategoryDiagnosticsId,
                Name = "PC Diagnostic",
                Description = "Full hardware and software diagnostic check",
                Price = 30.00m,
                DurationMinutes = 60,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new Service
            {
                Id = SeedConstants.ServiceComputerRepairId,
                ServiceCategoryId = SeedConstants.CategoryRepairId,
                Name = "Computer Repair",
                Description = "Repair of desktop and laptop computers",
                Price = 50.00m,
                DurationMinutes = 120,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new Service
            {
                Id = SeedConstants.ServiceHardwareUpgradeId,
                ServiceCategoryId = SeedConstants.CategoryHardwareId,
                Name = "Hardware Upgrade",
                Description = "RAM, SSD, and component upgrades",
                Price = 80.00m,
                DurationMinutes = 90,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new Service
            {
                Id = SeedConstants.ServiceSoftwareInstallationId,
                ServiceCategoryId = SeedConstants.CategorySoftwareId,
                Name = "Software Installation",
                Description = "Operating system and application installation",
                Price = 40.00m,
                DurationMinutes = 75,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new Service
            {
                Id = SeedConstants.ServiceNetworkSetupId,
                ServiceCategoryId = SeedConstants.CategoryNetworkId,
                Name = "Network Setup",
                Description = "Home and office network configuration",
                Price = 60.00m,
                DurationMinutes = 90,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new Service
            {
                Id = SeedConstants.ServiceMaintenanceId,
                ServiceCategoryId = SeedConstants.CategoryMaintenanceId,
                Name = "Maintenance Service",
                Description = "Routine cleaning, updates, and optimization",
                Price = 35.00m,
                DurationMinutes = 60,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            });
    }
}
