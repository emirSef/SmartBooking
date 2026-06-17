namespace SmartBooking.Application.DTOs;

/// <summary>
/// Read-only system lookup values. These drive backend business rules
/// and are intentionally not editable from the admin UI.
/// </summary>
public class SystemLookupsDto
{
    public IReadOnlyList<SystemLookupItemDto> AppointmentStatuses { get; set; } = [];
    public IReadOnlyList<SystemLookupItemDto> PaymentStatuses { get; set; } = [];
    public IReadOnlyList<SystemLookupItemDto> PaymentMethods { get; set; } = [];
    public IReadOnlyList<SystemLookupItemDto> Roles { get; set; } = [];
}

public class SystemLookupItemDto
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Code { get; set; } = string.Empty;
    public bool IsActive { get; set; }
}
