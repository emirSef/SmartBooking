using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class RecommendationLog : BaseEntity
{
    public Guid UserId { get; set; }
    public Guid? ServiceId { get; set; }
    public string RecommendationType { get; set; } = string.Empty;
    public decimal? Score { get; set; }
    public string? Context { get; set; }

    public User User { get; set; } = null!;
    public Service? Service { get; set; }
}
