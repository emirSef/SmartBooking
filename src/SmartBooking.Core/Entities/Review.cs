using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class Review : BaseEntity
{
    public Guid AppointmentId { get; set; }
    public Guid UserId { get; set; }
    public Guid ServiceId { get; set; }
    public int Rating { get; set; }
    public string? Comment { get; set; }
    public bool IsApproved { get; set; }

    public Appointment Appointment { get; set; } = null!;
    public User User { get; set; } = null!;
    public Service Service { get; set; } = null!;
}
