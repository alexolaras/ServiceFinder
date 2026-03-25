using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Auth.Commands;

public sealed class LogoutCommandHandler : IRequestHandler<LogoutCommand>
{
    private readonly ICurrentUserService _currentUserService;
    private readonly IUserRepository _userRepo;
    private readonly IUnitOfWork _unitOfWork;

    public LogoutCommandHandler(
        ICurrentUserService currentUserService,
        IUserRepository userRepo,
        IUnitOfWork unitOfWork)
    {
        _currentUserService = currentUserService;
        _userRepo = userRepo;
        _unitOfWork = unitOfWork;
    }

    public async Task Handle(LogoutCommand request, CancellationToken ct)
    {
        var userId = _currentUserService.UserId
            ?? throw new DomainException("Authenticated user not found.");

        var user = await _userRepo.GetByIdAsync(userId, ct)
            ?? throw new NotFoundException("User", userId);

        user.RevokeRefreshToken();
        await _userRepo.UpdateAsync(user, ct);
        await _unitOfWork.SaveChangesAsync(ct);
    }
}
