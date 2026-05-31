namespace SmartBooking.Application.Models;

public class StripeWebhookEvent
{
    public string Type { get; set; } = string.Empty;
    public string PaymentIntentId { get; set; } = string.Empty;
    public string? FailureReason { get; set; }
}
