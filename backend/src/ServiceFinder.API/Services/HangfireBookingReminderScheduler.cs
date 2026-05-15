using Hangfire;
using Microsoft.Extensions.Logging;
using ServiceFinder.Application.Common.Interfaces;

namespace ServiceFinder.API.Services;

public sealed class HangfireBookingReminderScheduler : IBookingReminderScheduler
{
    private readonly IBackgroundJobClient _jobs;
    private readonly ILogger<HangfireBookingReminderScheduler> _logger;

    public HangfireBookingReminderScheduler(IBackgroundJobClient jobs, ILogger<HangfireBookingReminderScheduler> logger)
    {
        _jobs = jobs;
        _logger = logger;
    }

    public IReadOnlyList<string> ScheduleReminders(Guid bookingId, DateTime scheduledAtUtc)
    {
        var now = DateTime.UtcNow;
        var jobIds = new List<string>();

        var at24h = scheduledAtUtc - TimeSpan.FromHours(24);
        if (at24h > now)
        {
            var jobId = _jobs.Schedule<BookingReminderJob>(
                job => job.SendReminderAsync(bookingId, "24h", CancellationToken.None),
                at24h);
            jobIds.Add(jobId);
        }

        var at1h = scheduledAtUtc - TimeSpan.FromHours(1);
        if (at1h > now)
        {
            var jobId = _jobs.Schedule<BookingReminderJob>(
                job => job.SendReminderAsync(bookingId, "1h", CancellationToken.None),
                at1h);
            jobIds.Add(jobId);
        }

        return jobIds;
    }

    public void CancelReminders(IEnumerable<string> jobIds)
    {
        foreach (var id in jobIds)
        {
            try { _jobs.Delete(id); }
            catch (Exception ex) { _logger.LogWarning(ex, "Failed to cancel reminder job {JobId}", id); }
        }
    }
}
