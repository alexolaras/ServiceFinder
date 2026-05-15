using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed class ConfirmBookingCommandHandler : IRequestHandler<ConfirmBookingCommand, Unit>
{
    private readonly IBookingRepository _bookingRepo;
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;
    private readonly IBookingReminderScheduler _reminders;

    public ConfirmBookingCommandHandler(
        IBookingRepository bookingRepo,
        IProviderRepository providerRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork,
        IBookingReminderScheduler reminders)
    {
        _bookingRepo = bookingRepo;
        _providerRepo = providerRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
        _reminders = reminders;
    }

    public async Task<Unit> Handle(ConfirmBookingCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var provider = await _providerRepo.GetByUserIdAsync(userId, ct)
            ?? throw new NotFoundException("Provider", userId.ToString());

        var booking = await _bookingRepo.GetByIdAsync(Guid.Parse(request.BookingId), ct)
            ?? throw new NotFoundException("Booking", request.BookingId);

        if (booking.ProviderId != provider.Id)
            throw new DomainException("Booking does not belong to this provider.");

        booking.Confirm();
        var jobIds = _reminders.ScheduleReminders(booking.Id, booking.ScheduledAt);
        booking.SetReminderJobIds(jobIds);
        await _bookingRepo.UpdateAsync(booking, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Unit.Value;
    }
}
