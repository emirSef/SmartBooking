namespace SmartBooking.Application.Models;

public class CurrentUserContext
{
    public Guid UserId { get; init; }
    public IReadOnlyList<string> Roles { get; init; } = Array.Empty<string>();

    public bool IsAdmin => Roles.Contains(Common.RoleNames.Admin);
    public bool IsCustomer => Roles.Contains(Common.RoleNames.Customer);
    public bool IsTechnician => Roles.Contains(Common.RoleNames.Technician);
}
