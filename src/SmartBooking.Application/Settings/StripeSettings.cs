namespace SmartBooking.Application.Settings;

public class StripeSettings
{
    public const string SectionName = "Stripe";

    public string SecretKey { get; set; } = string.Empty;
    public string PublishableKey { get; set; } = string.Empty;
    public string WebhookSecret { get; set; } = string.Empty;

    /// <summary>ISO currency code for Stripe charges (e.g. eur, bam).</summary>
    public string Currency { get; set; } = "eur";

    /// <summary>Currency shown in SmartBooking payment records.</summary>
    public string DisplayCurrency { get; set; } = "KM";

    /// <summary>
    /// Exchange rate: how many display-currency units equal 1 charge-currency unit.
    /// BAM (KM) is pegged to EUR at 1.95583 KM per 1 EUR.
    /// </summary>
    public decimal DisplayToChargeRate { get; set; } = 1.95583m;
}
