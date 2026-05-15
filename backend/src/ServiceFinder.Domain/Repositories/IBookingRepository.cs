using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Domain.Repositories;

public interface IBookingRepository
{
    Task<Booking?> GetByIdAsync(Guid id, CancellationToken ct = default);
    Task<List<Booking>> GetByUserIdAsync(Guid userId, CancellationToken ct = default);
    Task<List<Booking>> GetByProviderIdAsync(Guid providerId, CancellationToken ct = default);
    Task<bool> HasConflictAsync(Guid providerId, DateTime scheduledAt, TimeSpan duration, CancellationToken ct = default);
    Task<bool> HasOtherInProgressAsync(Guid providerId, Guid excludeBookingId, CancellationToken ct = default);
    Task<List<DateTime>> GetBookedSlotsAsync(Guid providerId, DateTime dateUtc, CancellationToken ct = default);
    Task AddAsync(Booking booking, CancellationToken ct = default);
    Task UpdateAsync(Booking booking, CancellationToken ct = default);
}
