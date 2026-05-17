using FluentValidation;

namespace ServiceFinder.Application.Bookings.Commands;

public sealed class CreateBookingCommandValidator : AbstractValidator<CreateBookingCommand>
{
    public CreateBookingCommandValidator()
    {
        RuleFor(x => x.ProviderId).NotEmpty();
        RuleFor(x => x.ScheduledAt).GreaterThan(DateTime.UtcNow)
            .WithMessage("Booking must be scheduled in the future.");

        RuleFor(x => x)
            .Must(HasAddressOrCoordinates)
            .WithName("Location")
            .WithMessage("Either an address or a map location is required so the provider can navigate to you.");

        When(x => !string.IsNullOrWhiteSpace(x.Address), () =>
        {
            RuleFor(x => x.Address!)
                .MinimumLength(5)
                .WithMessage("Address is too short.");
        });

        RuleFor(x => x)
            .Must(x => (x.Latitude is null) == (x.Longitude is null))
            .WithName("Coordinates")
            .WithMessage("Latitude and longitude must be provided together.");

        When(x => x.Latitude.HasValue, () =>
        {
            RuleFor(x => x.Latitude!.Value)
                .InclusiveBetween(-90, 90)
                .WithMessage("Latitude must be between -90 and 90.");
        });

        When(x => x.Longitude.HasValue, () =>
        {
            RuleFor(x => x.Longitude!.Value)
                .InclusiveBetween(-180, 180)
                .WithMessage("Longitude must be between -180 and 180.");
        });
    }

    private static bool HasAddressOrCoordinates(CreateBookingCommand cmd)
        => !string.IsNullOrWhiteSpace(cmd.Address)
           || (cmd.Latitude.HasValue && cmd.Longitude.HasValue);
}
