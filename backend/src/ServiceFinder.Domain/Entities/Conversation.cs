using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class Conversation : BaseEntity
{
    public Guid UserId { get; private set; }
    public Guid ProviderId { get; private set; }

    // Navigation
    public User User { get; private set; } = null!;
    public ServiceProvider Provider { get; private set; } = null!;
    public ICollection<Message> Messages { get; private set; } = [];

    private Conversation() { }

    public static Conversation Create(Guid userId, Guid providerId)
    {
        return new Conversation
        {
            UserId = userId,
            ProviderId = providerId,
        };
    }
}
