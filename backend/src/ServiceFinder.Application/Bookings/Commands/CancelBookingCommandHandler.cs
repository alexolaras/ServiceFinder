using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed class CancelBookingCommandHandler : IRequestHandler<CancelBookingCommand, Unit>
{
    private readonly IBookingRepository _repo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public CancelBookingCommandHandler(
        IBookingRepository repo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _repo = repo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<Unit> Handle(CancelBookingCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var booking = await _repo.GetByIdAsync(Guid.Parse(request.BookingId), ct)
            ?? throw new NotFoundException("Booking", request.BookingId);

        booking.CancelByCustomer(userId);
        await _repo.UpdateAsync(booking, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Unit.Value;
    }
}
