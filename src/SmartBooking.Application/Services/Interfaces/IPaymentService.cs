using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IPaymentService
{
    Task<PagedResult<PaymentDto>> GetPagedAsync(
        PaymentFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<PaymentDetailsDto?> GetByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<PaymentDetailsDto?> GetByAppointmentIdAsync(
        Guid appointmentId,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<PaymentHistoryItemDto>> GetHistoryByAppointmentIdAsync(
        Guid appointmentId,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<PaymentDetailsDto> CreateForAppointmentAsync(
        Guid appointmentId,
        CreatePaymentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<PaymentDetailsDto> MarkPaidAsync(
        Guid id,
        MarkPaymentPaidRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<PaymentDetailsDto> FailAsync(
        Guid id,
        FailPaymentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<PaymentDetailsDto> RefundAsync(
        Guid id,
        RefundPaymentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
