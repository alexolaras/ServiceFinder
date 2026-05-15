using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface IDeviceTokenRepository
{
    Task<DeviceToken?> GetByTokenAsync(string token, CancellationToken ct = default);
    Task<List<DeviceToken>> GetByUserIdAsync(Guid userId, CancellationToken ct = default);
    Task<List<DeviceToken>> GetByUserIdsAsync(IEnumerable<Guid> userIds, CancellationToken ct = default);
    Task AddAsync(DeviceToken token, CancellationToken ct = default);
    Task DeleteByTokenAsync(string token, CancellationToken ct = default);
    Task DeleteManyAsync(IEnumerable<string> tokens, CancellationToken ct = default);
}
