using MediatR;
using ServiceFinder.Application.Auth.DTOs;

namespace ServiceFinder.Application.Auth.Commands;

public sealed record RegisterCommand(
    string Name,
    string Email,
    string Password) : IRequest<AuthResponseDto>;
