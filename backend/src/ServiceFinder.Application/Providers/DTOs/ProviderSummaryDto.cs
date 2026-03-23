using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Providers.DTOs;

public sealed class ProviderSummaryDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("name")]
    public string Name { get; init; } = string.Empty;

    [JsonPropertyName("category_id")]
    public string CategoryId { get; init; } = string.Empty;

    [JsonPropertyName("description")]
    public string? Description { get; init; }

    [JsonPropertyName("avatar_url")]
    public string? AvatarUrl { get; init; }

    [JsonPropertyName("phone")]
    public string? Phone { get; init; }

    [JsonPropertyName("latitude")]
    public double Latitude { get; init; }

    [JsonPropertyName("longitude")]
    public double Longitude { get; init; }

    [JsonPropertyName("rating")]
    public double Rating { get; init; }

    [JsonPropertyName("review_count")]
    public int ReviewCount { get; init; }

    [JsonPropertyName("is_available")]
    public bool IsAvailable { get; init; }

    [JsonPropertyName("distance_km")]
    public double? DistanceKm { get; init; }

    [JsonPropertyName("cover_image_url")]
    public string? CoverImageUrl { get; init; }

    [JsonPropertyName("bio")]
    public string? Bio { get; init; }

    [JsonPropertyName("verified")]
    public bool Verified { get; init; }

    [JsonPropertyName("specialty")]
    public string? Specialty { get; init; }

    [JsonPropertyName("price_min")]
    public double? PriceMin { get; init; }

    [JsonPropertyName("price_max")]
    public double? PriceMax { get; init; }

    [JsonPropertyName("services")]
    public List<ProviderServiceDto> Services { get; init; } = [];

    [JsonPropertyName("reviews")]
    public List<ReviewDto> Reviews { get; init; } = [];

    [JsonPropertyName("availability")]
    public Dictionary<string, List<string>> Availability { get; init; } = new();
}

public sealed class ProviderServiceDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("name")]
    public string Name { get; init; } = string.Empty;

    [JsonPropertyName("base_price")]
    public double BasePrice { get; init; }
}

public sealed class ReviewDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("user_name")]
    public string UserName { get; init; } = string.Empty;

    [JsonPropertyName("user_avatar")]
    public string? UserAvatar { get; init; }

    [JsonPropertyName("rating")]
    public double Rating { get; init; }

    [JsonPropertyName("date")]
    public DateTime Date { get; init; }

    [JsonPropertyName("comment")]
    public string Comment { get; init; } = string.Empty;
}
