using System.Text;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using SmartBooking.API;
using SmartBooking.API.Middleware;
using SmartBooking.Application;
using SmartBooking.Application.Settings;
using SmartBooking.Core.Common;
using SmartBooking.Infrastructure;
using SmartBooking.Infrastructure.Persistence;

DotEnvLoader.LoadFromRepositoryRoot();

var builder = WebApplication.CreateBuilder(args);

var businessTimeZone = builder.Configuration["BusinessTimeZone"]
    ?? builder.Configuration[$"{BusinessTimeZoneSettings.SectionName}:Id"]
    ?? Environment.GetEnvironmentVariable("BUSINESS_TIME_ZONE")
    ?? "Europe/Sarajevo";
BusinessTime.Configure(businessTimeZone);

builder.Services.AddApplication();
builder.Services.AddInfrastructure(builder.Configuration);

var jwtSettings = builder.Configuration.GetSection(JwtSettings.SectionName).Get<JwtSettings>()!;
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ValidIssuer = jwtSettings.Issuer,
            ValidAudience = jwtSettings.Audience,
            IssuerSigningKey = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(jwtSettings.SecretKey))
        };
    });
builder.Services.AddAuthorization();

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
    options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Name = "Authorization",
        Type = SecuritySchemeType.Http,
        Scheme = "Bearer",
        BearerFormat = "JWT",
        In = ParameterLocation.Header,
        Description = "Enter JWT token. Example: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
    });

    options.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference
                {
                    Type = ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

var app = builder.Build();

await MigrateDatabaseAsync(app);

if (app.Environment.IsDevelopment())
{
    var stripeConfigured = !string.IsNullOrWhiteSpace(
        app.Configuration.GetSection(StripeSettings.SectionName).Get<StripeSettings>()?.SecretKey);
    app.Logger.LogInformation("Stripe sandbox configured: {StripeConfigured}", stripeConfigured);
}

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseMiddleware<ExceptionHandlingMiddleware>();

// HTTPS redirection is skipped in Development/Docker where only the HTTP
// endpoint is exposed; otherwise it would 307-redirect clients to a port
// that is not listening and break the admin/mobile login calls.
if (!app.Environment.IsDevelopment())
{
    app.UseHttpsRedirection();
}

app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();

// Applies EF Core migrations (which also carry the seed data) on startup, with
// retries so the API can wait out the last moments of SQL Server warm-up.
static async Task MigrateDatabaseAsync(WebApplication app)
{
    var runMigrations = app.Environment.IsDevelopment()
        || string.Equals(
            Environment.GetEnvironmentVariable("RUN_DB_MIGRATIONS"),
            "true",
            StringComparison.OrdinalIgnoreCase);

    if (!runMigrations)
    {
        return;
    }

    using var scope = app.Services.CreateScope();
    var dbContext = scope.ServiceProvider.GetRequiredService<ApplicationDbContext>();
    var logger = scope.ServiceProvider.GetRequiredService<ILogger<Program>>();

    const int maxAttempts = 12;
    for (var attempt = 1; attempt <= maxAttempts; attempt++)
    {
        try
        {
            await dbContext.Database.MigrateAsync();
            logger.LogInformation("Database migrations applied successfully.");
            return;
        }
        catch (Exception ex) when (attempt < maxAttempts)
        {
            logger.LogWarning(
                ex,
                "Database not ready (attempt {Attempt}/{MaxAttempts}). Retrying in 5s...",
                attempt,
                maxAttempts);
            await Task.Delay(TimeSpan.FromSeconds(5));
        }
    }
}
