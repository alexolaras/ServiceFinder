using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface IReviewRepository
{
    Task<List<Review>> GetByProviderIdAsync(Guid providerId, CancellationToken ct = default);
    Task AddAsync(Review review, CancellationToken ct = default);
    Task<bool> HasUserReviewedProviderAsync(Guid userId, Guid providerId, CancellationToken ct = default);
}
