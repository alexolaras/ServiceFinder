using ServiceFinder.Domain.Common;
using ServiceFinder.Domain.Enums;

namespace ServiceFinder.Domain.Entities;

public class User : BaseEntity
{
    public string Name { get; private set; } = string.Empty;
    public string Email { get; private set; } = string.Empty;
    public string PasswordHash { get; private set; } = string.Empty;
    public string? Phone { get; private set; }
    public string? AvatarUrl { get; private set; }
    public string? Address { get; private set; }
    public UserRole Role { get; private set; } = UserRole.Customer;
    public string? RefreshToken { get; private set; }
    public DateTime? RefreshTokenExpiryTime { get; private set; }
    public string? PasswordResetTokenHash { get; private set; }
    public DateTime? PasswordResetExpiry { get; private set; }

    // Navigation properties
    public ICollection<Booking> Bookings { get; private set; } = [];
    public ICollection<Review> Reviews { get; private set; } = [];

    private User() { } // EF Core

    public static User Create(string name, string email, string passwordHash, string? phone = null)
    {
        return new User
        {
            Name = name,
            Email = email.ToLowerInvariant(),
            PasswordHash = passwordHash,
            Phone = phone,
        };
    }

    public void UpdateProfile(string? name, string? phone, string? address)
    {
        if (name is not null) Name = name;
        if (phone is not null) Phone = phone;
        if (address is not null) Address = address;
        UpdatedAt = DateTime.UtcNow;
    }

    public void SetRefreshToken(string token, DateTime expiryTime)
    {
        RefreshToken = token;
        RefreshTokenExpiryTime = expiryTime;
    }

    public void RevokeRefreshToken()
    {
        RefreshToken = null;
        RefreshTokenExpiryTime = null;
    }

    public void SetPasswordResetToken(string tokenHash, DateTime expiry)
    {
        PasswordResetTokenHash = tokenHash;
        PasswordResetExpiry = expiry;
    }

    public void ClearPasswordResetToken()
    {
        PasswordResetTokenHash = null;
        PasswordResetExpiry = null;
    }

    // Enforces the invariant: a successful reset always invalidates the reset token
    // and the refresh token atomically, preventing session continuity after compromise.
    public void ResetPassword(string newPasswordHash)
    {
        PasswordHash = newPasswordHash;
        ClearPasswordResetToken();
        RevokeRefreshToken();
        UpdatedAt = DateTime.UtcNow;
    }

    public void SetRole(UserRole role)
    {
        Role = role;
        UpdatedAt = DateTime.UtcNow;
    }
}
