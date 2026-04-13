using ServiceFinder.Domain.Entities;

namespace ServiceFinder.Application.Providers.DTOs;

internal static class MyProviderDtoMapper
{
    public static MyProviderDto ToDto(ServiceProvider provider)
    {
        return new MyProviderDto
        {
            Id = provider.Id.ToString(),
            Name = provider.Name,
            CategoryId = provider.CategoryId.ToString(),
            Description = provider.Description,
            Phone = provider.Phone,
            Bio = provider.Bio,
            Specialty = provider.Specialty,
            Latitude = provider.Location.Latitude,
            Longitude = provider.Location.Longitude,
            IsAvailable = provider.IsAvailable,
            Verified = provider.Verified,
            Rating = provider.CalculateAverageRating(),
            ReviewCount = provider.Reviews.Count,
            AvatarUrl = provider.AvatarUrl,
            CoverImageUrl = provider.CoverImageUrl,
            Services = provider.Services.Select(s => new ProviderServiceDto
            {
                Id = s.Id.ToString(),
                Name = s.Name,
                BasePrice = s.BasePrice,
            }).ToList(),
            Availability = provider.Availabilities
                .GroupBy(a => a.DayOfWeek)
                .ToDictionary(g => g.Key, g => g.Select(a => a.TimeSlot).ToList()),
        };
    }
}
