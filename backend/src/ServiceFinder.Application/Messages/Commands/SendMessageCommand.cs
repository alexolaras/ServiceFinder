using MediatR;
using ServiceFinder.Application.Messages.DTOs;

namespace ServiceFinder.Application.Messages.Commands;

public sealed record SendMessageCommand(
    string ConversationId,
    string Text) : IRequest<MessageDto>;
