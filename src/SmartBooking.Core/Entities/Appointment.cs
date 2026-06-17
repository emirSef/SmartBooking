using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class Appointment : BaseEntity
{
    public Guid CustomerId { get; set; }
    public Guid ServiceId { get; set; }
    public Guid? TechnicianId { get; set; }
    public int AppointmentStatusId { get; set; }
    public DateTime StartAt { get; set; }
    public DateTime EndAt { get; set; }
    public string? Notes { get; set; }
    public string? CancellationReason { get; set; }
    public Guid? ApprovedByUserId { get; set; }
    public DateTime? ApprovedAt { get; set; }
    public Guid? CancelledByUserId { get; set; }
    public DateTime? CancelledAt { get; set; }

    public User Customer { get; set; } = null!;
    public Service Service { get; set; } = null!;
    public Technician? Technician { get; set; }
    public AppointmentStatus AppointmentStatus { get; set; } = null!;
    public User? ApprovedByUser { get; set; }
    public User? CancelledByUser { get; set; }
    public ICollection<Payment> Payments { get; set; } = new List<Payment>();
    public Review? Review { get; set; }

    /// <summary>The most recent (active) payment attempt. Older records are kept as financial history.</summary>
    public Payment? LatestPayment => Payments
        .OrderByDescending(p => p.CreatedAt)
        .FirstOrDefault();
}
