using SmartBooking.Application.Common;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Interfaces;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class TechnicianService : ITechnicianService
{
    private const string TechnicianRoleCode = "TECHNICIAN";

    private readonly ITechnicianRepository _technicianRepository;
    private readonly IUserRepository _userRepository;
    private readonly IRoleRepository _roleRepository;
    private readonly ICityRepository _cityRepository;
    private readonly IServiceRepository _serviceRepository;
    private readonly IPasswordHasher _passwordHasher;

    public TechnicianService(
        ITechnicianRepository technicianRepository,
        IUserRepository userRepository,
        IRoleRepository roleRepository,
        ICityRepository cityRepository,
        IServiceRepository serviceRepository,
        IPasswordHasher passwordHasher)
    {
        _technicianRepository = technicianRepository;
        _userRepository = userRepository;
        _roleRepository = roleRepository;
        _cityRepository = cityRepository;
        _serviceRepository = serviceRepository;
        _passwordHasher = passwordHasher;
    }

    public async Task<PagedResult<TechnicianDto>> GetPagedAsync(
        TechnicianFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);

        var (items, totalCount) = await _technicianRepository.GetPagedAsync(
            new TechnicianQueryFilter
            {
                Search = filter.Search,
                IsActive = filter.IsActive,
                Page = filter.Page,
                PageSize = filter.PageSize
            },
            cancellationToken);

        var page = Math.Max(filter.Page, 1);
        var pageSize = Math.Clamp(filter.PageSize, 1, 100);
        var totalPages = totalCount == 0 ? 0 : (int)Math.Ceiling(totalCount / (double)pageSize);

        return new PagedResult<TechnicianDto>
        {
            Items = items.Select(MapToDto).ToList(),
            Page = page,
            PageSize = pageSize,
            TotalCount = totalCount,
            TotalPages = totalPages
        };
    }

    public async Task<TechnicianDetailsDto?> GetByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);

        var technician = await _technicianRepository.GetDetailsByIdAsync(id, cancellationToken);
        return technician is null ? null : MapToDetailsDto(technician);
    }

    public async Task<TechnicianDetailsDto> CreateAsync(
        CreateTechnicianRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);
        ValidatePassword(request.Password);
        await ValidateEmailAvailableAsync(request.Email, cancellationToken);
        await ValidateCityAsync(request.CityId, cancellationToken);
        var serviceIds = NormalizeServiceIds(request.ServiceIds);
        await ValidateServicesAsync(serviceIds, cancellationToken);
        var availability = NormalizeAvailability(request.Availability);

        var technicianRole = await _roleRepository.GetByCodeAsync(TechnicianRoleCode, cancellationToken)
            ?? throw new ValidationException("Technician role is not configured.");

        var now = DateTime.UtcNow;
        var userId = Guid.NewGuid();
        var technicianId = Guid.NewGuid();
        var normalizedEmail = request.Email.Trim().ToLowerInvariant();

        var user = new User
        {
            Id = userId,
            FirstName = request.FirstName.Trim(),
            LastName = request.LastName.Trim(),
            Email = normalizedEmail,
            PhoneNumber = request.PhoneNumber?.Trim(),
            PasswordHash = _passwordHasher.Hash(request.Password),
            CityId = request.CityId,
            IsActive = request.IsActive,
            CreatedAt = now,
            UserRoles = new List<UserRole>
            {
                new()
                {
                    UserId = userId,
                    RoleId = technicianRole.Id,
                    AssignedAt = now
                }
            }
        };

        var technician = new Technician
        {
            Id = technicianId,
            UserId = userId,
            Bio = request.Bio?.Trim(),
            IsActive = request.IsActive,
            CreatedAt = now
        };

        await _userRepository.AddAsync(user, cancellationToken);
        await _technicianRepository.AddAsync(technician, cancellationToken);
        await _technicianRepository.AddServicesAsync(technicianId, serviceIds, cancellationToken);
        await _technicianRepository.AddAvailabilitiesAsync(
            technicianId,
            availability.Select(window => new TechnicianAvailability
            {
                Id = Guid.NewGuid(),
                TechnicianId = technicianId,
                DayOfWeek = window.DayOfWeek,
                StartTime = window.StartTime,
                EndTime = window.EndTime,
                IsAvailable = window.IsAvailable,
                CreatedAt = now
            }),
            cancellationToken);
        await _technicianRepository.SaveChangesAsync(cancellationToken);

        var created = await _technicianRepository.GetDetailsByIdAsync(technicianId, cancellationToken);
        return MapToDetailsDto(created!);
    }

    public async Task<TechnicianDetailsDto> UpdateAsync(
        Guid id,
        UpdateTechnicianRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);
        await ValidateCityAsync(request.CityId, cancellationToken);

        var technician = await _technicianRepository.GetDetailsByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Technician not found.");

        technician.User.FirstName = request.FirstName.Trim();
        technician.User.LastName = request.LastName.Trim();
        technician.User.PhoneNumber = request.PhoneNumber?.Trim();
        technician.User.CityId = request.CityId;
        technician.User.IsActive = request.IsActive;
        technician.User.UpdatedAt = DateTime.UtcNow;
        technician.Bio = request.Bio?.Trim();
        technician.IsActive = request.IsActive;
        technician.UpdatedAt = DateTime.UtcNow;

        _technicianRepository.Update(technician);
        await _technicianRepository.SaveChangesAsync(cancellationToken);

        var updated = await _technicianRepository.GetDetailsByIdAsync(id, cancellationToken);
        return MapToDetailsDto(updated!);
    }

    public async Task<TechnicianDetailsDto> UpdateServicesAsync(
        Guid id,
        UpdateTechnicianServicesRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);

        var technician = await _technicianRepository.GetByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Technician not found.");

        var serviceIds = NormalizeServiceIds(request.ServiceIds);
        await ValidateServicesAsync(serviceIds, cancellationToken);

        await _technicianRepository.ReplaceServicesAsync(id, serviceIds, cancellationToken);
        await _technicianRepository.SaveChangesAsync(cancellationToken);

        var updated = await _technicianRepository.GetDetailsByIdAsync(id, cancellationToken);
        return MapToDetailsDto(updated!);
    }

    public async Task<TechnicianDetailsDto> UpdateAvailabilityAsync(
        Guid id,
        UpdateTechnicianAvailabilityRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);

        var technician = await _technicianRepository.GetByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Technician not found.");

        var windows = NormalizeAvailability(request.Availability);
        var now = DateTime.UtcNow;
        var entities = windows.Select(window => new TechnicianAvailability
        {
            Id = Guid.NewGuid(),
            TechnicianId = id,
            DayOfWeek = window.DayOfWeek,
            StartTime = window.StartTime,
            EndTime = window.EndTime,
            IsAvailable = window.IsAvailable,
            CreatedAt = now
        }).ToList();

        await _technicianRepository.ReplaceAvailabilitiesAsync(id, entities, cancellationToken);
        await _technicianRepository.SaveChangesAsync(cancellationToken);

        var updated = await _technicianRepository.GetDetailsByIdAsync(id, cancellationToken);
        return MapToDetailsDto(updated!);
    }

    private static void EnsureAdminOnly(CurrentUserContext currentUser)
    {
        if (!currentUser.IsAdmin)
        {
            throw new ForbiddenException("Only administrators can manage technicians.");
        }
    }

    private static void ValidatePassword(string password)
    {
        if (string.IsNullOrWhiteSpace(password))
        {
            throw new ValidationException("Password is required.");
        }

        if (password.Length < 8)
        {
            throw new ValidationException("Password must be at least 8 characters long.");
        }
    }

    private async Task ValidateEmailAvailableAsync(string email, CancellationToken cancellationToken)
    {
        var normalizedEmail = email.Trim().ToLowerInvariant();
        if (await _userRepository.EmailExistsAsync(normalizedEmail, cancellationToken))
        {
            throw new ConflictException("Email is already registered.");
        }
    }

    private async Task ValidateCityAsync(Guid cityId, CancellationToken cancellationToken)
    {
        if (!await _cityRepository.ExistsActiveAsync(cityId, cancellationToken))
        {
            throw new ValidationException("Invalid city.");
        }
    }

    private static List<Guid> NormalizeServiceIds(IEnumerable<Guid> serviceIds)
    {
        var ids = serviceIds
            .Where(id => id != Guid.Empty)
            .Distinct()
            .ToList();

        if (ids.Count == 0)
        {
            throw new ValidationException("At least one service must be selected.");
        }

        return ids;
    }

    private async Task ValidateServicesAsync(IReadOnlyCollection<Guid> serviceIds, CancellationToken cancellationToken)
    {
        var count = await _serviceRepository.CountActiveByIdsAsync(serviceIds, cancellationToken);
        if (count != serviceIds.Count)
        {
            throw new ValidationException("One or more selected services do not exist or are inactive.");
        }
    }

    private static List<TechnicianAvailabilityWindowRequest> NormalizeAvailability(
        IEnumerable<TechnicianAvailabilityWindowRequest> availability)
    {
        var windows = availability
            .Where(window => window.IsAvailable)
            .ToList();

        if (windows.Count == 0)
        {
            throw new ValidationException("At least one availability window must be provided.");
        }

        foreach (var window in windows)
        {
            if (window.StartTime >= window.EndTime)
            {
                throw new ValidationException("Availability start time must be before end time.");
            }
        }

        return windows;
    }

    private static TechnicianDto MapToDto(Technician technician)
    {
        var activeServices = technician.TechnicianServices
            .Where(ts => ts.IsActive)
            .ToList();

        return new TechnicianDto
        {
            Id = technician.Id,
            UserId = technician.UserId,
            FirstName = technician.User.FirstName,
            LastName = technician.User.LastName,
            FullName = $"{technician.User.FirstName} {technician.User.LastName}".Trim(),
            Email = technician.User.Email,
            PhoneNumber = technician.User.PhoneNumber,
            CityId = technician.User.CityId,
            CityName = technician.User.City?.Name,
            IsActive = technician.IsActive && technician.User.IsActive,
            Bio = technician.Bio,
            ServiceIds = activeServices.Select(ts => ts.ServiceId).OrderBy(id => id).ToList(),
            ServiceNames = activeServices.Select(ts => ts.Service.Name).OrderBy(name => name).ToList(),
            ServiceCount = activeServices.Count,
            AvailabilityWindowCount = technician.Availabilities.Count(ta => ta.IsAvailable),
            CreatedAt = technician.CreatedAt
        };
    }

    private static TechnicianDetailsDto MapToDetailsDto(Technician technician)
    {
        var dto = MapToDto(technician);

        return new TechnicianDetailsDto
        {
            Id = dto.Id,
            UserId = dto.UserId,
            FirstName = dto.FirstName,
            LastName = dto.LastName,
            FullName = dto.FullName,
            Email = dto.Email,
            PhoneNumber = dto.PhoneNumber,
            CityId = dto.CityId,
            CityName = dto.CityName,
            IsActive = dto.IsActive,
            Bio = dto.Bio,
            ServiceIds = dto.ServiceIds,
            ServiceNames = dto.ServiceNames,
            ServiceCount = dto.ServiceCount,
            AvailabilityWindowCount = dto.AvailabilityWindowCount,
            CreatedAt = dto.CreatedAt,
            Services = technician.TechnicianServices
                .OrderBy(ts => ts.Service.Name)
                .Select(ts => new TechnicianServiceAssignmentDto
                {
                    ServiceId = ts.ServiceId,
                    ServiceName = ts.Service.Name,
                    IsActive = ts.IsActive
                })
                .ToList(),
            Availability = technician.Availabilities
                .OrderBy(ta => ta.DayOfWeek)
                .ThenBy(ta => ta.StartTime)
                .Select(ta => new TechnicianAvailabilityDto
                {
                    Id = ta.Id,
                    DayOfWeek = ta.DayOfWeek,
                    StartTime = ta.StartTime,
                    EndTime = ta.EndTime,
                    IsAvailable = ta.IsAvailable
                })
                .ToList()
        };
    }
}
