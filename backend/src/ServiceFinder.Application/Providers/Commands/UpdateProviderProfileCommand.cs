using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Providers.Commands;

public sealed record UpdateProviderProfileCommand(
    string? Name = null,
    string? Description = null,
    string? Phone = null,
    string? Bio = null,
    string? Specialty = null) : IRequest<MyProviderDto>;
