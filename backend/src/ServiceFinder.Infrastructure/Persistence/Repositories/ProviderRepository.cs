using Microsoft.EntityFrameworkCore;
using NetTopologySuite.Geometries;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class ProviderRepository : IProviderRepository
{
    private readonly AppDbContext _db;

    public ProviderRepository(AppDbContext db) => _db = db;

    public async Task<ServiceProvider?> GetByIdAsync(Guid id, CancellationToken ct = default)
        => await FullQuery().FirstOrDefaultAsync(p => p.Id == id, ct);

    public async Task<ServiceProvider?> GetByUserIdAsync(Guid userId, CancellationToken ct = default)
        => await FullQuery().FirstOrDefaultAsync(p => p.UserId == userId, ct);

    public async Task<List<ServiceProvider>> GetFilteredAsync(
        Guid? categoryId = null,
        double? maxDistanceKm = null,
        Point? fromPoint = null,
        double? minRating = null,
        bool? availableOnly = null,
        string? searchQuery = null,
        int page = 1,
        int pageSize = 20,
        CancellationToken ct = default)
    {
        var query = FullQuery();

        if (categoryId.HasValue)
            query = query.Where(p => p.CategoryId == categoryId.Value);

        if (availableOnly == true)
            query = query.Where(p => p.IsAvailable);

        if (!string.IsNullOrWhiteSpace(searchQuery))
            query = query.Where(p =>
                EF.Functions.ILike(p.Name, $"%{searchQuery}%") ||
                (p.Description != null && EF.Functions.ILike(p.Description, $"%{searchQuery}%")) ||
                (p.Specialty != null && EF.Functions.ILike(p.Specialty, $"%{searchQuery}%")));

        if (fromPoint is not null && maxDistanceKm.HasValue)
        {
            var radiusMeters = maxDistanceKm.Value * 1000;
            query = query.Where(p => p.Location.Coordinates.IsWithinDistance(fromPoint, radiusMeters));
        }

        // Pagination
        query = query.Skip((page - 1) * pageSize).Take(pageSize);

        var results = await query.ToListAsync(ct);

        // Post-filter by rating (computed from Reviews collection)
        if (minRating.HasValue)
            results = results.Where(p => p.CalculateAverageRating() >= minRating.Value).ToList();

        return results;
    }

    public async Task<List<ServiceProvider>> GetNearbyAsync(
        Point fromPoint,
        double radiusKm,
        Guid? categoryId = null,
        CancellationToken ct = default)
    {
        var radiusMeters = radiusKm * 1000;

        var query = FullQuery()
            .Where(p => p.Location.Coordinates.IsWithinDistance(fromPoint, radiusMeters));

        if (categoryId.HasValue)
            query = query.Where(p => p.CategoryId == categoryId.Value);

        return await query.ToListAsync(ct);
    }

    public async Task AddAsync(ServiceProvider provider, CancellationToken ct = default)
        => await _db.ServiceProviders.AddAsync(provider, ct);

    public Task UpdateAsync(ServiceProvider provider, CancellationToken ct = default)
    {
        _db.ServiceProviders.Update(provider);
        return Task.CompletedTask;
    }

    private IQueryable<ServiceProvider> FullQuery()
        => _db.ServiceProviders
            .Include(p => p.Category)
            .Include(p => p.Services)
            .Include(p => p.Reviews).ThenInclude(r => r.User)
            .Include(p => p.Availabilities)
            .AsSplitQuery();
}
