using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record ReviewCreatedEvent(
    Guid ReviewId,
    Guid UserId,
    Guid ProviderId,
    double Rating) : IDomainEvent;
