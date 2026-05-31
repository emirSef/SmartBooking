using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class RoleConfiguration : IEntityTypeConfiguration<Role>
{
    public void Configure(EntityTypeBuilder<Role> builder)
    {
        builder.HasKey(r => r.Id);

        builder.Property(r => r.Name)
            .IsRequired()
            .HasMaxLength(100);

        builder.Property(r => r.Code)
            .IsRequired()
            .HasMaxLength(50);

        builder.HasIndex(r => r.Code)
            .IsUnique();

        builder.HasData(
            new Role { Id = 1, Name = "Admin", Code = "ADMIN", IsActive = true },
            new Role { Id = 2, Name = "Customer", Code = "CUSTOMER", IsActive = true },
            new Role { Id = 3, Name = "Technician", Code = "TECHNICIAN", IsActive = true });
    }
}
