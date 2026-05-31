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

    public ServiceCategory ServiceCategory { get; set; } = null!;
    public ICollection<TechnicianService> TechnicianServices { get; set; } = new List<TechnicianService>();
    public ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();
    public ICollection<Review> Reviews { get; set; } = new List<Review>();
    public ICollection<RecommendationLog> RecommendationLogs { get; set; } = new List<RecommendationLog>();
}
