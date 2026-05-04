using System.Security.Cryptography;
using MediatR;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using ServiceFinder.Application.Auth.Settings;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Auth.Commands;

public sealed class ForgotPasswordCommandHandler : IRequestHandler<ForgotPasswordCommand>
{
    private readonly IUserRepository _userRepo;
    private readonly IUnitOfWork _unitOfWork;
    private readonly IEmailService _emailService;
    private readonly PasswordResetSettings _settings;
    private readonly ILogger<ForgotPasswordCommandHandler> _logger;

    public ForgotPasswordCommandHandler(
        IUserRepository userRepo,
        IUnitOfWork unitOfWork,
        IEmailService emailService,
        IOptions<PasswordResetSettings> settings,
        ILogger<ForgotPasswordCommandHandler> logger)
    {
        _userRepo = userRepo;
        _unitOfWork = unitOfWork;
        _emailService = emailService;
        _settings = settings.Value;
        _logger = logger;
    }

    public async Task Handle(ForgotPasswordCommand request, CancellationToken ct)
    {
        var user = await _userRepo.GetByEmailAsync(request.Email, ct);
        if (user is null)
            return; // enumeration protection — silent success

        var rawToken = GenerateRawToken();
        var tokenHash = HashToken(rawToken);

        user.SetPasswordResetToken(tokenHash, DateTime.UtcNow.AddMinutes(_settings.TokenLifetimeMinutes));
        await _userRepo.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        var resetLink = string.Format(_settings.ClientUrlTemplate, Uri.EscapeDataString(rawToken));

        try
        {
            await _emailService.SendPasswordResetEmailAsync(user.Email, user.Name, resetLink, ct);
        }
        catch (Exception ex)
        {
            // Email failure must never surface to the caller — that would leak account existence.
            _logger.LogError(ex, "Failed to send password reset email for user {UserId}", user.Id);
        }
    }

    private static string GenerateRawToken()
    {
        var bytes = RandomNumberGenerator.GetBytes(32);
        return Convert.ToBase64String(bytes)
            .Replace('+', '-').Replace('/', '_').TrimEnd('=');
    }

    internal static string HashToken(string rawToken)
    {
        var hash = SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(rawToken));
        return Convert.ToHexString(hash).ToLowerInvariant();
    }
}
