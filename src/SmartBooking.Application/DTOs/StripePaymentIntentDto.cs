namespace SmartBooking.Application.DTOs;

public class StripePaymentIntentDto
{
    public Guid PaymentId { get; set; }
    public Guid AppointmentId { get; set; }
    public string PaymentIntentId { get; set; } = string.Empty;
    public string ClientSecret { get; set; } = string.Empty;
    /// <summary>Amount shown to the user, in the display currency (KM).</summary>
    public decimal Amount { get; set; }

    /// <summary>Display currency (KM).</summary>
    public string Currency { get; set; } = "KM";

    /// <summary>Amount actually charged by Stripe, in <see cref="StripeCurrency"/>.</summary>
    public decimal ChargedAmount { get; set; }

    /// <summary>Currency actually charged by Stripe (e.g. eur).</summary>
    public string StripeCurrency { get; set; } = "eur";

    /// <summary>Exchange rate used: display units per 1 charged unit.</summary>
    public decimal ExchangeRate { get; set; } = 1m;

    public string Status { get; set; } = string.Empty;
}
