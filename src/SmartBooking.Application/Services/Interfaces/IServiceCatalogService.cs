using SmartBooking.Application.DTOs;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IServiceCatalogService
{
    Task<PagedResult<ServiceDto>> GetPagedAsync(
        string? search,
        Guid? categoryId,
        decimal? minPrice,
        decimal? maxPrice,
        bool? isActive,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default);

    Task<ServiceDto?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<ServiceDto> CreateAsync(CreateServiceRequest request, CancellationToken cancellationToken = default);

    Task<ServiceDto?> UpdateAsync(Guid id, UpdateServiceRequest request, CancellationToken cancellationToken = default);

    Task<ServiceDeleteResult?> DeleteAsync(Guid id, CancellationToken cancellationToken = default);
}

public class ServiceDeleteResult
{
    public bool Deactivated { get; set; }
    public ServiceDto Service { get; set; } = null!;
}
