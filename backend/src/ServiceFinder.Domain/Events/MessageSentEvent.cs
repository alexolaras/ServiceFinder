using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record MessageSentEvent(
    Guid MessageId,
    Guid ConversationId,
    Guid SenderId,
    string Text,
    DateTime Timestamp) : IDomainEvent;
