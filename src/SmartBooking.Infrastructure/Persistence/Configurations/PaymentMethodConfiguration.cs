using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class PaymentMethodConfiguration : IEntityTypeConfiguration<PaymentMethod>
{
    public void Configure(EntityTypeBuilder<PaymentMethod> builder)
    {
        builder.HasKey(pm => pm.Id);

        builder.Property(pm => pm.Name)
            .IsRequired()
            .HasMaxLength(100);

        builder.Property(pm => pm.Code)
            .IsRequired()
            .HasMaxLength(50);

        builder.HasIndex(pm => pm.Code)
            .IsUnique();

        builder.HasData(
            new PaymentMethod { Id = 1, Name = "Cash", Code = "CASH", IsActive = true },
            new PaymentMethod { Id = 2, Name = "Card", Code = "CARD", IsActive = true },
            new PaymentMethod { Id = 3, Name = "PayPal", Code = "PAYPAL", IsActive = true },
            new PaymentMethod { Id = 4, Name = "Stripe", Code = "STRIPE", IsActive = true });
    }
}
