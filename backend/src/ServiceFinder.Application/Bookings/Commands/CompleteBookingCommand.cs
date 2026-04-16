using MediatR;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed record CompleteBookingCommand(string BookingId) : IRequest<Unit>;
