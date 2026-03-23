using MediatR;
using ServiceFinder.Application.Messages.DTOs;

namespace ServiceFinder.Application.Messages.Commands;

public sealed record CreateConversationCommand(
    string ProviderId) : IRequest<ConversationDto>;
