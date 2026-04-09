using MediatR;
using ServiceFinder.Application.Auth.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Enums;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;
using ServiceFinder.Domain.ValueObjects;

namespace ServiceFinder.Application.Providers.Commands;

public sealed class CreateProviderCommandHandler
    : IRequestHandler<CreateProviderCommand, CreateProviderResponseDto>
{
    private readonly IProviderRepository _providerRepo;
    private readonly IUserRepository _userRepo;
    private readonly ICategoryRepository _categoryRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IJwtService _jwtService;
    private readonly IUnitOfWork _unitOfWork;

    public CreateProviderCommandHandler(
        IProviderRepository providerRepo,
        IUserRepository userRepo,
        ICategoryRepository categoryRepo,
        ICurrentUserService currentUser,
        IJwtService jwtService,
        IUnitOfWork unitOfWork)
    {
        _providerRepo = providerRepo;
        _userRepo = userRepo;
        _categoryRepo = categoryRepo;
        _currentUser = currentUser;
        _jwtService = jwtService;
        _unitOfWork = unitOfWork;
    }

    public async Task<CreateProviderResponseDto> Handle(CreateProviderCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var user = await _userRepo.GetByIdAsync(userId, ct)
            ?? throw new NotFoundException("User", userId);

        var existingProvider = await _providerRepo.GetByUserIdAsync(userId, ct);
        if (existingProvider is not null)
            throw new DomainException("User is already registered as a provider.");

        var category = await _categoryRepo.GetByIdAsync(request.CategoryId, ct)
            ?? throw new NotFoundException("Category", request.CategoryId);

        var location = new Location(request.Latitude, request.Longitude);

        var provider = ServiceProvider.Create(
            userId,
            request.Name,
            category.Id,
            location,
            request.Description,
            request.Phone,
            request.Bio,
            request.Specialty);

        user.SetRole(UserRole.Provider);

        await _providerRepo.AddAsync(provider, ct);
        await _userRepo.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        var accessToken = _jwtService.GenerateAccessToken(user);
        var refreshToken = _jwtService.GenerateRefreshToken();
        user.SetRefreshToken(refreshToken, DateTime.UtcNow.AddDays(7));
        await _userRepo.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new CreateProviderResponseDto
        {
            ProviderId = provider.Id.ToString(),
            Name = provider.Name,
            CategoryId = provider.CategoryId.ToString(),
            Latitude = location.Latitude,
            Longitude = location.Longitude,
            Description = provider.Description,
            Phone = provider.Phone,
            Bio = provider.Bio,
            Specialty = provider.Specialty,
            Tokens = new TokenDto(accessToken, refreshToken),
        };
    }
}
