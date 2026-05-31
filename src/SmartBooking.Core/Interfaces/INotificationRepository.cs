using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public class NotificationQueryFilter
{
    public Guid? UserId { get; set; }
    public bool? IsRead { get; set; }
    public string? NotificationType { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
}

public interface INotificationRepository : IRepository<Notification>
{
    Task<Notification?> GetDetailsByIdAsync(Guid id, CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<Notification> Items, int TotalCount)> GetPagedAsync(
        NotificationQueryFilter filter,
        CancellationToken cancellationToken = default);

    Task<int> MarkAllAsReadAsync(Guid userId, CancellationToken cancellationToken = default);
}
