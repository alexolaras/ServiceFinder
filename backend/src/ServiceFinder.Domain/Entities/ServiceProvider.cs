using ServiceFinder.Domain.Common;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.ValueObjects;

namespace ServiceFinder.Domain.Entities;

public class ServiceProvider : BaseEntity
{
    public Guid UserId { get; private set; }
    public string Name { get; private set; } = string.Empty;
    public Guid CategoryId { get; private set; }
    public string? Description { get; private set; }
    public string? AvatarUrl { get; private set; }
    public string? CoverImageUrl { get; private set; }
    public string? Phone { get; private set; }
    public string? Bio { get; private set; }
    public bool Verified { get; private set; }
    public string? Specialty { get; private set; }
    public double? PriceMin { get; private set; }
    public double? PriceMax { get; private set; }
    public bool IsAvailable { get; private set; } = true;
    public Location Location { get; private set; } = null!;

    // Navigation
    public User User { get; private set; } = null!;
    public ServiceCategory Category { get; private set; } = null!;
    public ICollection<ProviderService> Services { get; private set; } = [];
    public ICollection<Review> Reviews { get; private set; } = [];
    public ICollection<Booking> Bookings { get; private set; } = [];
    public ICollection<ProviderAvailability> Availabilities { get; private set; } = [];

    private ServiceProvider() { }

    public static ServiceProvider Create(
        Guid userId,
        string name,
        Guid categoryId,
        Location location,
        string? description = null,
        string? phone = null,
        string? bio = null,
        string? specialty = null)
    {
        return new ServiceProvider
        {
            UserId = userId,
            Name = name,
            CategoryId = categoryId,
            Location = location,
            Description = description,
            Phone = phone,
            Bio = bio,
            Specialty = specialty,
        };
    }

    public void UpdateLocation(Location newLocation)
    {
        Location = newLocation;
        UpdatedAt = DateTime.UtcNow;
        AddDomainEvent(new ProviderLocationUpdatedEvent(Id, newLocation.Latitude, newLocation.Longitude));
    }

    public void SetAvailability(bool isAvailable)
    {
        IsAvailable = isAvailable;
        UpdatedAt = DateTime.UtcNow;
    }

    public void UpdateProfile(
        string? name = null,
        string? description = null,
        string? phone = null,
        string? bio = null,
        string? specialty = null)
    {
        if (name is not null) Name = name;
        if (description is not null) Description = description;
        if (phone is not null) Phone = phone;
        if (bio is not null) Bio = bio;
        if (specialty is not null) Specialty = specialty;
        UpdatedAt = DateTime.UtcNow;
    }

    public double CalculateAverageRating()
    {
        if (Reviews.Count == 0) return 0;
        return Math.Round(Reviews.Average(r => r.Rating), 1);
    }

    public void ReplaceServices(IEnumerable<(string Name, double BasePrice)> services)
    {
        Services.Clear();
        foreach (var (name, basePrice) in services)
            Services.Add(ProviderService.Create(Id, name, basePrice));
        UpdatedAt = DateTime.UtcNow;
    }

    public void ReplaceAvailability(IDictionary<string, List<string>> schedule)
    {
        Availabilities.Clear();
        foreach (var (day, slots) in schedule)
            foreach (var slot in slots)
                Availabilities.Add(ProviderAvailability.Create(Id, day, slot));
        UpdatedAt = DateTime.UtcNow;
    }
}
