using MediatR;

namespace ServiceFinder.Application.Auth.Commands;

public sealed record ForgotPasswordCommand(string Email) : IRequest;
