using SmartBooking.Application.Common;
using SmartBooking.Application.DTOs;
using SmartBooking.Application.Exceptions;
using SmartBooking.Application.Models;
using SmartBooking.Application.Requests;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Core.Entities;
using SmartBooking.Core.Interfaces;

namespace SmartBooking.Application.Services;

public class ReviewService : IReviewService
{
    private readonly IReviewRepository _reviewRepository;
    private readonly IAppointmentRepository _appointmentRepository;
    private readonly IServiceRepository _serviceRepository;

    public ReviewService(
        IReviewRepository reviewRepository,
        IAppointmentRepository appointmentRepository,
        IServiceRepository serviceRepository)
    {
        _reviewRepository = reviewRepository;
        _appointmentRepository = appointmentRepository;
        _serviceRepository = serviceRepository;
    }

    public async Task<PagedResult<ReviewDto>> GetPagedAsync(
        ReviewFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var queryFilter = BuildQueryFilter(filter, currentUser);
        var (items, totalCount) = await _reviewRepository.GetPagedAsync(queryFilter, cancellationToken);
        var pageSize = queryFilter.PageSize;

        return new PagedResult<ReviewDto>
        {
            Items = items.Select(MapToDto).ToList(),
            Page = queryFilter.Page,
            PageSize = pageSize,
            TotalCount = totalCount,
            TotalPages = totalCount == 0 ? 0 : (int)Math.Ceiling(totalCount / (double)pageSize)
        };
    }

    public async Task<PagedResult<ReviewDto>> GetByServiceIdAsync(
        Guid serviceId,
        ReviewFilterRequest filter,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var service = await _serviceRepository.GetByIdAsync(serviceId, cancellationToken)
            ?? throw new NotFoundException("Service not found.");

        filter.ServiceId = service.Id;

        if (!currentUser.IsAdmin)
        {
            filter.IsApproved = true;
        }

        return await GetPagedAsync(filter, currentUser, cancellationToken);
    }

    public async Task<ReviewDetailsDto?> GetByIdAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var review = await _reviewRepository.GetDetailsByIdAsync(id, cancellationToken);
        if (review is null)
        {
            return null;
        }

        EnsureCanViewReview(review, currentUser);
        return MapToDetailsDto(review);
    }

    public async Task<ReviewDetailsDto> CreateForAppointmentAsync(
        Guid appointmentId,
        CreateReviewRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        if (currentUser.IsTechnician)
        {
            throw new ForbiddenException("Technicians cannot create reviews.");
        }

        if (!currentUser.IsCustomer && !currentUser.IsAdmin)
        {
            throw new ForbiddenException("You are not allowed to create reviews.");
        }

        var appointment = await _appointmentRepository.GetDetailsByIdAsync(appointmentId, cancellationToken)
            ?? throw new NotFoundException("Appointment not found.");

        if (!currentUser.IsAdmin && appointment.CustomerId != currentUser.UserId)
        {
            throw new ForbiddenException("You can only review your own appointments.");
        }

        ValidateAppointmentForReview(appointment);
        ValidateRating(request.Rating);

        if (await _reviewRepository.GetByAppointmentIdAsync(appointmentId, cancellationToken) is not null)
        {
            throw new ConflictException("A review already exists for this appointment.");
        }

        var review = new Review
        {
            Id = Guid.NewGuid(),
            AppointmentId = appointmentId,
            UserId = appointment.CustomerId,
            ServiceId = appointment.ServiceId,
            Rating = request.Rating,
            Comment = request.Comment?.Trim(),
            IsApproved = false,
            CreatedAt = DateTime.UtcNow
        };

        await _reviewRepository.AddAsync(review, cancellationToken);
        await _reviewRepository.SaveChangesAsync(cancellationToken);

        var created = await _reviewRepository.GetDetailsByIdAsync(review.Id, cancellationToken);
        return MapToDetailsDto(created!);
    }

    public async Task<ReviewDetailsDto> UpdateAsync(
        Guid id,
        UpdateReviewRequest request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        ValidateRating(request.Rating);

        var review = await _reviewRepository.GetDetailsByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Review not found.");

        if (currentUser.IsAdmin)
        {
            review.Rating = request.Rating;
            review.Comment = request.Comment?.Trim();
            review.UpdatedAt = DateTime.UtcNow;
        }
        else if (currentUser.IsCustomer && review.UserId == currentUser.UserId)
        {
            if (review.IsApproved)
            {
                throw new ForbiddenException("Approved reviews cannot be edited.");
            }

            review.Rating = request.Rating;
            review.Comment = request.Comment?.Trim();
            review.UpdatedAt = DateTime.UtcNow;
        }
        else
        {
            throw new ForbiddenException("You are not allowed to update this review.");
        }

        _reviewRepository.Update(review);
        await _reviewRepository.SaveChangesAsync(cancellationToken);

        var updated = await _reviewRepository.GetDetailsByIdAsync(id, cancellationToken);
        return MapToDetailsDto(updated!);
    }

    public async Task DeleteAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        var review = await _reviewRepository.GetDetailsByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Review not found.");

        if (currentUser.IsAdmin)
        {
            _reviewRepository.Remove(review);
        }
        else if (currentUser.IsCustomer && review.UserId == currentUser.UserId)
        {
            if (review.IsApproved)
            {
                throw new ForbiddenException("Approved reviews cannot be deleted.");
            }

            _reviewRepository.Remove(review);
        }
        else
        {
            throw new ForbiddenException("You are not allowed to delete this review.");
        }

        await _reviewRepository.SaveChangesAsync(cancellationToken);
    }

    public async Task<ReviewDetailsDto> ApproveAsync(
        Guid id,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);

        var review = await _reviewRepository.GetDetailsByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Review not found.");

        if (review.IsApproved)
        {
            throw new ValidationException("Review is already approved.");
        }

        review.IsApproved = true;
        review.ModerationStatus = ReviewModerationStatuses.Approved;
        review.RejectionReason = null;
        review.ModeratedByUserId = currentUser.UserId;
        review.ModeratedAt = DateTime.UtcNow;
        review.UpdatedAt = DateTime.UtcNow;

        _reviewRepository.Update(review);
        await _reviewRepository.SaveChangesAsync(cancellationToken);

        var updated = await _reviewRepository.GetDetailsByIdAsync(id, cancellationToken);
        return MapToDetailsDto(updated!);
    }

    public async Task RejectAsync(
        Guid id,
        ModerateReviewRequest? request,
        CurrentUserContext currentUser,
        CancellationToken cancellationToken = default)
    {
        EnsureAdminOnly(currentUser);

        var review = await _reviewRepository.GetDetailsByIdAsync(id, cancellationToken)
            ?? throw new NotFoundException("Review not found.");

        if (review.ModerationStatus == ReviewModerationStatuses.Rejected)
        {
            throw new ValidationException("Review is already rejected.");
        }

        // Rejection is a moderation decision, not a delete - the record is kept
        // with the reason, the moderator and the timestamp as an audit trail.
        review.IsApproved = false;
        review.ModerationStatus = ReviewModerationStatuses.Rejected;
        review.RejectionReason = string.IsNullOrWhiteSpace(request?.Reason)
            ? null
            : request.Reason.Trim();
        review.ModeratedByUserId = currentUser.UserId;
        review.ModeratedAt = DateTime.UtcNow;
        review.UpdatedAt = DateTime.UtcNow;

        _reviewRepository.Update(review);
        await _reviewRepository.SaveChangesAsync(cancellationToken);
    }

    private static ReviewQueryFilter BuildQueryFilter(ReviewFilterRequest filter, CurrentUserContext currentUser)
    {
        // Normalize paging here so the response metadata reflects the page size
        // that was actually used by the repository.
        var page = filter.Page < 1 ? 1 : filter.Page;
        var pageSize = filter.PageSize < 1 ? 10 : filter.PageSize > 100 ? 100 : filter.PageSize;

        var queryFilter = new ReviewQueryFilter
        {
            ServiceId = filter.ServiceId,
            Rating = filter.Rating,
            DateFrom = filter.DateFrom,
            DateTo = filter.DateTo,
            Page = page,
            PageSize = pageSize
        };

        if (currentUser.IsAdmin)
        {
            queryFilter.UserId = filter.UserId;
            queryFilter.IsApproved = filter.IsApproved;
        }
        else
        {
            queryFilter.IsApproved = true;
        }

        return queryFilter;
    }

    private static void EnsureAdminOnly(CurrentUserContext currentUser)
    {
        if (!currentUser.IsAdmin)
        {
            throw new ForbiddenException("Only administrators can perform this action.");
        }
    }

    private static void EnsureCanViewReview(Review review, CurrentUserContext currentUser)
    {
        if (currentUser.IsAdmin || review.IsApproved)
        {
            return;
        }

        if (currentUser.IsCustomer && review.UserId == currentUser.UserId)
        {
            return;
        }

        throw new ForbiddenException("You are not allowed to view this review.");
    }

    private static void ValidateAppointmentForReview(Appointment appointment)
    {
        if (appointment.AppointmentStatusId != AppointmentStatuses.Completed)
        {
            throw new ValidationException("Reviews can only be created for completed appointments.");
        }
    }

    private static void ValidateRating(int rating)
    {
        if (rating < 1 || rating > 5)
        {
            throw new ValidationException("Rating must be between 1 and 5.");
        }
    }

    private static ReviewDto MapToDto(Review review)
    {
        return new ReviewDto
        {
            Id = review.Id,
            AppointmentId = review.AppointmentId,
            UserId = review.UserId,
            UserName = $"{review.User.FirstName} {review.User.LastName}",
            ServiceId = review.ServiceId,
            ServiceName = review.Service.Name,
            Rating = review.Rating,
            Comment = review.Comment,
            IsApproved = review.IsApproved,
            ModerationStatus = review.ModerationStatus,
            RejectionReason = review.RejectionReason,
            CreatedAt = review.CreatedAt
        };
    }

    private static ReviewDetailsDto MapToDetailsDto(Review review)
    {
        return new ReviewDetailsDto
        {
            Id = review.Id,
            AppointmentId = review.AppointmentId,
            UserId = review.UserId,
            UserName = $"{review.User.FirstName} {review.User.LastName}",
            UserEmail = review.User.Email,
            ServiceId = review.ServiceId,
            ServiceName = review.Service.Name,
            Rating = review.Rating,
            Comment = review.Comment,
            IsApproved = review.IsApproved,
            ModerationStatus = review.ModerationStatus,
            RejectionReason = review.RejectionReason,
            ModeratedAt = review.ModeratedAt,
            CreatedAt = review.CreatedAt,
            UpdatedAt = review.UpdatedAt
        };
    }
}
