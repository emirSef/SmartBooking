using System.ComponentModel.DataAnnotations;

namespace SmartBooking.Application.Requests;

public class UpdateServiceRequest
{
    [Required]
    [MaxLength(200)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(1000)]
    public string? Description { get; set; }

    [Required]
    public Guid ServiceCategoryId { get; set; }

    [Range(0.01, double.MaxValue, ErrorMessage = "Price must be greater than 0.")]
    public decimal Price { get; set; }

    [Range(1, int.MaxValue, ErrorMessage = "DurationMinutes must be greater than 0.")]
    public int DurationMinutes { get; set; }

    [MaxLength(500)]
    [Url(ErrorMessage = "ImageUrl must be a valid URL.")]
    public string? ImageUrl { get; set; }

    public bool IsActive { get; set; } = true;
}
