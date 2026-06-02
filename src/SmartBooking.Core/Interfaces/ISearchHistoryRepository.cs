namespace SmartBooking.Core.Interfaces;

public interface ISearchHistoryRepository
{
    Task AddQueryAsync(Guid userId, string query, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<string>> GetRecentQueriesByUserIdAsync(
        Guid userId,
        int take = 20,
        CancellationToken cancellationToken = default);
}
