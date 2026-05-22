using MediatR;
using ServiceFinder.Application.Categories.DTOs;
using ServiceFinder.Application.Categories.Localization;
using ServiceFinder.Domain.Repositories;
using System.Globalization;

namespace ServiceFinder.Application.Categories.Queries;

public sealed class GetCategoriesQueryHandler
    : IRequestHandler<GetCategoriesQuery, List<CategoryDto>>
{
    private readonly ICategoryRepository _repo;

    public GetCategoriesQueryHandler(ICategoryRepository repo) => _repo = repo;

    public async Task<List<CategoryDto>> Handle(GetCategoriesQuery request, CancellationToken ct)
    {
        var categories = await _repo.GetAllAsync(ct);

        var culture = CultureInfo.CurrentUICulture;

        return categories
            .Select(c => new CategoryDto
            {
                Id = c.Id.ToString(),
                Name = CategoryLocalization.Localize(c.NameKey, c.Name, culture),
                Description = c.Description,
                IconUrl = c.IconUrl,
                Emoji = c.Emoji,
                ColorValue = c.ColorValue,
                ProviderCount = c.Providers.Count,
            })
            .OrderBy(c => c.Name, StringComparer.Create(culture, ignoreCase: false))
            .ToList();
    }
}
