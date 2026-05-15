using MediatR;
using Microsoft.Extensions.Logging;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.EventHandlers;

public sealed class BookingCompletedPushHandler : INotificationHandler<BookingCompletedEvent>
{
    private readonly IProviderRepository _providerRepo;
    private readonly IPushNotificationService _push;
    private readonly ILogger<BookingCompletedPushHandler> _logger;

    public BookingCompletedPushHandler(
        IProviderRepository providerRepo,
        IPushNotificationService push,
        ILogger<BookingCompletedPushHandler> logger)
    {
        _providerRepo = providerRepo;
        _push = push;
        _logger = logger;
    }

    public async Task Handle(BookingCompletedEvent notification, CancellationToken ct)
    {
        try
        {
            var provider = await _providerRepo.GetByIdAsync(notification.ProviderId, ct);
            var providerName = provider?.Name ?? "Your provider";

            var payload = new PushPayload(
                "Service completed",
                $"{providerName} marked your booking as completed. Tap to leave a review.",
                new Dictionary<string, string>
                {
                    ["type"] = "booking_completed",
                    ["booking_id"] = notification.BookingId.ToString(),
                    ["provider_id"] = notification.ProviderId.ToString(),
                });

            await _push.SendToUserAsync(notification.UserId, payload, ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to send booking_completed push for {BookingId}", notification.BookingId);
        }
    }
}
