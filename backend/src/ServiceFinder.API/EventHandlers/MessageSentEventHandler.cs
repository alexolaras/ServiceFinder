using MediatR;
using Microsoft.AspNetCore.SignalR;
using ServiceFinder.API.Hubs;
using ServiceFinder.Domain.Events;

namespace ServiceFinder.API.EventHandlers;

public sealed class MessageSentEventHandler : INotificationHandler<MessageSentEvent>
{
    private readonly IHubContext<ChatHub> _hubContext;

    public MessageSentEventHandler(IHubContext<ChatHub> hubContext)
        => _hubContext = hubContext;

    public async Task Handle(MessageSentEvent notification, CancellationToken ct)
    {
        var groupName = $"conversation_{notification.ConversationId}";
        var senderConnections = ChatHub.GetConnectionIds(notification.SenderId.ToString());

        await _hubContext.Clients.GroupExcept(groupName, senderConnections).SendAsync("ReceiveMessage", new
        {
            id = notification.MessageId.ToString(),
            conversation_id = notification.ConversationId.ToString(),
            sender_id = notification.SenderId.ToString(),
            text = notification.Text,
            timestamp = notification.Timestamp,
            is_from_user = false,
        }, ct);
    }
}
