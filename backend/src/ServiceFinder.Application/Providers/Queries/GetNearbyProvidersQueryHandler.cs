using MediatR;
using NetTopologySuite.Geometries;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Providers.Queries;

public sealed class GetNearbyProvidersQueryHandler
    : IRequestHandler<GetNearbyProvidersQuery, List<ProviderSummaryDto>>
{
    private readonly IProviderRepository _repo;

    public GetNearbyProvidersQueryHandler(IProviderRepository repo) => _repo = repo;

    public async Task<List<ProviderSummaryDto>> Handle(GetNearbyProvidersQuery request, CancellationToken ct)
    {
        var fromPoint = new Point(request.Longitude, request.Latitude) { SRID = 4326 };
        Guid? categoryId = request.CategoryId is not null ? Guid.Parse(request.CategoryId) : null;

        var providers = await _repo.GetNearbyAsync(fromPoint, request.RadiusKm, categoryId, ct);

        return providers
            .Select(p => GetProvidersQueryHandler.MapToDto(p, fromPoint))
            .OrderBy(p => p.DistanceKm)
            .ToList();
    }
}
