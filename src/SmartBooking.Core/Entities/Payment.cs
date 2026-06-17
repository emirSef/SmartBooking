using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class Payment : BaseEntity
{
    public Guid AppointmentId { get; set; }
    public int PaymentMethodId { get; set; }
    public int PaymentStatusId { get; set; }

    /// <summary>Amount shown to the user (display currency, e.g. KM).</summary>
    public decimal Amount { get; set; }

    /// <summary>Display currency shown to the user (e.g. KM).</summary>
    public string Currency { get; set; } = "KM";

    /// <summary>Amount actually charged by the payment provider (e.g. EUR for Stripe).</summary>
    public decimal? ChargedAmount { get; set; }

    /// <summary>Currency actually charged by the payment provider.</summary>
    public string? ChargedCurrency { get; set; }

    /// <summary>Exchange rate used at payment time (display units per 1 charged unit).</summary>
    public decimal? ExchangeRate { get; set; }

    public string? TransactionReference { get; set; }
    public string? FailureReason { get; set; }
    public string? RefundReason { get; set; }
    public DateTime? PaidAt { get; set; }
    public DateTime? RefundedAt { get; set; }

    public Appointment Appointment { get; set; } = null!;
    public PaymentMethod PaymentMethod { get; set; } = null!;
    public PaymentStatus PaymentStatus { get; set; } = null!;
}
