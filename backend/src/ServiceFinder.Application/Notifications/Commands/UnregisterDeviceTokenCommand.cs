using MediatR;

namespace ServiceFinder.Application.Notifications.Commands;

public sealed record UnregisterDeviceTokenCommand(string Token) : IRequest<Unit>;
