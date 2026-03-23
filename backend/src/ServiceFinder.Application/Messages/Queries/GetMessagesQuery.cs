using MediatR;
using ServiceFinder.Application.Messages.DTOs;

namespace ServiceFinder.Application.Messages.Queries;

public sealed record GetMessagesQuery(
    string ConversationId,
    int Page = 1,
    int PageSize = 50) : IRequest<List<MessageDto>>;
