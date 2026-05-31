using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using SmartBooking.Core.Entities;

namespace SmartBooking.Infrastructure.Persistence.Configurations;

public class RecommendationLogConfiguration : IEntityTypeConfiguration<RecommendationLog>
{
    public void Configure(EntityTypeBuilder<RecommendationLog> builder)
    {
        builder.HasKey(r => r.Id);

        builder.Property(r => r.RecommendationType)
            .IsRequired()
            .HasMaxLength(100);

        builder.Property(r => r.Score)
            .HasPrecision(18, 4);

        builder.Property(r => r.Context)
            .HasMaxLength(2000);

        builder.HasOne(r => r.User)
            .WithMany(u => u.RecommendationLogs)
            .HasForeignKey(r => r.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(r => r.Service)
            .WithMany(s => s.RecommendationLogs)
            .HasForeignKey(r => r.ServiceId)
            .OnDelete(DeleteBehavior.SetNull);
    }
}
