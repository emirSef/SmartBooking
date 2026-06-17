using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class PaymentConfiguration : IEntityTypeConfiguration<Payment>
{
    public void Configure(EntityTypeBuilder<Payment> builder)
    {
        builder.HasKey(p => p.Id);

        builder.Property(p => p.Amount)
            .HasPrecision(18, 2);

        builder.Property(p => p.Currency)
            .HasMaxLength(10)
            .HasDefaultValue("KM");

        builder.Property(p => p.ChargedAmount)
            .HasPrecision(18, 2);

        builder.Property(p => p.ChargedCurrency)
            .HasMaxLength(10);

        builder.Property(p => p.ExchangeRate)
            .HasPrecision(18, 6);

        builder.Property(p => p.TransactionReference)
            .HasMaxLength(200);

        builder.Property(p => p.FailureReason)
            .HasMaxLength(500);

        builder.Property(p => p.RefundReason)
            .HasMaxLength(500);

        // Non-unique: an appointment can have multiple payment records (e.g. paid -> refunded -> paid again).
        builder.HasIndex(p => p.AppointmentId);

        builder.HasOne(p => p.Appointment)
            .WithMany(a => a.Payments)
            .HasForeignKey(p => p.AppointmentId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(p => p.PaymentMethod)
            .WithMany(pm => pm.Payments)
            .HasForeignKey(p => p.PaymentMethodId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(p => p.PaymentStatus)
            .WithMany(ps => ps.Payments)
            .HasForeignKey(p => p.PaymentStatusId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasData(
            new Payment
            {
                Id = SeedConstants.PaymentUnpaidId,
                AppointmentId = SeedConstants.AppointmentConfirmedWithPaymentId,
                PaymentMethodId = 4,
                PaymentStatusId = 1,
                Amount = 30.00m,
                Currency = "KM",
                CreatedAt = SeedConstants.SeedDate
            },
            new Payment
            {
                Id = SeedConstants.PaymentPaidId,
                AppointmentId = SeedConstants.AppointmentCompletedPaidId,
                PaymentMethodId = 4,
                PaymentStatusId = 2,
                Amount = 35.00m,
                Currency = "KM",
                TransactionReference = "pi_seed_paid_payment_demo",
                PaidAt = new DateTime(2026, 5, 10, 15, 5, 0, DateTimeKind.Utc),
                CreatedAt = SeedConstants.SeedDate
            });
    }
}
