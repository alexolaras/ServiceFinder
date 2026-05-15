using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record BookingMarkedInProgressEvent(
    Guid BookingId,
    Guid UserId,
    Guid ProviderId) : IDomainEvent;
