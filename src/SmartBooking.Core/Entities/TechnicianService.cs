namespace SmartBooking.Core.Entities;

public class TechnicianService
{
    public Guid TechnicianId { get; set; }
    public Guid ServiceId { get; set; }
    public bool IsActive { get; set; } = true;

    public Technician Technician { get; set; } = null!;
    public Service Service { get; set; } = null!;
}
