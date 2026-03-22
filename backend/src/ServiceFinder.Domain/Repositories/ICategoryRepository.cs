using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface ICategoryRepository
{
    Task<List<ServiceCategory>> GetAllAsync(CancellationToken ct = default);
    Task<ServiceCategory?> GetByIdAsync(Guid id, CancellationToken ct = default);
}
