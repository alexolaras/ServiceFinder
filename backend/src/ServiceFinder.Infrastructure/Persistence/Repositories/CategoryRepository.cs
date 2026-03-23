using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class CategoryRepository : ICategoryRepository
{
    private readonly AppDbContext _db;

    public CategoryRepository(AppDbContext db) => _db = db;

    public async Task<List<ServiceCategory>> GetAllAsync(CancellationToken ct = default)
        => await _db.ServiceCategories
            .Include(c => c.Providers)
            .OrderBy(c => c.Name)
            .ToListAsync(ct);

    public async Task<ServiceCategory?> GetByIdAsync(Guid id, CancellationToken ct = default)
        => await _db.ServiceCategories.FindAsync([id], ct);
}
