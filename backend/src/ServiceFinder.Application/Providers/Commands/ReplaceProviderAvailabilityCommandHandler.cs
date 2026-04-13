using MediatR;
using ServiceFinder.Application.Common.Interfaces;
using ServiceFinder.Application.Providers.DTOs;
using ServiceFinder.Domain.Exceptions;
using ServiceFinder.Domain.Repositories;

namespace ServiceFinder.Application.Providers.Commands;

public sealed class ReplaceProviderAvailabilityCommandHandler
    : IRequestHandler<ReplaceProviderAvailabilityCommand, MyProviderDto>
{
    private readonly IProviderRepository _providerRepo;
    private readonly ICurrentUserService _currentUser;
    private readonly IUnitOfWork _unitOfWork;

    public ReplaceProviderAvailabilityCommandHandler(
        IProviderRepository providerRepo,
        ICurrentUserService currentUser,
        IUnitOfWork unitOfWork)
    {
        _providerRepo = providerRepo;
        _currentUser = currentUser;
        _unitOfWork = unitOfWork;
    }

    public async Task<MyProviderDto> Handle(ReplaceProviderAvailabilityCommand request, CancellationToken ct)
    {
        var userId = _currentUser.UserId
            ?? throw new DomainException("Not authenticated.");

        var providerId = await _providerRepo.GetIdByUserIdAsync(userId, ct)
            ?? throw new NotFoundException("Provider", userId);

        await _providerRepo.ReplaceAvailabilityAsync(providerId, request.Availability, ct);

        await _unitOfWork.SaveChangesAsync(ct);

        var provider = await _providerRepo.GetByUserIdAsync(userId, ct)
            ?? throw new NotFoundException("Provider", userId);

        return MyProviderDtoMapper.ToDto(provider);
    }
}
