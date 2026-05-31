using System.ComponentModel.DataAnnotations;

namespace SmartBooking.Application.Requests;

public class UpdateServiceCategoryRequest
{
    [Required]
    [MaxLength(200)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(1000)]
    public string Description { get; set; } = string.Empty;

    public bool IsActive { get; set; } = true;
}
