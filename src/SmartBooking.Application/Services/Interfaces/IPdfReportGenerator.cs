using SmartBooking.Application.DTOs;

namespace SmartBooking.Application.Services.Interfaces;

public interface IPdfReportGenerator
{
    byte[] GenerateAppointmentsReport(AppointmentsReportDto report);
    byte[] GenerateRevenueReport(RevenueReportDto report);
}
