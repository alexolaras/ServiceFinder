using MediatR;
using Microsoft.Extensions.Logging;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.EventHandlers;

public sealed class BookingConfirmedPushHandler : INotificationHandler<BookingConfirmedEvent>
{
    private readonly IProviderRepository _providerRepo;
    private readonly IPushNotificationService _push;
    private readonly ILogger<BookingConfirmedPushHandler> _logger;

    public BookingConfirmedPushHandler(
        IProviderRepository providerRepo,
        IPushNotificationService push,
        ILogger<BookingConfirmedPushHandler> logger)
    {
        _providerRepo = providerRepo;
        _push = push;
        _logger = logger;
    }

    public async Task Handle(BookingConfirmedEvent notification, CancellationToken ct)
    {
        try
        {
            var provider = await _providerRepo.GetByIdAsync(notification.ProviderId, ct);
            var providerName = provider?.Name ?? "Your provider";

            var payload = new PushPayload(
                "Booking confirmed",
                $"{providerName} confirmed your booking.",
                new Dictionary<string, string>
                {
                    ["type"] = "booking_confirmed",
                    ["booking_id"] = notification.BookingId.ToString(),
                });

            await _push.SendToUserAsync(notification.UserId, payload, ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to send booking_confirmed push for {BookingId}", notification.BookingId);
        }
    }
}
