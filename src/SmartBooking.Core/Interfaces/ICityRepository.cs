using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public interface ICityRepository : IRepository<City>
{
    Task<bool> ExistsActiveAsync(Guid cityId, CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<City> Items, int TotalCount)> GetPagedAsync(
        string? search,
        bool? isActive,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default);

    Task<bool> NameExistsInCountryAsync(
        string name,
        Guid countryId,
        Guid? excludeId = null,
        CancellationToken cancellationToken = default);

    Task<bool> HasUsersAsync(Guid cityId, CancellationToken cancellationToken = default);
}
