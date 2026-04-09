using System.Text.Json.Serialization;
using ServiceFinder.Application.Auth.DTOs;

namespace ServiceFinder.Application.Providers.DTOs;

public sealed class CreateProviderResponseDto
{
    [JsonPropertyName("provider_id")]
    public string ProviderId { get; init; } = string.Empty;

    [JsonPropertyName("name")]
    public string Name { get; init; } = string.Empty;

    [JsonPropertyName("category_id")]
    public string CategoryId { get; init; } = string.Empty;

    [JsonPropertyName("latitude")]
    public double Latitude { get; init; }

    [JsonPropertyName("longitude")]
    public double Longitude { get; init; }

    [JsonPropertyName("description")]
    public string? Description { get; init; }

    [JsonPropertyName("phone")]
    public string? Phone { get; init; }

    [JsonPropertyName("bio")]
    public string? Bio { get; init; }

    [JsonPropertyName("specialty")]
    public string? Specialty { get; init; }

    [JsonPropertyName("tokens")]
    public required TokenDto Tokens { get; init; }
}
