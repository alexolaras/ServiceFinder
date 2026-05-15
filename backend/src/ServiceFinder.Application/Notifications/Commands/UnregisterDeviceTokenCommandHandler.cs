using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Notifications.Commands;

public sealed class UnregisterDeviceTokenCommandHandler : IRequestHandler<UnregisterDeviceTokenCommand, Unit>
{
    private readonly IDeviceTokenRepository _repo;
    private readonly IUnitOfWork _unitOfWork;

    public UnregisterDeviceTokenCommandHandler(IDeviceTokenRepository repo, IUnitOfWork unitOfWork)
    {
        _repo = repo;
        _unitOfWork = unitOfWork;
    }

    public async Task<Unit> Handle(UnregisterDeviceTokenCommand request, CancellationToken ct)
    {
        await _repo.DeleteByTokenAsync(request.Token, ct);
        await _unitOfWork.SaveChangesAsync(ct);
        return Unit.Value;
    }
}
