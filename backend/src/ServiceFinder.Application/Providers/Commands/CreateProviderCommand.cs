using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Providers.Commands;

public sealed record CreateProviderCommand(
    string Name,
    Guid CategoryId,
    double Latitude,
    double Longitude,
    string? Description = null,
    string? Phone = null,
    string? Bio = null,
    string? Specialty = null) : IRequest<CreateProviderResponseDto>;
