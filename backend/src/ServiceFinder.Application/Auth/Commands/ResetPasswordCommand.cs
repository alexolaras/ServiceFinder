using MediatR;

namespace ServiceFinder.Application.Auth.Commands;

public sealed record ResetPasswordCommand(string Token, string NewPassword) : IRequest;
