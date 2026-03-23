using MediatR;

namespace ServiceFinder.Application.Bookings.Queries;

public sealed record GetBookedSlotsQuery(string ProviderId, DateTime Date) : IRequest<List<string>>;
