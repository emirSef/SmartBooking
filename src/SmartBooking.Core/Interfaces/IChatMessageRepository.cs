using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public interface IChatMessageRepository : IRepository<ChatMessage>
{
    Task<IReadOnlyList<ChatMessage>> GetBySessionIdAsync(
        Guid chatSessionId,
        CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<ChatMessage> Items, int TotalCount)> GetPagedBySessionIdAsync(
        Guid chatSessionId,
        int page,
        int pageSize,
        CancellationToken cancellationToken = default);
}
