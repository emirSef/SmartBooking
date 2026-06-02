using SmartBooking.Application.DTOs;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface ICityService
{
    Task<PagedResult<CityDto>> GetPagedAsync(
        string? search,
        bool? isActive,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default);

    Task<CityDto?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<CountryDto>> GetCountriesAsync(CancellationToken cancellationToken = default);

    Task<CityDto> CreateAsync(CreateCityRequest request, CancellationToken cancellationToken = default);

    Task<CityDto?> UpdateAsync(Guid id, UpdateCityRequest request, CancellationToken cancellationToken = default);

    Task<CityDeleteResult?> DeleteAsync(Guid id, CancellationToken cancellationToken = default);
}
