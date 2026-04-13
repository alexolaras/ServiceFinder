using ServiceFinder.Domain.Entities;
using NetTopologySuite.Geometries;

namespace ServiceFinder.Domain.Repositories;

public interface IProviderRepository
{
    Task<ServiceProvider?> GetByIdAsync(Guid id, CancellationToken ct = default);
    Task<ServiceProvider?> GetByUserIdAsync(Guid userId, CancellationToken ct = default);

    Task<List<ServiceProvider>> GetFilteredAsync(
        Guid? categoryId = null,
        double? maxDistanceKm = null,
        Point? fromPoint = null,
        double? minRating = null,
        bool? availableOnly = null,
        string? searchQuery = null,
        int page = 1,
        int pageSize = 20,
        CancellationToken ct = default);

    Task<List<ServiceProvider>> GetNearbyAsync(
        Point fromPoint,
        double radiusKm,
        Guid? categoryId = null,
        CancellationToken ct = default);

    Task AddAsync(ServiceProvider provider, CancellationToken ct = default);
    Task UpdateAsync(ServiceProvider provider, CancellationToken ct = default);

    Task<Guid?> GetIdByUserIdAsync(Guid userId, CancellationToken ct = default);

    Task ReplaceServicesAsync(
        Guid providerId,
        IEnumerable<(string Name, double BasePrice)> services,
        CancellationToken ct = default);

    Task ReplaceAvailabilityAsync(
        Guid providerId,
        IDictionary<string, List<string>> schedule,
        CancellationToken ct = default);
}
