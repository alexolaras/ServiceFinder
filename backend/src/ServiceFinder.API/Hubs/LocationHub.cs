using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace ServiceFinder.API.Hubs;

[Authorize]
public class LocationHub : Hub
{
    public async Task BroadcastLocationUpdate(string providerId, double latitude, double longitude)
    {
        await Clients.Others.SendAsync("ProviderLocationUpdated", new
        {
            providerId,
            latitude,
            longitude,
        });
    }

    public override async Task OnConnectedAsync()
    {
        await base.OnConnectedAsync();
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        await base.OnDisconnectedAsync(exception);
    }
}
