using MediatR;
using Microsoft.AspNetCore.SignalR;
using ServiceFinder.API.Hubs;
using ServiceFinder.Domain.Events;

namespace ServiceFinder.API.EventHandlers;

public sealed class ProviderLocationUpdatedEventHandler
    : INotificationHandler<ProviderLocationUpdatedEvent>
{
    private readonly IHubContext<LocationHub> _hubContext;

    public ProviderLocationUpdatedEventHandler(IHubContext<LocationHub> hubContext)
        => _hubContext = hubContext;

    public async Task Handle(ProviderLocationUpdatedEvent notification, CancellationToken ct)
    {
        await _hubContext.Clients.All.SendAsync("ProviderLocationUpdated", new
        {
            providerId = notification.ProviderId.ToString(),
            latitude = notification.Latitude,
            longitude = notification.Longitude,
        }, ct);
    }
}
