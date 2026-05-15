using MediatR;
using ServiceFinder.Domain.Enums;

namespace ServiceFinder.Application.Notifications.Commands;

public sealed record RegisterDeviceTokenCommand(string Token, DevicePlatform Platform) : IRequest<Unit>;
