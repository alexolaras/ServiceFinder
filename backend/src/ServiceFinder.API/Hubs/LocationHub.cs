using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.Hubs;

[Authorize]
public class LocationHub(IProviderRepository providerRepository) : Hub
{
    public async Task BroadcastLocationUpdate(double latitude, double longitude)
    {
        var userId = GetUserId()
            ?? throw new HubException("Unable to identify the authenticated user.");

        var provider = await providerRepository.GetByUserIdAsync(Guid.Parse(userId))
            ?? throw new HubException("No provider profile found for the authenticated user.");

        await Clients.Others.SendAsync("ProviderLocationUpdated", new
        {
            providerId = provider.Id.ToString(),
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

    private string? GetUserId()
    {
        return Context.User?.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? Context.User?.FindFirstValue(JwtRegisteredClaimNames.Sub);
    }
}
