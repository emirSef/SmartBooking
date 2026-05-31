using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public interface IServiceCategoryRepository : IRepository<ServiceCategory>
{
    Task<(IReadOnlyList<ServiceCategory> Items, int TotalCount)> GetPagedAsync(
        string? search,
        bool? isActive,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default);

    Task<bool> NameExistsAsync(string name, Guid? excludeId = null, CancellationToken cancellationToken = default);

    Task<bool> HasServicesAsync(Guid categoryId, CancellationToken cancellationToken = default);
}
