using MediatR;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Bookings.Queries;

public sealed class GetBookedSlotsQueryHandler
    : IRequestHandler<GetBookedSlotsQuery, List<string>>
{
    private readonly IBookingRepository _bookingRepo;

    public GetBookedSlotsQueryHandler(IBookingRepository bookingRepo)
        => _bookingRepo = bookingRepo;

    public async Task<List<string>> Handle(GetBookedSlotsQuery request, CancellationToken ct)
    {
        var providerId = Guid.Parse(request.ProviderId);
        var dateUtc = DateTime.SpecifyKind(request.Date.Date, DateTimeKind.Utc);

        var slots = await _bookingRepo.GetBookedSlotsAsync(providerId, dateUtc, ct);

        return slots.Select(s => s.ToString("HH:mm")).ToList();
    }
}
