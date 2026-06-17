using SmartBooking.Application.DTOs;

namespace SmartBooking.Application.Services.Interfaces;

public interface IAvailabilityService
{
    /// <summary>
    /// Computes real free slots for a service on a business-local date, based on
    /// technician availability windows and existing non-cancelled appointments.
    /// </summary>
    Task<ServiceAvailabilityDto> GetAvailableSlotsAsync(
        Guid serviceId,
        DateOnly date,
        CancellationToken cancellationToken = default);
}
