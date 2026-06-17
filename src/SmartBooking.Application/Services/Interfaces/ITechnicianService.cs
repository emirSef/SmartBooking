using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface ITechnicianService
{
    Task<PagedResult<TechnicianDto>> GetPagedAsync(
        TechnicianFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<TechnicianDetailsDto?> GetByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<TechnicianDetailsDto> CreateAsync(
        CreateTechnicianRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<TechnicianDetailsDto> UpdateAsync(
        Guid id,
        UpdateTechnicianRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<TechnicianDetailsDto> UpdateServicesAsync(
        Guid id,
        UpdateTechnicianServicesRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<TechnicianDetailsDto> UpdateAvailabilityAsync(
        Guid id,
        UpdateTechnicianAvailabilityRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
