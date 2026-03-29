using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Messages.DTOs;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Messages.Commands;

public sealed class CreateConversationCommandHandler
    : IRequestHandler<CreateConversationCommand, ConversationDto>
{
    private readonly IConversationRepository _conversationRepo;
    private readonly IProviderRepository _providerRepo;
    private readonly IMessageRepository _messageRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public CreateConversationCommandHandler(
        IConversationRepository conversationRepo,
        IProviderRepository providerRepo,
        IMessageRepository messageRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _conversationRepo = conversationRepo;
        _providerRepo = providerRepo;
        _messageRepo = messageRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<ConversationDto> Handle(CreateConversationCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var providerId = Guid.Parse(request.ProviderId);
        var provider = await _providerRepo.GetByIdAsync(providerId, ct)
            ?? throw new NotFoundException("Provider", request.ProviderId);

        // Return existing conversation if one already exists
        var existing = await _conversationRepo.GetByParticipantsAsync(userId, providerId, ct);
        if (existing is not null)
        {
            var lastMessage = existing.Messages
                .OrderByDescending(m => m.CreatedAt)
                .FirstOrDefault();

            var unreadCount = await _messageRepo.GetUnreadCountAsync(existing.Id, userId, ct);

            return new ConversationDto
            {
                Id = existing.Id.ToString(),
                ProviderId = provider.Id.ToString(),
                ProviderName = provider.Name,
                ProviderSpecialty = provider.Specialty ?? "",
                ProviderAvatarUrl = provider.AvatarUrl ?? "",
                LastMessage = lastMessage?.Text ?? "",
                LastMessageTime = lastMessage?.CreatedAt ?? existing.CreatedAt,
                UnreadCount = unreadCount,
                IsOnline = false,
            };
        }

        var conversation = Conversation.Create(userId, providerId);
        await _conversationRepo.AddAsync(conversation, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new ConversationDto
        {
            Id = conversation.Id.ToString(),
            ProviderId = provider.Id.ToString(),
            ProviderName = provider.Name,
            ProviderSpecialty = provider.Specialty ?? "",
            ProviderAvatarUrl = provider.AvatarUrl ?? "",
            LastMessage = "",
            LastMessageTime = conversation.CreatedAt,
            UnreadCount = 0,
            IsOnline = false,
        };
    }
}
