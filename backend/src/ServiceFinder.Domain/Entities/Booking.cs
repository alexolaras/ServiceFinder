using ServiceFinder.Domain.Common;
using ServiceFinder.Domain.Enums;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Exceptions;

namespace ServiceFinder.Domain.Entities;

public class Booking : BaseEntity
{
    public Guid UserId { get; private set; }
    public Guid ProviderId { get; private set; }
    public DateTime ScheduledAt { get; private set; }
    public BookingStatus Status { get; private set; } = BookingStatus.Pending;
    public string? Notes { get; private set; }
    public string? ServiceType { get; private set; }
    public string? Address { get; private set; }
    public double? Price { get; private set; }
    public string? TimeSlot { get; private set; }
    public string? ReminderJobIds { get; private set; }

    // Navigation
    public User User { get; private set; } = null!;
    public ServiceProvider Provider { get; private set; } = null!;

    private Booking() { }

    public static Booking Create(
        Guid userId,
        Guid providerId,
        DateTime scheduledAt,
        string? notes = null,
        string? serviceType = null,
        string? address = null,
        double? price = null,
        string? timeSlot = null)
    {
        if (scheduledAt <= DateTime.UtcNow)
            throw new DomainException("Booking must be scheduled in the future.");

        var booking = new Booking
        {
            UserId = userId,
            ProviderId = providerId,
            ScheduledAt = scheduledAt,
            Notes = notes,
            ServiceType = serviceType,
            Address = address,
            Price = price,
            TimeSlot = timeSlot,
        };

        booking.AddDomainEvent(new BookingCreatedEvent(booking.Id, userId, providerId));
        return booking;
    }

    public void CancelByCustomer(Guid requestingUserId)
    {
        if (Status == BookingStatus.Cancelled)
            throw new DomainException("Booking is already cancelled.");

        if (Status == BookingStatus.Completed)
            throw new DomainException("Cannot cancel a completed booking.");

        if (UserId != requestingUserId)
            throw new DomainException("Only the booking owner can cancel.");

        Status = BookingStatus.Cancelled;
        UpdatedAt = DateTime.UtcNow;
        AddDomainEvent(new BookingCancelledByCustomerEvent(Id, UserId, ProviderId));
    }

    public void CancelByProvider(Guid providerId)
    {
        if (Status is BookingStatus.Cancelled or BookingStatus.Completed)
            throw new DomainException("Booking cannot be cancelled in its current state.");

        if (ProviderId != providerId)
            throw new DomainException("Only the booking's provider can cancel.");

        Status = BookingStatus.Cancelled;
        UpdatedAt = DateTime.UtcNow;
        AddDomainEvent(new BookingCancelledByProviderEvent(Id, UserId, ProviderId));
    }

    public void Confirm()
    {
        if (Status != BookingStatus.Pending)
            throw new DomainException("Only pending bookings can be confirmed.");
        Status = BookingStatus.Confirmed;
        UpdatedAt = DateTime.UtcNow;
        AddDomainEvent(new BookingConfirmedEvent(Id, UserId, ProviderId, ScheduledAt));
    }

    public void MarkInProgress()
    {
        if (Status != BookingStatus.Confirmed)
            throw new DomainException("Only confirmed bookings can be marked in progress.");
        Status = BookingStatus.InProgress;
        UpdatedAt = DateTime.UtcNow;
        AddDomainEvent(new BookingMarkedInProgressEvent(Id, UserId, ProviderId));
    }

    public void Complete()
    {
        if (Status != BookingStatus.InProgress)
            throw new DomainException("Only in-progress bookings can be completed.");
        Status = BookingStatus.Completed;
        UpdatedAt = DateTime.UtcNow;
        AddDomainEvent(new BookingCompletedEvent(Id, UserId, ProviderId));
    }

    public void SetReminderJobIds(IEnumerable<string> jobIds)
    {
        var ids = jobIds.Where(s => !string.IsNullOrWhiteSpace(s)).ToList();
        ReminderJobIds = ids.Count == 0 ? null : string.Join(",", ids);
        UpdatedAt = DateTime.UtcNow;
    }

    public IReadOnlyList<string> GetReminderJobIds()
        => string.IsNullOrWhiteSpace(ReminderJobIds)
            ? []
            : ReminderJobIds.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);

    public void ClearReminderJobIds()
    {
        ReminderJobIds = null;
        UpdatedAt = DateTime.UtcNow;
    }

    public bool ConflictsWith(DateTime otherScheduledAt, TimeSpan duration)
    {
        var thisEnd = ScheduledAt.Add(duration);
        var otherEnd = otherScheduledAt.Add(duration);
        return ScheduledAt < otherEnd && otherScheduledAt < thisEnd;
    }
}
