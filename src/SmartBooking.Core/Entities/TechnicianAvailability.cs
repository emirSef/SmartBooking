using SmartBooking.Core.Common;

namespace SmartBooking.Core.Entities;

public class TechnicianAvailability : BaseEntity
{
    public Guid TechnicianId { get; set; }
    public DayOfWeek DayOfWeek { get; set; }
    public TimeOnly StartTime { get; set; }
    public TimeOnly EndTime { get; set; }
    public bool IsAvailable { get; set; } = true;

    public Technician Technician { get; set; } = null!;
}
