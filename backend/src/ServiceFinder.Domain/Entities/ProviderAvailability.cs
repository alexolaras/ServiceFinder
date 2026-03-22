using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class ProviderAvailability : BaseEntity
{
    public Guid ProviderId { get; private set; }
    public string DayOfWeek { get; private set; } = string.Empty; // "Monday", "Tuesday", etc.
    public string TimeSlot { get; private set; } = string.Empty;  // "09:00-12:00", "13:00-17:00"

    // Navigation
    public ServiceProvider Provider { get; private set; } = null!;

    private ProviderAvailability() { }

    public static ProviderAvailability Create(Guid providerId, string dayOfWeek, string timeSlot)
    {
        return new ProviderAvailability
        {
            ProviderId = providerId,
            DayOfWeek = dayOfWeek,
            TimeSlot = timeSlot,
        };
    }
}
