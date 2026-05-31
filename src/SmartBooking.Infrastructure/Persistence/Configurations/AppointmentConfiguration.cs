using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class AppointmentConfiguration : IEntityTypeConfiguration<Appointment>
{
    public void Configure(EntityTypeBuilder<Appointment> builder)
    {
        builder.HasKey(a => a.Id);

        builder.Property(a => a.Notes)
            .HasMaxLength(1000);

        builder.Property(a => a.CancellationReason)
            .HasMaxLength(500);

        builder.HasOne(a => a.Customer)
            .WithMany(u => u.Appointments)
            .HasForeignKey(a => a.CustomerId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(a => a.Service)
            .WithMany(s => s.Appointments)
            .HasForeignKey(a => a.ServiceId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(a => a.Technician)
            .WithMany(t => t.Appointments)
            .HasForeignKey(a => a.TechnicianId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasOne(a => a.AppointmentStatus)
            .WithMany(s => s.Appointments)
            .HasForeignKey(a => a.AppointmentStatusId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(a => a.ApprovedByUser)
            .WithMany()
            .HasForeignKey(a => a.ApprovedByUserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(a => a.CancelledByUser)
            .WithMany()
            .HasForeignKey(a => a.CancelledByUserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasData(
            new Appointment
            {
                Id = SeedConstants.AppointmentConfirmedUnpaidId,
                CustomerId = SeedConstants.Customer1UserId,
                ServiceId = SeedConstants.ServiceComputerRepairId,
                TechnicianId = SeedConstants.Technician1Id,
                AppointmentStatusId = 2,
                StartAt = new DateTime(2026, 6, 18, 9, 0, 0, DateTimeKind.Utc),
                EndAt = new DateTime(2026, 6, 18, 10, 0, 0, DateTimeKind.Utc),
                Notes = "Seed confirmed appointment eligible for Stripe payment.",
                CreatedAt = SeedConstants.SeedDate
            },
            new Appointment
            {
                Id = SeedConstants.AppointmentConfirmedWithPaymentId,
                CustomerId = SeedConstants.Customer1UserId,
                ServiceId = SeedConstants.ServicePcDiagnosticId,
                TechnicianId = SeedConstants.Technician1Id,
                AppointmentStatusId = 2,
                StartAt = new DateTime(2026, 6, 20, 11, 0, 0, DateTimeKind.Utc),
                EndAt = new DateTime(2026, 6, 20, 11, 30, 0, DateTimeKind.Utc),
                Notes = "Seed confirmed appointment with unpaid payment record.",
                CreatedAt = SeedConstants.SeedDate
            },
            new Appointment
            {
                Id = SeedConstants.AppointmentCompletedPaidId,
                CustomerId = SeedConstants.Customer2UserId,
                ServiceId = SeedConstants.ServiceMaintenanceId,
                TechnicianId = SeedConstants.Technician2Id,
                AppointmentStatusId = 4,
                StartAt = new DateTime(2026, 5, 10, 14, 0, 0, DateTimeKind.Utc),
                EndAt = new DateTime(2026, 5, 10, 15, 0, 0, DateTimeKind.Utc),
                Notes = "Seed completed appointment with paid payment.",
                CreatedAt = SeedConstants.SeedDate
            });
    }
}
