using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class Message : BaseEntity
{
    public Guid ConversationId { get; private set; }
    public Guid SenderId { get; private set; }
    public string Text { get; private set; } = string.Empty;

    // Navigation
    public Conversation Conversation { get; private set; } = null!;

    private Message() { }

    public static Message Create(Guid conversationId, Guid senderId, string text)
    {
        if (string.IsNullOrWhiteSpace(text))
            throw new ArgumentException("Message text cannot be empty.");

        var message = new Message
        {
            ConversationId = conversationId,
            SenderId = senderId,
            Text = text,
        };

        message.AddDomainEvent(new Events.MessageSentEvent(
            message.Id, conversationId, senderId, text, message.CreatedAt));

        return message;
    }
}
