using MediatR;
using ServiceFinder.Application.Auth.DTOs;

namespace ServiceFinder.Application.Auth.Commands;

public sealed record RefreshTokenCommand(
    string AccessToken,
    string RefreshToken) : IRequest<TokenDto>;
