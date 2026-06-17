using Microsoft.Extensions.Options;
using SmartBooking.Application.Common;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Interfaces;
using SmartBooking.Application.Messaging;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Application.Settings;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class StripePaymentService : IStripePaymentService
{
    private readonly IPaymentRepository _paymentRepository;
    private readonly IAppointmentRepository _appointmentRepository;
    private readonly IStripePaymentGateway _stripePaymentGateway;
    private readonly IMessagePublisher _messagePublisher;
    private readonly StripeSettings _stripeSettings;

    public StripePaymentService(
        IPaymentRepository paymentRepository,
        IAppointmentRepository appointmentRepository,
        IStripePaymentGateway stripePaymentGateway,
        IMessagePublisher messagePublisher,
        IOptions<StripeSettings> stripeSettings)
    {
        _paymentRepository = paymentRepository;
        _appointmentRepository = appointmentRepository;
        _stripePaymentGateway = stripePaymentGateway;
        _messagePublisher = messagePublisher;
        _stripeSettings = stripeSettings.Value;
    }

    public async Task<StripePaymentIntentDto> CreatePaymentIntentAsync(
        Guid appointmentId,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        if (currentUser.IsTechnician)
        {
            throw new ForbiddenException("Technicians cannot create Stripe payment intents.");
        }

        if (!currentUser.IsAdmin && !currentUser.IsCustomer)
        {
            throw new ForbiddenException("You are not allowed to create Stripe payment intents.");
        }

        var appointment = await _appointmentRepository.GetDetailsByIdAsync(appointmentId, cancellationToken)
            ?? throw new NotFoundException("Appointment not found.");

        if (!currentUser.IsAdmin && appointment.CustomerId != currentUser.UserId)
        {
            throw new ForbiddenException("You can only create payment intents for your own appointments.");
        }

        ValidateAppointmentForStripePayment(appointment);

        var existingPayment = await _paymentRepository.GetByAppointmentIdAsync(appointmentId, cancellationToken);
        if (existingPayment?.PaymentStatusId == PaymentStatuses.Paid)
        {
            throw new ConflictException("Payment is already completed for this appointment.");
        }

        // The service price is stored in the display currency (KM). Stripe charges
        // in _stripeSettings.Currency (EUR), so the amount must be converted before
        // it is sent to Stripe. Both amounts and the rate are stored on the payment.
        var displayAmount = appointment.Service.Price;
        var (chargedAmount, exchangeRate) = ConvertToChargeAmount(displayAmount);

        var payment = await GetOrCreateStripePaymentAsync(
            existingPayment, appointmentId, displayAmount, chargedAmount, exchangeRate, cancellationToken);

        var metadata = new Dictionary<string, string>
        {
            ["paymentId"] = payment.Id.ToString(),
            ["appointmentId"] = appointmentId.ToString(),
            ["displayAmount"] = $"{displayAmount} {_stripeSettings.DisplayCurrency}",
            ["exchangeRate"] = exchangeRate.ToString("0.######")
        };

        StripePaymentIntentResult intent;
        try
        {
            intent = await _stripePaymentGateway.CreatePaymentIntentAsync(chargedAmount, metadata, cancellationToken);
        }
        catch (ValidationException)
        {
            throw;
        }
        catch (Exception)
        {
            throw new ValidationException("Unable to start Stripe payment. Please try again.");
        }

        payment.TransactionReference = intent.PaymentIntentId;
        payment.UpdatedAt = DateTime.UtcNow;
        _paymentRepository.Update(payment);
        await _paymentRepository.SaveChangesAsync(cancellationToken);

        return new StripePaymentIntentDto
        {
            PaymentId = payment.Id,
            AppointmentId = appointmentId,
            PaymentIntentId = intent.PaymentIntentId,
            ClientSecret = intent.ClientSecret,
            Amount = displayAmount,
            Currency = _stripeSettings.DisplayCurrency,
            ChargedAmount = chargedAmount,
            StripeCurrency = _stripeSettings.Currency.ToLowerInvariant(),
            ExchangeRate = exchangeRate,
            Status = intent.Status
        };
    }

    private (decimal ChargedAmount, decimal ExchangeRate) ConvertToChargeAmount(decimal displayAmount)
    {
        if (string.Equals(_stripeSettings.Currency, _stripeSettings.DisplayCurrency, StringComparison.OrdinalIgnoreCase))
        {
            return (displayAmount, 1m);
        }

        var rate = _stripeSettings.DisplayToChargeRate;
        if (rate <= 0)
        {
            throw new ValidationException("Stripe exchange rate is not configured correctly.");
        }

        return (Math.Round(displayAmount / rate, 2, MidpointRounding.AwayFromZero), rate);
    }

    public async Task HandleWebhookAsync(
        string json,
        string stripeSignature,
        CancellationToken cancellationToken = default)
    {
        StripeWebhookEvent stripeEvent;
        try
        {
            stripeEvent = _stripePaymentGateway.ParseWebhookEvent(json, stripeSignature);
        }
        catch (ValidationException)
        {
            throw;
        }

        switch (stripeEvent.Type)
        {
            case "payment_intent.succeeded":
                await HandlePaymentIntentSucceededAsync(stripeEvent.PaymentIntentId, cancellationToken);
                break;
            case "payment_intent.payment_failed":
                await HandlePaymentIntentFailedAsync(stripeEvent.PaymentIntentId, stripeEvent.FailureReason, cancellationToken);
                break;
            case "charge.refunded":
            case "refund.updated":
                await HandlePaymentRefundedAsync(stripeEvent.PaymentIntentId, cancellationToken);
                break;
        }
    }

    public async Task<PaymentDetailsDto> VerifyStripePaymentAsync(
        Guid paymentId,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanAccessPayment(currentUser);

        var payment = await _paymentRepository.GetDetailsByIdAsync(paymentId, cancellationToken)
            ?? throw new NotFoundException("Payment not found.");

        EnsureCanViewPayment(payment, currentUser);

        if (payment.PaymentMethodId != PaymentMethodIds.Stripe)
        {
            throw new ValidationException("This endpoint only supports Stripe payments.");
        }

        if (payment.PaymentStatusId == PaymentStatuses.Paid)
        {
            return MapToDetailsDto(payment);
        }

        if (string.IsNullOrWhiteSpace(payment.TransactionReference))
        {
            throw new ValidationException("Payment has no Stripe payment intent reference.");
        }

        var intent = await _stripePaymentGateway.GetPaymentIntentAsync(
            payment.TransactionReference,
            cancellationToken);

        if (string.Equals(intent.Status, "succeeded", StringComparison.OrdinalIgnoreCase))
        {
            await HandlePaymentIntentSucceededAsync(intent.PaymentIntentId, cancellationToken);
        }
        else if (string.Equals(intent.Status, "canceled", StringComparison.OrdinalIgnoreCase)
            || string.Equals(intent.Status, "requires_payment_method", StringComparison.OrdinalIgnoreCase))
        {
            await HandlePaymentIntentFailedAsync(
                intent.PaymentIntentId,
                $"Stripe payment intent status: {intent.Status}",
                cancellationToken);
        }

        var updated = await _paymentRepository.GetDetailsByIdAsync(paymentId, cancellationToken);
        return MapToDetailsDto(updated!);
    }

    public async Task<PaymentDetailsDto> RefundAsync(
        Guid paymentId,
        RefundPaymentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);

        var payment = await _paymentRepository.GetDetailsByIdAsync(paymentId, cancellationToken)
            ?? throw new NotFoundException("Payment not found.");

        if (payment.PaymentMethodId != PaymentMethodIds.Stripe)
        {
            throw new ValidationException("This endpoint only supports Stripe payments.");
        }

        if (payment.PaymentStatusId != PaymentStatuses.Paid)
        {
            throw new ValidationException("Only paid payments can be refunded.");
        }

        if (string.IsNullOrWhiteSpace(payment.TransactionReference))
        {
            throw new ValidationException("Payment has no Stripe payment intent reference.");
        }

        try
        {
            await _stripePaymentGateway.CreateRefundAsync(payment.TransactionReference, cancellationToken);
        }
        catch (ValidationException)
        {
            throw;
        }

        payment.PaymentStatusId = PaymentStatuses.Refunded;
        payment.RefundReason = request.Reason?.Trim();
        payment.RefundedAt = DateTime.UtcNow;
        payment.UpdatedAt = DateTime.UtcNow;

        _paymentRepository.Update(payment);
        await _paymentRepository.SaveChangesAsync(cancellationToken);

        var updated = await _paymentRepository.GetDetailsByIdAsync(paymentId, cancellationToken);
        await PublishPaymentRefundedAsync(updated!, cancellationToken);

        return MapToDetailsDto(updated!);
    }

    private async Task<Payment> GetOrCreateStripePaymentAsync(
        Payment? existingPayment,
        Guid appointmentId,
        decimal displayAmount,
        decimal chargedAmount,
        decimal exchangeRate,
        CancellationToken cancellationToken)
    {
        if (existingPayment is not null)
        {
            if (existingPayment.PaymentStatusId != PaymentStatuses.Unpaid
                && existingPayment.PaymentStatusId != PaymentStatuses.Failed
                && existingPayment.PaymentStatusId != PaymentStatuses.Refunded)
            {
                throw new ConflictException("An active payment already exists for this appointment.");
            }

            // A refunded payment is a closed financial record. Never reset it -
            // paying again creates a NEW payment row so the paid -> refunded
            // history stays intact.
            if (existingPayment.PaymentStatusId != PaymentStatuses.Refunded)
            {
                existingPayment.PaymentMethodId = PaymentMethodIds.Stripe;
                existingPayment.PaymentStatusId = PaymentStatuses.Unpaid;
                existingPayment.Amount = displayAmount;
                existingPayment.Currency = _stripeSettings.DisplayCurrency;
                existingPayment.ChargedAmount = chargedAmount;
                existingPayment.ChargedCurrency = _stripeSettings.Currency.ToUpperInvariant();
                existingPayment.ExchangeRate = exchangeRate;
                existingPayment.TransactionReference = null;
                existingPayment.FailureReason = null;
                existingPayment.UpdatedAt = DateTime.UtcNow;
                _paymentRepository.Update(existingPayment);
                await _paymentRepository.SaveChangesAsync(cancellationToken);
                return existingPayment;
            }
        }

        var payment = new Payment
        {
            Id = Guid.NewGuid(),
            AppointmentId = appointmentId,
            PaymentMethodId = PaymentMethodIds.Stripe,
            PaymentStatusId = PaymentStatuses.Unpaid,
            Amount = displayAmount,
            Currency = _stripeSettings.DisplayCurrency,
            ChargedAmount = chargedAmount,
            ChargedCurrency = _stripeSettings.Currency.ToUpperInvariant(),
            ExchangeRate = exchangeRate,
            CreatedAt = DateTime.UtcNow
        };

        await _paymentRepository.AddAsync(payment, cancellationToken);
        await _paymentRepository.SaveChangesAsync(cancellationToken);
        return payment;
    }

    private async Task HandlePaymentIntentSucceededAsync(string paymentIntentId, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(paymentIntentId))
        {
            return;
        }

        var payment = await _paymentRepository.GetByTransactionReferenceAsync(paymentIntentId, cancellationToken);
        if (payment is null)
        {
            return;
        }

        if (payment.PaymentStatusId == PaymentStatuses.Paid)
        {
            return;
        }

        payment.PaymentStatusId = PaymentStatuses.Paid;
        payment.PaidAt = DateTime.UtcNow;
        payment.FailureReason = null;
        payment.UpdatedAt = DateTime.UtcNow;

        _paymentRepository.Update(payment);
        await _paymentRepository.SaveChangesAsync(cancellationToken);

        var updated = await _paymentRepository.GetDetailsByIdAsync(payment.Id, cancellationToken);
        await PublishPaymentPaidAsync(updated!, cancellationToken);
    }

    private async Task HandlePaymentIntentFailedAsync(
        string paymentIntentId,
        string? failureReason,
        CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(paymentIntentId))
        {
            return;
        }

        var payment = await _paymentRepository.GetByTransactionReferenceAsync(paymentIntentId, cancellationToken);
        if (payment is null)
        {
            return;
        }

        if (payment.PaymentStatusId == PaymentStatuses.Paid || payment.PaymentStatusId == PaymentStatuses.Failed)
        {
            return;
        }

        payment.PaymentStatusId = PaymentStatuses.Failed;
        payment.FailureReason = failureReason;
        payment.UpdatedAt = DateTime.UtcNow;

        _paymentRepository.Update(payment);
        await _paymentRepository.SaveChangesAsync(cancellationToken);

        var updated = await _paymentRepository.GetDetailsByIdAsync(payment.Id, cancellationToken);
        await PublishPaymentFailedAsync(updated!, cancellationToken);
    }

    private async Task HandlePaymentRefundedAsync(string paymentIntentId, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(paymentIntentId))
        {
            return;
        }

        var payment = await _paymentRepository.GetByTransactionReferenceAsync(paymentIntentId, cancellationToken);
        if (payment is null)
        {
            return;
        }

        if (payment.PaymentStatusId == PaymentStatuses.Refunded)
        {
            return;
        }

        if (payment.PaymentStatusId != PaymentStatuses.Paid)
        {
            return;
        }

        payment.PaymentStatusId = PaymentStatuses.Refunded;
        payment.RefundedAt = DateTime.UtcNow;
        payment.UpdatedAt = DateTime.UtcNow;

        _paymentRepository.Update(payment);
        await _paymentRepository.SaveChangesAsync(cancellationToken);

        var updated = await _paymentRepository.GetDetailsByIdAsync(payment.Id, cancellationToken);
        await PublishPaymentRefundedAsync(updated!, cancellationToken);
    }

    private static void ValidateAppointmentForStripePayment(Appointment appointment)
    {
        if (appointment.AppointmentStatusId == AppointmentStatuses.Cancelled)
        {
            throw new ValidationException("Payments cannot be created for cancelled appointments.");
        }

        if (appointment.AppointmentStatusId == AppointmentStatuses.Pending)
        {
            throw new ValidationException("Payments cannot be created for pending appointments.");
        }

        if (appointment.AppointmentStatusId != AppointmentStatuses.Confirmed
            && appointment.AppointmentStatusId != AppointmentStatuses.Completed)
        {
            throw new ValidationException("Stripe payments can only be created for confirmed or completed appointments.");
        }
    }

    private static void EnsureAdminOnly(CurrentUserContext currentUser)
    {
        if (!currentUser.IsAdmin)
        {
            throw new ForbiddenException("Only administrators can refund Stripe payments.");
        }
    }

    private static void EnsureCanAccessPayment(CurrentUserContext currentUser)
    {
        if (currentUser.IsTechnician)
        {
            throw new ForbiddenException("Technicians cannot verify payments.");
        }

        if (!currentUser.IsAdmin && !currentUser.IsCustomer)
        {
            throw new ForbiddenException("You are not allowed to verify payments.");
        }
    }

    private static void EnsureCanViewPayment(Payment payment, CurrentUserContext currentUser)
    {
        if (!currentUser.IsAdmin && payment.Appointment.CustomerId != currentUser.UserId)
        {
            throw new ForbiddenException("You can only verify your own payments.");
        }
    }

    private static PaymentDetailsDto MapToDetailsDto(Payment payment)
    {
        return new PaymentDetailsDto
        {
            Id = payment.Id,
            AppointmentId = payment.AppointmentId,
            CustomerId = payment.Appointment.CustomerId,
            CustomerName = $"{payment.Appointment.Customer.FirstName} {payment.Appointment.Customer.LastName}",
            CustomerEmail = payment.Appointment.Customer.Email,
            ServiceId = payment.Appointment.ServiceId,
            ServiceName = payment.Appointment.Service.Name,
            PaymentMethodId = payment.PaymentMethodId,
            PaymentMethodName = payment.PaymentMethod.Name,
            PaymentStatusId = payment.PaymentStatusId,
            PaymentStatusName = payment.PaymentStatus.Name,
            Amount = payment.Amount,
            Currency = payment.Currency,
            ChargedAmount = payment.ChargedAmount,
            ChargedCurrency = payment.ChargedCurrency,
            ExchangeRate = payment.ExchangeRate,
            TransactionReference = payment.TransactionReference,
            FailureReason = payment.FailureReason,
            RefundReason = payment.RefundReason,
            PaidAt = payment.PaidAt,
            RefundedAt = payment.RefundedAt,
            CreatedAt = payment.CreatedAt,
            UpdatedAt = payment.UpdatedAt
        };
    }

    private async Task PublishPaymentPaidAsync(Payment payment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new PaymentPaidMessage
        {
            UserId = payment.Appointment.CustomerId,
            Title = "Payment Received",
            Message = $"Your payment of {payment.Amount} {payment.Currency} for {payment.Appointment.Service.Name} has been marked as paid.",
            NotificationType = NotificationTypes.PaymentPaid,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = payment.Id
        }, cancellationToken);
    }

    private async Task PublishPaymentFailedAsync(Payment payment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new PaymentFailedMessage
        {
            UserId = payment.Appointment.CustomerId,
            Title = "Payment Failed",
            Message = $"Your payment of {payment.Amount} {payment.Currency} for {payment.Appointment.Service.Name} has failed.",
            NotificationType = NotificationTypes.PaymentFailed,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = payment.Id
        }, cancellationToken);
    }

    private async Task PublishPaymentRefundedAsync(Payment payment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new PaymentRefundedMessage
        {
            UserId = payment.Appointment.CustomerId,
            Title = "Payment Refunded",
            Message = $"Your payment of {payment.Amount} {payment.Currency} for {payment.Appointment.Service.Name} has been refunded.",
            NotificationType = NotificationTypes.PaymentRefunded,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = payment.Id
        }, cancellationToken);
    }
}
