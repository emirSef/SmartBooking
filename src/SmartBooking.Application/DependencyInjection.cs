using Microsoft.Extensions.DependencyInjection;
using SmartBooking.Application.Services;
using SmartBooking.Application.Services.Interfaces;

namespace SmartBooking.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddScoped<IAppointmentService, AppointmentService>();
        services.AddScoped<IPaymentService, PaymentService>();
        services.AddScoped<IReviewService, ReviewService>();
        services.AddScoped<INotificationService, NotificationService>();
        services.AddScoped<INotificationIngestService, NotificationIngestService>();
        services.AddScoped<IRecommendationService, RecommendationService>();
        services.AddScoped<ISearchHistoryService, SearchHistoryService>();
        services.AddScoped<IChatService, ChatService>();
        services.AddScoped<IChatAssistantService, ChatAssistantService>();
        services.AddScoped<IAuthService, AuthService>();
        services.AddScoped<IServiceCategoryService, ServiceCategoryService>();
        services.AddScoped<IServiceCatalogService, ServiceCatalogService>();
        services.AddScoped<IDashboardService, DashboardService>();
        services.AddScoped<IReportService, ReportService>();
        services.AddScoped<IStripePaymentService, StripePaymentService>();
        services.AddScoped<ILookupService, LookupService>();
        services.AddScoped<ICityService, CityService>();
        services.AddScoped<IAvailabilityService, AvailabilityService>();
        services.AddScoped<IUserProfileService, UserProfileService>();
        services.AddScoped<ITechnicianService, TechnicianService>();
        return services;
    }
}
