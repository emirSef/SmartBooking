using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class AppointmentStatusConfiguration : IEntityTypeConfiguration<AppointmentStatus>
{
    public void Configure(EntityTypeBuilder<AppointmentStatus> builder)
    {
        builder.HasKey(s => s.Id);

        builder.Property(s => s.Name)
            .IsRequired()
            .HasMaxLength(100);

        builder.Property(s => s.Code)
            .IsRequired()
            .HasMaxLength(50);

        builder.HasIndex(s => s.Code)
            .IsUnique();

        builder.HasData(
            new AppointmentStatus { Id = 1, Name = "Pending", Code = "PENDING", IsActive = true },
            new AppointmentStatus { Id = 2, Name = "Confirmed", Code = "CONFIRMED", IsActive = true },
            new AppointmentStatus { Id = 3, Name = "InProgress", Code = "IN_PROGRESS", IsActive = true },
            new AppointmentStatus { Id = 4, Name = "Completed", Code = "COMPLETED", IsActive = true },
            new AppointmentStatus { Id = 5, Name = "Cancelled", Code = "CANCELLED", IsActive = true });
    }
}
