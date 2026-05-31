namespace SmartBooking.Application.DTOs;

public class AppointmentDetailsDto : AppointmentDto
{
    public string? CancellationReason { get; set; }
    public Guid? ApprovedByUserId { get; set; }
    public DateTime? ApprovedAt { get; set; }
    public Guid? CancelledByUserId { get; set; }
    public DateTime? CancelledAt { get; set; }
    public decimal ServicePrice { get; set; }
    public int ServiceDurationMinutes { get; set; }
    public int? PaymentStatusId { get; set; }
    public string? PaymentStatusName { get; set; }
}
