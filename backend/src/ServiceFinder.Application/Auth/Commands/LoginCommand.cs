using MediatR;
using ServiceFinder.Application.Auth.DTOs;

namespace ServiceFinder.Application.Auth.Commands;

public sealed record LoginCommand(
    string Email,
    string Password) : IRequest<AuthResponseDto>;
