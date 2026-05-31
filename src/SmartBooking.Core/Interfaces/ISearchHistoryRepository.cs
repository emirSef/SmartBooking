namespace SmartBooking.Core.Interfaces;

public interface ISearchHistoryRepository
{
    Task<IReadOnlyList<string>> GetRecentQueriesByUserIdAsync(
        Guid userId,
        int take = 20,
        CancellationToken cancellationToken = default);
}
