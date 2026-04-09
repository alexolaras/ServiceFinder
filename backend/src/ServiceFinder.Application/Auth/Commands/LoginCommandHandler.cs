using MediatR;
using ServiceFinder.Application.Auth.DTOs;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;
using BCrypt.Net;

namespace ServiceFinder.Application.Auth.Commands;

public sealed class LoginCommandHandler : IRequestHandler<LoginCommand, AuthResponseDto>
{
    private readonly IUserRepository _userRepo;
    private readonly IJwtService _jwtService;
    private readonly IUnitOfWork _unitOfWork;

    public LoginCommandHandler(
        IUserRepository userRepo,
        IJwtService jwtService,
        IUnitOfWork unitOfWork)
    {
        _userRepo = userRepo;
        _jwtService = jwtService;
        _unitOfWork = unitOfWork;
    }

    public async Task<AuthResponseDto> Handle(LoginCommand request, CancellationToken ct)
    {
        var user = await _userRepo.GetByEmailAsync(request.Email, ct)
            ?? throw new DomainException("Invalid email or password.");

        if (!BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
            throw new DomainException("Invalid email or password.");

        var accessToken = _jwtService.GenerateAccessToken(user);
        var refreshToken = _jwtService.GenerateRefreshToken();

        user.SetRefreshToken(refreshToken, DateTime.UtcNow.AddDays(7));
        await _userRepo.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return new AuthResponseDto(
            new UserDto(user.Id.ToString(), user.Name, user.Email, user.Phone, user.AvatarUrl, user.Role.ToString()),
            new TokenDto(accessToken, refreshToken));
    }
}
