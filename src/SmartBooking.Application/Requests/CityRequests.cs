using System.ComponentModel.DataAnnotations;

namespace SmartBooking.Application.Requests;

public class CreateCityRequest
{
    [Required]
    public Guid CountryId { get; set; }

    [Required]
    [MaxLength(200)]
    public string Name { get; set; } = string.Empty;
}

public class UpdateCityRequest
{
    [Required]
    public Guid CountryId { get; set; }

    [Required]
    [MaxLength(200)]
    public string Name { get; set; } = string.Empty;

    public bool IsActive { get; set; } = true;
}
