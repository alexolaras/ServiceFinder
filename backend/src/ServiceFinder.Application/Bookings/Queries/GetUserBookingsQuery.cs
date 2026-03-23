using MediatR;
using ServiceFinder.Application.Bookings.DTOs;

namespace ServiceFinder.Application.Bookings.Queries;

public sealed record GetUserBookingsQuery : IRequest<List<BookingDto>>;
