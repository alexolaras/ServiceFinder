using MediatR;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed record CancelBookingCommand(string BookingId) : IRequest<Unit>;
