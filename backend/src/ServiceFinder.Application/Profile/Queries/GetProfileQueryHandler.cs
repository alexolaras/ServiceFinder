using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Profile.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Profile.Queries;

public sealed class GetProfileQueryHandler : IRequestHandler<GetProfileQuery, ProfileDto>
{
    private readonly IUserRepository _userRepo;
    private readonly ICurrentUserService _currentUser;

    public GetProfileQueryHandler(IUserRepository userRepo, ICurrentUserService currentUser)
    {
        _userRepo = userRepo;
        _currentUser = currentUser;
    }

    public async Task<ProfileDto> Handle(GetProfileQuery request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var user = await _userRepo.GetByIdAsync(userId, ct)
            ?? throw new NotFoundException("User", userId);

        return new ProfileDto
        {
            Id = user.Id.ToString(),
            Name = user.Name,
            Email = user.Email,
            Phone = user.Phone,
            AvatarUrl = user.AvatarUrl,
            Address = user.Address,
            Location = user.Address,
            Role = user.Role.ToString(),
            TotalBookings = user.Bookings.Count,
            ProvidersSaved = 0, // TODO: populate when favorites feature is implemented
            ReviewsGiven = user.Reviews.Count,
        };
    }
}
