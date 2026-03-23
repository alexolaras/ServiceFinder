using MediatR;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Reviews.Queries;

public sealed class GetProviderReviewsQueryHandler
    : IRequestHandler<GetProviderReviewsQuery, List<ReviewDto>>
{
    private readonly IReviewRepository _repo;

    public GetProviderReviewsQueryHandler(IReviewRepository repo) => _repo = repo;

    public async Task<List<ReviewDto>> Handle(GetProviderReviewsQuery request, CancellationToken ct)
    {
        var reviews = await _repo.GetByProviderIdAsync(Guid.Parse(request.ProviderId), ct);

        return reviews.Select(r => new ReviewDto
        {
            Id = r.Id.ToString(),
            UserName = r.User?.Name ?? "Anonymous",
            UserAvatar = r.User?.AvatarUrl,
            Rating = r.Rating,
            Date = r.CreatedAt,
            Comment = r.Comment,
        }).ToList();
    }
}
