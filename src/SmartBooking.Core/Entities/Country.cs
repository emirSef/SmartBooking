using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class Country : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public string IsoCode { get; set; } = string.Empty;
    public bool IsActive { get; set; } = true;

    public ICollection<City> Cities { get; set; } = new List<City>();
}
