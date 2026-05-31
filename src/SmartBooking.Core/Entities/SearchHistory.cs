using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class SearchHistory : BaseEntity
{
    public Guid UserId { get; set; }
    public string SearchQuery { get; set; } = string.Empty;

    public User User { get; set; } = null!;
}
