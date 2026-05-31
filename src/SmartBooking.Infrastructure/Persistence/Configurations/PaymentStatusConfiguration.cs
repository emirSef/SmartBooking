using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class PaymentStatusConfiguration : IEntityTypeConfiguration<PaymentStatus>
{
    public void Configure(EntityTypeBuilder<PaymentStatus> builder)
    {
        builder.HasKey(ps => ps.Id);

        builder.Property(ps => ps.Name)
            .IsRequired()
            .HasMaxLength(100);

        builder.Property(ps => ps.Code)
            .IsRequired()
            .HasMaxLength(50);

        builder.HasIndex(ps => ps.Code)
            .IsUnique();

        builder.HasData(
            new PaymentStatus { Id = 1, Name = "Unpaid", Code = "UNPAID", IsActive = true },
            new PaymentStatus { Id = 2, Name = "Paid", Code = "PAID", IsActive = true },
            new PaymentStatus { Id = 3, Name = "Failed", Code = "FAILED", IsActive = true },
            new PaymentStatus { Id = 4, Name = "Refunded", Code = "REFUNDED", IsActive = true });
    }
}
