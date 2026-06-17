using System.ComponentModel.DataAnnotations;

namespace SmartBooking.Application.Requests;

public class TechnicianAvailabilityWindowRequest
{
    public DayOfWeek DayOfWeek { get; set; }

    [Required]
    public TimeOnly StartTime { get; set; }

    [Required]
    public TimeOnly EndTime { get; set; }

    public bool IsAvailable { get; set; } = true;
}

public class CreateTechnicianRequest
{
    [Required]
    [MaxLength(100)]
    public string FirstName { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string LastName { get; set; } = string.Empty;

    [Required]
    [EmailAddress]
    [MaxLength(256)]
    public string Email { get; set; } = string.Empty;

    [Required]
    [MinLength(8)]
    public string Password { get; set; } = string.Empty;

    [MaxLength(30)]
    public string? PhoneNumber { get; set; }

    [Required]
    public Guid CityId { get; set; }

    public bool IsActive { get; set; } = true;

    [MaxLength(2000)]
    public string? Bio { get; set; }

    [Required]
    [MinLength(1, ErrorMessage = "At least one service must be selected.")]
    public List<Guid> ServiceIds { get; set; } = new();

    [Required]
    [MinLength(1, ErrorMessage = "At least one availability window must be provided.")]
    public List<TechnicianAvailabilityWindowRequest> Availability { get; set; } = new();
}

public class UpdateTechnicianRequest
{
    [Required]
    [MaxLength(100)]
    public string FirstName { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string LastName { get; set; } = string.Empty;

    [MaxLength(30)]
    public string? PhoneNumber { get; set; }

    [Required]
    public Guid CityId { get; set; }

    public bool IsActive { get; set; } = true;

    [MaxLength(2000)]
    public string? Bio { get; set; }
}

public class UpdateTechnicianServicesRequest
{
    [Required]
    [MinLength(1, ErrorMessage = "At least one service must be selected.")]
    public List<Guid> ServiceIds { get; set; } = new();
}

public class UpdateTechnicianAvailabilityRequest
{
    [Required]
    [MinLength(1, ErrorMessage = "At least one availability window must be provided.")]
    public List<TechnicianAvailabilityWindowRequest> Availability { get; set; } = new();
}

public class TechnicianFilterRequest
{
    public string? Search { get; set; }
    public bool? IsActive { get; set; }
    public int Page { get; set; } = 1;
    public int PageSize { get; set; } = 10;
}
