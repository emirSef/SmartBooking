using SmartBooking.Core.Common;

namespace SmartBooking.Core.Interfaces;

/// <summary>
/// Read-only access to system lookup tables (statuses, methods, roles).
/// These values drive business rules and are not editable through the UI.
/// </summary>
public interface ISystemLookupRepository
{
    Task<IReadOnlyList<LookupEntity>> GetAppointmentStatusesAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<LookupEntity>> GetPaymentStatusesAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<LookupEntity>> GetPaymentMethodsAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<LookupEntity>> GetRolesAsync(CancellationToken cancellationToken = default);
}
