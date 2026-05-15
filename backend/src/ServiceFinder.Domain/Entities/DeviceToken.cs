using ServiceFinder.Domain.Common;
using ServiceFinder.Domain.Enums;

namespace ServiceFinder.Domain.Entities;

public class DeviceToken : BaseEntity
{
    public Guid UserId { get; private set; }
    public string Token { get; private set; } = string.Empty;
    public DevicePlatform Platform { get; private set; }
    public DateTime LastSeenAt { get; private set; }

    public User User { get; private set; } = null!;

    private DeviceToken() { }

    public static DeviceToken Create(Guid userId, string token, DevicePlatform platform)
    {
        return new DeviceToken
        {
            UserId = userId,
            Token = token,
            Platform = platform,
            LastSeenAt = DateTime.UtcNow,
        };
    }

    public void Reassign(Guid newUserId)
    {
        UserId = newUserId;
        LastSeenAt = DateTime.UtcNow;
        UpdatedAt = DateTime.UtcNow;
    }

    public void TouchLastSeen()
    {
        LastSeenAt = DateTime.UtcNow;
        UpdatedAt = DateTime.UtcNow;
    }

    public void UpdatePlatform(DevicePlatform platform)
    {
        Platform = platform;
        UpdatedAt = DateTime.UtcNow;
    }
}
