using MediatR;
using ServiceFinder.Application.Bookings.DTOs;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed record CreateBookingCommand(
    string ProviderId,
    DateTime ScheduledAt,
    string? Notes = null,
    string? ServiceType = null,
    string? Address = null,
    double? Price = null,
    string? TimeSlot = null,
    double? Latitude = null,
    double? Longitude = null) : IRequest<BookingDto>;
