using MediatR;
using Microsoft.Extensions.Logging;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.EventHandlers;

public sealed class BookingCreatedPushHandler : INotificationHandler<BookingCreatedEvent>
{
    private readonly IProviderRepository _providerRepo;
    private readonly IUserRepository _userRepo;
    private readonly IPushNotificationService _push;
    private readonly ILogger<BookingCreatedPushHandler> _logger;

    public BookingCreatedPushHandler(
        IProviderRepository providerRepo,
        IUserRepository userRepo,
        IPushNotificationService push,
        ILogger<BookingCreatedPushHandler> logger)
    {
        _providerRepo = providerRepo;
        _userRepo = userRepo;
        _push = push;
        _logger = logger;
    }

    public async Task Handle(BookingCreatedEvent notification, CancellationToken ct)
    {
        try
        {
            var provider = await _providerRepo.GetByIdAsync(notification.ProviderId, ct);
            if (provider is null) return;

            var customer = await _userRepo.GetByIdAsync(notification.UserId, ct);
            var customerName = customer?.Name ?? "A customer";

            var payload = new PushPayload(
                "New booking request",
                $"{customerName} requested a booking.",
                new Dictionary<string, string>
                {
                    ["type"] = "booking_created",
                    ["booking_id"] = notification.BookingId.ToString(),
                });

            await _push.SendToUserAsync(provider.UserId, payload, ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to send booking_created push for {BookingId}", notification.BookingId);
        }
    }
}
