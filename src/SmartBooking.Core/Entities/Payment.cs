using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class Payment : BaseEntity
{
    public Guid AppointmentId { get; set; }
    public int PaymentMethodId { get; set; }
    public int PaymentStatusId { get; set; }
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "KM";
    public string? TransactionReference { get; set; }
    public string? FailureReason { get; set; }
    public string? RefundReason { get; set; }
    public DateTime? PaidAt { get; set; }
    public DateTime? RefundedAt { get; set; }

    public Appointment Appointment { get; set; } = null!;
    public PaymentMethod PaymentMethod { get; set; } = null!;
    public PaymentStatus PaymentStatus { get; set; } = null!;
}
