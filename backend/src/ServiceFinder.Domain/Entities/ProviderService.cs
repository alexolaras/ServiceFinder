using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class ProviderService : BaseEntity
{
    public Guid ProviderId { get; private set; }
    public string Name { get; private set; } = string.Empty;
    public double BasePrice { get; private set; }

    // Navigation
    public ServiceProvider Provider { get; private set; } = null!;

    private ProviderService() { }

    public static ProviderService Create(Guid providerId, string name, double basePrice)
    {
        return new ProviderService
        {
            ProviderId = providerId,
            Name = name,
            BasePrice = basePrice,
        };
    }
}
