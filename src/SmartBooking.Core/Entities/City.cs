using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class City : BaseEntity
{
    public Guid CountryId { get; set; }
    public string Name { get; set; } = string.Empty;
    public bool IsActive { get; set; } = true;

    public Country Country { get; set; } = null!;
    public ICollection<User> Users { get; set; } = new List<User>();
}
