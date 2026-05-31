using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class CityConfiguration : IEntityTypeConfiguration<City>
{
    public void Configure(EntityTypeBuilder<City> builder)
    {
        builder.HasKey(c => c.Id);

        builder.Property(c => c.Name)
            .IsRequired()
            .HasMaxLength(200);

        builder.HasOne(c => c.Country)
            .WithMany(co => co.Cities)
            .HasForeignKey(c => c.CountryId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasData(
            new City
            {
                Id = SeedConstants.CitySarajevoId,
                CountryId = SeedConstants.CountryId,
                Name = "Sarajevo",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new City
            {
                Id = SeedConstants.CityMostarId,
                CountryId = SeedConstants.CountryId,
                Name = "Mostar",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new City
            {
                Id = SeedConstants.CityTuzlaId,
                CountryId = SeedConstants.CountryId,
                Name = "Tuzla",
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            });
    }
}
