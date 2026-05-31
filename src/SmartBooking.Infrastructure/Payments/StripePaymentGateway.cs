using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Models;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Application.Settings;
using Stripe;

namespace SmartBooking.Infrastructure.Payments;

public class StripePaymentGateway : IStripePaymentGateway
{
    public const string NotConfiguredMessage = "Stripe sandbox is not configured.";

    private static readonly HashSet<string> ZeroDecimalCurrencies = new(StringComparer.OrdinalIgnoreCase)
    {
        "bif", "clp", "djf", "gnf", "jpy", "kmf", "krw", "mga", "pyg", "rwf", "ugx", "vnd", "vuv", "xaf", "xof", "xpf"
    };

    private readonly StripeSettings _settings;
    private readonly ILogger<StripePaymentGateway> _logger;

    public StripePaymentGateway(
        IOptions<StripeSettings> settings,
        ILogger<StripePaymentGateway> logger)
    {
        _settings = settings.Value;
        _logger = logger;

        if (!string.IsNullOrWhiteSpace(_settings.SecretKey))
        {
            StripeConfiguration.ApiKey = _settings.SecretKey;
        }
    }

    public async Task<StripePaymentIntentResult> CreatePaymentIntentAsync(
        decimal amount,
        IReadOnlyDictionary<string, string> metadata,
        CancellationToken cancellationToken = default)
    {
        EnsureConfigured();

        try
        {
            var service = new PaymentIntentService();
            var options = new PaymentIntentCreateOptions
            {
                Amount = ConvertToStripeAmount(amount, _settings.Currency),
                Currency = _settings.Currency.ToLowerInvariant(),
                AutomaticPaymentMethods = new PaymentIntentAutomaticPaymentMethodsOptions
                {
                    Enabled = true
                },
                Metadata = metadata.ToDictionary(x => x.Key, x => x.Value)
            };

            var intent = await service.CreateAsync(options, cancellationToken: cancellationToken);

            return new StripePaymentIntentResult
            {
                PaymentIntentId = intent.Id,
                ClientSecret = intent.ClientSecret,
                Status = intent.Status
            };
        }
        catch (StripeException ex)
        {
            _logger.LogError(ex, "Stripe payment intent creation failed.");
            throw new ValidationException("Unable to start Stripe payment. Please try again.");
        }
    }

    public async Task<StripePaymentIntentStatusResult> GetPaymentIntentAsync(
        string paymentIntentId,
        CancellationToken cancellationToken = default)
    {
        EnsureConfigured();

        try
        {
            var service = new PaymentIntentService();
            var intent = await service.GetAsync(paymentIntentId, cancellationToken: cancellationToken);

            return new StripePaymentIntentStatusResult
            {
                PaymentIntentId = intent.Id,
                Status = intent.Status
            };
        }
        catch (StripeException ex)
        {
            _logger.LogError(ex, "Stripe payment intent lookup failed for {PaymentIntentId}.", paymentIntentId);
            throw new ValidationException("Unable to verify Stripe payment status.");
        }
    }

    public async Task CreateRefundAsync(string paymentIntentId, CancellationToken cancellationToken = default)
    {
        EnsureConfigured();

        try
        {
            var service = new RefundService();
            await service.CreateAsync(new RefundCreateOptions
            {
                PaymentIntent = paymentIntentId
            }, cancellationToken: cancellationToken);
        }
        catch (StripeException ex)
        {
            _logger.LogError(ex, "Stripe refund failed for {PaymentIntentId}.", paymentIntentId);
            throw new ValidationException("Stripe refund failed. Please try again.");
        }
    }

    public StripeWebhookEvent ParseWebhookEvent(string json, string stripeSignature)
    {
        EnsureWebhookConfigured();

        try
        {
            var stripeEvent = EventUtility.ConstructEvent(
                json,
                stripeSignature,
                _settings.WebhookSecret);

            if (stripeEvent.Data.Object is PaymentIntent paymentIntent)
            {
                return new StripeWebhookEvent
                {
                    Type = stripeEvent.Type,
                    PaymentIntentId = paymentIntent.Id,
                    FailureReason = paymentIntent.LastPaymentError?.Message
                };
            }

            if (stripeEvent.Data.Object is Charge charge)
            {
                return new StripeWebhookEvent
                {
                    Type = stripeEvent.Type,
                    PaymentIntentId = charge.PaymentIntentId ?? string.Empty,
                    FailureReason = charge.FailureMessage
                };
            }

            return new StripeWebhookEvent { Type = stripeEvent.Type };
        }
        catch (StripeException ex)
        {
            _logger.LogWarning(ex, "Invalid Stripe webhook signature.");
            throw new ValidationException("Invalid Stripe webhook signature.");
        }
    }

    private void EnsureConfigured()
    {
        if (string.IsNullOrWhiteSpace(_settings.SecretKey))
        {
            _logger.LogWarning("Stripe SecretKey is missing.");
            throw new ValidationException(NotConfiguredMessage);
        }
    }

    private void EnsureWebhookConfigured()
    {
        if (string.IsNullOrWhiteSpace(_settings.WebhookSecret))
        {
            _logger.LogWarning("Stripe WebhookSecret is missing.");
            throw new ValidationException(NotConfiguredMessage);
        }
    }

    internal static long ConvertToStripeAmount(decimal amount, string currency)
    {
        var normalizedCurrency = currency.ToLowerInvariant();

        if (ZeroDecimalCurrencies.Contains(normalizedCurrency))
        {
            return (long)Math.Round(amount, MidpointRounding.AwayFromZero);
        }

        return (long)Math.Round(amount * 100m, MidpointRounding.AwayFromZero);
    }
}
