using MediatR;
using ServiceFinder.Application.Profile.DTOs;

namespace ServiceFinder.Application.Profile.Commands;

public sealed record UpdateProfileCommand(
    string? Name,
    string? Phone,
    string? Address) : IRequest<ProfileDto>;
