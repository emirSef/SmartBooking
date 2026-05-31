using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class ServiceCategoryConfiguration : IEntityTypeConfiguration<ServiceCategory>
{
    public void Configure(EntityTypeBuilder<ServiceCategory> builder)
    {
        builder.HasKey(sc => sc.Id);

        builder.Property(sc => sc.Name)
            .IsRequired()
            .HasMaxLength(200);

        builder.Property(sc => sc.Description)
            .IsRequired()
            .HasMaxLength(1000);

        builder.HasData(
            new ServiceCategory
            {
                Id = SeedConstants.CategoryDiagnosticsId,
                Name = "Diagnostics",
                Description = "Device and system diagnostic services",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new ServiceCategory
            {
                Id = SeedConstants.CategoryRepairId,
                Name = "Repair",
                Description = "Computer and device repair services",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new ServiceCategory
            {
                Id = SeedConstants.CategoryHardwareId,
                Name = "Hardware",
                Description = "Hardware upgrade and replacement services",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new ServiceCategory
            {
                Id = SeedConstants.CategorySoftwareId,
                Name = "Software",
                Description = "Software installation and configuration services",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new ServiceCategory
            {
                Id = SeedConstants.CategoryNetworkId,
                Name = "Network",
                Description = "Network setup and troubleshooting services",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new ServiceCategory
            {
                Id = SeedConstants.CategoryMaintenanceId,
                Name = "Maintenance",
                Description = "Preventive maintenance and tune-up services",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            });
    }
}
