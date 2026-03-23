using System.Text.Json.Serialization;

namespace ServiceFinder.Application.Messages.DTOs;

public sealed class MessageDto
{
    [JsonPropertyName("id")]
    public string Id { get; init; } = string.Empty;

    [JsonPropertyName("conversation_id")]
    public string ConversationId { get; init; } = string.Empty;

    [JsonPropertyName("sender_id")]
    public string SenderId { get; init; } = string.Empty;

    [JsonPropertyName("text")]
    public string Text { get; init; } = string.Empty;

    [JsonPropertyName("timestamp")]
    public DateTime Timestamp { get; init; }

    [JsonPropertyName("is_from_user")]
    public bool IsFromUser { get; init; }
}
