using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IStripePaymentService
{
    Task<StripePaymentIntentDto> CreatePaymentIntentAsync(
        Guid appointmentId,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task HandleWebhookAsync(
        string json,
        string stripeSignature,
        CancellationToken cancellationToken = default);

    Task<PaymentDetailsDto> RefundAsync(
        Guid paymentId,
        RefundPaymentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<PaymentDetailsDto> VerifyStripePaymentAsync(
        Guid paymentId,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
