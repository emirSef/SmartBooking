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
    public Guid? PaymentId { get; set; }
    public int? PaymentStatusId { get; set; }
    public string? PaymentStatusName { get; set; }
    public int? PaymentMethodId { get; set; }
    public string? PaymentMethodName { get; set; }
    public decimal? PaymentAmount { get; set; }
    public string? PaymentCurrency { get; set; }
    public decimal? PaymentChargedAmount { get; set; }
    public string? PaymentChargedCurrency { get; set; }
    public decimal? PaymentExchangeRate { get; set; }
    public IReadOnlyList<PaymentHistoryItemDto> PaymentHistory { get; set; } = Array.Empty<PaymentHistoryItemDto>();
}
