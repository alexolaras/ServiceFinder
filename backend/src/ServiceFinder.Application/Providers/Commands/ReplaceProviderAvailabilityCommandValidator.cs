using System.Globalization;
using System.Text.RegularExpressions;
using FluentValidation;

namespace ServiceFinder.Application.Providers.Commands;

public sealed partial class ReplaceProviderAvailabilityCommandValidator
    : AbstractValidator<ReplaceProviderAvailabilityCommand>
{
    private static readonly HashSet<string> ValidDays = new(StringComparer.Ordinal)
    {
        "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"
    };

    [GeneratedRegex(@"^(?<sh>\d{2}):(?<sm>\d{2})-(?<eh>\d{2}):(?<em>\d{2})$")]
    private static partial Regex SlotRegex();

    public ReplaceProviderAvailabilityCommandValidator()
    {
        RuleFor(x => x.Availability)
            .NotNull()
            .Must(a => a.Keys.All(ValidDays.Contains))
            .WithMessage("Day keys must be one of Monday..Sunday.");

        RuleFor(x => x.Availability)
            .Must(a => a.Values.All(slots => slots.All(IsValidSlot)))
            .WithMessage("Each slot must match HH:mm-HH:mm with start < end.");
    }

    private static bool IsValidSlot(string slot)
    {
        var match = SlotRegex().Match(slot);
        if (!match.Success) return false;

        var sh = int.Parse(match.Groups["sh"].Value, CultureInfo.InvariantCulture);
        var sm = int.Parse(match.Groups["sm"].Value, CultureInfo.InvariantCulture);
        var eh = int.Parse(match.Groups["eh"].Value, CultureInfo.InvariantCulture);
        var em = int.Parse(match.Groups["em"].Value, CultureInfo.InvariantCulture);

        if (sh is < 0 or > 23 || eh is < 0 or > 23) return false;
        if (sm is < 0 or > 59 || em is < 0 or > 59) return false;

        var start = sh * 60 + sm;
        var end = eh * 60 + em;
        return start < end;
    }
}
