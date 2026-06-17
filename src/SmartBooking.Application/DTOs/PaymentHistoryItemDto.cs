namespace SmartBooking.Application.DTOs;

public class PaymentHistoryItemDto
{
    public Guid Id { get; set; }
    public int PaymentStatusId { get; set; }
    public string PaymentStatusName { get; set; } = string.Empty;
    public int PaymentMethodId { get; set; }
    public string PaymentMethodName { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public string Currency { get; set; } = "KM";
    public decimal? ChargedAmount { get; set; }
    public string? ChargedCurrency { get; set; }
    public string? TransactionReference { get; set; }
    public string? RefundReason { get; set; }
    public DateTime? PaidAt { get; set; }
    public DateTime? RefundedAt { get; set; }
    public DateTime CreatedAt { get; set; }
}
