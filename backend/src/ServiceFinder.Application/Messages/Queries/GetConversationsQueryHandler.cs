using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Messages.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Messages.Queries;

public sealed class GetConversationsQueryHandler
    : IRequestHandler<GetConversationsQuery, List<ConversationDto>>
{
    private readonly IConversationRepository _conversationRepo;
    private readonly IMessageRepository _messageRepo;
    private readonly ICurrentUserService _currentUser;

    public GetConversationsQueryHandler(
        IConversationRepository conversationRepo,
        IMessageRepository messageRepo,
        ICurrentUserService currentUser)
    {
        _conversationRepo = conversationRepo;
        _messageRepo = messageRepo;
        _currentUser = currentUser;
    }

    public async Task<List<ConversationDto>> Handle(GetConversationsQuery request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var conversations = await _conversationRepo.GetByUserIdAsync(userId, ct);

        var result = new List<ConversationDto>();
        foreach (var conv in conversations)
        {
            var lastMessage = conv.Messages
                .OrderByDescending(m => m.CreatedAt)
                .FirstOrDefault();

            var unreadCount = await _messageRepo.GetUnreadCountAsync(conv.Id, userId, ct);

            var isProvider = conv.Provider?.UserId == userId;

            result.Add(new ConversationDto
            {
                Id = conv.Id.ToString(),
                ProviderId = conv.ProviderId.ToString(),
                ProviderName = conv.Provider?.Name ?? "",
                ProviderSpecialty = conv.Provider?.Specialty ?? "",
                ProviderAvatarUrl = conv.Provider?.AvatarUrl ?? "",
                LastMessage = lastMessage?.Text ?? "",
                LastMessageTime = lastMessage?.CreatedAt ?? conv.CreatedAt,
                UnreadCount = unreadCount,
                IsOnline = false, // Updated via SignalR presence tracking
                DisplayName = isProvider ? (conv.User?.Name ?? "") : (conv.Provider?.Name ?? ""),
                DisplayAvatarUrl = isProvider ? (conv.User?.AvatarUrl ?? "") : (conv.Provider?.AvatarUrl ?? ""),
            });
        }

        return result.OrderByDescending(c => c.LastMessageTime).ToList();
    }
}
