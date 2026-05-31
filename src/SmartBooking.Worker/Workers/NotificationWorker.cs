using System.Text;
using System.Text.Json;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using RabbitMQ.Client;
using RabbitMQ.Client.Events;
using SmartBooking.Application.Messaging;
using SmartBooking.Application.Services.Interfaces;
using SmartBooking.Application.Settings;

namespace SmartBooking.Worker.Workers;

public class NotificationWorker : BackgroundService
{
    private static readonly TimeSpan RetryDelay = TimeSpan.FromSeconds(5);

    private readonly IServiceScopeFactory _scopeFactory;
    private readonly ILogger<NotificationWorker> _logger;
    private readonly RabbitMqSettings _settings;

    public NotificationWorker(
        IServiceScopeFactory scopeFactory,
        ILogger<NotificationWorker> logger,
        IOptions<RabbitMqSettings> settings)
    {
        _scopeFactory = scopeFactory;
        _logger = logger;
        _settings = settings.Value;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        _logger.LogInformation(
            "Notification worker started. Target queue: {QueueName}",
            _settings.QueueName);

        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                await ConsumeAsync(stoppingToken);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
            catch (Exception ex)
            {
                _logger.LogError(
                    ex,
                    "RabbitMQ consumer failed for queue {QueueName}. Retrying in {RetrySeconds}s...",
                    _settings.QueueName,
                    RetryDelay.TotalSeconds);

                try
                {
                    await Task.Delay(RetryDelay, stoppingToken);
                }
                catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
                {
                    break;
                }
            }
        }

        _logger.LogInformation("Notification worker stopped.");
    }

    private async Task ConsumeAsync(CancellationToken stoppingToken)
    {
        var factory = new ConnectionFactory
        {
            HostName = _settings.HostName,
            Port = _settings.Port,
            UserName = _settings.UserName,
            Password = _settings.Password
        };

        await using var connection = await factory.CreateConnectionAsync(stoppingToken);
        await using var channel = await connection.CreateChannelAsync(cancellationToken: stoppingToken);

        await channel.QueueDeclareAsync(
            queue: _settings.QueueName,
            durable: true,
            exclusive: false,
            autoDelete: false,
            arguments: null,
            cancellationToken: stoppingToken);

        var consumer = new AsyncEventingBasicConsumer(channel);
        consumer.ReceivedAsync += async (_, eventArgs) =>
        {
            await HandleMessageAsync(channel, eventArgs, stoppingToken);
        };

        await channel.BasicConsumeAsync(
            queue: _settings.QueueName,
            autoAck: false,
            consumer: consumer,
            cancellationToken: stoppingToken);

        _logger.LogInformation(
            "Connected to RabbitMQ at {HostName}:{Port}. Waiting for messages on {QueueName}...",
            _settings.HostName,
            _settings.Port,
            _settings.QueueName);

        await Task.Delay(Timeout.Infinite, stoppingToken);
    }

    private async Task HandleMessageAsync(IChannel channel, BasicDeliverEventArgs eventArgs, CancellationToken stoppingToken)
    {
        var bodyText = Encoding.UTF8.GetString(eventArgs.Body.ToArray());

        try
        {
            _logger.LogInformation("Received notification message: {Message}", bodyText);

            var message = JsonSerializer.Deserialize<NotificationMessage>(bodyText)
                ?? throw new InvalidOperationException("Notification message payload is empty.");

            using var scope = _scopeFactory.CreateScope();
            var ingestService = scope.ServiceProvider.GetRequiredService<INotificationIngestService>();
            await ingestService.IngestAsync(message, stoppingToken);

            await channel.BasicAckAsync(eventArgs.DeliveryTag, multiple: false, stoppingToken);
            _logger.LogInformation(
                "Processed notification message. Type: {NotificationType}, UserId: {UserId}",
                message.NotificationType,
                message.UserId);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to process notification message: {Message}", bodyText);
            await channel.BasicNackAsync(eventArgs.DeliveryTag, multiple: false, requeue: false, stoppingToken);
        }
    }
}
