using MediatR;
using Microsoft.Extensions.Logging;
using ServiceFinder.API.Hubs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.EventHandlers;

public sealed class MessageSentPushHandler : INotificationHandler<MessageSentEvent>
{
    private readonly IConversationRepository _conversationRepo;
    private readonly IUserRepository _userRepo;
    private readonly IProviderRepository _providerRepo;
    private readonly IPushNotificationService _push;
    private readonly ILogger<MessageSentPushHandler> _logger;

    public MessageSentPushHandler(
        IConversationRepository conversationRepo,
        IUserRepository userRepo,
        IProviderRepository providerRepo,
        IPushNotificationService push,
        ILogger<MessageSentPushHandler> logger)
    {
        _conversationRepo = conversationRepo;
        _userRepo = userRepo;
        _providerRepo = providerRepo;
        _push = push;
        _logger = logger;
    }

    public async Task Handle(MessageSentEvent notification, CancellationToken ct)
    {
        try
        {
            var conversation = await _conversationRepo.GetByIdAsync(notification.ConversationId, ct);
            if (conversation is null) return;

            var provider = await _providerRepo.GetByIdAsync(conversation.ProviderId, ct);
            if (provider is null) return;

            var recipientUserId = notification.SenderId == conversation.UserId
                ? provider.UserId
                : conversation.UserId;

            if (ChatHub.IsUserViewingConversation(recipientUserId.ToString(), notification.ConversationId.ToString()))
                return;

            var sender = await _userRepo.GetByIdAsync(notification.SenderId, ct);
            var title = sender?.Name ?? "New message";
            var body = notification.Text.Length > 140
                ? notification.Text[..140] + "…"
                : notification.Text;

            var payload = new PushPayload(title, body, new Dictionary<string, string>
            {
                ["type"] = "message",
                ["conversation_id"] = notification.ConversationId.ToString(),
                ["sender_id"] = notification.SenderId.ToString(),
                ["message_id"] = notification.MessageId.ToString(),
            });

            await _push.SendToUserAsync(recipientUserId, payload, ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to send message push for {MessageId}", notification.MessageId);
        }
    }
}
