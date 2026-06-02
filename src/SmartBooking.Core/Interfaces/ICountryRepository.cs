using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public interface ICountryRepository
{
    Task<IReadOnlyList<Country>> GetActiveAsync(CancellationToken cancellationToken = default);

    Task<Country?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);
}
