using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class CityService : ICityService
{
    private readonly ICityRepository _cityRepository;
    private readonly ICountryRepository _countryRepository;

    public CityService(ICityRepository cityRepository, ICountryRepository countryRepository)
    {
        _cityRepository = cityRepository;
        _countryRepository = countryRepository;
    }

    public async Task<PagedResult<CityDto>> GetPagedAsync(
        string? search,
        bool? isActive,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default)
    {
        var (pageNumber, size) = NormalizePaging(page, pageSize);
        var (items, totalCount) = await _cityRepository.GetPagedAsync(search, isActive, pageNumber, size, cancellationToken);

        return new PagedResult<CityDto>
        {
            Items = items.Select(MapToDto).ToList(),
            Page = pageNumber,
            PageSize = size,
            TotalCount = totalCount,
            TotalPages = CalculateTotalPages(totalCount, size)
        };
    }

    public async Task<CityDto?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default)
    {
        var city = await _cityRepository.GetByIdAsync(id, cancellationToken);
        if (city is null)
        {
            return null;
        }

        await EnsureCountryLoadedAsync(city, cancellationToken);
        return MapToDto(city);
    }

    public async Task<IReadOnlyList<CountryDto>> GetCountriesAsync(CancellationToken cancellationToken = default)
    {
        var countries = await _countryRepository.GetActiveAsync(cancellationToken);
        return countries.Select(c => new CountryDto
        {
            Id = c.Id,
            Name = c.Name,
            IsoCode = c.IsoCode,
            IsActive = c.IsActive
        }).ToList();
    }

    public async Task<CityDto> CreateAsync(CreateCityRequest request, CancellationToken cancellationToken = default)
    {
        await EnsureCountryExistsAsync(request.CountryId, cancellationToken);

        if (await _cityRepository.NameExistsInCountryAsync(request.Name, request.CountryId, cancellationToken: cancellationToken))
        {
            throw new ConflictException("A city with this name already exists in the selected country.");
        }

        var city = new City
        {
            Id = Guid.NewGuid(),
            CountryId = request.CountryId,
            Name = request.Name.Trim(),
            IsActive = true,
            CreatedAt = DateTime.UtcNow
        };

        await _cityRepository.AddAsync(city, cancellationToken);
        await _cityRepository.SaveChangesAsync(cancellationToken);

        city.Country = (await _countryRepository.GetByIdAsync(city.CountryId, cancellationToken))!;
        return MapToDto(city);
    }

    public async Task<CityDto?> UpdateAsync(Guid id, UpdateCityRequest request, CancellationToken cancellationToken = default)
    {
        var city = await _cityRepository.GetByIdAsync(id, cancellationToken);
        if (city is null)
        {
            return null;
        }

        await EnsureCountryExistsAsync(request.CountryId, cancellationToken);

        if (await _cityRepository.NameExistsInCountryAsync(request.Name, request.CountryId, id, cancellationToken))
        {
            throw new ConflictException("A city with this name already exists in the selected country.");
        }

        city.CountryId = request.CountryId;
        city.Name = request.Name.Trim();
        city.IsActive = request.IsActive;
        city.UpdatedAt = DateTime.UtcNow;

        _cityRepository.Update(city);
        await _cityRepository.SaveChangesAsync(cancellationToken);

        city.Country = (await _countryRepository.GetByIdAsync(city.CountryId, cancellationToken))!;
        return MapToDto(city);
    }

    public async Task<CityDeleteResult?> DeleteAsync(Guid id, CancellationToken cancellationToken = default)
    {
        var city = await _cityRepository.GetByIdAsync(id, cancellationToken);
        if (city is null)
        {
            return null;
        }

        await EnsureCountryLoadedAsync(city, cancellationToken);

        if (await _cityRepository.HasUsersAsync(id, cancellationToken))
        {
            city.IsActive = false;
            city.UpdatedAt = DateTime.UtcNow;
            _cityRepository.Update(city);
            await _cityRepository.SaveChangesAsync(cancellationToken);

            return new CityDeleteResult
            {
                Deactivated = true,
                City = MapToDto(city)
            };
        }

        _cityRepository.Remove(city);
        await _cityRepository.SaveChangesAsync(cancellationToken);

        return new CityDeleteResult
        {
            Deactivated = false,
            City = MapToDto(city)
        };
    }

    private async Task EnsureCountryExistsAsync(Guid countryId, CancellationToken cancellationToken)
    {
        var country = await _countryRepository.GetByIdAsync(countryId, cancellationToken);
        if (country is null || !country.IsActive)
        {
            throw new ValidationException("Selected country is not valid.");
        }
    }

    private async Task EnsureCountryLoadedAsync(City city, CancellationToken cancellationToken)
    {
        if (city.Country is not null)
        {
            return;
        }

        city.Country = (await _countryRepository.GetByIdAsync(city.CountryId, cancellationToken))!;
    }

    private static CityDto MapToDto(City city)
    {
        return new CityDto
        {
            Id = city.Id,
            CountryId = city.CountryId,
            CountryName = city.Country?.Name ?? string.Empty,
            Name = city.Name,
            IsActive = city.IsActive,
            CreatedAt = city.CreatedAt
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
