using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class TechnicianAvailabilityConfiguration : IEntityTypeConfiguration<TechnicianAvailability>
{
    public void Configure(EntityTypeBuilder<TechnicianAvailability> builder)
    {
        builder.HasKey(ta => ta.Id);

        builder.HasOne(ta => ta.Technician)
            .WithMany(t => t.Availabilities)
            .HasForeignKey(ta => ta.TechnicianId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(ta => new { ta.TechnicianId, ta.DayOfWeek, ta.StartTime, ta.EndTime })
            .IsUnique();

        builder.HasData(
            CreateAvailability(SeedConstants.Tech1AvailabilityMonId, SeedConstants.Technician1Id, DayOfWeek.Monday),
            CreateAvailability(SeedConstants.Tech1AvailabilityTueId, SeedConstants.Technician1Id, DayOfWeek.Tuesday),
            CreateAvailability(SeedConstants.Tech1AvailabilityWedId, SeedConstants.Technician1Id, DayOfWeek.Wednesday),
            CreateAvailability(SeedConstants.Tech1AvailabilityThuId, SeedConstants.Technician1Id, DayOfWeek.Thursday),
            CreateAvailability(SeedConstants.Tech1AvailabilityFriId, SeedConstants.Technician1Id, DayOfWeek.Friday),
            CreateAvailability(SeedConstants.Tech2AvailabilityMonId, SeedConstants.Technician2Id, DayOfWeek.Monday),
            CreateAvailability(SeedConstants.Tech2AvailabilityTueId, SeedConstants.Technician2Id, DayOfWeek.Tuesday),
            CreateAvailability(SeedConstants.Tech2AvailabilityWedId, SeedConstants.Technician2Id, DayOfWeek.Wednesday),
            CreateAvailability(SeedConstants.Tech2AvailabilityThuId, SeedConstants.Technician2Id, DayOfWeek.Thursday),
            CreateAvailability(SeedConstants.Tech2AvailabilityFriId, SeedConstants.Technician2Id, DayOfWeek.Friday),
            CreateAvailability(SeedConstants.Tech3AvailabilityMonId, SeedConstants.Technician3Id, DayOfWeek.Monday),
            CreateAvailability(SeedConstants.Tech3AvailabilityTueId, SeedConstants.Technician3Id, DayOfWeek.Tuesday),
            CreateAvailability(SeedConstants.Tech3AvailabilityWedId, SeedConstants.Technician3Id, DayOfWeek.Wednesday),
            CreateAvailability(SeedConstants.Tech3AvailabilityThuId, SeedConstants.Technician3Id, DayOfWeek.Thursday),
            CreateAvailability(SeedConstants.Tech3AvailabilityFriId, SeedConstants.Technician3Id, DayOfWeek.Friday));
    }

    private static TechnicianAvailability CreateAvailability(Guid id, Guid technicianId, DayOfWeek dayOfWeek)
    {
        return new TechnicianAvailability
        {
            Id = id,
            TechnicianId = technicianId,
            DayOfWeek = dayOfWeek,
            StartTime = SeedConstants.WorkDayStart,
            EndTime = SeedConstants.WorkDayEnd,
            IsAvailable = true,
            CreatedAt = SeedConstants.SeedDate
        };
    }
}
