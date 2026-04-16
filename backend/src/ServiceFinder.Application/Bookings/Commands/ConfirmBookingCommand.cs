using MediatR;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed record ConfirmBookingCommand(string BookingId) : IRequest<Unit>;
