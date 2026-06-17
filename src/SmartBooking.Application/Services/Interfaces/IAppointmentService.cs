using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IAppointmentService
{
    Task<PagedResult<AppointmentDto>> GetPagedAsync(
        AppointmentFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<AppointmentDetailsDto?> GetByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<AppointmentDetailsDto> CreateAsync(
        CreateAppointmentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<AppointmentDetailsDto?> UpdateAsync(
        Guid id,
        UpdateAppointmentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<AppointmentDetailsDto?> ConfirmAsync(
        Guid id,
        AssignTechnicianRequest? request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<AppointmentDetailsDto?> AssignTechnicianAsync(
        Guid id,
        AssignTechnicianRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<AppointmentDetailsDto?> StartAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<AppointmentDetailsDto?> CompleteAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<AppointmentDetailsDto?> CancelAsync(
        Guid id,
        CancelAppointmentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
