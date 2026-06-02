using SmartBooking.Application.Requests;

namespace SmartBooking.Application.Services.Interfaces;

public interface ISearchHistoryService
{
    Task RecordQueryAsync(Guid userId, RecordSearchHistoryRequest request, CancellationToken cancellationToken = default);
}
