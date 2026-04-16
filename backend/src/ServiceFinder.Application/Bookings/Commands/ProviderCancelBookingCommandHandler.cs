using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed class ProviderCancelBookingCommandHandler : IRequestHandler<ProviderCancelBookingCommand, Unit>
{
    private readonly IBookingRepository _bookingRepo;
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public ProviderCancelBookingCommandHandler(
        IBookingRepository bookingRepo,
        IProviderRepository providerRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _bookingRepo = bookingRepo;
        _providerRepo = providerRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<Unit> Handle(ProviderCancelBookingCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var provider = await _providerRepo.GetByUserIdAsync(userId, ct)
            ?? throw new NotFoundException("Provider", userId.ToString());

        var booking = await _bookingRepo.GetByIdAsync(Guid.Parse(request.BookingId), ct)
            ?? throw new NotFoundException("Booking", request.BookingId);

        if (booking.ProviderId != provider.Id)
            throw new DomainException("Booking does not belong to this provider.");

        booking.CancelByProvider(provider.Id);
        await _bookingRepo.UpdateAsync(booking, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Unit.Value;
    }
}
