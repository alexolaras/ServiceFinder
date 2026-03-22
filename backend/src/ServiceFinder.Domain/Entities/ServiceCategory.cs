using ServiceFinder.Domain.Common;

namespace ServiceFinder.Domain.Entities;

public class ServiceCategory : BaseEntity
{
    public string Name { get; private set; } = string.Empty;
    public string? Description { get; private set; }
    public string? IconUrl { get; private set; }
    public string? Emoji { get; private set; }
    public int? ColorValue { get; private set; }

    // Navigation
    public ICollection<ServiceProvider> Providers { get; private set; } = [];

    private ServiceCategory() { }

    public static ServiceCategory Create(
        string name,
        string? description = null,
        string? iconUrl = null,
        string? emoji = null,
        int? colorValue = null)
    {
        return new ServiceCategory
        {
            Name = name,
            Description = description,
            IconUrl = iconUrl,
            Emoji = emoji,
            ColorValue = colorValue,
        };
    }
}
