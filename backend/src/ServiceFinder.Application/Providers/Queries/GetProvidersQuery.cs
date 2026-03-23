using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Providers.Queries;

public sealed record GetProvidersQuery(
    string? CategoryId,
    double? MaxDistanceKm,
    double? MinRating,
    bool? AvailableOnly,
    string? SearchQuery,
    int Page = 1,
    int PageSize = 20,
    double? UserLatitude = null,
    double? UserLongitude = null) : IRequest<List<ProviderSummaryDto>>;
