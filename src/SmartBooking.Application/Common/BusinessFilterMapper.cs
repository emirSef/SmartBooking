using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Core.Common;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Common;

/// <summary>
/// Converts calendar-date filters from clients into UTC instant bounds using the business timezone.
/// </summary>
public static class BusinessFilterMapper
{
    public static ReportFilter ToReportFilter(ReportFilterRequest request)
    {
        return new ReportFilter
        {
            DateFrom = BusinessTime.ToInclusiveUtcStart(request.DateFrom),
            DateTo = BusinessTime.ToExclusiveUtcEnd(request.DateTo),
            ServiceId = request.ServiceId,
            TechnicianId = request.TechnicianId,
            StatusId = request.StatusId,
            PaymentStatusId = request.PaymentStatusId
        };
    }

    public static AppointmentQueryFilter ToAppointmentQueryFilter(
        AppointmentFilterRequest filter,
        CurrentUserContext currentUser)
    {
        var page = filter.Page < 1 ? 1 : filter.Page;
        var pageSize = filter.PageSize < 1 ? 10 : filter.PageSize > 100 ? 100 : filter.PageSize;

        var queryFilter = new AppointmentQueryFilter
        {
            Search = filter.Search,
            ServiceId = filter.ServiceId,
            TechnicianId = filter.TechnicianId,
            StatusId = filter.StatusId,
            DateFrom = BusinessTime.ToInclusiveUtcStart(filter.DateFrom),
            DateTo = BusinessTime.ToExclusiveUtcEnd(filter.DateTo),
            PaymentStatusId = filter.PaymentStatusId,
            Page = page,
            PageSize = pageSize
        };

        if (currentUser.IsAdmin)
        {
            return queryFilter;
        }

        if (currentUser.IsCustomer)
        {
            queryFilter.CustomerId = currentUser.UserId;
            return queryFilter;
        }

        if (currentUser.IsTechnician)
        {
            queryFilter.TechnicianUserId = currentUser.UserId;
            return queryFilter;
        }

        throw new ForbiddenException("You are not allowed to view appointments.");
    }
}
