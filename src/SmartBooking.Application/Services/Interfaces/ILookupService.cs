using SmartBooking.Application.DTOs;

namespace SmartBooking.Application.Services.Interfaces;

public interface ILookupService
{
    Task<IReadOnlyList<LookupItemDto>> GetCustomersAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<LookupItemDto>> GetTechniciansAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<LookupItemDto>> GetCitiesAsync(CancellationToken cancellationToken = default);
    Task<SystemLookupsDto> GetSystemLookupsAsync(CancellationToken cancellationToken = default);
}
