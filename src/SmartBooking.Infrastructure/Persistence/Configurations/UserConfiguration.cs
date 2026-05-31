using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class UserConfiguration : IEntityTypeConfiguration<User>
{
    public void Configure(EntityTypeBuilder<User> builder)
    {
        builder.HasKey(u => u.Id);

        builder.Property(u => u.FirstName)
            .IsRequired()
            .HasMaxLength(100);

        builder.Property(u => u.LastName)
            .IsRequired()
            .HasMaxLength(100);

        builder.Property(u => u.Email)
            .IsRequired()
            .HasMaxLength(256);

        builder.Property(u => u.PasswordHash)
            .IsRequired()
            .HasMaxLength(512);

        builder.Property(u => u.PhoneNumber)
            .HasMaxLength(50);

        builder.HasIndex(u => u.Email)
            .IsUnique();

        builder.HasOne(u => u.City)
            .WithMany(c => c.Users)
            .HasForeignKey(u => u.CityId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasData(
            new User
            {
                Id = SeedConstants.AdminUserId,
                FirstName = "Admin",
                LastName = "User",
                Email = "admin@smartbooking.local",
                PasswordHash = SeedConstants.DemoPasswordHash,
                CityId = SeedConstants.CitySarajevoId,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new User
            {
                Id = SeedConstants.Customer1UserId,
                FirstName = "Amira",
                LastName = "Hodzic",
                Email = "customer1@smartbooking.local",
                PasswordHash = SeedConstants.DemoPasswordHash,
                CityId = SeedConstants.CitySarajevoId,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new User
            {
                Id = SeedConstants.Customer2UserId,
                FirstName = "Kenan",
                LastName = "Basic",
                Email = "customer2@smartbooking.local",
                PasswordHash = SeedConstants.DemoPasswordHash,
                CityId = SeedConstants.CityMostarId,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new User
            {
                Id = SeedConstants.Tech1UserId,
                FirstName = "Emir",
                LastName = "Kovacevic",
                Email = "tech1@smartbooking.local",
                PasswordHash = SeedConstants.DemoPasswordHash,
                CityId = SeedConstants.CitySarajevoId,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new User
            {
                Id = SeedConstants.Tech2UserId,
                FirstName = "Lejla",
                LastName = "Memic",
                Email = "tech2@smartbooking.local",
                PasswordHash = SeedConstants.DemoPasswordHash,
                CityId = SeedConstants.CityTuzlaId,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            },
            new User
            {
                Id = SeedConstants.Tech3UserId,
                FirstName = "Adnan",
                LastName = "Selimovic",
                Email = "tech3@smartbooking.local",
                PasswordHash = SeedConstants.DemoPasswordHash,
                CityId = SeedConstants.CityMostarId,
                IsActive = true,
                CreatedAt = SeedConstants.SeedDate
            });
    }
}
