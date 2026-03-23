using System.Text.Json;
using MediatR;
using ServiceFinder.Application.Bookings.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Bookings.Queries;

public sealed class GetUserBookingsQueryHandler(IBookingRepository repo, ICurrentUserService currentUser)
    : IRequestHandler<GetUserBookingsQuery, List<BookingDto>>
{
    public async Task<List<BookingDto>> Handle(GetUserBookingsQuery request, CancellationToken ct)
    {
        var userId = currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var bookings = await repo.GetByUserIdAsync(userId, ct);

        return bookings.Select(b => new BookingDto
        {
            Id = b.Id.ToString(),
            UserId = b.UserId.ToString(),
            ProviderId = b.ProviderId.ToString(),
            ProviderName = b.Provider?.Name ?? "",
            CategoryName = b.Provider?.Category?.Name ?? "",
            ScheduledAt = b.ScheduledAt,
            Status = JsonNamingPolicy.CamelCase.ConvertName(b.Status.ToString()),
            Notes = b.Notes,
            CreatedAt = b.CreatedAt,
            ProviderAvatarUrl = b.Provider?.AvatarUrl,
            ServiceType = b.ServiceType,
            Address = b.Address,
            Price = b.Price,
            TimeSlot = b.TimeSlot,
        }).ToList();
    }
}
