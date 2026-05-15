using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record BookingCompletedEvent(
    Guid BookingId,
    Guid UserId,
    Guid ProviderId) : IDomainEvent;
