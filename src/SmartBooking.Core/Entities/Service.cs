using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class Service : BaseEntity
{
    public Guid ServiceCategoryId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public decimal Price { get; set; }
    public int DurationMinutes { get; set; }
    public bool IsActive { get; set; } = true;

    /// <summary>URL of the service image shown in lists and detail screens.</summary>
    public string? ImageUrl { get; set; }

    public ServiceCategory ServiceCategory { get; set; } = null!;
    public ICollection<TechnicianService> TechnicianServices { get; set; } = new List<TechnicianService>();
    public ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();
    public ICollection<Review> Reviews { get; set; } = new List<Review>();
    public ICollection<RecommendationLog> RecommendationLogs { get; set; } = new List<RecommendationLog>();
}
