using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;
using SmartBooking.Infrastructure.Persistence.Seed;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class UserRoleConfiguration : IEntityTypeConfiguration<UserRole>
{
    public void Configure(EntityTypeBuilder<UserRole> builder)
    {
        builder.HasKey(ur => new { ur.UserId, ur.RoleId });

        builder.HasOne(ur => ur.User)
            .WithMany(u => u.UserRoles)
            .HasForeignKey(ur => ur.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(ur => ur.Role)
            .WithMany(r => r.UserRoles)
            .HasForeignKey(ur => ur.RoleId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasData(
            new UserRole { UserId = SeedConstants.AdminUserId, RoleId = SeedConstants.RoleAdminId, AssignedAt = SeedConstants.SeedDate },
            new UserRole { UserId = SeedConstants.Customer1UserId, RoleId = SeedConstants.RoleCustomerId, AssignedAt = SeedConstants.SeedDate },
            new UserRole { UserId = SeedConstants.Customer2UserId, RoleId = SeedConstants.RoleCustomerId, AssignedAt = SeedConstants.SeedDate },
            new UserRole { UserId = SeedConstants.Tech1UserId, RoleId = SeedConstants.RoleTechnicianId, AssignedAt = SeedConstants.SeedDate },
            new UserRole { UserId = SeedConstants.Tech2UserId, RoleId = SeedConstants.RoleTechnicianId, AssignedAt = SeedConstants.SeedDate },
            new UserRole { UserId = SeedConstants.Tech3UserId, RoleId = SeedConstants.RoleTechnicianId, AssignedAt = SeedConstants.SeedDate });
    }
}
