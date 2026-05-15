using System.Collections.Concurrent;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace ServiceFinder.API.Hubs;

[Authorize]
public class ChatHub : Hub
{
    private static readonly ConcurrentDictionary<string, HashSet<string>> _userConnections = new();
    // connectionId -> set of conversationIds currently focused on that connection
    private static readonly ConcurrentDictionary<string, HashSet<string>> _connectionFocus = new();

    public async Task JoinConversation(string conversationId)
    {
        await Groups.AddToGroupAsync(Context.ConnectionId, $"conversation_{conversationId}");
        _connectionFocus.AddOrUpdate(
            Context.ConnectionId,
            _ => new HashSet<string> { conversationId },
            (_, set) => { lock (set) { set.Add(conversationId); } return set; });
    }

    public async Task LeaveConversation(string conversationId)
    {
        await Groups.RemoveFromGroupAsync(Context.ConnectionId, $"conversation_{conversationId}");
        if (_connectionFocus.TryGetValue(Context.ConnectionId, out var set))
        {
            lock (set) { set.Remove(conversationId); }
        }
    }

    public async Task SendMessage(string conversationId, string senderId, string text, string messageId)
    {
        await Clients.OthersInGroup($"conversation_{conversationId}").SendAsync("ReceiveMessage", new
        {
            id = messageId,
            conversation_id = conversationId,
            sender_id = senderId,
            text,
            timestamp = DateTime.UtcNow,
            is_from_user = false,
        });
    }

    public override async Task OnConnectedAsync()
    {
        var userId = GetUserId();
        if (userId is not null)
        {
            _userConnections.AddOrUpdate(
                userId,
                _ => [Context.ConnectionId],
                (_, connections) => { connections.Add(Context.ConnectionId); return connections; });
        }
        await base.OnConnectedAsync();
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        var userId = GetUserId();
        if (userId is not null && _userConnections.TryGetValue(userId, out var connections))
        {
            connections.Remove(Context.ConnectionId);
            if (connections.Count == 0)
                _userConnections.TryRemove(userId, out _);
        }
        _connectionFocus.TryRemove(Context.ConnectionId, out _);
        await base.OnDisconnectedAsync(exception);
    }

    public static bool IsUserOnline(string userId) => _userConnections.ContainsKey(userId);

    public static IReadOnlyList<string> GetConnectionIds(string userId)
    {
        if (_userConnections.TryGetValue(userId, out var connections))
            return connections.ToList();
        return [];
    }

    public static bool IsUserViewingConversation(string userId, string conversationId)
    {
        if (!_userConnections.TryGetValue(userId, out var connections)) return false;
        foreach (var connId in connections.ToList())
        {
            if (_connectionFocus.TryGetValue(connId, out var focused))
            {
                lock (focused)
                {
                    if (focused.Contains(conversationId)) return true;
                }
            }
        }
        return false;
    }

    private string? GetUserId()
    {
        var raw = Context.User?.FindFirstValue(ClaimTypes.NameIdentifier)
            ?? Context.User?.FindFirstValue(JwtRegisteredClaimNames.Sub);

        // Normalize to standard Guid format so lookups from MessageSentEventHandler
        // (which uses Guid.ToString()) always match the stored key.
        return raw is not null && Guid.TryParse(raw, out var guid)
            ? guid.ToString()
            : raw;
    }
}
