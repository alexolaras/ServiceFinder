using MediatR;
using ServiceFinder.Application.Providers.DTOs;

namespace ServiceFinder.Application.Reviews.Queries;

public sealed record GetProviderReviewsQuery(string ProviderId) : IRequest<List<ReviewDto>>;
