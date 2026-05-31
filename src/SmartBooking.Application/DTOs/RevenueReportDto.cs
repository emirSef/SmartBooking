namespace SmartBooking.Application.DTOs;

public class RevenueReportDto
{
    public DateTime GeneratedAt { get; set; }
    public DateTime? DateFrom { get; set; }
    public DateTime? DateTo { get; set; }
    public decimal TotalRevenue { get; set; }
    public int TotalPayments { get; set; }
    public IReadOnlyList<RevenueReportRowDto> Items { get; set; } = Array.Empty<RevenueReportRowDto>();
}

public class RevenueReportRowDto
{
    public Guid PaymentId { get; set; }
    public string ServiceName { get; set; } = string.Empty;
    public string CustomerName { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "KM";
    public DateTime? PaidAt { get; set; }
    public string PaymentMethodName { get; set; } = string.Empty;
}
