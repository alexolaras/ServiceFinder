using System.Collections.Concurrent;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using ServiceFinder.Domain.Enums;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.Hubs;

[Authorize]
public class LocationHub : Hub
{
    private readonly IProviderRepository _providerRepository;
    private readonly IBookingRepository _bookingRepository;
    private readonly ProviderBroadcastRateLimiter _rateLimiter;

    public LocationHub(
        IProviderRepository providerRepository,
        IBookingRepository bookingRepository,
        ProviderBroadcastRateLimiter rateLimiter)
    {
        _providerRepository = providerRepository;
        _bookingRepository = bookingRepository;
        _rateLimiter = rateLimiter;
    }

    public static string BookingGroup(Guid bookingId) => $"booking-{bookingId}";
    public static string TileGroup(string geohash) => $"geo-{geohash}";

    /// <summary>
    /// Booking participant subscribes to the per-booking fine stream.
    /// </summary>
    public async Task JoinBookingTracking(string bookingId)
    {
        if (!Guid.TryParse(bookingId, out var bookingGuid))
            throw new HubException("Invalid booking id.");

        var userId = GetUserGuid()
            ?? throw new HubException("Unable to identify the authenticated user.");

        var booking = await _bookingRepository.GetByIdAsync(bookingGuid)
            ?? throw new HubException("Booking not found.");

        var isCustomer = booking.UserId == userId;
        var isProvider = booking.Provider?.UserId == userId;
        if (!isCustomer && !isProvider)
            throw new HubException("Not a participant of this booking.");

        await Groups.AddToGroupAsync(Context.ConnectionId, BookingGroup(bookingGuid));
    }

    public Task LeaveBookingTracking(string bookingId)
    {
        if (!Guid.TryParse(bookingId, out var bookingGuid))
            return Task.CompletedTask;
        return Groups.RemoveFromGroupAsync(Context.ConnectionId, BookingGroup(bookingGuid));
    }

    /// <summary>
    /// Map viewers subscribe to one or more geohash-5 tile groups covering the
    /// current viewport. Server keeps fanout proportional to viewers in tile.
    /// </summary>
    public Task JoinTileTracking(string geohash) =>
        IsValidTile(geohash)
            ? Groups.AddToGroupAsync(Context.ConnectionId, TileGroup(geohash))
            : Task.CompletedTask;

    public Task LeaveTileTracking(string geohash) =>
        IsValidTile(geohash)
            ? Groups.RemoveFromGroupAsync(Context.ConnectionId, TileGroup(geohash))
            : Task.CompletedTask;

    /// <summary>
    /// Provider-only. Fine stream: broadcasts to each in-progress booking group
    /// only. Server-side rate limit (5s/provider) protects against chatty clients.
    /// Map viewers don't see this — they get the coarse stream from the REST
    /// persist path via <see cref="EventHandlers.ProviderLocationUpdatedEventHandler"/>.
    /// </summary>
    public async Task BroadcastLocationUpdate(double latitude, double longitude)
    {
        var userId = GetUserGuid()
            ?? throw new HubException("Unable to identify the authenticated user.");

        var provider = await _providerRepository.GetByUserIdAsync(userId)
            ?? throw new HubException("No provider profile found for the authenticated user.");

        if (!_rateLimiter.TryAcquire(provider.Id))
            return;

        var bookings = await _bookingRepository.GetByProviderIdAsync(provider.Id);
        var activeBookingIds = bookings
            .Where(b => b.Status == BookingStatus.InProgress)
            .Select(b => b.Id)
            .ToList();

        if (activeBookingIds.Count == 0) return;

        var payload = new
        {
            providerId = provider.Id.ToString(),
            latitude,
            longitude,
        };

        foreach (var bookingId in activeBookingIds)
        {
            await Clients.Group(BookingGroup(bookingId))
                .SendAsync("ProviderLocationUpdated", payload);
        }
    }

    private static bool IsValidTile(string? geohash) =>
        !string.IsNullOrWhiteSpace(geohash)
        && geohash.Length is >= 4 and <= 7
        && geohash.All(c => "0123456789bcdefghjkmnpqrstuvwxyz".Contains(c));

    private Guid? GetUserGuid()
    {
        var raw = Context.User?.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? Context.User?.FindFirstValue(JwtRegisteredClaimNames.Sub);
        return Guid.TryParse(raw, out var guid) ? guid : null;
    }
}

/// <summary>
/// Per-provider sliding window rate limiter (memory-only). Drops broadcasts
/// that arrive faster than the configured minimum interval. Survives across
/// connections for the same provider. Cleared eagerly to keep memory bounded.
/// </summary>
public sealed class ProviderBroadcastRateLimiter
{
    private static readonly TimeSpan MinInterval = TimeSpan.FromSeconds(5);
    private static readonly TimeSpan EvictionTtl = TimeSpan.FromMinutes(10);

    private readonly ConcurrentDictionary<Guid, DateTime> _lastEmitUtc = new();
    private DateTime _lastSweepUtc = DateTime.UtcNow;

    public bool TryAcquire(Guid providerId)
    {
        var now = DateTime.UtcNow;
        SweepIfDue(now);

        var allow = false;
        _lastEmitUtc.AddOrUpdate(
            providerId,
            _ =>
            {
                allow = true;
                return now;
            },
            (_, previous) =>
            {
                if (now - previous >= MinInterval)
                {
                    allow = true;
                    return now;
                }
                return previous;
            });
        return allow;
    }

    private void SweepIfDue(DateTime now)
    {
        if (now - _lastSweepUtc < TimeSpan.FromMinutes(1)) return;
        _lastSweepUtc = now;
        foreach (var kvp in _lastEmitUtc)
        {
            if (now - kvp.Value > EvictionTtl)
                _lastEmitUtc.TryRemove(kvp.Key, out _);
        }
    }
}
