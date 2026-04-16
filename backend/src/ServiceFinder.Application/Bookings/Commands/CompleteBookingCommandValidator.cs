using FluentValidation;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed class CompleteBookingCommandValidator : AbstractValidator<CompleteBookingCommand>
{
    public CompleteBookingCommandValidator()
    {
        RuleFor(x => x.BookingId).NotEmpty()
            .Must(id => Guid.TryParse(id, out _))
            .WithMessage("BookingId must be a valid GUID.");
    }
}
