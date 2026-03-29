using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Messages.DTOs;

public sealed class ConversationDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("provider_id")]
    public string ProviderId { get; init; } = string.Empty;

    [JsonPropertyName("provider_name")]
    public string ProviderName { get; init; } = string.Empty;

    [JsonPropertyName("provider_specialty")]
    public string ProviderSpecialty { get; init; } = string.Empty;

    [JsonPropertyName("provider_avatar_url")]
    public string ProviderAvatarUrl { get; init; } = string.Empty;

    [JsonPropertyName("last_message")]
    public string LastMessage { get; init; } = string.Empty;

    [JsonPropertyName("last_message_time")]
    public DateTime LastMessageTime { get; init; }

    [JsonPropertyName("unread_count")]
    public int UnreadCount { get; init; }

    [JsonPropertyName("is_online")]
    public bool IsOnline { get; init; }

    [JsonPropertyName("display_name")]
    public string DisplayName { get; init; } = string.Empty;

    [JsonPropertyName("display_avatar_url")]
    public string DisplayAvatarUrl { get; init; } = string.Empty;
}
