using System.Text.Json;
using System.Text.Json.Serialization;
using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Application.Bookings.DTOs;

public sealed class BookingDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("user_id")]
    public string UserId { get; init; } = string.Empty;

    [JsonPropertyName("provider_id")]
    public string ProviderId { get; init; } = string.Empty;

    [JsonPropertyName("provider_name")]
    public string ProviderName { get; init; } = string.Empty;

    [JsonPropertyName("category_name")]
    public string CategoryName { get; init; } = string.Empty;

    [JsonPropertyName("scheduled_at")]
    public DateTime ScheduledAt { get; init; }

    [JsonPropertyName("status")]
    public string Status { get; init; } = string.Empty;

    [JsonPropertyName("notes")]
    public string? Notes { get; init; }

    [JsonPropertyName("created_at")]
    public DateTime CreatedAt { get; init; }

    [JsonPropertyName("provider_avatar_url")]
    public string? ProviderAvatarUrl { get; init; }

    [JsonPropertyName("service_type")]
    public string? ServiceType { get; init; }

    [JsonPropertyName("address")]
    public string? Address { get; init; }

    [JsonPropertyName("price")]
    public double? Price { get; init; }

    [JsonPropertyName("time_slot")]
    public string? TimeSlot { get; init; }

    [JsonPropertyName("latitude")]
    public double? Latitude { get; init; }

    [JsonPropertyName("longitude")]
    public double? Longitude { get; init; }

    [JsonPropertyName("customer_name")]
    public string? CustomerName { get; init; }

    [JsonPropertyName("customer_avatar_url")]
    public string? CustomerAvatarUrl { get; init; }

    public static BookingDto FromEntity(Booking booking, ServiceProvider? provider = null)
    {
        var p = provider ?? booking.Provider;
        return new BookingDto
        {
            Id = booking.Id.ToString(),
            UserId = booking.UserId.ToString(),
            ProviderId = booking.ProviderId.ToString(),
            ProviderName = p?.Name ?? "",
            CategoryName = p?.Category?.Name ?? "",
            ScheduledAt = booking.ScheduledAt,
            Status = JsonNamingPolicy.CamelCase.ConvertName(booking.Status.ToString()),
            Notes = booking.Notes,
            CreatedAt = booking.CreatedAt,
            ProviderAvatarUrl = p?.AvatarUrl,
            ServiceType = booking.ServiceType,
            Address = booking.Address,
            Price = booking.Price,
            TimeSlot = booking.TimeSlot,
            Latitude = booking.Latitude,
            Longitude = booking.Longitude,
            CustomerName = booking.User?.Name,
            CustomerAvatarUrl = booking.User?.AvatarUrl,
        };
    }
}
