using MediatR;
using ServiceFinder.Application.Messages.DTOs;

namespace ServiceFinder.Application.Messages.Queries;

public sealed record GetConversationsQuery : IRequest<List<ConversationDto>>;
