using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record BookingCancelledByProviderEvent(
    Guid BookingId,
    Guid UserId,
    Guid ProviderId) : IDomainEvent;
