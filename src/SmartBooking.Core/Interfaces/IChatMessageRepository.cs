using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public interface IChatMessageRepository : IRepository<ChatMessage>
{
    Task<IReadOnlyList<ChatMessage>> GetBySessionIdAsync(
        Guid chatSessionId,
        CancellationToken cancellationToken = default);
}
