namespace ServiceFinder.Application.Auth.Settings;

public sealed class PasswordResetSettings
{
    public int TokenLifetimeMinutes { get; init; } = 30;
    public string ClientUrlTemplate { get; init; } = "servicefinder://reset?token={0}";
}
