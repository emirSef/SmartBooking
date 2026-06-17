using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public static class ReviewModerationStatuses
{
    public const string Pending = "Pending";
    public const string Approved = "Approved";
    public const string Rejected = "Rejected";
}

public class Review : BaseEntity
{
    public Guid AppointmentId { get; set; }
    public Guid UserId { get; set; }
    public Guid ServiceId { get; set; }
    public int Rating { get; set; }
    public string? Comment { get; set; }
    public bool IsApproved { get; set; }

    /// <summary>Moderation status: Pending, Approved or Rejected. Rejected reviews are kept for audit.</summary>
    public string ModerationStatus { get; set; } = ReviewModerationStatuses.Pending;
    public string? RejectionReason { get; set; }
    public Guid? ModeratedByUserId { get; set; }
    public DateTime? ModeratedAt { get; set; }

    public Appointment Appointment { get; set; } = null!;
    public User User { get; set; } = null!;
    public Service Service { get; set; } = null!;
}
