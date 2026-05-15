using MediatR;
using Microsoft.Extensions.Logging;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.EventHandlers;

public sealed class BookingCancelledByProviderPushHandler : INotificationHandler<BookingCancelledByProviderEvent>
{
    private readonly IProviderRepository _providerRepo;
    private readonly IPushNotificationService _push;
    private readonly ILogger<BookingCancelledByProviderPushHandler> _logger;

    public BookingCancelledByProviderPushHandler(
        IProviderRepository providerRepo,
        IPushNotificationService push,
        ILogger<BookingCancelledByProviderPushHandler> logger)
    {
        _providerRepo = providerRepo;
        _push = push;
        _logger = logger;
    }

    public async Task Handle(BookingCancelledByProviderEvent notification, CancellationToken ct)
    {
        try
        {
            var provider = await _providerRepo.GetByIdAsync(notification.ProviderId, ct);
            var providerName = provider?.Name ?? "Your provider";

            var payload = new PushPayload(
                "Booking cancelled",
                $"{providerName} cancelled your booking.",
                new Dictionary<string, string>
                {
                    ["type"] = "booking_cancelled_by_provider",
                    ["booking_id"] = notification.BookingId.ToString(),
                });

            await _push.SendToUserAsync(notification.UserId, payload, ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to send booking_cancelled_by_provider push for {BookingId}", notification.BookingId);
        }
    }
}
