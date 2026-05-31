using SmartBooking.Application.DTOs;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IServiceCategoryService
{
    Task<PagedResult<ServiceCategoryDto>> GetPagedAsync(
        string? search,
        bool? isActive,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default);

    Task<ServiceCategoryDto?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<ServiceCategoryDto> CreateAsync(CreateServiceCategoryRequest request, CancellationToken cancellationToken = default);

    Task<ServiceCategoryDto?> UpdateAsync(Guid id, UpdateServiceCategoryRequest request, CancellationToken cancellationToken = default);

    Task<ServiceCategoryDeleteResult?> DeleteAsync(Guid id, CancellationToken cancellationToken = default);
}

public class ServiceCategoryDeleteResult
{
    public bool Deactivated { get; set; }
    public ServiceCategoryDto Category { get; set; } = null!;
}
