using SmartBooking.Application.Messaging;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class NotificationIngestService : INotificationIngestService
{
    private readonly INotificationRepository _notificationRepository;

    public NotificationIngestService(INotificationRepository notificationRepository)
    {
        _notificationRepository = notificationRepository;
    }

    public async Task IngestAsync(NotificationMessage message, CancellationToken cancellationToken = default)
    {
        var notification = new Notification
        {
            Id = Guid.NewGuid(),
            UserId = message.UserId,
            Title = message.Title,
            Message = message.Message,
            NotificationType = message.NotificationType,
            IsRead = false,
            CreatedAt = message.CreatedAt == default ? DateTime.UtcNow : message.CreatedAt
        };

        await _notificationRepository.AddAsync(notification, cancellationToken);
        await _notificationRepository.SaveChangesAsync(cancellationToken);
    }
}
