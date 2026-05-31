using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public interface IRoleRepository
{
    Task<Role?> GetByCodeAsync(string code, CancellationToken cancellationToken = default);
}
