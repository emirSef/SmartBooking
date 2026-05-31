using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IReviewService
{
    Task<PagedResult<ReviewDto>> GetPagedAsync(
        ReviewFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<PagedResult<ReviewDto>> GetByServiceIdAsync(
        Guid serviceId,
        ReviewFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<ReviewDetailsDto?> GetByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<ReviewDetailsDto> CreateForAppointmentAsync(
        Guid appointmentId,
        CreateReviewRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<ReviewDetailsDto> UpdateAsync(
        Guid id,
        UpdateReviewRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task DeleteAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<ReviewDetailsDto> ApproveAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task RejectAsync(
        Guid id,
        ModerateReviewRequest? request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
