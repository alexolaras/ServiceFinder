using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Messages.DTOs;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Messages.Commands;

public sealed class SendMessageCommandHandler : IRequestHandler<SendMessageCommand, MessageDto>
{
    private readonly IConversationRepository _conversationRepo;
    private readonly IMessageRepository _messageRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public SendMessageCommandHandler(
        IConversationRepository conversationRepo,
        IMessageRepository messageRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _conversationRepo = conversationRepo;
        _messageRepo = messageRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<MessageDto> Handle(SendMessageCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var conversationId = Guid.Parse(request.ConversationId);
        var conversation = await _conversationRepo.GetByIdAsync(conversationId, ct)
            ?? throw new NotFoundException("Conversation", request.ConversationId);

        if (conversation.UserId != userId && conversation.Provider.UserId != userId)
            throw new DomainException("You are not a participant of this conversation.");

        var message = Message.Create(conversationId, userId, request.Text);

        await _messageRepo.AddAsync(message, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new MessageDto
        {
            Id = message.Id.ToString(),
            ConversationId = message.ConversationId.ToString(),
            SenderId = message.SenderId.ToString(),
            Text = message.Text,
            Timestamp = message.CreatedAt,
            IsFromUser = message.SenderId == userId,
        };
    }
}
