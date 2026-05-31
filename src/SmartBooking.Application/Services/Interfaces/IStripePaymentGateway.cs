using SmartBooking.Application.Models;

namespace SmartBooking.Application.Services.Interfaces;

public class StripePaymentIntentResult
{
    public string PaymentIntentId { get; set; } = string.Empty;
    public string ClientSecret { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
}

public class StripePaymentIntentStatusResult
{
    public string PaymentIntentId { get; set; } = string.Empty;
    public string Status { get; set; } = string.Empty;
}

public interface IStripePaymentGateway
{
    Task<StripePaymentIntentResult> CreatePaymentIntentAsync(
        decimal amount,
        IReadOnlyDictionary<string, string> metadata,
        CancellationToken cancellationToken = default);

    Task<StripePaymentIntentStatusResult> GetPaymentIntentAsync(
        string paymentIntentId,
        CancellationToken cancellationToken = default);

    Task CreateRefundAsync(
        string paymentIntentId,
        CancellationToken cancellationToken = default);

    StripeWebhookEvent ParseWebhookEvent(string json, string stripeSignature);
}
