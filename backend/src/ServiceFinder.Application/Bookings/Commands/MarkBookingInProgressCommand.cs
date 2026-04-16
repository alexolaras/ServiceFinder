using MediatR;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed record MarkBookingInProgressCommand(string BookingId) : IRequest<Unit>;
