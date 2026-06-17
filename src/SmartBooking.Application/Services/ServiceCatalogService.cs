using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class ServiceCatalogService : IServiceCatalogService
{
    private readonly IServiceRepository _serviceRepository;
    private readonly IServiceCategoryRepository _categoryRepository;
    private readonly IReviewRepository _reviewRepository;

    public ServiceCatalogService(
        IServiceRepository serviceRepository,
        IServiceCategoryRepository categoryRepository,
        IReviewRepository reviewRepository)
    {
        _serviceRepository = serviceRepository;
        _categoryRepository = categoryRepository;
        _reviewRepository = reviewRepository;
    }

    public async Task<PagedResult<ServiceDto>> GetPagedAsync(
        string? search,
        Guid? categoryId,
        decimal? minPrice,
        decimal? maxPrice,
        bool? isActive,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default)
    {
        var (pageNumber, size) = NormalizePaging(page, pageSize);
        var (items, totalCount) = await _serviceRepository.GetPagedAsync(
            search, categoryId, minPrice, maxPrice, isActive, pageNumber, size, cancellationToken);

        var ratings = await _reviewRepository.GetApprovedRatingsByServiceIdsAsync(
            items.Select(s => s.Id),
            cancellationToken);

        return new PagedResult<ServiceDto>
        {
            Items = items.Select(s => MapToDto(s, ratings)).ToList(),
            Page = pageNumber,
            PageSize = size,
            TotalCount = totalCount,
            TotalPages = CalculateTotalPages(totalCount, size)
        };
    }

    public async Task<ServiceDto?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        var service = await _serviceRepository.GetByIdWithCategoryAsync(id, cancellationToken);
        if (service is null)
        {
            return null;
        }

        var rating = await _reviewRepository.GetApprovedRatingSummaryAsync(id, cancellationToken);
        return MapToDto(service, rating);
    }

    public async Task<ServiceDto> CreateAsync(CreateServiceRequest request, CancellationToken cancellationToken = default)
    {
        await ValidateCategoryAsync(request.ServiceCategoryId, cancellationToken);

        if (request.Price <= 0)
        {
            throw new ValidationException("Price must be greater than 0.");
        }

        if (request.DurationMinutes <= 0)
        {
            throw new ValidationException("DurationMinutes must be greater than 0.");
        }

        if (await _serviceRepository.NameExistsAsync(request.Name, cancellationToken: cancellationToken))
        {
            throw new ConflictException("A service with this name already exists.");
        }

        var service = new Service
        {
            Id = Guid.NewGuid(),
            ServiceCategoryId = request.ServiceCategoryId,
            Name = request.Name.Trim(),
            Description = request.Description?.Trim() ?? string.Empty,
            Price = request.Price,
            DurationMinutes = request.DurationMinutes,
            ImageUrl = string.IsNullOrWhiteSpace(request.ImageUrl) ? null : request.ImageUrl.Trim(),
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        await _serviceRepository.AddAsync(service, cancellationToken);
        await _serviceRepository.SaveChangesAsync(cancellationToken);

        var created = await _serviceRepository.GetByIdWithCategoryAsync(service.Id, cancellationToken);
        var rating = await _reviewRepository.GetApprovedRatingSummaryAsync(service.Id, cancellationToken);
        return MapToDto(created!, rating);
    }

    public async Task<ServiceDto?> UpdateAsync(Guid id, UpdateServiceRequest request, CancellationToken cancellationToken = default)
    {
        var service = await _serviceRepository.GetByIdWithCategoryAsync(id, cancellationToken);
        if (service is null)
        {
            return null;
        }

        await ValidateCategoryAsync(request.ServiceCategoryId, cancellationToken);

        if (request.Price <= 0)
        {
            throw new ValidationException("Price must be greater than 0.");
        }

        if (request.DurationMinutes <= 0)
        {
            throw new ValidationException("DurationMinutes must be greater than 0.");
        }

        if (await _serviceRepository.NameExistsAsync(request.Name, id, cancellationToken))
        {
            throw new ConflictException("A service with this name already exists.");
        }

        service.ServiceCategoryId = request.ServiceCategoryId;
        service.Name = request.Name.Trim();
        service.Description = request.Description?.Trim() ?? string.Empty;
        service.Price = request.Price;
        service.DurationMinutes = request.DurationMinutes;
        service.ImageUrl = string.IsNullOrWhiteSpace(request.ImageUrl) ? null : request.ImageUrl.Trim();
        service.IsActive = request.IsActive;
        service.UpdatedAt = DateTime.UtcNow;

        _serviceRepository.Update(service);
        await _serviceRepository.SaveChangesAsync(cancellationToken);

        var updated = await _serviceRepository.GetByIdWithCategoryAsync(id, cancellationToken);
        var rating = await _reviewRepository.GetApprovedRatingSummaryAsync(id, cancellationToken);
        return MapToDto(updated!, rating);
    }

    public async Task<ServiceDeleteResult?> DeleteAsync(Guid id, CancellationToken cancellationToken = default)
    {
        var service = await _serviceRepository.GetByIdWithCategoryAsync(id, cancellationToken);
        if (service is null)
        {
            return null;
        }

        if (await _serviceRepository.HasAppointmentsAsync(id, cancellationToken))
        {
            service.IsActive = false;
            service.UpdatedAt = DateTime.UtcNow;
            _serviceRepository.Update(service);
            await _serviceRepository.SaveChangesAsync(cancellationToken);

            var rating = await _reviewRepository.GetApprovedRatingSummaryAsync(id, cancellationToken);
            return new ServiceDeleteResult
            {
                Deactivated = true,
                Service = MapToDto(service, rating)
            };
        }

        _serviceRepository.Remove(service);
        await _serviceRepository.SaveChangesAsync(cancellationToken);

        var deletedRating = await _reviewRepository.GetApprovedRatingSummaryAsync(id, cancellationToken);
        return new ServiceDeleteResult
        {
            Deactivated = false,
            Service = MapToDto(service, deletedRating)
        };
    }

    private async Task ValidateCategoryAsync(Guid categoryId, CancellationToken cancellationToken)
    {
        var category = await _categoryRepository.GetByIdAsync(categoryId, cancellationToken);
        if (category is null || !category.IsActive)
        {
            throw new ValidationException("Service category does not exist or is not active.");
        }
    }

    private static ServiceDto MapToDto(Service service, ServiceRatingSummary? rating = null)
    {
        return new ServiceDto
        {
            Id = service.Id,
            ServiceCategoryId = service.ServiceCategoryId,
            ServiceCategoryName = service.ServiceCategory?.Name ?? string.Empty,
            Name = service.Name,
            Description = service.Description,
            Price = service.Price,
            DurationMinutes = service.DurationMinutes,
            IsActive = service.IsActive,
            ImageUrl = service.ImageUrl,
            AverageRating = rating?.AverageRating,
            ReviewCount = rating?.ReviewCount ?? 0,
            CreatedAt = service.CreatedAt
        };
    }

    private static ServiceDto MapToDto(
        Service service,
        IReadOnlyDictionary<Guid, ServiceRatingSummary> ratings)
    {
        ratings.TryGetValue(service.Id, out var rating);
        return MapToDto(service, rating);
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
