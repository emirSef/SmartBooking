namespace SmartBooking.Application.DTOs;

public class StripePaymentIntentDto
{
    public Guid PaymentId { get; set; }
    public Guid AppointmentId { get; set; }
    public string PaymentIntentId { get; set; } = string.Empty;
    public string ClientSecret { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "KM";
    public string StripeCurrency { get; set; } = "eur";
    public string Status { get; set; } = string.Empty;
}
