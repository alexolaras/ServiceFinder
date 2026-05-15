using MediatR;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.Logging;
using ServiceFinder.API.Hubs;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.EventHandlers;

/// <summary>
/// Pushes BookingChanged events over SignalR to both the customer and provider
/// user groups so list pages can refresh in real time without a manual reload.
/// </summary>
public sealed class BookingRealtimeEventHandler :
    INotificationHandler<BookingCreatedEvent>,
    INotificationHandler<BookingConfirmedEvent>,
    INotificationHandler<BookingMarkedInProgressEvent>,
    INotificationHandler<BookingCompletedEvent>,
    INotificationHandler<BookingCancelledByCustomerEvent>,
    INotificationHandler<BookingCancelledByProviderEvent>
{
    private readonly IHubContext<BookingHub> _hub;
    private readonly IProviderRepository _providerRepo;
    private readonly ILogger<BookingRealtimeEventHandler> _logger;

    public BookingRealtimeEventHandler(
        IHubContext<BookingHub> hub,
        IProviderRepository providerRepo,
        ILogger<BookingRealtimeEventHandler> logger)
    {
        _hub = hub;
        _providerRepo = providerRepo;
        _logger = logger;
    }

    public Task Handle(BookingCreatedEvent n, CancellationToken ct)
        => BroadcastAsync("booking_created", n.BookingId, n.UserId, n.ProviderId, ct);

    public Task Handle(BookingConfirmedEvent n, CancellationToken ct)
        => BroadcastAsync("booking_confirmed", n.BookingId, n.UserId, n.ProviderId, ct);

    public Task Handle(BookingMarkedInProgressEvent n, CancellationToken ct)
        => BroadcastAsync("booking_in_progress", n.BookingId, n.UserId, n.ProviderId, ct);

    public Task Handle(BookingCompletedEvent n, CancellationToken ct)
        => BroadcastAsync("booking_completed", n.BookingId, n.UserId, n.ProviderId, ct);

    public Task Handle(BookingCancelledByCustomerEvent n, CancellationToken ct)
        => BroadcastAsync("booking_cancelled_by_customer", n.BookingId, n.UserId, n.ProviderId, ct);

    public Task Handle(BookingCancelledByProviderEvent n, CancellationToken ct)
        => BroadcastAsync("booking_cancelled_by_provider", n.BookingId, n.UserId, n.ProviderId, ct);

    private async Task BroadcastAsync(
        string type,
        Guid bookingId,
        Guid customerUserId,
        Guid providerId,
        CancellationToken ct)
    {
        try
        {
            var payload = new
            {
                type,
                booking_id = bookingId.ToString(),
                timestamp = DateTime.UtcNow,
            };

            var customerGroup = BookingHub.UserGroup(customerUserId);
            await _hub.Clients.Group(customerGroup).SendAsync("BookingChanged", payload, ct);

            var provider = await _providerRepo.GetByIdAsync(providerId, ct);
            if (provider is not null)
            {
                var providerGroup = BookingHub.UserGroup(provider.UserId);
                await _hub.Clients.Group(providerGroup).SendAsync("BookingChanged", payload, ct);
            }
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to broadcast BookingChanged ({Type}) for {BookingId}", type, bookingId);
        }
    }
}
