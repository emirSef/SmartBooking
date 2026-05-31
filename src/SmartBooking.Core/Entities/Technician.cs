using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class Technician : BaseEntity
{
    public Guid UserId { get; set; }
    public string? Bio { get; set; }
    public bool IsActive { get; set; } = true;

    public User User { get; set; } = null!;
    public ICollection<TechnicianService> TechnicianServices { get; set; } = new List<TechnicianService>();
    public ICollection<TechnicianAvailability> Availabilities { get; set; } = new List<TechnicianAvailability>();
    public ICollection<Appointment> Appointments { get; set; } = new List<Appointment>();
}
