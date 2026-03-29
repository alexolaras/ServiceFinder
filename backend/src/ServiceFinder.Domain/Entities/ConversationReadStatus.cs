namespace ServiceFinder.Domain.Entities;

public class ConversationReadStatus
{
    public Guid ConversationId { get; private set; }
    public Guid UserId { get; private set; }
    public DateTime LastReadAt { get; private set; }

    private ConversationReadStatus() { }

    public static ConversationReadStatus Create(Guid conversationId, Guid userId)
    {
        return new ConversationReadStatus
        {
            ConversationId = conversationId,
            UserId = userId,
            LastReadAt = DateTime.UtcNow,
        };
    }

    public void MarkAsRead()
    {
        LastReadAt = DateTime.UtcNow;
    }
}
