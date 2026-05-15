using Hangfire;
using Microsoft.Extensions.Logging;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Enums;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.Services;

public sealed class BookingReminderJob
{
    private readonly IBookingRepository _bookingRepo;
    private readonly IProviderRepository _providerRepo;
    private readonly IPushNotificationService _push;
    private readonly ILogger<BookingReminderJob> _logger;

    public BookingReminderJob(
        IBookingRepository bookingRepo,
        IProviderRepository providerRepo,
        IPushNotificationService push,
        ILogger<BookingReminderJob> logger)
    {
        _bookingRepo = bookingRepo;
        _providerRepo = providerRepo;
        _push = push;
        _logger = logger;
    }

    [AutomaticRetry(Attempts = 3)]
    public async Task SendReminderAsync(Guid bookingId, string window, CancellationToken ct)
    {
        var booking = await _bookingRepo.GetByIdAsync(bookingId, ct);
        if (booking is null) return;
        if (booking.Status != BookingStatus.Confirmed)
        {
            _logger.LogInformation("Skip reminder {Window} for {BookingId}: status={Status}", window, bookingId, booking.Status);
            return;
        }

        var provider = await _providerRepo.GetByIdAsync(booking.ProviderId, ct);
        var providerName = provider?.Name ?? "Your provider";
        var title = window switch
        {
            "24h" => "Booking tomorrow",
            "1h" => "Booking in 1 hour",
            _ => "Booking reminder",
        };
        var body = $"{providerName} — {booking.ScheduledAt:MMM d, HH:mm} UTC";

        var payload = new PushPayload(title, body, new Dictionary<string, string>
        {
            ["type"] = "booking_reminder",
            ["booking_id"] = bookingId.ToString(),
            ["window"] = window,
        });

        await _push.SendToUserAsync(booking.UserId, payload, ct);
    }
}
