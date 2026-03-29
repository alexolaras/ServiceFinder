using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Messages.Commands;

public sealed record MarkConversationAsReadCommand(string ConversationId) : IRequest;

public sealed class MarkConversationAsReadCommandHandler : IRequestHandler<MarkConversationAsReadCommand>
{
    private readonly IConversationRepository _conversationRepo;
    private readonly IMessageRepository _messageRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public MarkConversationAsReadCommandHandler(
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

    public async Task Handle(MarkConversationAsReadCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var conversationId = Guid.Parse(request.ConversationId);
        var conversation = await _conversationRepo.GetByIdAsync(conversationId, ct)
            ?? throw new NotFoundException("Conversation", request.ConversationId);

        if (conversation.UserId != userId && conversation.Provider.UserId != userId)
            throw new DomainException("You are not a participant of this conversation.");

        await _messageRepo.MarkConversationAsReadAsync(conversationId, userId, ct);
        await _unitOfWork.SaveChangesAsync(ct);
    }
}
