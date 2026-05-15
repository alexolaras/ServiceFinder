namespace ServiceFinder.Application.Common.Interfaces;

public interface IBookingReminderScheduler
{
    IReadOnlyList<string> ScheduleReminders(Guid bookingId, DateTime scheduledAtUtc);
    void CancelReminders(IEnumerable<string> jobIds);
}
