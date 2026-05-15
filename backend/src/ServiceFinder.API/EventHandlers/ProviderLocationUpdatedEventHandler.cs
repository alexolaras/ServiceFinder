using MediatR;
using Microsoft.AspNetCore.SignalR;
using ServiceFinder.API.Hubs;
using ServiceFinder.Domain.Events;

namespace ServiceFinder.API.EventHandlers;

/// <summary>
/// Coarse public stream. The provider-side broadcaster persists location via
/// REST every ~30s; that triggers <see cref="ProviderLocationUpdatedEvent"/>,
/// which we fan out to the geohash-5 tile group containing the new position.
/// Map viewers subscribed to that tile receive the update; everyone else is
/// untouched. Keeps server fanout proportional to viewers-in-tile.
/// </summary>
public sealed class ProviderLocationUpdatedEventHandler
    : INotificationHandler<ProviderLocationUpdatedEvent>
{
    private readonly IHubContext<LocationHub> _hubContext;

    public ProviderLocationUpdatedEventHandler(IHubContext<LocationHub> hubContext)
        => _hubContext = hubContext;

    public Task Handle(ProviderLocationUpdatedEvent notification, CancellationToken ct)
    {
        var tile = Geohash.Encode(notification.Latitude, notification.Longitude, precision: 5);
        return _hubContext.Clients.Group(LocationHub.TileGroup(tile))
            .SendAsync("ProviderLocationUpdated", new
            {
                providerId = notification.ProviderId.ToString(),
                latitude = notification.Latitude,
                longitude = notification.Longitude,
            }, ct);
    }
}
