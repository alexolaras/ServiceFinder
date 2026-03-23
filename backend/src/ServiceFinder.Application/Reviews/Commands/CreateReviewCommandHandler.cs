using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Reviews.Commands;

public sealed class CreateReviewCommandHandler : IRequestHandler<CreateReviewCommand, ReviewDto>
{
    private readonly IReviewRepository _reviewRepo;
    private readonly IUserRepository _userRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public CreateReviewCommandHandler(
        IReviewRepository reviewRepo,
        IUserRepository userRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _reviewRepo = reviewRepo;
        _userRepo = userRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<ReviewDto> Handle(CreateReviewCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var providerId = Guid.Parse(request.ProviderId);

        var alreadyReviewed = await _reviewRepo.HasUserReviewedProviderAsync(userId, providerId, ct);
        if (alreadyReviewed)
            throw new DomainException("You have already reviewed this provider.");

        var user = await _userRepo.GetByIdAsync(userId, ct)
            ?? throw new NotFoundException("User", userId);

        var review = Review.Create(userId, providerId, request.Rating, request.Comment);

        await _reviewRepo.AddAsync(review, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new ReviewDto
        {
            Id = review.Id.ToString(),
            UserName = user.Name,
            UserAvatar = user.AvatarUrl,
            Rating = review.Rating,
            Date = review.CreatedAt,
            Comment = review.Comment,
        };
    }
}
