using Microsoft.EntityFrameworkCore;
using SmartBooking.Core.Common;
using SmartBooking.Core.Interfaces;
using SmartBooking.Infrastructure.Persistence;

namespace SmartBooking.Infrastructure.Persistence.Repositories;

public class StatisticsRepository : IStatisticsRepository
{
    private const int PendingStatusId = 1;
    private const int ConfirmedStatusId = 2;
    private const int CompletedStatusId = 4;
    private const int CancelledStatusId = 5;
    private const int PaidPaymentStatusId = 2;

    private readonly ApplicationDbContext _context;

    public StatisticsRepository(ApplicationDbContext context)
    {
        _context = context;
    }

    public async Task<DashboardSummaryData> GetDashboardSummaryAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default)
    {
        var appointmentsQuery = ApplyAppointmentFilters(_context.Appointments.AsQueryable(), filter);

        var statusCounts = await appointmentsQuery
            .GroupBy(a => a.AppointmentStatusId)
            .Select(g => new { StatusId = g.Key, Count = g.Count() })
            .ToListAsync(cancellationToken);

        var paymentsQuery = _context.Payments
            .Where(p => p.PaymentStatusId == PaidPaymentStatusId);

        if (filter.DateFrom.HasValue)
        {
            paymentsQuery = paymentsQuery.Where(p => p.PaidAt >= filter.DateFrom.Value);
        }

        if (filter.DateTo.HasValue)
        {
            paymentsQuery = paymentsQuery.Where(p => p.PaidAt < filter.DateTo.Value);
        }

        if (filter.ServiceId.HasValue)
        {
            paymentsQuery = paymentsQuery.Where(p => p.Appointment.ServiceId == filter.ServiceId.Value);
        }

        var totalRevenue = await paymentsQuery.SumAsync(p => (decimal?)p.Amount, cancellationToken) ?? 0m;
        var paidAppointmentsCount = await paymentsQuery.CountAsync(cancellationToken);

        var activeServicesCount = await _context.Services.CountAsync(s => s.IsActive, cancellationToken);
        var activeTechniciansCount = await _context.Technicians.CountAsync(t => t.IsActive, cancellationToken);

        var averageRating = await _context.Reviews
            .Where(r => r.IsApproved)
            .AverageAsync(r => (double?)r.Rating, cancellationToken);

        return new DashboardSummaryData
        {
            TotalAppointments = statusCounts.Sum(x => x.Count),
            PendingAppointments = statusCounts.FirstOrDefault(x => x.StatusId == PendingStatusId)?.Count ?? 0,
            ConfirmedAppointments = statusCounts.FirstOrDefault(x => x.StatusId == ConfirmedStatusId)?.Count ?? 0,
            CompletedAppointments = statusCounts.FirstOrDefault(x => x.StatusId == CompletedStatusId)?.Count ?? 0,
            CancelledAppointments = statusCounts.FirstOrDefault(x => x.StatusId == CancelledStatusId)?.Count ?? 0,
            TotalRevenue = totalRevenue,
            PaidAppointmentsCount = paidAppointmentsCount,
            ActiveServicesCount = activeServicesCount,
            ActiveTechniciansCount = activeTechniciansCount,
            AverageCustomerRating = averageRating.HasValue ? Math.Round(averageRating.Value, 2) : null
        };
    }

    public async Task<IReadOnlyList<AppointmentsByDayData>> GetAppointmentsByDayAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default)
    {
        var query = ApplyAppointmentFilters(_context.Appointments.AsQueryable(), filter);

        var startTimes = await query
            .Select(a => a.StartAt)
            .ToListAsync(cancellationToken);

        return startTimes
            .GroupBy(BusinessTime.GetBusinessLocalDate)
            .Select(g => new AppointmentsByDayData
            {
                Date = g.Key.ToDateTime(TimeOnly.MinValue),
                Count = g.Count()
            })
            .OrderBy(x => x.Date)
            .ToList();
    }

    public async Task<IReadOnlyList<RevenueByServiceData>> GetRevenueByServiceAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default)
    {
        var query = _context.Payments
            .Where(p => p.PaymentStatusId == PaidPaymentStatusId);

        query = ApplyPaymentFilters(query, filter, paidOnly: true);

        return await query
            .GroupBy(p => new { p.Appointment.ServiceId, p.Appointment.Service.Name })
            .Select(g => new RevenueByServiceData
            {
                ServiceId = g.Key.ServiceId,
                ServiceName = g.Key.Name,
                Revenue = g.Sum(p => p.Amount),
                PaymentCount = g.Count()
            })
            .OrderByDescending(x => x.Revenue)
            .ToListAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<TopServiceData>> GetTopServicesAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default)
    {
        var appointmentsQuery = ApplyAppointmentFilters(_context.Appointments.AsQueryable(), filter)
            .Where(a => a.AppointmentStatusId == CompletedStatusId);

        var completedCounts = await appointmentsQuery
            .GroupBy(a => new { a.ServiceId, a.Service.Name })
            .Select(g => new
            {
                g.Key.ServiceId,
                g.Key.Name,
                CompletedCount = g.Count()
            })
            .ToListAsync(cancellationToken);

        var reviewStats = await _context.Reviews
            .Where(r => r.IsApproved)
            .GroupBy(r => r.ServiceId)
            .Select(g => new
            {
                ServiceId = g.Key,
                AverageRating = g.Average(r => r.Rating),
                ReviewCount = g.Count()
            })
            .ToListAsync(cancellationToken);

        return completedCounts
            .Select(item =>
            {
                var review = reviewStats.FirstOrDefault(r => r.ServiceId == item.ServiceId);
                return new TopServiceData
                {
                    ServiceId = item.ServiceId,
                    ServiceName = item.Name,
                    CompletedCount = item.CompletedCount,
                    AverageRating = review is null ? null : Math.Round(review.AverageRating, 2),
                    ReviewCount = review?.ReviewCount ?? 0
                };
            })
            .OrderByDescending(x => x.CompletedCount)
            .ThenByDescending(x => x.AverageRating ?? 0)
            .ToList();
    }

    public async Task<IReadOnlyList<TechnicianPerformanceData>> GetTechnicianPerformanceAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default)
    {
        return await BuildTechnicianPerformanceAsync(filter, cancellationToken);
    }

    public async Task<IReadOnlyList<AppointmentReportRowData>> GetAppointmentsReportAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default)
    {
        var query = ApplyAppointmentFilters(
            _context.Appointments
                .Include(a => a.Customer)
                .Include(a => a.Service)
                .Include(a => a.Technician!)
                .ThenInclude(t => t.User)
                .Include(a => a.AppointmentStatus)
                .Include(a => a.Payments)
                .ThenInclude(p => p.PaymentStatus)
                .AsQueryable(),
            filter);

        return await query
            .OrderByDescending(a => a.StartAt)
            .Select(a => new AppointmentReportRowData
            {
                AppointmentId = a.Id,
                CustomerName = a.Customer.FirstName + " " + a.Customer.LastName,
                ServiceName = a.Service.Name,
                TechnicianName = a.Technician != null
                    ? a.Technician.User.FirstName + " " + a.Technician.User.LastName
                    : null,
                StatusName = a.AppointmentStatus.Name,
                StartAt = a.StartAt,
                PaymentAmount = a.Payments
                    .OrderByDescending(p => p.CreatedAt)
                    .Select(p => (decimal?)p.Amount)
                    .FirstOrDefault(),
                PaymentStatusName = a.Payments
                    .OrderByDescending(p => p.CreatedAt)
                    .Select(p => p.PaymentStatus.Name)
                    .FirstOrDefault()
            })
            .ToListAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<RevenueReportRowData>> GetRevenueReportAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default)
    {
        var query = _context.Payments
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Service)
            .Include(p => p.Appointment)
            .ThenInclude(a => a.Customer)
            .Include(p => p.PaymentMethod)
            .AsQueryable();

        query = ApplyPaymentFilters(query, filter, paidOnly: !filter.PaymentStatusId.HasValue);

        if (filter.PaymentStatusId.HasValue)
        {
            query = query.Where(p => p.PaymentStatusId == filter.PaymentStatusId.Value);
        }

        return await query
            .OrderByDescending(p => p.PaidAt ?? p.CreatedAt)
            .Select(p => new RevenueReportRowData
            {
                PaymentId = p.Id,
                ServiceName = p.Appointment.Service.Name,
                CustomerName = p.Appointment.Customer.FirstName + " " + p.Appointment.Customer.LastName,
                Amount = p.Amount,
                Currency = p.Currency,
                PaidAt = p.PaidAt,
                PaymentMethodName = p.PaymentMethod.Name
            })
            .ToListAsync(cancellationToken);
    }

    public Task<IReadOnlyList<TechnicianPerformanceData>> GetTechnicianPerformanceReportAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default)
    {
        return BuildTechnicianPerformanceAsync(filter, cancellationToken);
    }

    public async Task<IReadOnlyList<ServicePopularityRowData>> GetServicePopularityReportAsync(
        ReportFilter filter,
        CancellationToken cancellationToken = default)
    {
        var appointmentsQuery = ApplyAppointmentFilters(_context.Appointments.AsQueryable(), filter);

        var appointmentStats = await appointmentsQuery
            .GroupBy(a => new { a.ServiceId, a.Service.Name })
            .Select(g => new
            {
                g.Key.ServiceId,
                g.Key.Name,
                TotalAppointmentsCount = g.Count(),
                CompletedAppointmentsCount = g.Count(a => a.AppointmentStatusId == CompletedStatusId)
            })
            .ToListAsync(cancellationToken);

        var reviewStats = await _context.Reviews
            .Where(r => r.IsApproved)
            .GroupBy(r => r.ServiceId)
            .Select(g => new
            {
                ServiceId = g.Key,
                AverageRating = g.Average(r => r.Rating),
                ReviewCount = g.Count()
            })
            .ToListAsync(cancellationToken);

        return appointmentStats
            .Select(item =>
            {
                var review = reviewStats.FirstOrDefault(r => r.ServiceId == item.ServiceId);
                return new ServicePopularityRowData
                {
                    ServiceId = item.ServiceId,
                    ServiceName = item.Name,
                    CompletedAppointmentsCount = item.CompletedAppointmentsCount,
                    TotalAppointmentsCount = item.TotalAppointmentsCount,
                    AverageRating = review is null ? null : Math.Round(review.AverageRating, 2),
                    ReviewCount = review?.ReviewCount ?? 0
                };
            })
            .OrderByDescending(x => x.CompletedAppointmentsCount)
            .ThenByDescending(x => x.TotalAppointmentsCount)
            .ToList();
    }

    private async Task<IReadOnlyList<TechnicianPerformanceData>> BuildTechnicianPerformanceAsync(
        ReportFilter filter,
        CancellationToken cancellationToken)
    {
        var query = ApplyAppointmentFilters(
            _context.Appointments.Where(a => a.TechnicianId != null),
            filter);

        var stats = await query
            .GroupBy(a => new
            {
                TechnicianId = a.TechnicianId!.Value,
                a.Technician!.User.FirstName,
                a.Technician.User.LastName
            })
            .Select(g => new
            {
                g.Key.TechnicianId,
                TechnicianName = g.Key.FirstName + " " + g.Key.LastName,
                AssignedAppointmentsCount = g.Count(),
                CompletedAppointmentsCount = g.Count(a => a.AppointmentStatusId == CompletedStatusId),
                CancellationCount = g.Count(a => a.AppointmentStatusId == CancelledStatusId)
            })
            .ToListAsync(cancellationToken);

        return stats
            .Select(item => new TechnicianPerformanceData
            {
                TechnicianId = item.TechnicianId,
                TechnicianName = item.TechnicianName,
                AssignedAppointmentsCount = item.AssignedAppointmentsCount,
                CompletedAppointmentsCount = item.CompletedAppointmentsCount,
                CancellationCount = item.CancellationCount,
                CompletionRate = item.AssignedAppointmentsCount == 0
                    ? 0
                    : Math.Round((decimal)item.CompletedAppointmentsCount / item.AssignedAppointmentsCount * 100, 2)
            })
            .OrderByDescending(x => x.CompletionRate)
            .ThenByDescending(x => x.CompletedAppointmentsCount)
            .ToList();
    }

    private static IQueryable<Core.Entities.Appointment> ApplyAppointmentFilters(
        IQueryable<Core.Entities.Appointment> query,
        ReportFilter filter)
    {
        if (filter.DateFrom.HasValue)
        {
            query = query.Where(a => a.StartAt >= filter.DateFrom.Value);
        }

        if (filter.DateTo.HasValue)
        {
            query = query.Where(a => a.StartAt < filter.DateTo.Value);
        }

        if (filter.ServiceId.HasValue)
        {
            query = query.Where(a => a.ServiceId == filter.ServiceId.Value);
        }

        if (filter.TechnicianId.HasValue)
        {
            query = query.Where(a => a.TechnicianId == filter.TechnicianId.Value);
        }

        if (filter.StatusId.HasValue)
        {
            query = query.Where(a => a.AppointmentStatusId == filter.StatusId.Value);
        }

        if (filter.PaymentStatusId.HasValue)
        {
            query = query.Where(a => a.Payments
                .OrderByDescending(p => p.CreatedAt)
                .Select(p => (int?)p.PaymentStatusId)
                .FirstOrDefault() == filter.PaymentStatusId.Value);
        }

        return query;
    }

    private static IQueryable<Core.Entities.Payment> ApplyPaymentFilters(
        IQueryable<Core.Entities.Payment> query,
        ReportFilter filter,
        bool paidOnly)
    {
        if (paidOnly)
        {
            query = query.Where(p => p.PaymentStatusId == PaidPaymentStatusId);
        }

        if (filter.DateFrom.HasValue)
        {
            query = query.Where(p => (p.PaidAt ?? p.CreatedAt) >= filter.DateFrom.Value);
        }

        if (filter.DateTo.HasValue)
        {
            query = query.Where(p => (p.PaidAt ?? p.CreatedAt) < filter.DateTo.Value);
        }

        if (filter.ServiceId.HasValue)
        {
            query = query.Where(p => p.Appointment.ServiceId == filter.ServiceId.Value);
        }

        if (filter.TechnicianId.HasValue)
        {
            query = query.Where(p => p.Appointment.TechnicianId == filter.TechnicianId.Value);
        }

        return query;
    }
}
