using System.ComponentModel.DataAnnotations;

namespace SmartBooking.Application.Requests;

public class RecordSearchHistoryRequest
{
    [Required]
    [MinLength(2)]
    [MaxLength(500)]
    public string Query { get; set; } = string.Empty;
}
