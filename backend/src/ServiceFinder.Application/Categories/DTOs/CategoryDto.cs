using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Categories.DTOs;

public sealed class CategoryDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("name")]
    public string Name { get; init; } = string.Empty;

    [JsonPropertyName("description")]
    public string? Description { get; init; }

    [JsonPropertyName("icon_url")]
    public string? IconUrl { get; init; }

    [JsonPropertyName("emoji")]
    public string? Emoji { get; init; }

    [JsonPropertyName("color_value")]
    public int? ColorValue { get; init; }

    [JsonPropertyName("provider_count")]
    public int ProviderCount { get; init; }
}
