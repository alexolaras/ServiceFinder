using MailKit.Net.Smtp;
using MailKit.Security;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using MimeKit;
using ServiceFinder.Application.Common.Interfaces;

namespace ServiceFinder.Infrastructure.Services;

public sealed class SmtpEmailService : IEmailService
{
    private readonly EmailSettings _settings;
    private readonly ILogger<SmtpEmailService> _logger;

    public SmtpEmailService(IOptions<EmailSettings> settings, ILogger<SmtpEmailService> logger)
    {
        _settings = settings.Value;
        _logger = logger;
    }

    public async Task SendPasswordResetEmailAsync(
        string toEmail,
        string toName,
        string resetLink,
        CancellationToken ct = default)
    {
        var message = new MimeMessage();
        message.From.Add(new MailboxAddress(_settings.FromName, _settings.FromAddress));
        message.To.Add(new MailboxAddress(toName, toEmail));
        message.Subject = "Reset your ServiceFinder password";

        var bodyBuilder = new BodyBuilder
        {
            TextBody = BuildPlainText(toName, resetLink),
            HtmlBody = BuildHtml(toName, resetLink),
        };
        message.Body = bodyBuilder.ToMessageBody();

        using var client = new SmtpClient();
        var secureSocket = _settings.UseSsl ? SecureSocketOptions.StartTls : SecureSocketOptions.None;

        await client.ConnectAsync(_settings.SmtpHost, _settings.SmtpPort, secureSocket, ct);

        if (!string.IsNullOrWhiteSpace(_settings.Username))
            await client.AuthenticateAsync(_settings.Username, _settings.Password, ct);

        await client.SendAsync(message, ct);
        await client.DisconnectAsync(quit: true, ct);

        _logger.LogInformation("Password reset email dispatched to {ToEmail}", toEmail);
    }

    private static string BuildPlainText(string name, string link) => $"""
        Hi {name},

        We received a request to reset your ServiceFinder password.
        Click the link below (valid for 30 minutes):

        {link}

        If you didn't request this, you can safely ignore this email.

        — The ServiceFinder team
        """;

    private static string BuildHtml(string name, string link) => $"""
        <!DOCTYPE html>
        <html lang="en">
        <body style="font-family:Arial,sans-serif;max-width:600px;margin:0 auto;padding:24px;color:#333">
          <h2 style="color:#4F46E5">Reset your password</h2>
          <p>Hi {System.Net.WebUtility.HtmlEncode(name)},</p>
          <p>We received a request to reset your ServiceFinder password.
             The link below expires in <strong>30&nbsp;minutes</strong>.</p>
          <p style="margin:32px 0">
            <a href="{link}"
               style="background:#4F46E5;color:#fff;padding:12px 24px;border-radius:6px;text-decoration:none;font-weight:bold">
              Reset Password
            </a>
          </p>
          <p style="font-size:13px;color:#666">
            If you didn't request this, you can safely ignore this email.
          </p>
          <hr style="border:none;border-top:1px solid #eee;margin:32px 0"/>
          <p style="font-size:12px;color:#999">The ServiceFinder team</p>
        </body>
        </html>
        """;
}
