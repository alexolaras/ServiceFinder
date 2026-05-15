using MediatR;
using Microsoft.Extensions.Logging;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.EventHandlers;

public sealed class ReviewCreatedPushHandler : INotificationHandler<ReviewCreatedEvent>
{
    private readonly IProviderRepository _providerRepo;
    private readonly IUserRepository _userRepo;
    private readonly IPushNotificationService _push;
    private readonly ILogger<ReviewCreatedPushHandler> _logger;

    public ReviewCreatedPushHandler(
        IProviderRepository providerRepo,
        IUserRepository userRepo,
        IPushNotificationService push,
        ILogger<ReviewCreatedPushHandler> logger)
    {
        _providerRepo = providerRepo;
        _userRepo = userRepo;
        _push = push;
        _logger = logger;
    }

    public async Task Handle(ReviewCreatedEvent notification, CancellationToken ct)
    {
        try
        {
            var provider = await _providerRepo.GetByIdAsync(notification.ProviderId, ct);
            if (provider is null) return;

            var customer = await _userRepo.GetByIdAsync(notification.UserId, ct);
            var customerName = customer?.Name ?? "A customer";

            var payload = new PushPayload(
                "New review",
                $"{customerName} left you a {notification.Rating:0.#}★ review.",
                new Dictionary<string, string>
                {
                    ["type"] = "review_created",
                    ["review_id"] = notification.ReviewId.ToString(),
                    ["provider_id"] = notification.ProviderId.ToString(),
                });

            await _push.SendToUserAsync(provider.UserId, payload, ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to send review_created push for {ReviewId}", notification.ReviewId);
        }
    }
}
