using FluentValidation;

namespace ServiceFinder.Application.Providers.Commands;

public sealed class UpdateProviderProfileCommandValidator : AbstractValidator<UpdateProviderProfileCommand>
{
    public UpdateProviderProfileCommandValidator()
    {
        RuleFor(x => x.Name)
            .MaximumLength(100)
            .When(x => x.Name is not null);

        RuleFor(x => x.Description)
            .MaximumLength(500)
            .When(x => x.Description is not null);

        RuleFor(x => x.Phone)
            .MaximumLength(20)
            .When(x => x.Phone is not null);

        RuleFor(x => x.Bio)
            .MaximumLength(1000)
            .When(x => x.Bio is not null);

        RuleFor(x => x.Specialty)
            .MaximumLength(100)
            .When(x => x.Specialty is not null);
    }
}
