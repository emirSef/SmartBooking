using SmartBooking.Application.Messaging;

namespace SmartBooking.Application.Interfaces;

public interface IMessagePublisher
{
    Task PublishAsync(NotificationMessage message, CancellationToken cancellationToken = default);
}
