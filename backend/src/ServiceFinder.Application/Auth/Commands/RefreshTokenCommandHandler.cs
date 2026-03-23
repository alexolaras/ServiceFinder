using MediatR;
using ServiceFinder.Application.Auth.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Auth.Commands;

public sealed class RefreshTokenCommandHandler : IRequestHandler<RefreshTokenCommand, TokenDto>
{
    private readonly IUserRepository _userRepo;
    private readonly IJwtService _jwtService;
    private readonly IUnitOfWork _unitOfWork;

    public RefreshTokenCommandHandler(
        IUserRepository userRepo,
        IJwtService jwtService,
        IUnitOfWork unitOfWork)
    {
        _userRepo = userRepo;
        _jwtService = jwtService;
        _unitOfWork = unitOfWork;
    }

    public async Task<TokenDto> Handle(RefreshTokenCommand request, CancellationToken ct)
    {
        var userId = _jwtService.ValidateAccessToken(request.AccessToken)
            ?? throw new DomainException("Invalid access token.");

        var user = await _userRepo.GetByIdAsync(userId, ct)
            ?? throw new NotFoundException("User", userId);

        if (user.RefreshToken != request.RefreshToken || user.RefreshTokenExpiryTime <= DateTime.UtcNow)
            throw new DomainException("Invalid or expired refresh token.");

        var newAccessToken = _jwtService.GenerateAccessToken(user);
        var newRefreshToken = _jwtService.GenerateRefreshToken();

        user.SetRefreshToken(newRefreshToken, DateTime.UtcNow.AddDays(7));
        await _userRepo.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new TokenDto(newAccessToken, newRefreshToken);
    }
}
