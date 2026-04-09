using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Profile.DTOs;

public sealed class ProfileDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("name")]
    public string Name { get; init; } = string.Empty;

    [JsonPropertyName("email")]
    public string Email { get; init; } = string.Empty;

    [JsonPropertyName("phone")]
    public string? Phone { get; init; }

    [JsonPropertyName("avatar_url")]
    public string? AvatarUrl { get; init; }

    [JsonPropertyName("address")]
    public string? Address { get; init; }

    [JsonPropertyName("role")]
    public string Role { get; init; } = string.Empty;

    [JsonPropertyName("location")]
    public string? Location { get; init; }

    [JsonPropertyName("total_bookings")]
    public int TotalBookings { get; init; }

    [JsonPropertyName("providers_saved")]
    public int ProvidersSaved { get; init; }

    [JsonPropertyName("reviews_given")]
    public int ReviewsGiven { get; init; }
}
