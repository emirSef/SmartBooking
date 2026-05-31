using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Messaging;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class NotificationService : INotificationService
{
    private readonly INotificationRepository _notificationRepository;

    public NotificationService(INotificationRepository notificationRepository)
    {
        _notificationRepository = notificationRepository;
    }

    public async Task<PagedResult<NotificationDto>> GetPagedAsync(
        NotificationFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var queryFilter = BuildQueryFilter(filter, currentUser);
        var (items, totalCount) = await _notificationRepository.GetPagedAsync(queryFilter, cancellationToken);
        var pageSize = queryFilter.PageSize;

        return new PagedResult<NotificationDto>
        {
            Items = items.Select(MapToDto).ToList(),
            Page = queryFilter.Page,
            PageSize = pageSize,
            TotalCount = totalCount,
            TotalPages = totalCount == 0 ? 0 : (int)Math.Ceiling(totalCount / (double)pageSize)
        };
    }

    public async Task<NotificationDto?> GetByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var notification = await _notificationRepository.GetDetailsByIdAsync(id, cancellationToken);
        if (notification is null)
        {
            return null;
        }

        EnsureCanAccess(notification, currentUser);
        return MapToDto(notification);
    }

    public async Task<NotificationDto> MarkAsReadAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var notification = await _notificationRepository.GetDetailsByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Notification not found.");

        EnsureCanAccess(notification, currentUser);

        if (!notification.IsRead)
        {
            notification.IsRead = true;
            notification.ReadAt = DateTime.UtcNow;
            notification.UpdatedAt = DateTime.UtcNow;
            _notificationRepository.Update(notification);
            await _notificationRepository.SaveChangesAsync(cancellationToken);
        }

        return MapToDto(notification);
    }

    public async Task<int> MarkAllAsReadAsync(
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var userId = ResolveUserIdForMutation(currentUser);
        return await _notificationRepository.MarkAllAsReadAsync(userId, cancellationToken);
    }

    private static NotificationQueryFilter BuildQueryFilter(
        NotificationFilterRequest filter,
        CurrentUserContext currentUser)
    {
        var queryFilter = new NotificationQueryFilter
        {
            IsRead = filter.IsRead,
            NotificationType = filter.NotificationType,
            DateFrom = filter.DateFrom,
            DateTo = filter.DateTo,
            Page = filter.Page,
            PageSize = filter.PageSize
        };

        if (currentUser.IsAdmin && filter.UserId.HasValue)
        {
            queryFilter.UserId = filter.UserId;
        }
        else
        {
            queryFilter.UserId = currentUser.UserId;
        }

        return queryFilter;
    }

    private static void EnsureCanAccess(Notification notification, CurrentUserContext currentUser)
    {
        if (currentUser.IsAdmin)
        {
            return;
        }

        if (notification.UserId == currentUser.UserId)
        {
            return;
        }

        throw new ForbiddenException("You are not allowed to access this notification.");
    }

    private static Guid ResolveUserIdForMutation(CurrentUserContext currentUser)
    {
        if (currentUser.IsAdmin)
        {
            return currentUser.UserId;
        }

        return currentUser.UserId;
    }

    private static NotificationDto MapToDto(Notification notification)
    {
        return new NotificationDto
        {
            Id = notification.Id,
            UserId = notification.UserId,
            Title = notification.Title,
            Message = notification.Message,
            NotificationType = notification.NotificationType,
            IsRead = notification.IsRead,
            ReadAt = notification.ReadAt,
            CreatedAt = notification.CreatedAt
        };
    }
}
