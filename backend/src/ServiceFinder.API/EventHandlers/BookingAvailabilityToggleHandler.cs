using MediatR;
using Microsoft.Extensions.Logging;
using ServiceFinder.Domain.Events;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.API.EventHandlers;

/// <summary>
/// Flips ServiceProvider.IsAvailable based on booking state transitions.
/// InProgress acquires the provider; Completed/Cancelled releases it (only when no other
/// InProgress booking remains, to handle the unlikely overlap case safely).
/// </summary>
public sealed class BookingAvailabilityToggleHandler :
    INotificationHandler<BookingMarkedInProgressEvent>,
    INotificationHandler<BookingCompletedEvent>,
    INotificationHandler<BookingCancelledByCustomerEvent>,
    INotificationHandler<BookingCancelledByProviderEvent>
{
    private readonly IProviderRepository _providerRepo;
    private readonly IBookingRepository _bookingRepo;
    private readonly IUnitOfWork _unitOfWork;
    private readonly ILogger<BookingAvailabilityToggleHandler> _logger;

    public BookingAvailabilityToggleHandler(
        IProviderRepository providerRepo,
        IBookingRepository bookingRepo,
        IUnitOfWork unitOfWork,
        ILogger<BookingAvailabilityToggleHandler> logger)
    {
        _providerRepo = providerRepo;
        _bookingRepo = bookingRepo;
        _unitOfWork = unitOfWork;
        _logger = logger;
    }

    public Task Handle(BookingMarkedInProgressEvent n, CancellationToken ct)
        => SetAvailabilityAsync(n.ProviderId, n.BookingId, available: false, ct);

    public Task Handle(BookingCompletedEvent n, CancellationToken ct)
        => ReleaseIfNoOtherActiveAsync(n.ProviderId, n.BookingId, ct);

    public Task Handle(BookingCancelledByCustomerEvent n, CancellationToken ct)
        => ReleaseIfNoOtherActiveAsync(n.ProviderId, n.BookingId, ct);

    public Task Handle(BookingCancelledByProviderEvent n, CancellationToken ct)
        => ReleaseIfNoOtherActiveAsync(n.ProviderId, n.BookingId, ct);

    private async Task ReleaseIfNoOtherActiveAsync(Guid providerId, Guid bookingId, CancellationToken ct)
    {
        var stillBusy = await _bookingRepo.HasOtherInProgressAsync(providerId, bookingId, ct);
        if (stillBusy) return;
        await SetAvailabilityAsync(providerId, bookingId, available: true, ct);
    }

    private async Task SetAvailabilityAsync(Guid providerId, Guid bookingId, bool available, CancellationToken ct)
    {
        try
        {
            var provider = await _providerRepo.GetByIdAsync(providerId, ct);
            if (provider is null) return;
            if (provider.IsAvailable == available) return;

            provider.SetAvailability(available);
            await _providerRepo.UpdateAsync(provider, ct);
            await _unitOfWork.SaveChangesAsync(ct);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex,
                "Failed to toggle availability for provider {ProviderId} (booking {BookingId})",
                providerId, bookingId);
        }
    }
}
