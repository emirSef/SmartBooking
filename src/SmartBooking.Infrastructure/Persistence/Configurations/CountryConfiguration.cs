using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class CountryConfiguration : IEntityTypeConfiguration<Country>
{
    public void Configure(EntityTypeBuilder<Country> builder)
    {
        builder.HasKey(c => c.Id);

        builder.Property(c => c.Name)
            .IsRequired()
            .HasMaxLength(200);

        builder.Property(c => c.IsoCode)
            .IsRequired()
            .HasMaxLength(3);

        builder.HasIndex(c => c.IsoCode)
            .IsUnique();

        builder.HasData(
            new Country
            {
                Id = SeedConstants.CountryId,
                Name = "Bosnia and Herzegovina",
                IsoCode = "BA",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            });
    }
}
