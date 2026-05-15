using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class DeviceTokenRepository : IDeviceTokenRepository
{
    private readonly AppDbContext _db;

    public DeviceTokenRepository(AppDbContext db) => _db = db;

    public Task<DeviceToken?> GetByTokenAsync(string token, CancellationToken ct = default)
        => _db.DeviceTokens.FirstOrDefaultAsync(t => t.Token == token, ct);

    public Task<List<DeviceToken>> GetByUserIdAsync(Guid userId, CancellationToken ct = default)
        => _db.DeviceTokens.Where(t => t.UserId == userId).ToListAsync(ct);

    public Task<List<DeviceToken>> GetByUserIdsAsync(IEnumerable<Guid> userIds, CancellationToken ct = default)
    {
        var ids = userIds.ToList();
        return _db.DeviceTokens.Where(t => ids.Contains(t.UserId)).ToListAsync(ct);
    }

    public async Task AddAsync(DeviceToken token, CancellationToken ct = default)
        => await _db.DeviceTokens.AddAsync(token, ct);

    public async Task DeleteByTokenAsync(string token, CancellationToken ct = default)
    {
        var existing = await _db.DeviceTokens.FirstOrDefaultAsync(t => t.Token == token, ct);
        if (existing is not null) _db.DeviceTokens.Remove(existing);
    }

    public async Task DeleteManyAsync(IEnumerable<string> tokens, CancellationToken ct = default)
    {
        var list = tokens.ToList();
        if (list.Count == 0) return;
        var existing = await _db.DeviceTokens.Where(t => list.Contains(t.Token)).ToListAsync(ct);
        _db.DeviceTokens.RemoveRange(existing);
    }
}
