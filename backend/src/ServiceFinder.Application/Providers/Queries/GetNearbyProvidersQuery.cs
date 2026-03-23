using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Providers.Queries;

public sealed record GetNearbyProvidersQuery(
    double Latitude,
    double Longitude,
    double RadiusKm,
    string? CategoryId = null) : IRequest<List<ProviderSummaryDto>>;
