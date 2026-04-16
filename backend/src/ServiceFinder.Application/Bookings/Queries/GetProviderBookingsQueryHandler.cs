using MediatR;
using ServiceFinder.Application.Bookings.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Bookings.Queries;

public sealed class GetProviderBookingsQueryHandler(
    IBookingRepository bookingRepo,
    IProviderRepository providerRepo,
    ICurrentUserService currentUser)
    : IRequestHandler<GetProviderBookingsQuery, List<BookingDto>>
{
    public async Task<List<BookingDto>> Handle(GetProviderBookingsQuery request, CancellationToken ct)
    {
        var userId = currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var provider = await providerRepo.GetByUserIdAsync(userId, ct)
            ?? throw new NotFoundException("Provider", userId.ToString());

        var bookings = await bookingRepo.GetByProviderIdAsync(provider.Id, ct);

        return bookings.Select(b => BookingDto.FromEntity(b)).ToList();
    }
}
