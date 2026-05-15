using MediatR;
using Microsoft.Extensions.Logging;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.EventHandlers;

public sealed class BookingMarkedInProgressPushHandler : INotificationHandler<BookingMarkedInProgressEvent>
{
    private readonly IProviderRepository _providerRepo;
    private readonly IPushNotificationService _push;
    private readonly ILogger<BookingMarkedInProgressPushHandler> _logger;

    public BookingMarkedInProgressPushHandler(
        IProviderRepository providerRepo,
        IPushNotificationService push,
        ILogger<BookingMarkedInProgressPushHandler> logger)
    {
        _providerRepo = providerRepo;
        _push = push;
        _logger = logger;
    }

    public async Task Handle(BookingMarkedInProgressEvent notification, CancellationToken ct)
    {
        try
        {
            var provider = await _providerRepo.GetByIdAsync(notification.ProviderId, ct);
            var providerName = provider?.Name ?? "Your provider";

            var payload = new PushPayload(
                "Service in progress",
                $"{providerName} started your booking.",
                new Dictionary<string, string>
                {
                    ["type"] = "booking_in_progress",
                    ["booking_id"] = notification.BookingId.ToString(),
                });

            await _push.SendToUserAsync(notification.UserId, payload, ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to send booking_in_progress push for {BookingId}", notification.BookingId);
        }
    }
}
