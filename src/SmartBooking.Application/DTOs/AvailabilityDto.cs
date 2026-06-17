namespace SmartBooking.Application.DTOs;

public class ServiceAvailabilityDto
{
    public Guid ServiceId { get; set; }
    public string ServiceName { get; set; } = string.Empty;
    public DateOnly Date { get; set; }
    public int DurationMinutes { get; set; }
    public IReadOnlyList<AvailableSlotDto> Slots { get; set; } = Array.Empty<AvailableSlotDto>();
}

public class AvailableSlotDto
{
    /// <summary>Slot start as UTC instant.</summary>
    public DateTime StartAt { get; set; }

    /// <summary>Slot end as UTC instant.</summary>
    public DateTime EndAt { get; set; }

    /// <summary>Slot start as business-local wall-clock time (what the user sees).</summary>
    public DateTime LocalStartAt { get; set; }

    /// <summary>Slot end as business-local wall-clock time.</summary>
    public DateTime LocalEndAt { get; set; }

    public IReadOnlyList<AvailableTechnicianDto> Technicians { get; set; } = Array.Empty<AvailableTechnicianDto>();
}

public class AvailableTechnicianDto
{
    public Guid TechnicianId { get; set; }
    public string FullName { get; set; } = string.Empty;
}
