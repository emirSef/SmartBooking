using Microsoft.Extensions.Logging;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Common;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class AvailabilityService : IAvailabilityService
{
    private const int SlotStepMinutes = 30;

    private readonly IServiceRepository _serviceRepository;
    private readonly ITechnicianRepository _technicianRepository;
    private readonly IAppointmentRepository _appointmentRepository;
    private readonly ILogger<AvailabilityService> _logger;

    public AvailabilityService(
        IServiceRepository serviceRepository,
        ITechnicianRepository technicianRepository,
        IAppointmentRepository appointmentRepository,
        ILogger<AvailabilityService> logger)
    {
        _serviceRepository = serviceRepository;
        _technicianRepository = technicianRepository;
        _appointmentRepository = appointmentRepository;
        _logger = logger;
    }
    public async Task<ServiceAvailabilityDto> GetAvailableSlotsAsync(
        Guid serviceId,
        DateOnly date,
        CancellationToken cancellationToken = default)
    {
        var service = await _serviceRepository.GetByIdWithCategoryAsync(serviceId, cancellationToken);
        if (service is null || !service.IsActive)
        {
            throw new NotFoundException("Service not found or inactive.");
        }

        var technicians = await _technicianRepository.GetActiveTechniciansForServiceAsync(serviceId, cancellationToken);
        _logger.LogDebug(
            "Availability lookup for service {ServiceId} on {Date}: {TechnicianCount} active technicians",
            serviceId,
            date,
            technicians.Count);

        if (technicians.Count == 0)
        {
            _logger.LogDebug(
                "No active technicians for service {ServiceId} on {Date}; returning empty slots",
                serviceId,
                date);
            return EmptyResult(service, date);
        }
        var technicianIds = technicians.Select(t => t.Id).ToList();
        var availabilities = await _technicianRepository.GetAvailabilitiesForDayAsync(
            technicianIds, date.DayOfWeek, cancellationToken);

        if (availabilities.Count == 0)
        {
            _logger.LogDebug(
                "No availability windows for service {ServiceId} on {Date}; returning empty slots",
                serviceId,
                date);
            return EmptyResult(service, date);
        }
        // The whole business-local day expressed as a UTC window, used to load
        // existing appointments that could collide with candidate slots.
        var (dayStartUtc, dayEndUtc) = BusinessTime.GetBusinessDayUtcRange(date);

        var existingAppointments = await _appointmentRepository.GetActiveAppointmentsForTechniciansAsync(
            technicianIds, dayStartUtc, dayEndUtc, cancellationToken);

        var techniciansById = technicians.ToDictionary(t => t.Id);
        var nowUtc = DateTime.UtcNow;
        var slotMap = new SortedDictionary<DateTime, List<AvailableTechnicianDto>>();

        foreach (var availability in availabilities)
        {
            if (!techniciansById.TryGetValue(availability.TechnicianId, out var technician))
            {
                continue;
            }

            for (var slotStart = availability.StartTime;
                 slotStart.AddMinutes(service.DurationMinutes) <= availability.EndTime;
                 slotStart = slotStart.AddMinutes(SlotStepMinutes))
            {
                var slotStartUtc = BusinessTime.ToUtc(date.ToDateTime(slotStart));
                var slotEndUtc = slotStartUtc.AddMinutes(service.DurationMinutes);

                if (slotStartUtc <= nowUtc)
                {
                    continue;
                }

                var hasOverlap = existingAppointments.Any(a =>
                    a.TechnicianId == technician.Id &&
                    a.StartAt < slotEndUtc &&
                    slotStartUtc < a.EndAt);

                if (hasOverlap)
                {
                    continue;
                }

                if (!slotMap.TryGetValue(slotStartUtc, out var slotTechnicians))
                {
                    slotTechnicians = new List<AvailableTechnicianDto>();
                    slotMap[slotStartUtc] = slotTechnicians;
                }

                if (slotTechnicians.All(t => t.TechnicianId != technician.Id))
                {
                    slotTechnicians.Add(new AvailableTechnicianDto
                    {
                        TechnicianId = technician.Id,
                        FullName = $"{technician.User.FirstName} {technician.User.LastName}".Trim()
                    });
                }
            }
        }

        var result = new ServiceAvailabilityDto
        {
            ServiceId = service.Id,
            ServiceName = service.Name,
            Date = date,
            DurationMinutes = service.DurationMinutes,
            Slots = slotMap.Select(kvp => new AvailableSlotDto
            {
                StartAt = kvp.Key,
                EndAt = kvp.Key.AddMinutes(service.DurationMinutes),
                LocalStartAt = BusinessTime.ToBusinessTime(kvp.Key),
                LocalEndAt = BusinessTime.ToBusinessTime(kvp.Key.AddMinutes(service.DurationMinutes)),
                Technicians = kvp.Value
            }).ToList()
        };

        _logger.LogDebug(
            "Availability lookup for service {ServiceId} on {Date}: {SlotCount} slots returned",
            serviceId,
            date,
            result.Slots.Count);

        return result;
    }
    private static ServiceAvailabilityDto EmptyResult(Service service, DateOnly date)
    {
        return new ServiceAvailabilityDto
        {
            ServiceId = service.Id,
            ServiceName = service.Name,
            Date = date,
            DurationMinutes = service.DurationMinutes,
            Slots = Array.Empty<AvailableSlotDto>()
        };
    }
}
