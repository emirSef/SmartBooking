using SmartBooking.Application;
using SmartBooking.Infrastructure;
using SmartBooking.Worker.Workers;

var builder = Host.CreateApplicationBuilder(args);

builder.Services.AddApplication();
builder.Services.AddInfrastructure(builder.Configuration);
builder.Services.AddHostedService<NotificationWorker>();

var host = builder.Build();
host.Run();
