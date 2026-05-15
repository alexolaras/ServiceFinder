using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record BookingConfirmedEvent(
    Guid BookingId,
    Guid UserId,
    Guid ProviderId,
    DateTime ScheduledAt) : IDomainEvent;
