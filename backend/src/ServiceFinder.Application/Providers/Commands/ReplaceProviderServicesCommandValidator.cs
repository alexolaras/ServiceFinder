using FluentValidation;

namespace ServiceFinder.Application.Providers.Commands;

public sealed class ReplaceProviderServicesCommandValidator : AbstractValidator<ReplaceProviderServicesCommand>
{
    private const int MaxServices = 50;

    public ReplaceProviderServicesCommandValidator()
    {
        RuleFor(x => x.Services)
            .NotNull()
            .Must(s => s.Count <= MaxServices)
            .WithMessage($"Cannot have more than {MaxServices} services.");

        RuleForEach(x => x.Services).ChildRules(service =>
        {
            service.RuleFor(s => s.Name)
                .NotEmpty()
                .MaximumLength(200);

            service.RuleFor(s => s.BasePrice)
                .GreaterThanOrEqualTo(0);
        });
    }
}
