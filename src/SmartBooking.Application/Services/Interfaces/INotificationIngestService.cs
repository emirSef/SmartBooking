using SmartBooking.Application.Messaging;

namespace SmartBooking.Application.Services.Interfaces;

public interface INotificationIngestService
{
    Task IngestAsync(NotificationMessage message, CancellationToken cancellationToken = default);
}
