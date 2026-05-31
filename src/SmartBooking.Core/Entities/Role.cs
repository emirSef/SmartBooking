using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class Role : LookupEntity
{
    public ICollection<UserRole> UserRoles { get; set; } = new List<UserRole>();
}
