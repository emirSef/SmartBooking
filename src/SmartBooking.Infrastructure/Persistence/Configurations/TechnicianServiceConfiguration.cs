using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class TechnicianServiceConfiguration : IEntityTypeConfiguration<TechnicianService>
{
    public void Configure(EntityTypeBuilder<TechnicianService> builder)
    {
        builder.HasKey(ts => new { ts.TechnicianId, ts.ServiceId });

        builder.HasOne(ts => ts.Technician)
            .WithMany(t => t.TechnicianServices)
            .HasForeignKey(ts => ts.TechnicianId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(ts => ts.Service)
            .WithMany(s => s.TechnicianServices)
            .HasForeignKey(ts => ts.ServiceId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasData(
            new TechnicianService { TechnicianId = SeedConstants.Technician1Id, ServiceId = SeedConstants.ServicePcDiagnosticId, IsActive = true },
            new TechnicianService { TechnicianId = SeedConstants.Technician1Id, ServiceId = SeedConstants.ServiceComputerRepairId, IsActive = true },
            new TechnicianService { TechnicianId = SeedConstants.Technician1Id, ServiceId = SeedConstants.ServiceHardwareUpgradeId, IsActive = true },
            new TechnicianService { TechnicianId = SeedConstants.Technician2Id, ServiceId = SeedConstants.ServiceSoftwareInstallationId, IsActive = true },
            new TechnicianService { TechnicianId = SeedConstants.Technician2Id, ServiceId = SeedConstants.ServiceNetworkSetupId, IsActive = true },
            new TechnicianService { TechnicianId = SeedConstants.Technician2Id, ServiceId = SeedConstants.ServicePcDiagnosticId, IsActive = true },
            new TechnicianService { TechnicianId = SeedConstants.Technician3Id, ServiceId = SeedConstants.ServiceMaintenanceId, IsActive = true },
            new TechnicianService { TechnicianId = SeedConstants.Technician3Id, ServiceId = SeedConstants.ServiceHardwareUpgradeId, IsActive = true },
            new TechnicianService { TechnicianId = SeedConstants.Technician3Id, ServiceId = SeedConstants.ServiceComputerRepairId, IsActive = true });
    }
}
