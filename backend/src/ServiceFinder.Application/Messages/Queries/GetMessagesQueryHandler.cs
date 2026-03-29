using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Messages.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Messages.Queries;

public sealed class GetMessagesQueryHandler
    : IRequestHandler<GetMessagesQuery, List<MessageDto>>
{
    private readonly IMessageRepository _messageRepo;
    private readonly IConversationRepository _conversationRepo;
    private readonly ICurrentUserService _currentUser;

    public GetMessagesQueryHandler(
        IMessageRepository messageRepo,
        IConversationRepository conversationRepo,
        ICurrentUserService currentUser)
    {
        _messageRepo = messageRepo;
        _conversationRepo = conversationRepo;
        _currentUser = currentUser;
    }

    public async Task<List<MessageDto>> Handle(GetMessagesQuery request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var conversationId = Guid.Parse(request.ConversationId);
        var conversation = await _conversationRepo.GetByIdAsync(conversationId, ct)
            ?? throw new NotFoundException("Conversation", request.ConversationId);

        // Verify the user is a participant (customer or provider)
        if (conversation.UserId != userId && conversation.Provider.UserId != userId)
            throw new DomainException("You are not a participant of this conversation.");

        var messages = await _messageRepo.GetByConversationIdAsync(
            conversationId, request.Page, request.PageSize, ct);

        return messages.Select(m => new MessageDto
        {
            Id = m.Id.ToString(),
            ConversationId = m.ConversationId.ToString(),
            SenderId = m.SenderId.ToString(),
            Text = m.Text,
            Timestamp = m.CreatedAt,
            IsFromUser = m.SenderId == userId,
        }).ToList();
    }
}
