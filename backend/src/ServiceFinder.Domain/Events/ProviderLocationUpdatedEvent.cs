using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Events;

public sealed record ProviderLocationUpdatedEvent(
    Guid ProviderId,
    double Latitude,
    double Longitude) : IDomainEvent;
