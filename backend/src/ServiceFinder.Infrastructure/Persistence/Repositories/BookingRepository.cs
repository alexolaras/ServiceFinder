using Microsoft.EntityFrameworkCore;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Enums;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Infrastructure.Persistence.Repositories;

public class BookingRepository : IBookingRepository
{
    private readonly AppDbContext _db;

    public BookingRepository(AppDbContext db) => _db = db;

    public async Task<Booking?> GetByIdAsync(Guid id, CancellationToken ct = default)
        => await _db.Bookings
            .Include(b => b.Provider).ThenInclude(p => p.Category)
            .FirstOrDefaultAsync(b => b.Id == id, ct);

    public async Task<List<Booking>> GetByUserIdAsync(Guid userId, CancellationToken ct = default)
        => await _db.Bookings
            .Include(b => b.Provider).ThenInclude(p => p.Category)
            .Where(b => b.UserId == userId)
            .OrderByDescending(b => b.ScheduledAt)
            .ToListAsync(ct);

    public async Task<List<Booking>> GetByProviderIdAsync(Guid providerId, CancellationToken ct = default)
        => await _db.Bookings
            .Include(b => b.Provider).ThenInclude(p => p.Category)
            .Include(b => b.User)
            .Where(b => b.ProviderId == providerId)
            .OrderByDescending(b => b.ScheduledAt)
            .ToListAsync(ct);

    public async Task<bool> HasConflictAsync(
        Guid providerId, DateTime scheduledAt, TimeSpan duration, CancellationToken ct = default)
    {
        var windowStart = scheduledAt;
        var windowEnd = scheduledAt.Add(duration);
        var durationMinutes = (int)duration.TotalMinutes;

        return await _db.Bookings.AnyAsync(b =>
            b.ProviderId == providerId &&
            b.Status != BookingStatus.Cancelled &&
            b.ScheduledAt < windowEnd &&
            b.ScheduledAt.AddMinutes(durationMinutes) > windowStart, ct);
    }

    public Task<bool> HasOtherInProgressAsync(
        Guid providerId, Guid excludeBookingId, CancellationToken ct = default)
        => _db.Bookings.AnyAsync(b =>
            b.ProviderId == providerId &&
            b.Id != excludeBookingId &&
            b.Status == BookingStatus.InProgress, ct);

    public async Task<List<DateTime>> GetBookedSlotsAsync(
        Guid providerId, DateTime dateUtc, CancellationToken ct = default)
    {
        var dayStart = dateUtc.Date;
        var dayEnd = dayStart.AddDays(1);

        return await _db.Bookings
            .Where(b => b.ProviderId == providerId &&
                        b.Status != BookingStatus.Cancelled &&
                        b.ScheduledAt >= dayStart &&
                        b.ScheduledAt < dayEnd)
            .Select(b => b.ScheduledAt)
            .ToListAsync(ct);
    }

    public async Task AddAsync(Booking booking, CancellationToken ct = default)
        => await _db.Bookings.AddAsync(booking, ct);

    public Task UpdateAsync(Booking booking, CancellationToken ct = default)
    {
        _db.Bookings.Update(booking);
        return Task.CompletedTask;
    }
}
