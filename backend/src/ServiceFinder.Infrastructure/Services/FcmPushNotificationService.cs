using FirebaseAdmin;
using FirebaseAdmin.Messaging;
using Google.Apis.Auth.OAuth2;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Services;

public sealed class FcmPushNotificationService : IPushNotificationService
{
    private const int MulticastBatchSize = 500;
    private static readonly object _initLock = new();
    private static FirebaseApp? _app;

    private readonly IDeviceTokenRepository _tokens;
    private readonly IUnitOfWork _unitOfWork;
    private readonly ILogger<FcmPushNotificationService> _logger;
    private readonly FirebaseMessaging? _messaging;

    public FcmPushNotificationService(
        IOptions<FcmSettings> settings,
        IDeviceTokenRepository tokens,
        IUnitOfWork unitOfWork,
        ILogger<FcmPushNotificationService> logger)
    {
        _tokens = tokens;
        _unitOfWork = unitOfWork;
        _logger = logger;
        _messaging = TryGetMessaging(settings.Value, logger);
    }

    public async Task SendToUserAsync(Guid userId, PushPayload payload, CancellationToken ct = default)
    {
        var deviceTokens = await _tokens.GetByUserIdAsync(userId, ct);
        if (deviceTokens.Count == 0)
        {
            _logger.LogWarning(
                "Push '{Title}' for user {UserId} skipped: no device tokens registered.",
                payload.Title, userId);
            return;
        }
        _logger.LogInformation(
            "Sending push '{Title}' to user {UserId} ({TokenCount} tokens).",
            payload.Title, userId, deviceTokens.Count);
        await SendToTokensAsync(deviceTokens.Select(d => d.Token), payload, ct);
    }

    public async Task SendToUsersAsync(IEnumerable<Guid> userIds, PushPayload payload, CancellationToken ct = default)
    {
        var deviceTokens = await _tokens.GetByUserIdsAsync(userIds, ct);
        if (deviceTokens.Count == 0)
        {
            _logger.LogWarning("Push '{Title}' skipped: no device tokens for any recipient.", payload.Title);
            return;
        }
        await SendToTokensAsync(deviceTokens.Select(d => d.Token), payload, ct);
    }

    public async Task SendToTokensAsync(IEnumerable<string> tokens, PushPayload payload, CancellationToken ct = default)
    {
        if (_messaging is null)
        {
            _logger.LogWarning("FCM not configured — skipping push '{Title}'", payload.Title);
            return;
        }

        var list = tokens.Distinct().ToList();
        if (list.Count == 0) return;

        var notification = new Notification { Title = payload.Title, Body = payload.Body };
        var data = payload.Data.ToDictionary(kv => kv.Key, kv => kv.Value);
        var invalidTokens = new List<string>();
        var successCount = 0;
        var failureCount = 0;

        for (var i = 0; i < list.Count; i += MulticastBatchSize)
        {
            var batch = list.GetRange(i, Math.Min(MulticastBatchSize, list.Count - i));
            var message = new MulticastMessage
            {
                Tokens = batch,
                Notification = notification,
                Data = data,
                Android = new AndroidConfig
                {
                    Priority = Priority.High,
                    Notification = new AndroidNotification
                    {
                        ChannelId = "default_channel",
                    },
                },
                Apns = new ApnsConfig
                {
                    Aps = new Aps { Sound = "default" },
                },
            };

            try
            {
                var response = await _messaging.SendEachForMulticastAsync(message, ct);
                successCount += response.SuccessCount;
                failureCount += response.FailureCount;
                for (var j = 0; j < response.Responses.Count; j++)
                {
                    var r = response.Responses[j];
                    if (r.IsSuccess) continue;
                    var code = r.Exception?.MessagingErrorCode;
                    if (code == MessagingErrorCode.Unregistered || code == MessagingErrorCode.InvalidArgument)
                    {
                        invalidTokens.Add(batch[j]);
                    }
                    else
                    {
                        _logger.LogWarning(r.Exception, "FCM send failed for token (code {Code})", code);
                    }
                }
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "FCM multicast send threw");
            }
        }

        _logger.LogInformation(
            "FCM send '{Title}': {Success} succeeded, {Failure} failed (of {Total} tokens).",
            payload.Title, successCount, failureCount, list.Count);

        if (invalidTokens.Count > 0)
        {
            try
            {
                await _tokens.DeleteManyAsync(invalidTokens, ct);
                await _unitOfWork.SaveChangesAsync(ct);
                _logger.LogInformation("Purged {Count} invalid FCM tokens", invalidTokens.Count);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Failed to purge invalid FCM tokens");
            }
        }
    }

    private static FirebaseMessaging? TryGetMessaging(FcmSettings settings, ILogger logger)
    {
        lock (_initLock)
        {
            if (_app is not null) return FirebaseMessaging.GetMessaging(_app);

            GoogleCredential? credential = null;
            try
            {
                if (!string.IsNullOrWhiteSpace(settings.CredentialsJson))
                {
                    var svc = CredentialFactory.FromJson<ServiceAccountCredential>(settings.CredentialsJson);
                    credential = GoogleCredential.FromServiceAccountCredential(svc);
                }
                else if (!string.IsNullOrWhiteSpace(settings.CredentialsFilePath) && File.Exists(settings.CredentialsFilePath))
                {
                    var svc = CredentialFactory.FromFile<ServiceAccountCredential>(settings.CredentialsFilePath);
                    credential = GoogleCredential.FromServiceAccountCredential(svc);
                }
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Failed to load FCM credentials");
                return null;
            }

            if (credential is null)
            {
                logger.LogWarning("FCM credentials not configured (Fcm:CredentialsJson or Fcm:CredentialsFilePath). Push notifications disabled.");
                return null;
            }

            _app = FirebaseApp.Create(new AppOptions { Credential = credential });
            logger.LogInformation("FCM initialized successfully.");
            return FirebaseMessaging.GetMessaging(_app);
        }
    }
}
