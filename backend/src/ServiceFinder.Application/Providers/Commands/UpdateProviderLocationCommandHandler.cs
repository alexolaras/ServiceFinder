using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;
using ServiceFinder.Domain.ValueObjects;

namespace ServiceFinder.Application.Providers.Commands;

public sealed class UpdateProviderLocationCommandHandler
    : IRequestHandler<UpdateProviderLocationCommand, Unit>
{
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public UpdateProviderLocationCommandHandler(
        IProviderRepository providerRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _providerRepo = providerRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<Unit> Handle(UpdateProviderLocationCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var provider = await _providerRepo.GetByUserIdAsync(userId, ct)
            ?? throw new NotFoundException("Provider", userId);

        provider.UpdateLocation(new Location(request.Latitude, request.Longitude));
        await _providerRepo.UpdateAsync(provider, ct);
        await _unitOfWork.SaveChangesAsync(ct);

        return Unit.Value;
    }
}
