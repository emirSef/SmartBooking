using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class ServiceCategoryService : IServiceCategoryService
{
    private readonly IServiceCategoryRepository _categoryRepository;

    public ServiceCategoryService(IServiceCategoryRepository categoryRepository)
    {
        _categoryRepository = categoryRepository;
    }

    public async Task<PagedResult<ServiceCategoryDto>> GetPagedAsync(
        string? search,
        bool? isActive,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default)
    {
        var (pageNumber, size) = NormalizePaging(page, pageSize);
        var (items, totalCount) = await _categoryRepository.GetPagedAsync(search, isActive, pageNumber, size, cancellationToken);

        return new PagedResult<ServiceCategoryDto>
        {
            Items = items.Select(MapToDto).ToList(),
            Page = pageNumber,
            PageSize = size,
            TotalCount = totalCount,
            TotalPages = CalculateTotalPages(totalCount, size)
        };
    }

    public async Task<ServiceCategoryDto?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        var category = await _categoryRepository.GetByIdAsync(id, cancellationToken);
        return category is null ? null : MapToDto(category);
    }

    public async Task<ServiceCategoryDto> CreateAsync(CreateServiceCategoryRequest request, CancellationToken cancellationToken = default)
    {
        if (await _categoryRepository.NameExistsAsync(request.Name, cancellationToken: cancellationToken))
        {
            throw new ConflictException("A service category with this name already exists.");
        }

        var category = new ServiceCategory
        {
            Id = Guid.NewGuid(),
            Name = request.Name.Trim(),
            Description = request.Description?.Trim() ?? string.Empty,
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        await _categoryRepository.AddAsync(category, cancellationToken);
        await _categoryRepository.SaveChangesAsync(cancellationToken);

        return MapToDto(category);
    }

    public async Task<ServiceCategoryDto?> UpdateAsync(Guid id, UpdateServiceCategoryRequest request, CancellationToken cancellationToken = default)
    {
        var category = await _categoryRepository.GetByIdAsync(id, cancellationToken);
        if (category is null)
        {
            return null;
        }

        if (await _categoryRepository.NameExistsAsync(request.Name, id, cancellationToken))
        {
            throw new ConflictException("A service category with this name already exists.");
        }

        category.Name = request.Name.Trim();
        category.Description = request.Description?.Trim() ?? string.Empty;
        category.IsActive = request.IsActive;
        category.UpdatedAt = DateTime.UtcNow;

        _categoryRepository.Update(category);
        await _categoryRepository.SaveChangesAsync(cancellationToken);

        return MapToDto(category);
    }

    public async Task<ServiceCategoryDeleteResult?> DeleteAsync(Guid id, CancellationToken cancellationToken = default)
    {
        var category = await _categoryRepository.GetByIdAsync(id, cancellationToken);
        if (category is null)
        {
            return null;
        }

        if (await _categoryRepository.HasServicesAsync(id, cancellationToken))
        {
            category.IsActive = false;
            category.UpdatedAt = DateTime.UtcNow;
            _categoryRepository.Update(category);
            await _categoryRepository.SaveChangesAsync(cancellationToken);

            return new ServiceCategoryDeleteResult
            {
                Deactivated = true,
                Category = MapToDto(category)
            };
        }

        _categoryRepository.Remove(category);
        await _categoryRepository.SaveChangesAsync(cancellationToken);

        return new ServiceCategoryDeleteResult
        {
            Deactivated = false,
            Category = MapToDto(category)
        };
    }

    private static ServiceCategoryDto MapToDto(ServiceCategory category)
    {
        return new ServiceCategoryDto
        {
            Id = category.Id,
            Name = category.Name,
            Description = category.Description,
            IsActive = category.IsActive,
            CreatedAt = category.CreatedAt
        };
    }

    private static (int Page, int PageSize) NormalizePaging(int page, int pageSize)
    {
        var normalizedPage = page < 1 ? 1 : page;
        var normalizedSize = pageSize < 1 ? 10 : pageSize > 100 ? 100 : pageSize;
        return (normalizedPage, normalizedSize);
    }

    private static int CalculateTotalPages(int totalCount, int pageSize)
    {
        return totalCount == 0 ? 0 : (int)Math.Ceiling(totalCount / (double)pageSize);
    }
}
