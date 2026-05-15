using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record BookingCancelledByCustomerEvent(
    Guid BookingId,
    Guid UserId,
    Guid ProviderId) : IDomainEvent;
