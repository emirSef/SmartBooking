using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public class ChatSessionQueryFilter
{
    public Guid? UserId { get; set; }
    public bool? IsActive { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
}

public interface IChatSessionRepository : IRepository<ChatSession>
{
    Task<ChatSession?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<ChatSession> Items, int TotalCount)> GetPagedAsync(
        ChatSessionQueryFilter filter,
        CancellationToken cancellationToken = default);
}
