using MediatR;
using Microsoft.Extensions.Logging;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.EventHandlers;

public sealed class BookingCancelledByCustomerPushHandler : INotificationHandler<BookingCancelledByCustomerEvent>
{
    private readonly IProviderRepository _providerRepo;
    private readonly IUserRepository _userRepo;
    private readonly IPushNotificationService _push;
    private readonly ILogger<BookingCancelledByCustomerPushHandler> _logger;

    public BookingCancelledByCustomerPushHandler(
        IProviderRepository providerRepo,
        IUserRepository userRepo,
        IPushNotificationService push,
        ILogger<BookingCancelledByCustomerPushHandler> logger)
    {
        _providerRepo = providerRepo;
        _userRepo = userRepo;
        _push = push;
        _logger = logger;
    }

    public async Task Handle(BookingCancelledByCustomerEvent notification, CancellationToken ct)
    {
        try
        {
            var provider = await _providerRepo.GetByIdAsync(notification.ProviderId, ct);
            if (provider is null) return;

            var customer = await _userRepo.GetByIdAsync(notification.UserId, ct);
            var customerName = customer?.Name ?? "A customer";

            var payload = new PushPayload(
                "Booking cancelled",
                $"{customerName} cancelled their booking.",
                new Dictionary<string, string>
                {
                    ["type"] = "booking_cancelled_by_customer",
                    ["booking_id"] = notification.BookingId.ToString(),
                });

            await _push.SendToUserAsync(provider.UserId, payload, ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to send booking_cancelled_by_customer push for {BookingId}", notification.BookingId);
        }
    }
}
