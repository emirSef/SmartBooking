namespace SmartBooking.Application.DTOs;

public class TechnicianDto
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string? PhoneNumber { get; set; }
    public Guid? CityId { get; set; }
    public string? CityName { get; set; }
    public bool IsActive { get; set; }
    public string? Bio { get; set; }
    public IReadOnlyList<Guid> ServiceIds { get; set; } = Array.Empty<Guid>();
    public IReadOnlyList<string> ServiceNames { get; set; } = Array.Empty<string>();
    public int ServiceCount { get; set; }
    public int AvailabilityWindowCount { get; set; }
    public DateTime CreatedAt { get; set; }
}

public class TechnicianAvailabilityDto
{
    public Guid Id { get; set; }
    public DayOfWeek DayOfWeek { get; set; }
    public TimeOnly StartTime { get; set; }
    public TimeOnly EndTime { get; set; }
    public bool IsAvailable { get; set; }
}

public class TechnicianServiceAssignmentDto
{
    public Guid ServiceId { get; set; }
    public string ServiceName { get; set; } = string.Empty;
    public bool IsActive { get; set; }
}

public class TechnicianDetailsDto : TechnicianDto
{
    public IReadOnlyList<TechnicianServiceAssignmentDto> Services { get; set; } = Array.Empty<TechnicianServiceAssignmentDto>();
    public IReadOnlyList<TechnicianAvailabilityDto> Availability { get; set; } = Array.Empty<TechnicianAvailabilityDto>();
}
