using MediatR;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed record ProviderCancelBookingCommand(string BookingId) : IRequest<Unit>;
