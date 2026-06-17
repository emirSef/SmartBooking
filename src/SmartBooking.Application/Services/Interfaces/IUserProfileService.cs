using SmartBooking.Application.DTOs;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface IUserProfileService
{
    Task<UserProfileDto> GetMeAsync(Guid userId, CancellationToken cancellationToken = default);

    Task<UserProfileDto> UpdateMeAsync(
        Guid userId,
        UpdateProfileRequest request,
        CancellationToken cancellationToken = default);

    Task ChangePasswordAsync(
        Guid userId,
        ChangePasswordRequest request,
        CancellationToken cancellationToken = default);

    Task<PagedResult<UserProfileDto>> GetPagedAsync(
        UserFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<UserProfileDto> AdminUpdateAsync(
        Guid userId,
        AdminUpdateUserRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);

    Task<UserProfileDto> SetActiveAsync(
        Guid userId,
        bool isActive,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default);
}
