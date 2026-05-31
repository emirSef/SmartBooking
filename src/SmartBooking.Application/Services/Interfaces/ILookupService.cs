using SmartBooking.Application.DTOs;

namespace SmartBooking.Application.Services.Interfaces;

public interface ILookupService
{
    Task<IReadOnlyList<LookupItemDto>> GetCustomersAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<LookupItemDto>> GetTechniciansAsync(CancellationToken cancellationToken = default);
}
