using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Entities;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Notifications.Commands;

public sealed class RegisterDeviceTokenCommandHandler : IRequestHandler<RegisterDeviceTokenCommand, Unit>
{
    private readonly IDeviceTokenRepository _repo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public RegisterDeviceTokenCommandHandler(
        IDeviceTokenRepository repo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _repo = repo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<Unit> Handle(RegisterDeviceTokenCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId ?? throw new DomainException("Not authenticated.");

        var existing = await _repo.GetByTokenAsync(request.Token, ct);
        if (existing is null)
        {
            await _repo.AddAsync(DeviceToken.Create(userId, request.Token, request.Platform), ct);
        }
        else
        {
            if (existing.UserId != userId) existing.Reassign(userId);
            else existing.TouchLastSeen();
            if (existing.Platform != request.Platform) existing.UpdatePlatform(request.Platform);
        }

        await _unitOfWork.SaveChangesAsync(ct);
        return Unit.Value;
    }
}
