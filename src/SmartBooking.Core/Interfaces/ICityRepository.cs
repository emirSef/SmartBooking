namespace SmartBooking.Core.Interfaces;

public interface ICityRepository
{
    Task<bool> ExistsActiveAsync(Guid cityId, CancellationToken cancellationToken = default);
}
