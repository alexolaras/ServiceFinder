using MediatR;
using NetTopologySuite.Geometries;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Providers.Queries;

public sealed class GetProvidersQueryHandler
    : IRequestHandler<GetProvidersQuery, List<ProviderSummaryDto>>
{
    private readonly IProviderRepository _repo;

    public GetProvidersQueryHandler(IProviderRepository repo) => _repo = repo;

    public async Task<List<ProviderSummaryDto>> Handle(GetProvidersQuery request, CancellationToken ct)
    {
        Point? fromPoint = null;
        if (request.UserLatitude.HasValue && request.UserLongitude.HasValue)
        {
            fromPoint = new Point(request.UserLongitude.Value, request.UserLatitude.Value) { SRID = 4326 };
        }

        Guid? categoryId = request.CategoryId is not null ? Guid.Parse(request.CategoryId) : null;

        var providers = await _repo.GetFilteredAsync(
            categoryId: categoryId,
            maxDistanceKm: request.MaxDistanceKm,
            fromPoint: fromPoint,
            minRating: request.MinRating,
            availableOnly: request.AvailableOnly,
            searchQuery: request.SearchQuery,
            page: request.Page,
            pageSize: request.PageSize,
            ct: ct);

        return providers.Select(p => MapToDto(p, fromPoint)).ToList();
    }

    internal static ProviderSummaryDto MapToDto(Domain.Entities.ServiceProvider p, Point? fromPoint)
    {
        double? distanceKm = null;
        if (fromPoint is not null)
        {
            distanceKm = Math.Round(HaversineKm(fromPoint.Y, fromPoint.X, p.Location.Latitude, p.Location.Longitude), 1);
        }

        return new ProviderSummaryDto
        {
            Id = p.Id.ToString(),
            Name = p.Name,
            CategoryId = p.CategoryId.ToString(),
            Description = p.Description,
            AvatarUrl = p.AvatarUrl,
            Phone = p.Phone,
            Latitude = p.Location.Latitude,
            Longitude = p.Location.Longitude,
            Rating = p.CalculateAverageRating(),
            ReviewCount = p.Reviews.Count,
            IsAvailable = p.IsAvailable,
            DistanceKm = distanceKm,
            CoverImageUrl = p.CoverImageUrl,
            Bio = p.Bio,
            Verified = p.Verified,
            Specialty = p.Specialty,
            PriceMin = p.Services.Any() ? (double?)p.Services.Min(s => s.BasePrice) : null,
            PriceMax = p.Services.Any() ? (double?)p.Services.Max(s => s.BasePrice) : null,
            Services = p.Services.Select(s => new ProviderServiceDto
            {
                Id = s.Id.ToString(),
                Name = s.Name,
                BasePrice = s.BasePrice,
            }).ToList(),
            Reviews = p.Reviews.Select(r => new ReviewDto
            {
                Id = r.Id.ToString(),
                UserName = r.User?.Name ?? "Anonymous",
                UserAvatar = r.User?.AvatarUrl,
                Rating = r.Rating,
                Date = r.CreatedAt,
                Comment = r.Comment,
            }).ToList(),
            Availability = p.Availabilities
                .GroupBy(a => a.DayOfWeek)
                .ToDictionary(g => g.Key, g => g.Select(a => a.TimeSlot).ToList()),
        };
    }

    private const double EarthRadiusKm = 6371.0088;

    private static double HaversineKm(double lat1, double lon1, double lat2, double lon2)
    {
        var dLat = DegreesToRadians(lat2 - lat1);
        var dLon = DegreesToRadians(lon2 - lon1);
        var a = Math.Sin(dLat / 2) * Math.Sin(dLat / 2)
              + Math.Cos(DegreesToRadians(lat1)) * Math.Cos(DegreesToRadians(lat2))
              * Math.Sin(dLon / 2) * Math.Sin(dLon / 2);
        var c = 2 * Math.Atan2(Math.Sqrt(a), Math.Sqrt(1 - a));
        return EarthRadiusKm * c;
    }

    private static double DegreesToRadians(double degrees) => degrees * Math.PI / 180.0;
}
