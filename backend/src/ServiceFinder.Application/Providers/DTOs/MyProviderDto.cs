using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Providers.DTOs;

public sealed class MyProviderDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("name")]
    public string Name { get; init; } = string.Empty;

    [JsonPropertyName("category_id")]
    public string CategoryId { get; init; } = string.Empty;

    [JsonPropertyName("description")]
    public string? Description { get; init; }

    [JsonPropertyName("phone")]
    public string? Phone { get; init; }

    [JsonPropertyName("bio")]
    public string? Bio { get; init; }

    [JsonPropertyName("specialty")]
    public string? Specialty { get; init; }

    [JsonPropertyName("latitude")]
    public double Latitude { get; init; }

    [JsonPropertyName("longitude")]
    public double Longitude { get; init; }

    [JsonPropertyName("is_available")]
    public bool IsAvailable { get; init; }

    [JsonPropertyName("verified")]
    public bool Verified { get; init; }

    [JsonPropertyName("rating")]
    public double Rating { get; init; }

    [JsonPropertyName("review_count")]
    public int ReviewCount { get; init; }

    [JsonPropertyName("avatar_url")]
    public string? AvatarUrl { get; init; }

    [JsonPropertyName("cover_image_url")]
    public string? CoverImageUrl { get; init; }

    [JsonPropertyName("services")]
    public List<ProviderServiceDto> Services { get; init; } = [];

    [JsonPropertyName("availability")]
    public Dictionary<string, List<string>> Availability { get; init; } = new();
}
