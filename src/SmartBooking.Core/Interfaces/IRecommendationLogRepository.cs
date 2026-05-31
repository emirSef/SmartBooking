using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public class RecommendationLogQueryFilter
{
    public Guid? UserId { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
}

public interface IRecommendationLogRepository : IRepository<RecommendationLog>
{
    Task AddRangeAsync(IEnumerable<RecommendationLog> logs, CancellationToken cancellationToken = default);

    Task<(IReadOnlyList<RecommendationLog> Items, int TotalCount)> GetPagedAsync(
        RecommendationLogQueryFilter filter,
        CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RecommendationLog>> GetLatestBatchForUserAsync(
        Guid userId,
        CancellationToken cancellationToken = default);
}
