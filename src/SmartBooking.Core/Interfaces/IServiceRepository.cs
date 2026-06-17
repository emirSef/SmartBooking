using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public interface IServiceRepository : IRepository<Service>
{
    Task<Service?> GetByIdWithCategoryAsync(Guid id, CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<Service> Items, int TotalCount)> GetPagedAsync(
        string? search,
        Guid? categoryId,
        decimal? minPrice,
        decimal? maxPrice,
        bool? isActive,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default);

    Task<bool> NameExistsAsync(string name, Guid? excludeId = null, CancellationToken cancellationToken = default);

    Task<bool> HasAppointmentsAsync(Guid serviceId, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<Service>> GetActiveWithCategoryAsync(
        CancellationToken cancellationToken = default);

    Task<int> CountActiveByIdsAsync(
        IReadOnlyCollection<Guid> serviceIds,
        CancellationToken cancellationToken = default);
}
