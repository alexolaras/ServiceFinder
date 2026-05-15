using ServiceFinder.Domain.Common;
using ServiceFinder.Domain.Events;

namespace ServiceFinder.Domain.Entities;

public class Review : BaseEntity
{
    public Guid UserId { get; private set; }
    public Guid ProviderId { get; private set; }
    public double Rating { get; private set; }
    public string Comment { get; private set; } = string.Empty;

    // Navigation
    public User User { get; private set; } = null!;
    public ServiceProvider Provider { get; private set; } = null!;

    private Review() { }

    public static Review Create(Guid userId, Guid providerId, double rating, string comment)
    {
        if (rating < 1 || rating > 5)
            throw new ArgumentOutOfRangeException(nameof(rating), "Rating must be between 1 and 5.");

        var review = new Review
        {
            UserId = userId,
            ProviderId = providerId,
            Rating = rating,
            Comment = comment,
        };
        review.AddDomainEvent(new ReviewCreatedEvent(review.Id, userId, providerId, rating));
        return review;
    }
}
