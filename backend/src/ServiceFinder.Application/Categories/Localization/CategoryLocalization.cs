using System.Globalization;
using System.Resources;

namespace ServiceFinder.Application.Categories.Localization;

public static class CategoryLocalization
{
    private static readonly ResourceManager ResourceManager = new(
        "ServiceFinder.Application.Resources.CategoryStrings",
        typeof(CategoryLocalization).Assembly);

    public static string Localize(string key, string fallback, CultureInfo? culture = null)
    {
        culture ??= CultureInfo.CurrentUICulture;
        return ResourceManager.GetString(key, culture) ?? fallback;
    }
}