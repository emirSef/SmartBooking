using SmartBooking.Application.Common;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Interfaces;
using SmartBooking.Application.Messaging;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class AppointmentService : IAppointmentService
{
    private readonly IAppointmentRepository _appointmentRepository;
    private readonly IServiceRepository _serviceRepository;
    private readonly ITechnicianRepository _technicianRepository;
    private readonly IUserRepository _userRepository;
    private readonly IMessagePublisher _messagePublisher;

    public AppointmentService(
        IAppointmentRepository appointmentRepository,
        IServiceRepository serviceRepository,
        ITechnicianRepository technicianRepository,
        IUserRepository userRepository,
        IMessagePublisher messagePublisher)
    {
        _appointmentRepository = appointmentRepository;
        _serviceRepository = serviceRepository;
        _technicianRepository = technicianRepository;
        _userRepository = userRepository;
        _messagePublisher = messagePublisher;
    }

    public async Task<PagedResult<AppointmentDto>> GetPagedAsync(
        AppointmentFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var queryFilter = BusinessFilterMapper.ToAppointmentQueryFilter(filter, currentUser);

        var (items, totalCount) = await _appointmentRepository.GetPagedAsync(queryFilter, cancellationToken);
        var pageSize = queryFilter.PageSize;

        return new PagedResult<AppointmentDto>
        {
            Items = items.Select(MapToDto).ToList(),
            Page = queryFilter.Page,
            PageSize = pageSize,
            TotalCount = totalCount,
            TotalPages = totalCount == 0 ? 0 : (int)Math.Ceiling(totalCount / (double)pageSize)
        };
    }

    public async Task<AppointmentDetailsDto?> GetByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var appointment = await _appointmentRepository.GetDetailsByIdAsync(id, cancellationToken);
        if (appointment is null)
        {
            return null;
        }

        EnsureCanView(appointment, currentUser);
        return MapToDetailsDto(appointment);
    }

    public async Task<AppointmentDetailsDto> CreateAsync(
        CreateAppointmentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var customerId = await ResolveCustomerIdForCreateAsync(request, currentUser, cancellationToken);

        var service = await GetActiveServiceAsync(request.ServiceId, cancellationToken);
        ValidateStartAtInFuture(request.StartAt);

        var endAt = request.StartAt.AddMinutes(service.DurationMinutes);

        if (currentUser.IsCustomer)
        {
            if (!request.TechnicianId.HasValue)
            {
                throw new ValidationException(
                    "Technician is required to book an available time slot.");
            }

            await ValidateTechnicianAssignmentAsync(
                request.TechnicianId.Value,
                request.ServiceId,
                request.StartAt,
                endAt,
                cancellationToken);
        }
        else if (request.TechnicianId.HasValue)
        {
            await ValidateTechnicianAssignmentAsync(
                request.TechnicianId.Value,
                request.ServiceId,
                request.StartAt,
                endAt,
                cancellationToken);
        }

        var appointment = new Appointment
        {
            Id = Guid.NewGuid(),
            CustomerId = customerId,
            ServiceId = request.ServiceId,
            TechnicianId = request.TechnicianId,
            AppointmentStatusId = AppointmentStatuses.Pending,
            StartAt = request.StartAt,
            EndAt = endAt,
            Notes = request.Notes?.Trim(),
            CreatedAt = DateTime.UtcNow
        };

        await _appointmentRepository.AddAsync(appointment, cancellationToken);
        await _appointmentRepository.SaveChangesAsync(cancellationToken);

        var created = await _appointmentRepository.GetDetailsByIdAsync(appointment.Id, cancellationToken);
        await PublishAppointmentCreatedAsync(created!, cancellationToken);

        return MapToDetailsDto(created!);
    }

    public async Task<AppointmentDetailsDto?> UpdateAsync(
        Guid id,
        UpdateAppointmentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        if (!currentUser.IsAdmin)
        {
            throw new ForbiddenException("Only admins can update appointments.");
        }

        var appointment = await GetAppointmentOrThrowAsync(id, cancellationToken);
        EnsureNotTerminal(appointment);

        var newStartAt = request.StartAt ?? appointment.StartAt;
        var newTechnicianId = request.TechnicianId ?? appointment.TechnicianId;
        var endAt = newStartAt.AddMinutes(appointment.Service.DurationMinutes);

        if (request.StartAt.HasValue)
        {
            ValidateStartAtInFuture(newStartAt);
        }

        if (newTechnicianId.HasValue)
        {
            await ValidateTechnicianAssignmentAsync(
                newTechnicianId.Value,
                appointment.ServiceId,
                newStartAt,
                endAt,
                cancellationToken,
                appointment.Id);
        }

        appointment.StartAt = newStartAt;
        appointment.EndAt = endAt;
        appointment.TechnicianId = newTechnicianId;

        if (request.Notes is not null)
        {
            appointment.Notes = request.Notes.Trim();
        }

        appointment.UpdatedAt = DateTime.UtcNow;
        _appointmentRepository.Update(appointment);
        await _appointmentRepository.SaveChangesAsync(cancellationToken);

        var updated = await _appointmentRepository.GetDetailsByIdAsync(id, cancellationToken);
        return MapToDetailsDto(updated!);
    }

    public async Task<AppointmentDetailsDto?> ConfirmAsync(
        Guid id,
        AssignTechnicianRequest? request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        if (!currentUser.IsAdmin)
        {
            throw new ForbiddenException("Only admins can confirm appointments.");
        }

        var appointment = await GetAppointmentOrThrowAsync(id, cancellationToken);
        ValidateStatusTransition(appointment.AppointmentStatusId, AppointmentStatuses.Confirmed);

        var technicianId = request?.TechnicianId ?? appointment.TechnicianId;
        if (!technicianId.HasValue)
        {
            throw new ValidationException("Technician is required to confirm appointment.");
        }

        await ValidateTechnicianAssignmentAsync(
            technicianId.Value,
            appointment.ServiceId,
            appointment.StartAt,
            appointment.EndAt,
            cancellationToken,
            appointment.Id);

        appointment.TechnicianId = technicianId;

        appointment.AppointmentStatusId = AppointmentStatuses.Confirmed;
        appointment.ApprovedByUserId = currentUser.UserId;
        appointment.ApprovedAt = DateTime.UtcNow;
        appointment.UpdatedAt = DateTime.UtcNow;

        _appointmentRepository.Update(appointment);
        await _appointmentRepository.SaveChangesAsync(cancellationToken);

        var updated = await _appointmentRepository.GetDetailsByIdAsync(id, cancellationToken);
        await PublishAppointmentConfirmedAsync(updated!, cancellationToken);

        return MapToDetailsDto(updated!);
    }

    public async Task<AppointmentDetailsDto?> AssignTechnicianAsync(
        Guid id,
        AssignTechnicianRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        if (!currentUser.IsAdmin)
        {
            throw new ForbiddenException("Only admins can assign technicians.");
        }

        if (!request.TechnicianId.HasValue)
        {
            throw new ValidationException("Technician is required.");
        }

        var appointment = await GetAppointmentOrThrowAsync(id, cancellationToken);
        EnsureNotTerminal(appointment);

        await ValidateTechnicianAssignmentAsync(
            request.TechnicianId.Value,
            appointment.ServiceId,
            appointment.StartAt,
            appointment.EndAt,
            cancellationToken,
            appointment.Id);

        appointment.TechnicianId = request.TechnicianId;
        appointment.UpdatedAt = DateTime.UtcNow;

        _appointmentRepository.Update(appointment);
        await _appointmentRepository.SaveChangesAsync(cancellationToken);

        var updated = await _appointmentRepository.GetDetailsByIdAsync(id, cancellationToken);
        return MapToDetailsDto(updated!);
    }

    public async Task<AppointmentDetailsDto?> StartAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        if (!currentUser.IsTechnician)
        {
            throw new ForbiddenException("Only technicians can start appointments.");
        }

        var appointment = await GetAppointmentOrThrowAsync(id, cancellationToken);
        var technician = await GetTechnicianForUserAsync(currentUser.UserId, cancellationToken);

        if (appointment.TechnicianId != technician.Id)
        {
            throw new ForbiddenException("You can only start appointments assigned to you.");
        }

        ValidateStatusTransition(appointment.AppointmentStatusId, AppointmentStatuses.InProgress);

        appointment.AppointmentStatusId = AppointmentStatuses.InProgress;
        appointment.UpdatedAt = DateTime.UtcNow;

        _appointmentRepository.Update(appointment);
        await _appointmentRepository.SaveChangesAsync(cancellationToken);

        var updated = await _appointmentRepository.GetDetailsByIdAsync(id, cancellationToken);
        return MapToDetailsDto(updated!);
    }

    public async Task<AppointmentDetailsDto?> CompleteAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        if (!currentUser.IsTechnician)
        {
            throw new ForbiddenException("Only technicians can complete appointments.");
        }

        var appointment = await GetAppointmentOrThrowAsync(id, cancellationToken);
        var technician = await GetTechnicianForUserAsync(currentUser.UserId, cancellationToken);

        if (appointment.TechnicianId != technician.Id)
        {
            throw new ForbiddenException("You can only complete appointments assigned to you.");
        }

        ValidateStatusTransition(appointment.AppointmentStatusId, AppointmentStatuses.Completed);

        appointment.AppointmentStatusId = AppointmentStatuses.Completed;
        appointment.UpdatedAt = DateTime.UtcNow;

        _appointmentRepository.Update(appointment);
        await _appointmentRepository.SaveChangesAsync(cancellationToken);

        var updated = await _appointmentRepository.GetDetailsByIdAsync(id, cancellationToken);
        await PublishAppointmentCompletedAsync(updated!, cancellationToken);

        return MapToDetailsDto(updated!);
    }

    public async Task<AppointmentDetailsDto?> CancelAsync(
        Guid id,
        CancelAppointmentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var appointment = await GetAppointmentOrThrowAsync(id, cancellationToken);

        if (appointment.AppointmentStatusId == AppointmentStatuses.Completed)
        {
            throw new ValidationException("Completed appointments cannot be cancelled.");
        }

        if (appointment.AppointmentStatusId == AppointmentStatuses.Cancelled)
        {
            throw new ValidationException("Appointment is already cancelled.");
        }

        // A paid appointment cannot simply be cancelled - the payment must be
        // refunded first so appointment status and payment status stay consistent.
        var activePayment = appointment.LatestPayment;
        if (activePayment is not null && activePayment.PaymentStatusId == PaymentStatuses.Paid)
        {
            throw new ValidationException(
                "This appointment has a paid payment. The payment must be refunded by an administrator before the appointment can be cancelled.");
        }

        if (currentUser.IsCustomer)
        {
            if (appointment.CustomerId != currentUser.UserId)
            {
                throw new ForbiddenException("You can only cancel your own appointments.");
            }

            if (appointment.AppointmentStatusId is AppointmentStatuses.InProgress or AppointmentStatuses.Completed)
            {
                throw new ValidationException("Customers cannot cancel appointments that are in progress or completed.");
            }
        }
        else if (currentUser.IsAdmin)
        {
            if (appointment.AppointmentStatusId is AppointmentStatuses.Confirmed or AppointmentStatuses.InProgress
                && string.IsNullOrWhiteSpace(request.CancellationReason))
            {
                throw new ValidationException("Cancellation reason is required when admin cancels a confirmed or in-progress appointment.");
            }
        }
        else
        {
            throw new ForbiddenException("You are not allowed to cancel this appointment.");
        }

        ValidateStatusTransition(appointment.AppointmentStatusId, AppointmentStatuses.Cancelled);

        appointment.AppointmentStatusId = AppointmentStatuses.Cancelled;
        appointment.CancelledByUserId = currentUser.UserId;
        appointment.CancelledAt = DateTime.UtcNow;
        appointment.CancellationReason = request.CancellationReason?.Trim();
        appointment.UpdatedAt = DateTime.UtcNow;

        _appointmentRepository.Update(appointment);
        await _appointmentRepository.SaveChangesAsync(cancellationToken);

        var updated = await _appointmentRepository.GetDetailsByIdAsync(id, cancellationToken);
        await PublishAppointmentCancelledAsync(updated!, cancellationToken);

        return MapToDetailsDto(updated!);
    }

    private void EnsureCanView(Appointment appointment, CurrentUserContext currentUser)
    {
        if (currentUser.IsAdmin)
        {
            return;
        }

        if (currentUser.IsCustomer && appointment.CustomerId == currentUser.UserId)
        {
            return;
        }

        if (currentUser.IsTechnician &&
            appointment.Technician?.UserId == currentUser.UserId)
        {
            return;
        }

        throw new ForbiddenException("You are not allowed to view this appointment.");
    }

    private static void ValidateStatusTransition(int currentStatusId, int targetStatusId)
    {
        var allowed = (currentStatusId, targetStatusId) switch
        {
            (AppointmentStatuses.Pending, AppointmentStatuses.Confirmed) => true,
            (AppointmentStatuses.Pending, AppointmentStatuses.Cancelled) => true,
            (AppointmentStatuses.Confirmed, AppointmentStatuses.InProgress) => true,
            (AppointmentStatuses.Confirmed, AppointmentStatuses.Cancelled) => true,
            (AppointmentStatuses.InProgress, AppointmentStatuses.Completed) => true,
            (AppointmentStatuses.InProgress, AppointmentStatuses.Cancelled) => true,
            _ => false
        };

        if (!allowed)
        {
            throw new ValidationException($"Invalid status transition from status id {currentStatusId} to {targetStatusId}.");
        }
    }

    private static void EnsureNotTerminal(Appointment appointment)
    {
        if (appointment.AppointmentStatusId is AppointmentStatuses.Completed or AppointmentStatuses.Cancelled)
        {
            throw new ValidationException("Cannot modify a completed or cancelled appointment.");
        }
    }

    private static void ValidateStartAtInFuture(DateTime startAt)
    {
        // Clients send StartAt as UTC (ISO 8601 with Z); compare UTC to UTC.
        var utcStart = startAt.Kind == DateTimeKind.Utc
            ? startAt
            : DateTime.SpecifyKind(startAt, DateTimeKind.Utc);

        if (utcStart <= DateTime.UtcNow)
        {
            throw new ValidationException("StartAt must be in the future.");
        }
    }

    /// <summary>Formats a UTC instant as business-local wall-clock time for user-facing messages.</summary>
    private static string FormatBusinessTime(DateTime utc)
    {
        return $"{SmartBooking.Core.Common.BusinessTime.ToBusinessTime(utc):yyyy-MM-dd HH:mm}";
    }

    private async Task<Guid> ResolveCustomerIdForCreateAsync(
        CreateAppointmentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken)
    {
        if (currentUser.IsAdmin)
        {
            if (!request.CustomerId.HasValue || request.CustomerId == Guid.Empty)
            {
                throw new ValidationException("CustomerId is required when creating an appointment as admin.");
            }

            var customer = await _userRepository.GetByIdWithRolesAsync(request.CustomerId.Value, cancellationToken);
            if (customer is null || !customer.IsActive)
            {
                throw new ValidationException("Customer does not exist or is not active.");
            }

            if (!customer.UserRoles.Any(ur => ur.Role.Name == RoleNames.Customer))
            {
                throw new ValidationException("Selected user is not a customer.");
            }

            return request.CustomerId.Value;
        }

        if (currentUser.IsCustomer)
        {
            if (request.CustomerId.HasValue && request.CustomerId != currentUser.UserId)
            {
                throw new ForbiddenException("Customers can only create appointments for themselves.");
            }

            return currentUser.UserId;
        }

        throw new ForbiddenException("Only customers and admins can create appointments.");
    }

    private async Task<Service> GetActiveServiceAsync(Guid serviceId, CancellationToken cancellationToken)
    {
        var service = await _serviceRepository.GetByIdWithCategoryAsync(serviceId, cancellationToken);
        if (service is null || !service.IsActive)
        {
            throw new ValidationException("Service does not exist or is not active.");
        }

        return service;
    }

    private async Task ValidateTechnicianAssignmentAsync(
        Guid technicianId,
        Guid serviceId,
        DateTime startAt,
        DateTime endAt,
        CancellationToken cancellationToken,
        Guid? excludeAppointmentId = null)
    {
        var technician = await _technicianRepository.GetByIdAsync(technicianId, cancellationToken);
        if (technician is null || !technician.IsActive)
        {
            throw new ValidationException("Technician does not exist or is not active.");
        }

        if (technician.User is null || !technician.User.IsActive)
        {
            throw new ValidationException("Technician account is not active.");
        }

        if (!await _technicianRepository.OffersServiceAsync(technicianId, serviceId, cancellationToken))
        {
            throw new ValidationException("Technician does not offer the selected service.");
        }

        if (!await _technicianRepository.IsAvailableForSlotAsync(technicianId, startAt, endAt, cancellationToken))
        {
            throw new ValidationException("Technician is not available at the requested time.");
        }

        if (await _appointmentRepository.HasTechnicianOverlapAsync(technicianId, startAt, endAt, excludeAppointmentId, cancellationToken))
        {
            throw new ConflictException("Technician has an overlapping appointment at the requested time.");
        }
    }

    private async Task<Appointment> GetAppointmentOrThrowAsync(Guid id, CancellationToken cancellationToken)
    {
        var appointment = await _appointmentRepository.GetDetailsByIdAsync(id, cancellationToken);
        if (appointment is null)
        {
            throw new NotFoundException("Appointment not found.");
        }

        return appointment;
    }

    private async Task<Technician> GetTechnicianForUserAsync(Guid userId, CancellationToken cancellationToken)
    {
        var technician = await _technicianRepository.GetByUserIdAsync(userId, cancellationToken);
        if (technician is null || !technician.IsActive)
        {
            throw new ForbiddenException("Technician profile not found or inactive.");
        }

        return technician;
    }

    private async Task PublishAppointmentCreatedAsync(Appointment appointment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new AppointmentCreatedMessage
        {
            UserId = appointment.CustomerId,
            Title = "Appointment Created",
            Message = $"Your appointment for {appointment.Service.Name} on {FormatBusinessTime(appointment.StartAt)} is pending confirmation.",
            NotificationType = NotificationTypes.AppointmentCreated,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = appointment.Id
        }, cancellationToken);
    }

    private async Task PublishAppointmentConfirmedAsync(Appointment appointment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new AppointmentConfirmedMessage
        {
            UserId = appointment.CustomerId,
            Title = "Appointment Confirmed",
            Message = $"Your appointment for {appointment.Service.Name} on {FormatBusinessTime(appointment.StartAt)} has been confirmed.",
            NotificationType = NotificationTypes.AppointmentConfirmed,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = appointment.Id
        }, cancellationToken);

        if (appointment.Technician is not null)
        {
            await _messagePublisher.PublishAsync(new AppointmentConfirmedMessage
            {
                UserId = appointment.Technician.UserId,
                Title = "New Assignment",
                Message = $"You have been assigned to {appointment.Service.Name} on {FormatBusinessTime(appointment.StartAt)}.",
                NotificationType = NotificationTypes.AppointmentConfirmed,
                CreatedAt = DateTime.UtcNow,
                RelatedEntityId = appointment.Id
            }, cancellationToken);
        }
    }

    private async Task PublishAppointmentCompletedAsync(Appointment appointment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new AppointmentCompletedMessage
        {
            UserId = appointment.CustomerId,
            Title = "Appointment Completed",
            Message = $"Your appointment for {appointment.Service.Name} has been completed.",
            NotificationType = NotificationTypes.AppointmentCompleted,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = appointment.Id
        }, cancellationToken);
    }

    private async Task PublishAppointmentCancelledAsync(Appointment appointment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new AppointmentCancelledMessage
        {
            UserId = appointment.CustomerId,
            Title = "Appointment Cancelled",
            Message = $"Your appointment for {appointment.Service.Name} on {FormatBusinessTime(appointment.StartAt)} has been cancelled.",
            NotificationType = NotificationTypes.AppointmentCancelled,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = appointment.Id
        }, cancellationToken);

        if (appointment.Technician is not null)
        {
            await _messagePublisher.PublishAsync(new AppointmentCancelledMessage
            {
                UserId = appointment.Technician.UserId,
                Title = "Assignment Cancelled",
                Message = $"The appointment for {appointment.Service.Name} on {FormatBusinessTime(appointment.StartAt)} has been cancelled.",
                NotificationType = NotificationTypes.AppointmentCancelled,
                CreatedAt = DateTime.UtcNow,
                RelatedEntityId = appointment.Id
            }, cancellationToken);
        }
    }

    private static AppointmentDto MapToDto(Appointment appointment)
    {
        return new AppointmentDto
        {
            Id = appointment.Id,
            CustomerId = appointment.CustomerId,
            CustomerName = $"{appointment.Customer.FirstName} {appointment.Customer.LastName}".Trim(),
            CustomerEmail = appointment.Customer.Email,
            ServiceId = appointment.ServiceId,
            ServiceName = appointment.Service.Name,
            TechnicianId = appointment.TechnicianId,
            TechnicianName = appointment.Technician?.User is null
                ? null
                : $"{appointment.Technician.User.FirstName} {appointment.Technician.User.LastName}".Trim(),
            AppointmentStatusId = appointment.AppointmentStatusId,
            AppointmentStatusName = appointment.AppointmentStatus.Name,
            StartAt = appointment.StartAt,
            EndAt = appointment.EndAt,
            Notes = appointment.Notes,
            CreatedAt = appointment.CreatedAt,
            PaymentStatusId = appointment.LatestPayment?.PaymentStatusId,
            PaymentStatusName = appointment.LatestPayment?.PaymentStatus.Name
        };
    }

    private static AppointmentDetailsDto MapToDetailsDto(Appointment appointment)
    {
        var dto = new AppointmentDetailsDto
        {
            Id = appointment.Id,
            CustomerId = appointment.CustomerId,
            CustomerName = $"{appointment.Customer.FirstName} {appointment.Customer.LastName}".Trim(),
            CustomerEmail = appointment.Customer.Email,
            ServiceId = appointment.ServiceId,
            ServiceName = appointment.Service.Name,
            TechnicianId = appointment.TechnicianId,
            TechnicianName = appointment.Technician?.User is null
                ? null
                : $"{appointment.Technician.User.FirstName} {appointment.Technician.User.LastName}".Trim(),
            AppointmentStatusId = appointment.AppointmentStatusId,
            AppointmentStatusName = appointment.AppointmentStatus.Name,
            StartAt = appointment.StartAt,
            EndAt = appointment.EndAt,
            Notes = appointment.Notes,
            CreatedAt = appointment.CreatedAt,
            CancellationReason = appointment.CancellationReason,
            ApprovedByUserId = appointment.ApprovedByUserId,
            ApprovedAt = appointment.ApprovedAt,
            CancelledByUserId = appointment.CancelledByUserId,
            CancelledAt = appointment.CancelledAt,
            ServicePrice = appointment.Service.Price,
            ServiceDurationMinutes = appointment.Service.DurationMinutes,
            PaymentId = appointment.LatestPayment?.Id,
            PaymentStatusId = appointment.LatestPayment?.PaymentStatusId,
            PaymentStatusName = appointment.LatestPayment?.PaymentStatus.Name,
            PaymentMethodId = appointment.LatestPayment?.PaymentMethodId,
            PaymentMethodName = appointment.LatestPayment?.PaymentMethod?.Name,
            PaymentAmount = appointment.LatestPayment?.Amount,
            PaymentCurrency = appointment.LatestPayment?.Currency,
            PaymentChargedAmount = appointment.LatestPayment?.ChargedAmount,
            PaymentChargedCurrency = appointment.LatestPayment?.ChargedCurrency,
            PaymentExchangeRate = appointment.LatestPayment?.ExchangeRate,
            PaymentHistory = appointment.Payments
                .OrderByDescending(p => p.CreatedAt)
                .Select(p => new PaymentHistoryItemDto
                {
                    Id = p.Id,
                    PaymentStatusId = p.PaymentStatusId,
                    PaymentStatusName = p.PaymentStatus.Name,
                    PaymentMethodId = p.PaymentMethodId,
                    PaymentMethodName = p.PaymentMethod.Name,
                    Amount = p.Amount,
                    Currency = p.Currency,
                    ChargedAmount = p.ChargedAmount,
                    ChargedCurrency = p.ChargedCurrency,
                    TransactionReference = p.TransactionReference,
                    RefundReason = p.RefundReason,
                    PaidAt = p.PaidAt,
                    RefundedAt = p.RefundedAt,
                    CreatedAt = p.CreatedAt
                })
                .ToList()
        };

        return dto;
    }
}
