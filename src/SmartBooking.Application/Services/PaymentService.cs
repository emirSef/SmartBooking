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

public class PaymentService : IPaymentService
{
    private const string DefaultCurrency = "KM";

    private readonly IPaymentRepository _paymentRepository;
    private readonly IAppointmentRepository _appointmentRepository;
    private readonly IPaymentMethodRepository _paymentMethodRepository;
    private readonly IMessagePublisher _messagePublisher;

    public PaymentService(
        IPaymentRepository paymentRepository,
        IAppointmentRepository appointmentRepository,
        IPaymentMethodRepository paymentMethodRepository,
        IMessagePublisher messagePublisher)
    {
        _paymentRepository = paymentRepository;
        _appointmentRepository = appointmentRepository;
        _paymentMethodRepository = paymentMethodRepository;
        _messagePublisher = messagePublisher;
    }

    public async Task<PagedResult<PaymentDto>> GetPagedAsync(
        PaymentFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanViewPayments(currentUser);

        var queryFilter = BuildQueryFilter(filter, currentUser);
        var (items, totalCount) = await _paymentRepository.GetPagedAsync(queryFilter, cancellationToken);
        var pageSize = queryFilter.PageSize;

        return new PagedResult<PaymentDto>
        {
            Items = items.Select(MapToDto).ToList(),
            Page = queryFilter.Page,
            PageSize = pageSize,
            TotalCount = totalCount,
            TotalPages = totalCount == 0 ? 0 : (int)Math.Ceiling(totalCount / (double)pageSize)
        };
    }

    public async Task<PaymentDetailsDto?> GetByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanViewPayments(currentUser);

        var payment = await _paymentRepository.GetDetailsByIdAsync(id, cancellationToken);
        if (payment is null)
        {
            return null;
        }

        EnsureCanViewPayment(payment, currentUser);
        return MapToDetailsDto(payment);
    }

    public async Task<PaymentDetailsDto?> GetByAppointmentIdAsync(
        Guid appointmentId,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanViewPayments(currentUser);

        var appointment = await _appointmentRepository.GetDetailsByIdAsync(appointmentId, cancellationToken);
        if (appointment is null)
        {
            return null;
        }

        EnsureCanViewAppointment(appointment, currentUser);

        var payment = await _paymentRepository.GetByAppointmentIdAsync(appointmentId, cancellationToken);
        return payment is null ? null : MapToDetailsDto(payment);
    }

    public async Task<IReadOnlyList<PaymentHistoryItemDto>> GetHistoryByAppointmentIdAsync(
        Guid appointmentId,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureCanViewPayments(currentUser);

        var appointment = await _appointmentRepository.GetDetailsByIdAsync(appointmentId, cancellationToken);
        if (appointment is null)
        {
            throw new NotFoundException("Appointment not found.");
        }

        EnsureCanViewAppointment(appointment, currentUser);

        var payments = await _paymentRepository.GetAllByAppointmentIdAsync(appointmentId, cancellationToken);
        return payments.Select(MapToHistoryDto).ToList();
    }

    public async Task<PaymentDetailsDto> CreateForAppointmentAsync(
        Guid appointmentId,
        CreatePaymentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        if (currentUser.IsTechnician)
        {
            throw new ForbiddenException("Technicians cannot manage payments.");
        }

        if (!currentUser.IsAdmin && !currentUser.IsCustomer)
        {
            throw new ForbiddenException("You are not allowed to create payments.");
        }

        var appointment = await _appointmentRepository.GetDetailsByIdAsync(appointmentId, cancellationToken)
            ?? throw new NotFoundException("Appointment not found.");

        if (!currentUser.IsAdmin && appointment.CustomerId != currentUser.UserId)
        {
            throw new ForbiddenException("You can only create payments for your own appointments.");
        }

        ValidateAppointmentForPayment(appointment);

        if (!await _paymentMethodRepository.ExistsActiveAsync(request.PaymentMethodId, cancellationToken))
        {
            throw new ValidationException("Payment method does not exist or is inactive.");
        }

        var existingPayment = await _paymentRepository.GetByAppointmentIdAsync(appointmentId, cancellationToken);
        if (existingPayment is not null && existingPayment.PaymentStatusId != PaymentStatuses.Refunded)
        {
            throw new ConflictException("An active payment already exists for this appointment.");
        }

        // A refunded payment is a closed financial record - paying again creates
        // a NEW payment row so the paid -> refunded history is never overwritten.
        var payment = new Payment
        {
            Id = Guid.NewGuid(),
            AppointmentId = appointmentId,
            PaymentMethodId = request.PaymentMethodId,
            PaymentStatusId = PaymentStatuses.Unpaid,
            Amount = appointment.Service.Price,
            Currency = DefaultCurrency,
            ChargedAmount = appointment.Service.Price,
            ChargedCurrency = DefaultCurrency,
            ExchangeRate = 1m,
            CreatedAt = DateTime.UtcNow
        };

        await _paymentRepository.AddAsync(payment, cancellationToken);

        await _paymentRepository.SaveChangesAsync(cancellationToken);
        var created = await _paymentRepository.GetDetailsByIdAsync(payment.Id, cancellationToken);
        await PublishPaymentCreatedAsync(created!, cancellationToken);

        return MapToDetailsDto(created!);
    }

    public async Task<PaymentDetailsDto> MarkPaidAsync(
        Guid id,
        MarkPaymentPaidRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);

        var payment = await _paymentRepository.GetDetailsByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Payment not found.");

        if (payment.PaymentStatusId == PaymentStatuses.Paid)
        {
            throw new ValidationException("Payment is already marked as paid.");
        }

        if (payment.PaymentStatusId != PaymentStatuses.Unpaid && payment.PaymentStatusId != PaymentStatuses.Failed)
        {
            throw new ValidationException("Only unpaid or failed payments can be marked as paid.");
        }

        payment.PaymentStatusId = PaymentStatuses.Paid;
        payment.PaidAt = DateTime.UtcNow;
        payment.TransactionReference = request.TransactionReference?.Trim();
        payment.FailureReason = null;
        payment.UpdatedAt = DateTime.UtcNow;

        _paymentRepository.Update(payment);
        await _paymentRepository.SaveChangesAsync(cancellationToken);
        var updated = await _paymentRepository.GetDetailsByIdAsync(id, cancellationToken);
        await PublishPaymentPaidAsync(updated!, cancellationToken);

        return MapToDetailsDto(updated!);
    }

    public async Task<PaymentDetailsDto> FailAsync(
        Guid id,
        FailPaymentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);

        var payment = await _paymentRepository.GetDetailsByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Payment not found.");

        if (payment.PaymentStatusId == PaymentStatuses.Refunded)
        {
            throw new ValidationException("Refunded payments cannot be marked as failed.");
        }

        if (payment.PaymentStatusId == PaymentStatuses.Paid)
        {
            throw new ValidationException("Paid payments cannot be marked as failed.");
        }

        if (payment.PaymentStatusId == PaymentStatuses.Failed)
        {
            throw new ValidationException("Payment is already marked as failed.");
        }

        payment.PaymentStatusId = PaymentStatuses.Failed;
        payment.FailureReason = request.Reason?.Trim();
        payment.UpdatedAt = DateTime.UtcNow;

        _paymentRepository.Update(payment);
        await _paymentRepository.SaveChangesAsync(cancellationToken);
        var updated = await _paymentRepository.GetDetailsByIdAsync(id, cancellationToken);
        await PublishPaymentFailedAsync(updated!, cancellationToken);

        return MapToDetailsDto(updated!);
    }

    public async Task<PaymentDetailsDto> RefundAsync(
        Guid id,
        RefundPaymentRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);

        var payment = await _paymentRepository.GetDetailsByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Payment not found.");

        if (payment.PaymentStatusId != PaymentStatuses.Paid)
        {
            throw new ValidationException("Only paid payments can be refunded.");
        }

        payment.PaymentStatusId = PaymentStatuses.Refunded;
        payment.RefundReason = request.Reason?.Trim();
        payment.RefundedAt = DateTime.UtcNow;
        payment.UpdatedAt = DateTime.UtcNow;

        _paymentRepository.Update(payment);
        await _paymentRepository.SaveChangesAsync(cancellationToken);
        var updated = await _paymentRepository.GetDetailsByIdAsync(id, cancellationToken);
        await PublishPaymentRefundedAsync(updated!, cancellationToken);

        return MapToDetailsDto(updated!);
    }

    private static PaymentQueryFilter BuildQueryFilter(PaymentFilterRequest filter, CurrentUserContext currentUser)
    {
        // Normalize paging here so the response metadata reflects the page size
        // that was actually used by the repository.
        var page = filter.Page < 1 ? 1 : filter.Page;
        var pageSize = filter.PageSize < 1 ? 10 : filter.PageSize > 100 ? 100 : filter.PageSize;

        var queryFilter = new PaymentQueryFilter
        {
            AppointmentId = filter.AppointmentId,
            PaymentStatusId = filter.PaymentStatusId,
            PaymentMethodId = filter.PaymentMethodId,
            DateFrom = filter.DateFrom,
            DateTo = filter.DateTo,
            Page = page,
            PageSize = pageSize
        };

        if (currentUser.IsCustomer)
        {
            queryFilter.CustomerId = currentUser.UserId;
        }
        else if (currentUser.IsAdmin && filter.CustomerId.HasValue)
        {
            queryFilter.CustomerId = filter.CustomerId;
        }

        return queryFilter;
    }

    private static void EnsureCanViewPayments(CurrentUserContext currentUser)
    {
        if (currentUser.IsTechnician)
        {
            throw new ForbiddenException("Technicians cannot access payments.");
        }

        if (!currentUser.IsAdmin && !currentUser.IsCustomer)
        {
            throw new ForbiddenException("You are not allowed to view payments.");
        }
    }

    private static void EnsureAdminOnly(CurrentUserContext currentUser)
    {
        if (currentUser.IsTechnician || currentUser.IsCustomer)
        {
            throw new ForbiddenException("Only administrators can manage payment statuses.");
        }

        if (!currentUser.IsAdmin)
        {
            throw new ForbiddenException("Only administrators can manage payment statuses.");
        }
    }

    private static void EnsureCanViewPayment(Payment payment, CurrentUserContext currentUser)
    {
        if (currentUser.IsAdmin)
        {
            return;
        }

        if (currentUser.IsCustomer && payment.Appointment.CustomerId == currentUser.UserId)
        {
            return;
        }

        throw new ForbiddenException("You are not allowed to view this payment.");
    }

    private static void EnsureCanViewAppointment(Appointment appointment, CurrentUserContext currentUser)
    {
        if (currentUser.IsAdmin)
        {
            return;
        }

        if (currentUser.IsCustomer && appointment.CustomerId == currentUser.UserId)
        {
            return;
        }

        throw new ForbiddenException("You are not allowed to view this appointment payment.");
    }

    private static void ValidateAppointmentForPayment(Appointment appointment)
    {
        if (appointment.AppointmentStatusId == AppointmentStatuses.Cancelled)
        {
            throw new ValidationException("Payments cannot be created for cancelled appointments.");
        }

        if (appointment.AppointmentStatusId != AppointmentStatuses.Confirmed
            && appointment.AppointmentStatusId != AppointmentStatuses.Completed)
        {
            throw new ValidationException("Payments can only be created for confirmed or completed appointments.");
        }
    }

    private static PaymentDto MapToDto(Payment payment)
    {
        return new PaymentDto
        {
            Id = payment.Id,
            AppointmentId = payment.AppointmentId,
            CustomerId = payment.Appointment.CustomerId,
            CustomerName = $"{payment.Appointment.Customer.FirstName} {payment.Appointment.Customer.LastName}",
            ServiceName = payment.Appointment.Service.Name,
            PaymentMethodId = payment.PaymentMethodId,
            PaymentMethodName = payment.PaymentMethod.Name,
            PaymentStatusId = payment.PaymentStatusId,
            PaymentStatusName = payment.PaymentStatus.Name,
            Amount = payment.Amount,
            Currency = payment.Currency,
            ChargedAmount = payment.ChargedAmount,
            ChargedCurrency = payment.ChargedCurrency,
            ExchangeRate = payment.ExchangeRate,
            PaidAt = payment.PaidAt,
            RefundedAt = payment.RefundedAt,
            CreatedAt = payment.CreatedAt
        };
    }

    private static PaymentDetailsDto MapToDetailsDto(Payment payment)
    {
        return new PaymentDetailsDto
        {
            Id = payment.Id,
            AppointmentId = payment.AppointmentId,
            CustomerId = payment.Appointment.CustomerId,
            CustomerName = $"{payment.Appointment.Customer.FirstName} {payment.Appointment.Customer.LastName}",
            CustomerEmail = payment.Appointment.Customer.Email,
            ServiceId = payment.Appointment.ServiceId,
            ServiceName = payment.Appointment.Service.Name,
            PaymentMethodId = payment.PaymentMethodId,
            PaymentMethodName = payment.PaymentMethod.Name,
            PaymentStatusId = payment.PaymentStatusId,
            PaymentStatusName = payment.PaymentStatus.Name,
            Amount = payment.Amount,
            Currency = payment.Currency,
            ChargedAmount = payment.ChargedAmount,
            ChargedCurrency = payment.ChargedCurrency,
            ExchangeRate = payment.ExchangeRate,
            TransactionReference = payment.TransactionReference,
            FailureReason = payment.FailureReason,
            RefundReason = payment.RefundReason,
            PaidAt = payment.PaidAt,
            RefundedAt = payment.RefundedAt,
            CreatedAt = payment.CreatedAt,
            UpdatedAt = payment.UpdatedAt
        };
    }

    private static PaymentHistoryItemDto MapToHistoryDto(Payment payment)
    {
        return new PaymentHistoryItemDto
        {
            Id = payment.Id,
            PaymentStatusId = payment.PaymentStatusId,
            PaymentStatusName = payment.PaymentStatus.Name,
            PaymentMethodId = payment.PaymentMethodId,
            PaymentMethodName = payment.PaymentMethod.Name,
            Amount = payment.Amount,
            Currency = payment.Currency,
            ChargedAmount = payment.ChargedAmount,
            ChargedCurrency = payment.ChargedCurrency,
            TransactionReference = payment.TransactionReference,
            RefundReason = payment.RefundReason,
            PaidAt = payment.PaidAt,
            RefundedAt = payment.RefundedAt,
            CreatedAt = payment.CreatedAt
        };
    }

    private async Task PublishPaymentCreatedAsync(Payment payment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new PaymentCreatedMessage
        {
            UserId = payment.Appointment.CustomerId,
            Title = "Payment Created",
            Message = $"A payment of {payment.Amount} {payment.Currency} was created for {payment.Appointment.Service.Name}.",
            NotificationType = NotificationTypes.PaymentCreated,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = payment.Id
        }, cancellationToken);
    }

    private async Task PublishPaymentPaidAsync(Payment payment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new PaymentPaidMessage
        {
            UserId = payment.Appointment.CustomerId,
            Title = "Payment Received",
            Message = $"Your payment of {payment.Amount} {payment.Currency} for {payment.Appointment.Service.Name} has been marked as paid.",
            NotificationType = NotificationTypes.PaymentPaid,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = payment.Id
        }, cancellationToken);
    }

    private async Task PublishPaymentFailedAsync(Payment payment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new PaymentFailedMessage
        {
            UserId = payment.Appointment.CustomerId,
            Title = "Payment Failed",
            Message = $"Your payment of {payment.Amount} {payment.Currency} for {payment.Appointment.Service.Name} has failed.",
            NotificationType = NotificationTypes.PaymentFailed,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = payment.Id
        }, cancellationToken);
    }

    private async Task PublishPaymentRefundedAsync(Payment payment, CancellationToken cancellationToken)
    {
        await _messagePublisher.PublishAsync(new PaymentRefundedMessage
        {
            UserId = payment.Appointment.CustomerId,
            Title = "Payment Refunded",
            Message = $"Your payment of {payment.Amount} {payment.Currency} for {payment.Appointment.Service.Name} has been refunded.",
            NotificationType = NotificationTypes.PaymentRefunded,
            CreatedAt = DateTime.UtcNow,
            RelatedEntityId = payment.Id
        }, cancellationToken);
    }
}
