using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Interfaces;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class UserProfileService : IUserProfileService
{
    private readonly IUserRepository _userRepository;
    private readonly ICityRepository _cityRepository;
    private readonly IPasswordHasher _passwordHasher;

    public UserProfileService(
        IUserRepository userRepository,
        ICityRepository cityRepository,
        IPasswordHasher passwordHasher)
    {
        _userRepository = userRepository;
        _cityRepository = cityRepository;
        _passwordHasher = passwordHasher;
    }

    public async Task<UserProfileDto> GetMeAsync(Guid userId, CancellationToken cancellationToken = default)
    {
        var user = await _userRepository.GetByIdWithRolesAndCityAsync(userId, cancellationToken)
            ?? throw new NotFoundException("User not found.");

        return MapToDto(user);
    }

    public async Task<UserProfileDto> UpdateMeAsync(
        Guid userId,
        UpdateProfileRequest request,
        CancellationToken cancellationToken = default)
    {
        var user = await _userRepository.GetByIdWithRolesAndCityAsync(userId, cancellationToken)
            ?? throw new NotFoundException("User not found.");

        if (request.CityId.HasValue
            && !await _cityRepository.ExistsActiveAsync(request.CityId.Value, cancellationToken))
        {
            throw new ValidationException("Invalid city.");
        }

        user.FirstName = request.FirstName.Trim();
        user.LastName = request.LastName.Trim();
        user.PhoneNumber = string.IsNullOrWhiteSpace(request.PhoneNumber) ? null : request.PhoneNumber.Trim();
        user.CityId = request.CityId;
        user.UpdatedAt = DateTime.UtcNow;

        _userRepository.Update(user);
        await _userRepository.SaveChangesAsync(cancellationToken);

        var updated = await _userRepository.GetByIdWithRolesAndCityAsync(userId, cancellationToken);
        return MapToDto(updated!);
    }

    public async Task ChangePasswordAsync(
        Guid userId,
        ChangePasswordRequest request,
        CancellationToken cancellationToken = default)
    {
        var user = await _userRepository.GetByIdWithRolesAsync(userId, cancellationToken)
            ?? throw new NotFoundException("User not found.");

        if (!_passwordHasher.Verify(request.CurrentPassword, user.PasswordHash))
        {
            throw new ValidationException("Current password is incorrect.");
        }

        if (request.NewPassword != request.ConfirmNewPassword)
        {
            throw new ValidationException("New password and confirmation do not match.");
        }

        if (request.NewPassword.Length < 8)
        {
            throw new ValidationException("New password must be at least 8 characters long.");
        }

        if (request.NewPassword == request.CurrentPassword)
        {
            throw new ValidationException("New password must be different from the current password.");
        }

        user.PasswordHash = _passwordHasher.Hash(request.NewPassword);
        user.UpdatedAt = DateTime.UtcNow;

        _userRepository.Update(user);
        await _userRepository.SaveChangesAsync(cancellationToken);
    }

    public async Task<PagedResult<UserProfileDto>> GetPagedAsync(
        UserFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);

        var page = filter.Page < 1 ? 1 : filter.Page;
        var pageSize = filter.PageSize < 1 ? 10 : filter.PageSize > 100 ? 100 : filter.PageSize;

        var queryFilter = new UserQueryFilter
        {
            Search = filter.Search,
            RoleName = filter.Role,
            IsActive = filter.IsActive,
            Page = page,
            PageSize = pageSize
        };

        var (items, totalCount) = await _userRepository.GetPagedAsync(queryFilter, cancellationToken);

        return new PagedResult<UserProfileDto>
        {
            Items = items.Select(MapToDto).ToList(),
            Page = page,
            PageSize = pageSize,
            TotalCount = totalCount,
            TotalPages = totalCount == 0 ? 0 : (int)Math.Ceiling(totalCount / (double)pageSize)
        };
    }

    public async Task<UserProfileDto> AdminUpdateAsync(
        Guid userId,
        AdminUpdateUserRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);

        var user = await _userRepository.GetByIdWithRolesAndCityAsync(userId, cancellationToken)
            ?? throw new NotFoundException("User not found.");

        if (request.CityId.HasValue
            && !await _cityRepository.ExistsActiveAsync(request.CityId.Value, cancellationToken))
        {
            throw new ValidationException("Invalid city.");
        }

        user.FirstName = request.FirstName.Trim();
        user.LastName = request.LastName.Trim();
        user.PhoneNumber = string.IsNullOrWhiteSpace(request.PhoneNumber) ? null : request.PhoneNumber.Trim();
        user.CityId = request.CityId;
        user.UpdatedAt = DateTime.UtcNow;

        _userRepository.Update(user);
        await _userRepository.SaveChangesAsync(cancellationToken);

        var updated = await _userRepository.GetByIdWithRolesAndCityAsync(userId, cancellationToken);
        return MapToDto(updated!);
    }

    public async Task<UserProfileDto> SetActiveAsync(
        Guid userId,
        bool isActive,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdmin(currentUser);

        if (userId == currentUser.UserId && !isActive)
        {
            throw new ValidationException("You cannot deactivate your own account.");
        }

        var user = await _userRepository.GetByIdWithRolesAndCityAsync(userId, cancellationToken)
            ?? throw new NotFoundException("User not found.");

        user.IsActive = isActive;
        user.UpdatedAt = DateTime.UtcNow;

        _userRepository.Update(user);
        await _userRepository.SaveChangesAsync(cancellationToken);

        return MapToDto(user);
    }

    private static void EnsureAdmin(CurrentUserContext currentUser)
    {
        if (!currentUser.IsAdmin)
        {
            throw new ForbiddenException("Only administrators can manage users.");
        }
    }

    private static UserProfileDto MapToDto(User user)
    {
        return new UserProfileDto
        {
            Id = user.Id,
            FirstName = user.FirstName,
            LastName = user.LastName,
            Email = user.Email,
            PhoneNumber = user.PhoneNumber,
            CityId = user.CityId,
            CityName = user.City?.Name,
            IsActive = user.IsActive,
            Roles = user.UserRoles.Select(ur => ur.Role.Name).ToList(),
            CreatedAt = user.CreatedAt
        };
    }
}
