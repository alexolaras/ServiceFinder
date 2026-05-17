using MediatR;
using ServiceFinder.Application.Bookings.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed class CreateBookingCommandHandler
    : IRequestHandler<CreateBookingCommand, BookingDto>
{
    private readonly IBookingRepository _bookingRepo;
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public CreateBookingCommandHandler(
        IBookingRepository bookingRepo,
        IProviderRepository providerRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _bookingRepo = bookingRepo;
        _providerRepo = providerRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<BookingDto> Handle(CreateBookingCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var providerId = Guid.Parse(request.ProviderId);
        var provider = await _providerRepo.GetByIdAsync(providerId, ct)
            ?? throw new NotFoundException("Provider", request.ProviderId);

        if (provider.UserId == userId)
            throw new DomainException("You cannot book your own provider profile.");

        // Ensure the DateTime is treated as UTC for PostgreSQL compatibility
        var scheduledAtUtc = request.ScheduledAt.Kind == DateTimeKind.Unspecified
            ? DateTime.SpecifyKind(request.ScheduledAt, DateTimeKind.Utc)
            : request.ScheduledAt.ToUniversalTime();

        // Check for time conflicts (1-hour default booking duration)
        var hasConflict = await _bookingRepo.HasConflictAsync(
            providerId, scheduledAtUtc, TimeSpan.FromHours(1), ct);

        if (hasConflict)
            throw new BookingConflictException();

        var booking = Booking.Create(
            userId, providerId, scheduledAtUtc, request.Notes,
            request.ServiceType, request.Address, request.Price, request.TimeSlot,
            request.Latitude, request.Longitude);

        await _bookingRepo.AddAsync(booking, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return BookingDto.FromEntity(booking, provider);
    }
}
