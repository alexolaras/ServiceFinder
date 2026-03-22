using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record BookingCreatedEvent(
    Guid BookingId,
    Guid UserId,
    Guid ProviderId) : IDomainEvent;
