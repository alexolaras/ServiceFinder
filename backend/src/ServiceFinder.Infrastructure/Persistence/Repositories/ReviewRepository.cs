using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class ReviewRepository : IReviewRepository
{
    private readonly AppDbContext _db;

    public ReviewRepository(AppDbContext db) => _db = db;

    public async Task<List<Review>> GetByProviderIdAsync(Guid providerId, CancellationToken ct = default)
        => await _db.Reviews
            .Include(r => r.User)
            .Where(r => r.ProviderId == providerId)
            .OrderByDescending(r => r.CreatedAt)
            .ToListAsync(ct);

    public async Task AddAsync(Review review, CancellationToken ct = default)
        => await _db.Reviews.AddAsync(review, ct);

    public async Task<bool> HasUserReviewedProviderAsync(
        Guid userId, Guid providerId, CancellationToken ct = default)
        => await _db.Reviews.AnyAsync(
            r => r.UserId == userId && r.ProviderId == providerId, ct);
}
