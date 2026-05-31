using SmartBooking.Core.Entities;

namespace SmartBooking.Core.Interfaces;

public interface ITechnicianRepository
{
    Task<Technician?> GetByIdAsync(Guid id, CancellationToken cancellationToken = default);
    Task<Technician?> GetByUserIdAsync(Guid userId, CancellationToken cancellationToken = default);
    Task<bool> OffersServiceAsync(Guid technicianId, Guid serviceId, CancellationToken cancellationToken = default);
    Task<bool> IsAvailableForSlotAsync(Guid technicianId, DateTime startAt, DateTime endAt, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<Technician>> GetActiveTechniciansAsync(CancellationToken cancellationToken = default);
}
